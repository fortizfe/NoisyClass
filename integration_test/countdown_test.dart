import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoAlertDialog;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/countdown/countdown.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/countdown/view_models/countdown_view_model.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_control.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_ribbon_painter.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_stepper.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_time_pill.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/settings/widgets/settings_panel.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';
import 'package:provider/provider.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_clock.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';

/// Plan 012, HU-01 end to end, with the app's countdown clock moved by
/// hand: turned on in the settings, started from its time, green → amber
/// → red → the pulse → finished, reset with its dialog, and turned off.
/// HU-02: 1:30 set with − and +, applied, run out, and still there after a
/// restart (real device storage). HU-03: 1:00 to 00:00, the red pulse for
/// 15 s, spent, Reset; and Apply in the pulse stops it at once.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// The dialogs' and sheets' entry or exit (the balls never settle).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  testWidgets('on in the settings, Start, the phases on a fake clock, Reset '
      'with its dialog, off', (tester) async {
    final clock = FakeClock();
    await tester.pumpWidget(
      App(
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        tilt: FakeTiltService(),
        countdownClock: clock.call,
        settings: SettingsRepository(
          initial: const AppSettings(themeId: BallThemeId.colorBalls),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    await tester.tap(find.text(l10n.startButton));
    await tester.pumpAndSettle();
    expect(find.byType(MainScreen), findsOneWidget);

    // Off by default: the strip as before.
    expect(find.byType(CountdownTimePill), findsNothing);

    Future<void> toggleInSettings() async {
      await tester.ensureVisible(find.bySemanticsLabel(l10n.settingsTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(l10n.settingsTitle).first);
      await settle(tester);
      final toggle = find.widgetWithText(
        SwitchListTile,
        l10n.settingsCountdownEnabled,
      );
      await tester.ensureVisible(toggle);
      await tester.tap(toggle);
      await settle(tester);
      await tester.tap(find.text(l10n.settingsClose));
      await settle(tester);
      expect(find.byType(SettingsPanel), findsNothing);
    }

    CountdownViewModel model() =>
        tester.element(find.byType(MainScreen)).read<CountdownViewModel>();
    final colors = Theme.of(tester.element(find.byType(MainScreen)))
        .extension<AppColors>()!;
    Color ribbonColor() =>
        (tester
                    .widget<CustomPaint>(
                      find.byWidgetPredicate(
                        (w) =>
                            w is CustomPaint &&
                            w.painter is CountdownRibbonPainter,
                      ),
                    )
                    .painter!
                as CountdownRibbonPainter)
            .color;

    /// [seconds] on the countdown's clock, then a tick.
    Future<void> advance(double seconds) async {
      clock.advance(seconds);
      await tester.pump(MotionTokens.countdownTick);
      await tester.pump();
    }

    await toggleInSettings();
    expect(find.text('10:00'), findsOneWidget);
    expect(ribbonColor(), colors.countdownGreen);

    await tester.ensureVisible(find.byType(CountdownTimePill));
    await tester.tap(find.byType(CountdownTimePill));
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(CountdownControl),
        matching: find.text(l10n.countdownStart),
      ),
    );
    await settle(tester);
    expect(model().status, CountdownStatus.running);

    await advance(210);
    expect(find.text('06:30'), findsOneWidget);
    expect(ribbonColor(), colors.countdownGreen);
    await advance(90);
    expect(find.text('05:00'), findsOneWidget);
    expect(ribbonColor(), colors.countdownAmber);
    await advance(180);
    expect(find.text('02:00'), findsOneWidget);
    expect(ribbonColor(), colors.over);
    await advance(120);
    expect(find.text('00:00'), findsOneWidget);
    expect(model().status, CountdownStatus.ending);
    expect(ribbonColor(), colors.over);
    await advance(15);
    expect(model().status, CountdownStatus.finished);
    expect(ribbonColor(), colors.countdownSpent);

    // Reset, confirmed in its dialog.
    await tester.tap(find.byType(CountdownTimePill));
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(CountdownControl),
        matching: find.text(l10n.countdownReset),
      ),
    );
    await settle(tester);
    expect(find.text(l10n.countdownResetTitle), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is CupertinoAlertDialog || w is Dialog,
        ),
        matching: find.text(l10n.countdownResetConfirm),
      ),
    );
    await settle(tester);
    expect(model().status, CountdownStatus.stopped);
    expect(find.text('10:00'), findsOneWidget);
    expect(find.byType(CountdownControl), findsNothing);

    // Off: the ribbon goes.
    await toggleInSettings();
    expect(find.byType(CountdownTimePill), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('HU-02: 1:30 with − and +, Apply, Start, finished on a fake '
      'clock; after a restart it is there, stopped at 01:30', (tester) async {
    // A clean device, and clean again at the end even if the test fails
    // (it shares the installed app's storage).
    await (await SettingsRepository.load()).reset();
    addTearDown(() async => await (await SettingsRepository.load()).reset());
    final first = await SettingsRepository.load();
    await first.update(
      first.settings.copyWith(
        themeId: BallThemeId.colorBalls,
        countdownEnabled: true,
      ),
    );
    final clock = FakeClock();
    Widget app(SettingsRepository settings) => App(
      sounds: FakeAlertSoundPlayer(),
      microphone: FakeMicrophoneService(),
      tilt: FakeTiltService(),
      countdownClock: clock.call,
      settings: settings,
    );
    await tester.pumpWidget(app(first));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    await tester.tap(find.text(l10n.startButton));
    await tester.pumpAndSettle();
    expect(find.text('10:00'), findsOneWidget);

    Finder inControl(Finder finder) =>
        find.descendant(of: find.byType(CountdownControl), matching: finder);
    Finder step(String label, IconData icon) => find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is CountdownStepper && w.label == label,
      ),
      matching: find.byIcon(icon),
    );
    Future<void> tapTimes(Finder finder, int times) async {
      for (var i = 0; i < times; i++) {
        await tester.tap(finder);
        await tester.pump();
      }
    }

    await tester.ensureVisible(find.byType(CountdownTimePill));
    await tester.tap(find.byType(CountdownTimePill));
    await settle(tester);
    await tapTimes(step(l10n.countdownMinutesLabel, Icons.remove_rounded), 9);
    await tapTimes(step(l10n.countdownSecondsLabel, Icons.add_rounded), 30);
    await tester.tap(inControl(find.text(l10n.countdownApply)));
    await settle(tester);
    expect(find.byType(CountdownControl), findsOneWidget, reason: 'open');
    expect(
      find.descendant(
        of: find.byType(CountdownTimePill),
        matching: find.text('01:30'),
      ),
      findsOneWidget,
    );
    await tester.tap(inControl(find.text(l10n.countdownStart)));
    await settle(tester);
    final model = tester
        .element(find.byType(MainScreen))
        .read<CountdownViewModel>();
    expect(model.status, CountdownStatus.running);

    clock.advance(89);
    await tester.pump(MotionTokens.countdownTick);
    await tester.pump();
    expect(find.text('00:01'), findsOneWidget);
    clock.advance(1);
    await tester.pump(MotionTokens.countdownTick);
    await tester.pump();
    expect(find.text('00:00'), findsOneWidget);
    expect(model.status, CountdownStatus.ending);
    clock.advance(15);
    await tester.pump(MotionTokens.countdownTick);
    await tester.pump();
    expect(model.status, CountdownStatus.finished);

    // The app closes and starts again with what the device kept.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    final reloaded = await SettingsRepository.load();
    expect(reloaded.settings.countdownSeconds, 90);
    await tester.pumpWidget(app(reloaded));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.startButton));
    await tester.pumpAndSettle();
    expect(find.text('01:30'), findsOneWidget);
    expect(
      tester.element(find.byType(MainScreen)).read<CountdownViewModel>().status,
      CountdownStatus.stopped,
    );
    await tester.pumpWidget(const SizedBox());
  });

  group('HU-03: the end', () {
    late FakeClock clock;
    late AppLocalizations l10n;

    /// The app with a 1:00 countdown on, started and run to 00:00.
    Future<void> toEnd(WidgetTester tester) async {
      clock = FakeClock();
      await tester.pumpWidget(
        App(
          sounds: FakeAlertSoundPlayer(),
          microphone: FakeMicrophoneService(),
          tilt: FakeTiltService(),
          countdownClock: clock.call,
          settings: SettingsRepository(
            initial: const AppSettings(
              themeId: BallThemeId.colorBalls,
              countdownEnabled: true,
              countdownSeconds: 60,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
      await tester.tap(find.text(l10n.startButton));
      await tester.pumpAndSettle();
      expect(find.text('01:00'), findsOneWidget);
      await tester.ensureVisible(find.byType(CountdownTimePill));
      await tester.tap(find.byType(CountdownTimePill));
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(CountdownControl),
          matching: find.text(l10n.countdownStart),
        ),
      );
      await settle(tester);
      clock.advance(60);
      await tester.pump(MotionTokens.countdownTick);
      await tester.pump();
    }

    CountdownViewModel model(WidgetTester tester) =>
        tester.element(find.byType(MainScreen)).read<CountdownViewModel>();
    CountdownRibbonPainter painter(WidgetTester tester) =>
        tester
                .widget<CustomPaint>(
                  find.byWidgetPredicate(
                    (w) =>
                        w is CustomPaint && w.painter is CountdownRibbonPainter,
                  ),
                )
                .painter!
            as CountdownRibbonPainter;
    AppColors colors(WidgetTester tester) =>
        Theme.of(tester.element(find.byType(MainScreen)))
            .extension<AppColors>()!;

    testWidgets('1:00 to 00:00: ten red segments pulsing and a solid red '
        '00:00; 15 s later spent; Reset → 01:00', (tester) async {
      await toEnd(tester);
      expect(model(tester).status, CountdownStatus.ending);
      expect(find.text('00:00'), findsOneWidget);
      expect(painter(tester).fillAll, isTrue);
      expect(painter(tester).color, colors(tester).over);
      expect(
        tester.widget<Text>(find.text('00:00')).style?.color,
        colors(tester).over,
      );
      // Half a beat in: at its dimmest; a beat in: back to full.
      await tester.pump(const Duration(milliseconds: 500));
      final dimmest = painter(tester).pulse!.value;
      expect(dimmest, lessThan(0.8));
      await tester.pump(const Duration(milliseconds: 500));
      expect(painter(tester).pulse!.value, greaterThan(dimmest));

      clock.advance(Countdown.endingSeconds.toDouble());
      await tester.pump(MotionTokens.countdownTick);
      await tester.pump();
      expect(model(tester).status, CountdownStatus.finished);
      expect(painter(tester).fillAll, isFalse);
      expect(painter(tester).color, colors(tester).countdownSpent);
      expect(painter(tester).pulse!.value, 1);

      await tester.tap(find.byType(CountdownTimePill));
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(CountdownControl),
          matching: find.text(l10n.countdownReset),
        ),
      );
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is CupertinoAlertDialog || w is Dialog,
          ),
          matching: find.text(l10n.countdownResetConfirm),
        ),
      );
      await settle(tester);
      expect(model(tester).status, CountdownStatus.stopped);
      expect(find.text('01:00'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('Apply in the pulse: stopped and full at once, no pulse', (
      tester,
    ) async {
      await toEnd(tester);
      expect(model(tester).status, CountdownStatus.ending);
      await tester.tap(find.byType(CountdownTimePill));
      await settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(CountdownControl),
          matching: find.text(l10n.countdownApply),
        ),
      );
      await settle(tester);
      expect(model(tester).status, CountdownStatus.stopped);
      expect(painter(tester).fillAll, isFalse);
      expect(painter(tester).color, colors(tester).countdownGreen);
      expect(painter(tester).pulse!.value, 1);
      expect(
        find.descendant(
          of: find.byType(CountdownTimePill),
          matching: find.text('01:00'),
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    });
  });
}
