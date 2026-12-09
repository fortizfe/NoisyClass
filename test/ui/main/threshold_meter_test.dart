import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/main/widgets/threshold_marker_shape.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  ListeningViewModel? listeningCreated;
  PlaygroundViewModel? playgroundCreated;
  AlertViewModel? alertCreated;

  // Created inside the test body: their streams live in its fake-async zone.
  ListeningViewModel listening() =>
      listeningCreated ??= listeningViewModel(microphone);
  PlaygroundViewModel playground() => playgroundCreated ??= playgroundViewModel(
    listening(),
    settings: settings,
  );
  AlertViewModel alert() =>
      alertCreated ??= alertViewModel(listening(), playground(), settings);

  setUp(() {
    microphone = FakeMicrophoneService();
    settings = ballSettingsRepository();
    listeningCreated = null;
    playgroundCreated = null;
    alertCreated = null;
  });

  tearDown(() {
    alertCreated?.dispose();
    playgroundCreated?.dispose();
    listeningCreated?.dispose();
  });

  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    await listening().start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening(),
      playground: playground(),
      alert: alert(),
      size: size,
      locale: locale,
      brightness: brightness,
      textScale: textScale,
    );
  }

  /// Loud sound (level ≈ 80) until the meter has followed it.
  Future<void> makeNoise(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      microphone.emit(loudPcm());
    }
    await tester.pump();
    await tester.pump(MotionTokens.fade * 2);
  }

  Finder slider() => find.byType(Slider);

  Slider sliderWidget(WidgetTester tester) => tester.widget<Slider>(slider());

  /// The slider's own node (the one a screen reader focuses).
  SemanticsNode sliderSemantics(WidgetTester tester) {
    SemanticsNode? found;
    bool visit(SemanticsNode node) {
      if (node.flagsCollection.isSlider) found = node;
      if (found == null) node.visitChildren(visit);
      return found == null;
    }

    visit(tester.getSemantics(slider()));
    return found!;
  }

  /// Where the marker of [threshold] is drawn: that share of the bar.
  Offset markerAt(WidgetTester tester, int threshold) {
    final bar = tester.getRect(find.byType(MeterBar));
    return Offset(
      bar.left + bar.width * threshold / 100,
      tester.getCenter(slider()).dy,
    );
  }

  ThresholdMarkerShape marker(WidgetTester tester) =>
      SliderTheme.of(tester.element(slider())).thumbShape!
          as ThresholdMarkerShape;

  bool sliderFocused(WidgetTester tester) => tester
      .widgetList<Focus>(
        find.descendant(of: slider(), matching: find.byType(Focus)),
      )
      .any((focus) => focus.focusNode?.hasFocus ?? false);

  for (final size in [compactSize, expandedSize]) {
    group('at $size', () {
      testWidgets('a marker of the threshold (60) on the bar, with its label', (
        tester,
      ) async {
        await pumpMain(tester, size: size);
        expect(sliderWidget(tester).value, 60);
        expect(sliderWidget(tester).min, 0);
        expect(sliderWidget(tester).max, 100);
        expect(sliderWidget(tester).divisions, 100);
        expect(find.text('Threshold 60'), findsOneWidget);
        // The control reaches half a touch target past each end of the
        // bar (so the marker can be grabbed at 0 and 100); value N sits at
        // N % of the bar.
        final bar = tester.getRect(find.byType(MeterBar));
        final control = tester.getRect(slider());
        expect(control.left, bar.left - 24);
        expect(control.right, bar.right + 24);
        expect(control.height, greaterThanOrEqualTo(48));
        // A dark vertical bar: distinguishable by its shape.
        final shape = marker(tester);
        expect(shape.size.height, greaterThan(shape.size.width * 4));
        expect(shape.opacity, 1);
      });

      testWidgets('dragging the marker moves the threshold', (tester) async {
        await pumpMain(tester, size: size);
        final bar = tester.getRect(find.byType(MeterBar));
        await tester.dragFrom(markerAt(tester, 60), Offset(bar.width * 0.2, 0));
        await tester.pumpAndSettle();
        expect(settings.settings.threshold, 80);
        expect(find.text('Threshold 80'), findsOneWidget);
      });

      testWidgets('at 0 and 100 the whole 48 px grab area works', (
        tester,
      ) async {
        await settings.update(const AppSettings(threshold: 0));
        await pumpMain(tester, size: size);
        final bar = tester.getRect(find.byType(MeterBar));
        // 20 px outside the bar, still within the marker's 48 px.
        await tester.dragFrom(
          markerAt(tester, 0) - const Offset(20, 0),
          Offset(bar.width * 0.1, 0),
        );
        await tester.pumpAndSettle();
        expect(settings.settings.threshold, 10);

        await settings.update(const AppSettings(threshold: 100));
        // The marker glides to its new place.
        await tester.pumpAndSettle();
        await tester.dragFrom(
          markerAt(tester, 100) + const Offset(20, 0),
          Offset(-bar.width * 0.1, 0),
        );
        await tester.pumpAndSettle();
        expect(settings.settings.threshold, 90);
      });

      testWidgets('a tap elsewhere on the bar does not move it', (
        tester,
      ) async {
        await pumpMain(tester, size: size);
        await tester.tapAt(markerAt(tester, 20));
        await tester.pumpAndSettle();
        expect(settings.settings.threshold, 60);
      });
    });
  }

  testWidgets('arrow keys move it in steps of 1, between 0 and 100', (
    tester,
  ) async {
    await pumpMain(tester);
    for (var i = 0; i < 5 && !sliderFocused(tester); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(sliderFocused(tester), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(settings.settings.threshold, 61);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(settings.settings.threshold, 59);

    await settings.update(const AppSettings(threshold: 100));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(settings.settings.threshold, 100);
  });

  testWidgets('screen readers hear "Threshold: N"; it can be adjusted', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpMain(tester);
    expect(
      sliderSemantics(tester),
      isSemantics(
        value: 'Threshold: 60',
        increasedValue: 'Threshold: 61',
        decreasedValue: 'Threshold: 59',
        isSlider: true,
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('in Spanish', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMain(tester, locale: const Locale('es'));
    expect(find.text('Umbral 60'), findsOneWidget);
    expect(sliderSemantics(tester).value, 'Umbral: 60');
    handle.dispose();
  });

  testWidgets('follows a change made elsewhere (Settings, HU-06)', (
    tester,
  ) async {
    await pumpMain(tester);
    await settings.update(const AppSettings(threshold: 35));
    await tester.pump();
    expect(sliderWidget(tester).value, 35);
    expect(find.text('Threshold 35'), findsOneWidget);
  });

  group('alert off (D7)', () {
    for (final brightness in Brightness.values) {
      testWidgets('${brightness.name}: an opaque contour keeps it ≥ 3:1 over '
          'the fill', (tester) async {
        await settings.update(const AppSettings(alertEnabled: false));
        await pumpMain(tester, brightness: brightness);
        final contour = brightness == Brightness.light
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF000000);
        expect(marker(tester).outline, contour);
        // Drawn opaque even though the marker is dimmed to 60 %.
        expect(tester.renderObject(slider()), paints..rrect(color: contour));
      });
    }

    testWidgets('the marker stays, dimmed to 60 %, says "Alert off"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await settings.update(const AppSettings(alertEnabled: false));
      await pumpMain(tester);
      expect(marker(tester).opacity, 0.6);
      expect(find.text('Threshold 60 · Alert off'), findsOneWidget);
      expect(sliderSemantics(tester).value, 'Threshold: 60, alert off');
      handle.dispose();
    });

    testWidgets('and it can still be moved', (tester) async {
      await settings.update(const AppSettings(alertEnabled: false));
      await pumpMain(tester);
      final bar = tester.getRect(find.byType(MeterBar));
      await tester.dragFrom(markerAt(tester, 60), Offset(-bar.width * 0.1, 0));
      await tester.pumpAndSettle();
      expect(settings.settings.threshold, 50);
    });

    testWidgets('Spanish: "Aviso desactivado"', (tester) async {
      final handle = tester.ensureSemantics();
      await settings.update(const AppSettings(alertEnabled: false));
      await pumpMain(tester, locale: const Locale('es'));
      expect(find.text('Umbral 60 · Aviso desactivado'), findsOneWidget);
      expect(sliderSemantics(tester).value, 'Umbral: 60, aviso desactivado');
      handle.dispose();
    });
  });

  group('over the threshold: never by colour alone', () {
    for (final size in [compactSize, expandedSize]) {
      testWidgets('▲ and "Above the threshold" at $size', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpMain(tester, size: size);
        expect(find.text('Above the threshold'), findsNothing);
        expect(tester.widget<MeterBar>(find.byType(MeterBar)).over, isFalse);

        await makeNoise(tester);
        final level = listening().level.value.round();
        expect(level, greaterThan(60));
        expect(find.text('Above the threshold'), findsOneWidget);
        expect(find.byIcon(Icons.arrow_drop_up_rounded), findsOneWidget);
        expect(tester.widget<MeterBar>(find.byType(MeterBar)).over, isTrue);
        expect(
          find.bySemanticsLabel(
            'Noise level: $level out of 100, above the threshold',
          ),
          findsOneWidget,
        );
        handle.dispose();
      });
    }

    for (final size in [compactSize, expandedSize]) {
      testWidgets('crossing the threshold moves nothing at $size', (
        tester,
      ) async {
        await pumpMain(tester, size: size);
        final bar = tester.getRect(find.byType(MeterBar));
        await makeNoise(tester);
        expect(find.text('Above the threshold'), findsOneWidget);
        expect(tester.getRect(find.byType(MeterBar)), bar);
      });
    }

    testWidgets('not with the alert off', (tester) async {
      await settings.update(const AppSettings(alertEnabled: false));
      await pumpMain(tester);
      await makeNoise(tester);
      expect(find.text('Above the threshold'), findsNothing);
      expect(tester.widget<MeterBar>(find.byType(MeterBar)).over, isFalse);
    });

    testWidgets('Spanish: "Por encima del umbral"', (tester) async {
      await pumpMain(tester, locale: const Locale('es'));
      await makeNoise(tester);
      expect(find.text('Por encima del umbral'), findsOneWidget);
    });
  });

  for (final size in [compactSize, expandedSize]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'a11y guidelines over the threshold, $size, ${brightness.name}',
        (tester) async {
          final handle = tester.ensureSemantics();
          await pumpMain(tester, size: size, brightness: brightness);
          await makeNoise(tester);
          await expectAccessibilityGuidelines(tester);
          handle.dispose();
        },
      );
    }
  }

  group('small phone 320×640, text at 200 %', () {
    const small = Size(320, 640);
    for (final alertEnabled in [true, false]) {
      testWidgets('alert ${alertEnabled ? 'on' : 'off'}: nothing leaves the '
          'screen', (tester) async {
        final handle = tester.ensureSemantics();
        await settings.update(AppSettings(alertEnabled: alertEnabled));
        await pumpMain(
          tester,
          size: small,
          textScale: 2,
          locale: const Locale('es'),
        );
        await makeNoise(tester);
        expect(tester.takeException(), isNull);
        final screen = Offset.zero & small;
        final mic = tester.getRect(findTooltip('Apagar micrófono'));
        expect(screen.contains(mic.bottomRight), isTrue);
        // The full label stays with screen readers.
        expect(
          sliderSemantics(tester).value,
          alertEnabled ? 'Umbral: 60' : 'Umbral: 60, aviso desactivado',
        );
        handle.dispose();
      });
    }
  });
}
