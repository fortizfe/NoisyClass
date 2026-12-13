import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoAlertDialog;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/countdown/view_models/countdown_view_model.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_control.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_ribbon_painter.dart';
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
/// → red → finished, reset with its dialog, and turned off.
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
}
