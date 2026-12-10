import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoAlertDialog;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/main/widgets/meter_strip.dart';
import 'package:noisyclass/ui/main/widgets/meter_value_text.dart';
import 'package:noisyclass/ui/main/widgets/threshold_pill.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/fakes/pcm.dart';
import '../test/helpers/ball_settings.dart';

/// Plan 007 HU-02 on a real desktop: the expanded strip in two floors still
/// does its job. At 1376 × 768 the threshold pill drags from 60 to 70 (and
/// is saved), and an alert counts and its ↺ resets it after the dialog. In
/// the real window, full screen in and out recomputes the number (7 % of
/// the height, 56 to 96): macOS only, like classroom_mode_test (the Linux
/// runner of the CI has no window manager to go full screen).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Frames for [duration] of real time (the balls never settle).
  Future<void> settle(WidgetTester tester, {int frames = 40}) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  /// Waits (real time) until [done], pumping frames.
  Future<void> waitFor(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 100 && !done(); i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(done(), isTrue);
  }

  double numberSize(WidgetTester tester) => tester
      .widget<Text>(
        find
            .descendant(
              of: find.byType(MeterValueText),
              matching: find.byType(Text),
            )
            .last,
      )
      .style!
      .fontSize!;

  double expectedSize(WidgetTester tester) => AppTypography.meterValueExpanded(
    MediaQuery.sizeOf(tester.element(find.byType(MainScreen))).height,
  ).fontSize!;

  testWidgets(
    'at 1376 × 768: the threshold pill and the alert ↺ from the strip',
    (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view.physicalSize =
          const Size(1376, 768) * tester.view.devicePixelRatio;
      addTearDown(tester.view.resetPhysicalSize);
      final microphone = FakeMicrophoneService();
      final settings = ballSettingsRepository();
      await tester.pumpWidget(
        App(
          tilt: FakeTiltService(),
          sounds: FakeAlertSoundPlayer(),
          microphone: microphone,
          settings: settings,
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(StartScreen)),
      );
      await tester.tap(find.text(l10n.startButton));
      await tester.pumpAndSettle();
      expect(find.byType(MeterStrip), findsOneWidget);
      expect(numberSize(tester), 56);

      // The pill, from 60 to 70: a tenth of the bar to the right.
      final bar = tester.getRect(find.byType(MeterBar));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(ThresholdPill)),
      );
      await gesture.moveBy(Offset(bar.width * 0.10, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(settings.settings.threshold, 70);
      expect(find.text(l10n.thresholdLabel(70)), findsOneWidget);

      // Loud (≈ 80, over 70) until an alert counts.
      final alert = Provider.of<AlertViewModel>(
        tester.element(find.byType(MainScreen)),
        listen: false,
      );
      final loud = Stopwatch()..start();
      while (alert.count == 0 && loud.elapsed < const Duration(seconds: 5)) {
        microphone.emit(loudPcm());
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(alert.count, 1);
      for (var i = 0; i < 10; i++) {
        microphone.emit(silentPcm());
        await tester.pump(const Duration(milliseconds: 100));
      }

      // Its ↺, by its accessible name, and the dialog of always.
      tester.semantics.tap(find.semantics.byLabel(l10n.alertCounterResetLabel));
      await settle(tester);
      expect(find.text(l10n.alertCounterResetTitle), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byWidgetPredicate(
            (widget) => widget is CupertinoAlertDialog || widget is Dialog,
          ),
          matching: find.text(l10n.alertCounterResetConfirm),
        ),
      );
      await settle(tester);
      expect(alert.count, 0);
      semantics.dispose();
    },
  );

  testWidgets('full screen in and out recomputes the number', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        settings: ballSettingsRepository(),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    await tester.tap(find.text(l10n.startButton));
    await tester.pumpAndSettle();
    expect(numberSize(tester), expectedSize(tester));
    final window = WindowManager.instance.getCurrent()!;
    final windowed = MediaQuery.sizeOf(tester.element(find.byType(MainScreen)));
    await tester.tap(find.bySemanticsLabel(l10n.classroomFullscreen));
    await waitFor(tester, () => window.isFullScreen);
    await waitFor(
      tester,
      () =>
          MediaQuery.sizeOf(tester.element(find.byType(MainScreen))) !=
          windowed,
    );
    await Future<void>.delayed(const Duration(seconds: 1));
    await settle(tester);
    expect(numberSize(tester), expectedSize(tester));

    await tester.tap(find.bySemanticsLabel(l10n.classroomExitFullscreen));
    await waitFor(tester, () => !window.isFullScreen);
    await Future<void>.delayed(const Duration(seconds: 1));
    await settle(tester);
    expect(numberSize(tester), expectedSize(tester));
    semantics.dispose();
  }, skip: !Platform.isMacOS);
}
