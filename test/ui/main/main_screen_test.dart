import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_ribbon.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_time_pill.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_compact_layout.dart';
import 'package:noisyclass/ui/main/widgets/main_expanded_layout.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/main/widgets/meter_track.dart';
import 'package:noisyclass/ui/main/widgets/meter_value_text.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeMicrophoneService microphone;
  ListeningViewModel? created;

  // Created on first use inside the test body, so its futures and streams
  // live in the test's fake-async zone (not in setUp's real one).
  ListeningViewModel listening() => created ??= listeningViewModel(microphone);

  setUp(() {
    microphone = FakeMicrophoneService();
    created = null;
  });

  tearDown(() => created?.dispose());

  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    double textScale = 1,
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
  }) async {
    await listening().start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening(),
      size: size,
      textScale: textScale,
      locale: locale,
      brightness: brightness,
    );
  }

  /// Loud sound. Pumps the meter's animation to its end; the balls keep
  /// bouncing while the level stays up, so it cannot "settle".
  Future<void> makeNoise(WidgetTester tester, {int chunks = 5}) async {
    for (var i = 0; i < chunks; i++) {
      microphone.emit(loudPcm());
    }
    await tester.pump();
    await tester.pump(MotionTokens.meterFollow * 2);
  }

  int shownLevel() => listening().level.value.round();

  /// [text] in the meter's number (the alert counter of HU-05 shows a
  /// number too).
  Finder meterNumber(String text) => find.descendant(
    of: find.byType(MeterValueText),
    matching: find.text(text),
  );

  MeterBar meterBar(WidgetTester tester) =>
      tester.widget<MeterBar>(find.byType(MeterBar));

  group('meter', () {
    testWidgets('shows the level as a number and a proportional bar', (
      tester,
    ) async {
      await pumpMain(tester);
      expect(meterNumber('0'), findsOneWidget);
      expect(meterBar(tester).value, 0);
      expect(find.text('Noise level'), findsOneWidget);

      await makeNoise(tester);

      expect(shownLevel(), greaterThan(0));
      expect(meterNumber('${shownLevel()}'), findsOneWidget);
      expect(meterBar(tester).value, shownLevel());
    });

    testWidgets('the bar follows the level smoothly, not in jumps', (
      tester,
    ) async {
      await pumpMain(tester);
      microphone.emit(loudPcm(rms: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      final fill = tester.widget<FractionallySizedBox>(
        find.descendant(
          of: find.byType(MeterBar),
          matching: find.byType(FractionallySizedBox),
        ),
      );
      expect(fill.widthFactor, inExclusiveRange(0, shownLevel() / 100));
      await tester.pump(MotionTokens.meterFollow);
    });

    testWidgets('screen readers hear "Noise level: N out of 100", not live', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpMain(tester);
      await makeNoise(tester);

      // (Over the default threshold it adds ", above the threshold".)
      final label = RegExp('^Noise level: ${shownLevel()} out of 100');
      expect(find.bySemanticsLabel(label), findsOneWidget);
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(node.flagsCollection.isLiveRegion, isFalse);
      handle.dispose();
    });

    testWidgets('speaks Spanish', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpMain(tester, locale: const Locale('es'));
      expect(find.text('Nivel de ruido'), findsOneWidget);
      expect(find.bySemanticsLabel('Nivel de ruido: 0 de 100'), findsOneWidget);
      expect(findTooltip('Apagar micrófono'), findsOneWidget);
      handle.dispose();
    });
  });

  group('microphone switch', () {
    testWidgets('off: releases the microphone and shows "Microphone off"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpMain(tester);
      await makeNoise(tester);

      await tester.tap(findTooltip('Turn microphone off'));
      await tester.pumpAndSettle();

      expect(listening().status, ListeningStatus.micOff);
      expect(microphone.isCapturing, isFalse);
      expect(find.text('Microphone off'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
      expect(meterBar(tester).value, isNull);
      expect(
        find.bySemanticsLabel('Noise level: Microphone off'),
        findsOneWidget,
      );

      await tester.tap(findTooltip('Turn microphone on'));
      await tester.pumpAndSettle();
      expect(listening().status, ListeningStatus.listening);
      handle.dispose();
    });

    testWidgets('Tab reaches the switch; Space and Enter toggle it', (
      tester,
    ) async {
      await pumpMain(tester);
      // Top to bottom: the threshold marker (HU-03), then the switch.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(listening().status, ListeningStatus.micOff);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(listening().status, ListeningStatus.listening);
    });

    testWidgets('the expanded layout labels the switch with visible text', (
      tester,
    ) async {
      await pumpMain(tester, size: boardSize);
      expect(find.text('Turn microphone off'), findsOneWidget);
    });
  });

  group('lifecycle', () {
    testWidgets('hidden stops listening; shown listens again', (tester) async {
      await pumpMain(tester);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pumpAndSettle();
      expect(listening().status, ListeningStatus.paused);
      expect(microphone.isCapturing, isFalse);
      expect(find.text('Paused'), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(listening().status, ListeningStatus.listening);
    });
  });

  group('disconnection', () {
    testWidgets('shows an accessible notice with Try again', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpMain(tester);

      await microphone.loseMicrophone();
      await tester.pumpAndSettle();

      expect(find.text('The microphone was disconnected'), findsOneWidget);
      final node = tester.getSemantics(
        find.text('The microphone was disconnected'),
      );
      var inLiveRegion = false;
      for (SemanticsNode? n = node; n != null; n = n.parent) {
        if (n.flagsCollection.isLiveRegion) inLiveRegion = true;
      }
      expect(inLiveRegion, isTrue);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(listening().status, ListeningStatus.listening);
      expect(find.text('The microphone was disconnected'), findsNothing);
      handle.dispose();
    });

    testWidgets('macOS: announced, and again when Try again fails', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await pumpMain(tester);
      await microphone.loseMicrophone();
      await tester.pumpAndSettle();
      final first = tester.takeAnnouncements();
      expect(first, hasLength(1));
      expect(first.single.message, contains('The microphone was disconnected'));

      microphone.devices = const [];
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(tester.takeAnnouncements(), hasLength(1));
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('the microphone switch also reconnects', (tester) async {
      await pumpMain(tester);
      await microphone.loseMicrophone();
      await tester.pumpAndSettle();

      await tester.tap(findTooltip('Turn microphone on'));
      await tester.pumpAndSettle();
      expect(listening().status, ListeningStatus.listening);
    });
  });

  group('saved microphone not connected (HU-06)', () {
    const missing = AppSettings(inputDeviceId: 'unplugged');
    const message =
        'The saved microphone is not connected. Using the system default.';

    Future<void> pumpWithMissingMicrophone(WidgetTester tester) async {
      final settings = SettingsRepository(initial: missing);
      created = listeningViewModel(microphone, settings: settings);
      await pumpMain(tester);
    }

    testWidgets('listens with the default and says so, in a live region', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpWithMissingMicrophone(tester);
      await tester.pumpAndSettle();

      expect(listening().status, ListeningStatus.listening);
      expect(find.text(message), findsOneWidget);
      var inLiveRegion = false;
      for (
        SemanticsNode? n = tester.getSemantics(find.text(message));
        n != null;
        n = n.parent
      ) {
        if (n.flagsCollection.isLiveRegion) inLiveRegion = true;
      }
      expect(inLiveRegion, isTrue);
      await expectAccessibilityGuidelines(tester);
      handle.dispose();
    });

    testWidgets('macOS: announced', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await pumpWithMissingMicrophone(tester);
      await tester.pumpAndSettle();
      expect(tester.takeAnnouncements().single.message, message);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('the notice can be dismissed', (tester) async {
      await pumpWithMissingMicrophone(tester);
      await tester.pumpAndSettle();
      await tester.tap(findTooltip('Dismiss'));
      await tester.pumpAndSettle();
      expect(find.text(message), findsNothing);
    });
  });

  group('settings button (HU-06)', () {
    testWidgets('compact: an icon button in the control bar', (tester) async {
      await pumpMain(tester);
      expect(findTooltip('Settings'), findsOneWidget);
    });

    testWidgets('expanded: with its label visible', (tester) async {
      await pumpMain(tester, size: boardSize);
      expect(find.text('Settings'), findsOneWidget);
    });
  });

  group('layouts', () {
    testWidgets('compact below 840, expanded from 840', (tester) async {
      await pumpMain(tester, size: const Size(839, 800));
      expect(find.byType(MainCompactLayout), findsOneWidget);
      await pumpMain(tester, size: const Size(840, 800));
      expect(find.byType(MainExpandedLayout), findsOneWidget);
    });

    testWidgets('compact 390×844: meter and switch fit without scrolling', (
      tester,
    ) async {
      await pumpMain(tester);
      // Nothing to scroll (the view only scrolls with large text).
      for (final scrollable in tester.stateList<ScrollableState>(
        find.byType(Scrollable),
      )) {
        expect(scrollable.position.maxScrollExtent, 0);
      }
      final screen = tester.getRect(find.byType(MainScreen));
      for (final finder in [
        find.byType(MeterBar),
        findTooltip('Turn microphone off'),
      ]) {
        expect(screen.contains(tester.getRect(finder).bottomRight), isTrue);
      }
      expect(
        tester.getSize(findTooltip('Turn microphone off')),
        const Size(48, 48),
      );
    });

    testWidgets('expanded: the empty track spans the strip at level 0', (
      tester,
    ) async {
      await pumpMain(tester, size: expandedSize);
      final track = tester.getSize(find.byType(MeterBar));
      expect(track.width, greaterThan(300));
    });

    testWidgets('expanded: the number is large enough to read from far away', (
      tester,
    ) async {
      await pumpMain(tester, size: expandedSize);
      final number = tester.widget<Text>(meterNumber('0'));
      // 7 % of the window height, between 56 and 96 (plan 007 HU-02).
      expect(number.style!.fontSize, inInclusiveRange(56, 96));
    });

    for (final size in [compactSize, expandedSize]) {
      for (final brightness in Brightness.values) {
        testWidgets(
          'meets the a11y guidelines at $size in ${brightness.name}',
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

    // Phone, laptop, narrowest expanded window, phone in landscape
    // (iPhone Pro Max, expanded) and a short wide window.
    for (final size in [
      compactSize,
      expandedSize,
      const Size(840, 800),
      const Size(932, 430),
      const Size(1194, 400),
      const Size(667, 375),
    ]) {
      testWidgets('text at 200 % does not overflow at $size', (tester) async {
        await pumpMain(tester, size: size, textScale: 2);
        await tester.pump();
        expect(tester.takeException(), isNull);
        // In the shortest windows the strip can take the whole height: the
        // screen scrolls and the balls keep their minimum height below it.
        final balls = find.byType(PlaygroundView, skipOffstage: false);
        await tester.ensureVisible(balls);
        await tester.pumpAndSettle();
        expect(find.byType(PlaygroundView), findsOneWidget);

        await microphone.loseMicrophone();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // Reachable, scrolling if the window is short.
        await tester.ensureVisible(find.text('Try again', skipOffstage: false));
        await tester.pumpAndSettle();
        expect(find.text('Try again'), findsOneWidget);
      });
    }
  });

  // Plan 012, HU-01 (design.md §8): the countdown's row under the bar, in
  // the compact card and the expanded strip; off, no gap.
  group('countdown ribbon', () {
    Future<void> turnOn(WidgetTester tester) async {
      final settings = tester
          .element(find.byType(MainScreen))
          .read<SettingsRepository>();
      await settings.update(settings.settings.copyWith(countdownEnabled: true));
      await tester.pump();
      await tester.pump(MotionTokens.fade * 2);
    }

    Finder card() => find
        .ancestor(
          of: find.byType(MeterTrack),
          matching: find.byType(GlassSurface),
        )
        .first;

    testWidgets('compact: inside the meter card under the bar; the balls '
        'lose that row only', (tester) async {
      await pumpMain(tester);
      expect(find.byType(CountdownTimePill), findsNothing);
      final cardOff = tester.getSize(card()).height;
      final ballsOff = tester.getSize(find.byType(PlaygroundView)).height;

      await turnOn(tester);
      expect(tester.takeException(), isNull);
      expect(
        find.descendant(of: card(), matching: find.byType(CountdownRibbon)),
        findsOneWidget,
      );
      expect(
        tester.getRect(find.byType(CountdownRibbon)).top,
        greaterThanOrEqualTo(tester.getRect(find.byType(MeterTrack)).bottom),
      );
      expect(tester.getSize(card()).height, closeTo(cardOff + 48, 0.01));
      expect(
        tester.getSize(find.byType(PlaygroundView)).height,
        closeTo(ballsOff - 48, 0.01),
      );
      for (final scrollable in tester.stateList<ScrollableState>(
        find.byType(Scrollable),
      )) {
        expect(scrollable.position.maxScrollExtent, 0);
      }
    });

    testWidgets('expanded: in the strip under the bar, the strip 48 taller', (
      tester,
    ) async {
      await pumpMain(tester, size: expandedSize);
      final stripOff = tester.getSize(card()).height;
      await turnOn(tester);
      expect(tester.takeException(), isNull);
      expect(
        find.descendant(of: card(), matching: find.byType(CountdownRibbon)),
        findsOneWidget,
      );
      expect(tester.getSize(card()).height, closeTo(stripOff + 48, 0.01));
    });
  });
}
