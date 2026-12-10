import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/main/widgets/meter_value_text.dart';
import 'package:noisyclass/ui/main/widgets/mic_toggle_button.dart';
import 'package:noisyclass/ui/main/widgets/threshold_pill.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

/// Distance from the pill's edge on the mark side to the mark's centre.
const anchor = 9.5;

/// Space between the control's edge and the bar: [anchor] + focus ring.
const inset = 13.5;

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
    bool disableAnimations = false,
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
      disableAnimations: disableAnimations,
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

  bool sliderFocused(WidgetTester tester) => tester
      .widgetList<Focus>(
        find.descendant(of: slider(), matching: find.byType(Focus)),
      )
      .any((focus) => focus.focusNode?.hasFocus ?? false);

  Finder pill() => find.byType(ThresholdPill);

  ThresholdPill pillWidget(WidgetTester tester) =>
      tester.widget<ThresholdPill>(pill());

  /// The vertical mark inside the pill, at the exact value.
  Finder mark() => find.descendant(
    of: pill(),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is SizedBox &&
          widget.width == AppSpacing.thresholdMarkWidth &&
          widget.height == AppSpacing.thresholdMarkHeight,
    ),
  );

  Finder label() => find.descendant(of: pill(), matching: find.byType(Text));

  Finder shape({required bool filled}) => find.descendant(
    of: pill(),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is ShapeDecoration &&
          ((widget.decoration as ShapeDecoration).color != null) == filled,
    ),
  );

  /// The capsule (filled, with its contour).
  Finder capsule() => shape(filled: true);

  /// The focus ring around the capsule.
  Finder ring() => shape(filled: false);

  ShapeDecoration decorationOf(WidgetTester tester, Finder finder) =>
      tester.widget<DecoratedBox>(finder).decoration as ShapeDecoration;

  Color markColor(WidgetTester tester) =>
      (tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: mark(),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration)
          .color!;

  Rect bar(WidgetTester tester) => tester.getRect(find.byType(MeterBar));

  /// Where [threshold] is on the bar.
  double valueX(WidgetTester tester, int threshold) =>
      bar(tester).left + bar(tester).width * threshold / 100;

  /// The mark is at the exact value, the text beside it without covering
  /// it, and the pill never more than [anchor] past either end of the bar.
  void expectPillAt(WidgetTester tester, int threshold) {
    final reason = 'threshold $threshold';
    final markRect = tester.getRect(mark());
    expect(
      markRect.center.dx,
      moreOrLessEquals(valueX(tester, threshold), epsilon: 0.01),
      reason: reason,
    );
    final pillRect = tester.getRect(capsule());
    expect(
      pillRect.left,
      greaterThanOrEqualTo(bar(tester).left - anchor - 0.01),
      reason: reason,
    );
    expect(
      pillRect.right,
      lessThanOrEqualTo(bar(tester).right + anchor + 0.01),
      reason: reason,
    );
    final text = tester.getRect(label());
    expect(
      text.left >= markRect.right || text.right <= markRect.left,
      isTrue,
      reason: '$reason: the text covers the mark',
    );
  }

  /// The threshold in the settings, every time it is saved.
  List<int> savedThresholds() {
    final saved = <int>[];
    settings.addListener(() => saved.add(settings.settings.threshold));
    return saved;
  }

  for (final size in [compactSize, expandedSize]) {
    group('at $size', () {
      testWidgets('a pill "Threshold 60" on the bar, the mark at 60 %, the '
          'text left of it, nothing under the bar', (tester) async {
        await pumpMain(tester, size: size);
        expect(sliderWidget(tester).value, 60);
        expect(sliderWidget(tester).min, 0);
        expect(sliderWidget(tester).max, 100);
        expect(sliderWidget(tester).divisions, 100);
        // The only "Threshold 60" is the pill's.
        expect(find.text('Threshold 60'), findsOneWidget);
        expect(
          find.descendant(of: pill(), matching: find.text('Threshold 60')),
          findsOneWidget,
        );
        expectPillAt(tester, 60);
        expect(
          tester.getRect(label()).right,
          lessThanOrEqualTo(tester.getRect(mark()).left),
        );
        expect(pillWidget(tester).textOnRight, isFalse);
        // Nothing of the threshold below the bar.
        final pillRect = tester.getRect(pill());
        expect(
          pillRect.bottom,
          lessThanOrEqualTo(tester.getRect(slider()).bottom),
        );
      });

      testWidgets('at 30 the text is right of the mark', (tester) async {
        await settings.update(const AppSettings(threshold: 30));
        await pumpMain(tester, size: size);
        expectPillAt(tester, 30);
        expect(
          tester.getRect(label()).left,
          greaterThanOrEqualTo(tester.getRect(mark()).right),
        );
        expect(pillWidget(tester).textOnRight, isTrue);
      });

      testWidgets('the mark is at the exact value at 0, 1, 50, 99 and 100', (
        tester,
      ) async {
        await settings.update(const AppSettings(threshold: 0));
        await pumpMain(tester, size: size);
        for (final threshold in [0, 1, 50, 99, 100]) {
          await settings.update(AppSettings(threshold: threshold));
          await tester.pump();
          expectPillAt(tester, threshold);
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('a 48 px tall target; the bar 13.5 px inside the control', (
        tester,
      ) async {
        await pumpMain(tester, size: size);
        expect(
          tester.getSize(pill()).height,
          greaterThanOrEqualTo(AppSpacing.minTarget),
        );
        expect(
          tester.getSize(capsule()).height,
          greaterThanOrEqualTo(AppSpacing.thresholdPillHeight),
        );
        final control = tester.getRect(slider());
        expect(control.left, moreOrLessEquals(bar(tester).left - inset));
        expect(control.right, moreOrLessEquals(bar(tester).right + inset));
        expect(control.height, greaterThanOrEqualTo(AppSpacing.minTarget));
      });

      testWidgets('dragging 45 → 55 → 49 flips the text once, at 54', (
        tester,
      ) async {
        await settings.update(const AppSettings(threshold: 45));
        await pumpMain(tester, size: size);
        expect(pillWidget(tester).textOnRight, isTrue);
        final flips = <int>[];
        var side = pillWidget(tester).textOnRight;
        final gesture = await tester.startGesture(tester.getCenter(mark()));
        final step = bar(tester).width / 200;
        var moved = 0.0;
        Future<void> moveUntil(int target, double dx) async {
          for (var i = 0; i < 2000; i++) {
            if (settings.settings.threshold == target) return;
            await gesture.moveBy(Offset(dx, 0));
            moved += dx;
            await tester.pump();
            final now = pillWidget(tester).textOnRight;
            if (now != side) flips.add(settings.settings.threshold);
            side = now;
          }
          fail('never reached $target');
        }

        await moveUntil(55, step);
        expect(flips, [54]);
        // The finger went 10 % of the bar, not more (it follows the finger).
        expect(moved, lessThanOrEqualTo(bar(tester).width * 0.10 + 0.01));
        await moveUntil(49, -step);
        await gesture.up();
        await tester.pump();
        expect(flips, [54]);
        expect(pillWidget(tester).textOnRight, isFalse);
        expectPillAt(tester, 49);
      });

      testWidgets('it does not change colour over the threshold', (
        tester,
      ) async {
        await pumpMain(tester, size: size);
        final before = decorationOf(tester, capsule());
        await makeNoise(tester);
        expect(tester.widget<MeterBar>(find.byType(MeterBar)).over, isTrue);
        final after = decorationOf(tester, capsule());
        expect(after.color, before.color);
        expect(after.color, AppColors.light.thresholdMarker);
        expect(
          (after.shape as StadiumBorder).side.color,
          AppColors.light.thresholdMarkerOutline,
        );
      });

      testWidgets('dragging the pill by its mark moves the threshold 1 by 1', (
        tester,
      ) async {
        await pumpMain(tester, size: size);
        final saved = savedThresholds();
        final gesture = await tester.startGesture(tester.getCenter(mark()));
        var moved = 0.0;
        for (var i = 0; i < 400 && settings.settings.threshold < 70; i++) {
          await gesture.moveBy(const Offset(1, 0));
          moved += 1;
          await tester.pump();
        }
        await gesture.up();
        await tester.pump();
        expect(settings.settings.threshold, 70);
        // It follows the finger: 10 steps take 10 % of the bar, no more
        // (no touch slop lost at the start).
        expect(moved, lessThanOrEqualTo(bar(tester).width * 0.10));
        expect(saved, [for (var t = 61; t <= 70; t++) t]);
        expect(find.text('Threshold 70'), findsOneWidget);
        expectPillAt(tester, 70);
      });

      testWidgets('the pill follows the finger from the first move', (
        tester,
      ) async {
        await pumpMain(tester, size: size);
        final gesture = await tester.startGesture(tester.getCenter(mark()));
        await gesture.moveBy(Offset(bar(tester).width * 0.10, 0));
        await tester.pump();
        expect(settings.settings.threshold, 70);
        expectPillAt(tester, 70);
        await gesture.up();
      });

      testWidgets('dragging the pill by the end of its text', (tester) async {
        await pumpMain(tester, size: size);
        final text = tester.getRect(label());
        // At 60 the text is left of the mark: its far end is its left.
        await tester.dragFrom(
          Offset(text.left + 2, text.center.dy),
          Offset(bar(tester).width * 0.2, 0),
        );
        await tester.pumpAndSettle();
        expect(settings.settings.threshold, 80);
        expect(find.text('Threshold 80'), findsOneWidget);
      });

      testWidgets('a tap or a drag on the bar outside the pill does nothing', (
        tester,
      ) async {
        await pumpMain(tester, size: size);
        // At 60 the text is left of the mark: the bar right of the pill.
        final away = Offset(valueX(tester, 95), bar(tester).center.dy);
        expect(tester.getRect(pill()).contains(away), isFalse);
        await tester.tapAt(away);
        await tester.pumpAndSettle();
        expect(settings.settings.threshold, 60);
        await tester.dragFrom(away, Offset(-bar(tester).width * 0.2, 0));
        await tester.pumpAndSettle();
        expect(settings.settings.threshold, 60);
      });

      testWidgets('with large text the pill overlaps neither the number nor '
          'the controls', (tester) async {
        await pumpMain(tester, size: size, textScale: 2);
        await makeNoise(tester);
        expect(tester.takeException(), isNull);
        final pillRect = tester.getRect(pill());
        expect(
          pillRect.overlaps(tester.getRect(find.byType(MeterValueText))),
          isFalse,
        );
        expect(
          pillRect.overlaps(tester.getRect(find.byType(MicToggleButton))),
          isFalse,
        );
        expectPillAt(tester, 60);
      });
    });
  }

  testWidgets('arrow keys move it in steps of 1, between 0 and 100, with a '
      'focus ring around the pill', (tester) async {
    await pumpMain(tester);
    expect(ring(), findsNothing);
    for (var i = 0; i < 5 && !sliderFocused(tester); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(sliderFocused(tester), isTrue);
    expect(ring(), findsOneWidget);
    final ringRect = tester.getRect(ring());
    final capsuleRect = tester.getRect(capsule());
    expect(ringRect.contains(capsuleRect.topLeft), isTrue);
    expect(
      ringRect.contains(capsuleRect.bottomRight - const Offset(1, 1)),
      isTrue,
    );
    expect(ringRect.width, greaterThan(capsuleRect.width));
    expect(
      (decorationOf(tester, ring()).shape as StadiumBorder).side.color,
      AppColors.light.focusRing,
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(settings.settings.threshold, 61);
    expectPillAt(tester, 61);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(settings.settings.threshold, 59);

    await settings.update(const AppSettings(threshold: 100));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(settings.settings.threshold, 100);
    expectPillAt(tester, 100);
  });

  testWidgets('no focus ring while the pill is dragged; it comes back '
      'after the drag while it keeps the focus', (tester) async {
    await pumpMain(tester);
    for (var i = 0; i < 5 && !sliderFocused(tester); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(ring(), findsOneWidget);

    final gesture = await tester.startGesture(tester.getCenter(mark()));
    for (var i = 0; i < 40; i++) {
      await gesture.moveBy(const Offset(1, 0));
      await tester.pump();
    }
    expect(settings.settings.threshold, greaterThan(60));
    expect(ring(), findsNothing);

    await gesture.up();
    await tester.pump();
    expect(sliderFocused(tester), isTrue);
    expect(ring(), findsOneWidget);
  });

  testWidgets('screen readers hear "Threshold: N"; it can be adjusted; the '
      'pill is not read twice', (tester) async {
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
    expect(find.bySemanticsLabel('Threshold 60'), findsNothing);
    handle.dispose();
  });

  testWidgets('in Spanish', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMain(tester, locale: const Locale('es'));
    expect(
      find.descendant(of: pill(), matching: find.text('Umbral 60')),
      findsOneWidget,
    );
    expect(sliderSemantics(tester).value, 'Umbral: 60');
    handle.dispose();
  });

  for (final disableAnimations in [false, true]) {
    testWidgets('a change made elsewhere (Settings) jumps there at once, '
        'reduced motion $disableAnimations', (tester) async {
      await pumpMain(tester, disableAnimations: disableAnimations);
      await settings.update(const AppSettings(threshold: 20));
      await tester.pump();
      expect(sliderWidget(tester).value, 20);
      expect(find.text('Threshold 20'), findsOneWidget);
      expectPillAt(tester, 20);
    });
  }

  group('alert off (D7)', () {
    for (final brightness in Brightness.values) {
      testWidgets('${brightness.name}: only the fill is dimmed to 60 %; text, '
          'mark and contour stay opaque', (tester) async {
        await settings.update(const AppSettings(alertEnabled: false));
        await pumpMain(tester, brightness: brightness);
        final colors = brightness == Brightness.light
            ? AppColors.light
            : AppColors.dark;
        final decoration = decorationOf(tester, capsule());
        expect(decoration.color, colors.thresholdMarker.withValues(alpha: 0.6));
        expect(
          (decoration.shape as StadiumBorder).side.color,
          colors.thresholdMarkerOutline,
        );
        expect(
          tester.widget<Text>(label()).style!.color,
          colors.thresholdMarkerOutline,
        );
        expect(markColor(tester), colors.thresholdMarkerOutline);
      });
    }

    testWidgets('it says "Alert off"', (tester) async {
      final handle = tester.ensureSemantics();
      await settings.update(const AppSettings(alertEnabled: false));
      await pumpMain(tester);
      expect(
        find.descendant(
          of: pill(),
          matching: find.text('Threshold 60 · Alert off'),
        ),
        findsOneWidget,
      );
      expect(sliderSemantics(tester).value, 'Threshold: 60, alert off');
      handle.dispose();
    });

    testWidgets('and it can still be dragged', (tester) async {
      await settings.update(const AppSettings(alertEnabled: false));
      await pumpMain(tester);
      await tester.dragFrom(
        tester.getCenter(mark()),
        Offset(-bar(tester).width * 0.1, 0),
      );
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
        final barRect = bar(tester);
        final pillRect = tester.getRect(pill());
        await makeNoise(tester);
        expect(find.text('Above the threshold'), findsOneWidget);
        expect(bar(tester), barRect);
        expect(tester.getRect(pill()), pillRect);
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
      for (final alertEnabled in [true, false]) {
        testWidgets(
          'a11y guidelines over the threshold, $size, ${brightness.name}, '
          'alert ${alertEnabled ? 'on' : 'off'}',
          (tester) async {
            final handle = tester.ensureSemantics();
            await settings.update(AppSettings(alertEnabled: alertEnabled));
            await pumpMain(tester, size: size, brightness: brightness);
            await makeNoise(tester);
            await expectAccessibilityGuidelines(tester);
            handle.dispose();
          },
        );
      }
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

    testWidgets('the strip scrolls, and the pill still follows the finger '
        'from the first move (no touch slop lost)', (tester) async {
      await pumpMain(
        tester,
        size: small,
        textScale: 2,
        locale: const Locale('es'),
      );
      // The strip scrolls: bring the pill out from under the controls.
      await tester.ensureVisible(pill());
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(tester.getCenter(mark()));
      await gesture.moveBy(Offset(bar(tester).width * 0.10, 0));
      await tester.pump();
      expect(settings.settings.threshold, 70);
      await gesture.up();
    });

    for (final threshold in [30, 70]) {
      testWidgets('alert off at $threshold: the pill fits its side and its '
          'text fades', (tester) async {
        await settings.update(
          AppSettings(alertEnabled: false, threshold: threshold),
        );
        await pumpMain(
          tester,
          size: small,
          textScale: 2,
          locale: const Locale('es'),
        );
        expect(tester.takeException(), isNull);
        final onRight = threshold < 50;
        expect(pillWidget(tester).textOnRight, onRight);
        // At most from the mark to the end of the bar on the text side,
        // plus its padding on the mark side.
        final x = valueX(tester, threshold);
        final max = onRight
            ? bar(tester).right - x + anchor
            : x - bar(tester).left + anchor;
        expect(tester.getSize(capsule()).width, lessThanOrEqualTo(max + 0.01));
        // Short of room: it takes all of it.
        expect(tester.getSize(capsule()).width, moreOrLessEquals(max));
        final text = tester.widget<Text>(label());
        expect(text.data, 'Umbral $threshold · Aviso desactivado');
        expect(text.overflow, TextOverflow.fade);
        expect(text.maxLines, 1);
        expectPillAt(tester, threshold);
        final screen = Offset.zero & small;
        final pillRect = tester.getRect(capsule());
        expect(pillRect.left, greaterThanOrEqualTo(screen.left));
        expect(pillRect.right, lessThanOrEqualTo(screen.right));
      });
    }
  });
}
