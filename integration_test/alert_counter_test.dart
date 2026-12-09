import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoAlertDialog;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/alert/widgets/alert_counter.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/fakes/pcm.dart';

/// HU-05 end to end, in real time: each alert that fires adds one to the
/// counter, a confirmed reset puts it back to 0 and a new session starts
/// at 0.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// The app, from the start screen to listening.
  Future<AppLocalizations> open(
    WidgetTester tester,
    FakeMicrophoneService microphone,
  ) async {
    await tester.pumpWidget(
      App(
        sounds: FakeAlertSoundPlayer(),
        microphone: microphone,
        tilt: FakeTiltService(),
        // Short times so the test does not wait 7 s per alert.
        settings: SettingsRepository(
          initial: const AppSettings(
            sustainSeconds: 0.5,
            cooldownSeconds: 1,
            themeId: BallThemeId.colorBalls,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    await tester.tap(find.text(l10n.startButton));
    await tester.pumpAndSettle();
    expect(find.byType(MainScreen), findsOneWidget);
    return l10n;
  }

  Finder counterText(String text) =>
      find.descendant(of: find.byType(AlertCounter), matching: find.text(text));

  /// Loud until the counter shows [count] (at most 5 s of real time).
  Future<void> loudUntil(
    WidgetTester tester,
    FakeMicrophoneService microphone,
    int count,
  ) async {
    final stopwatch = Stopwatch()..start();
    while (counterText('$count').evaluate().isEmpty &&
        stopwatch.elapsed < const Duration(seconds: 5)) {
      microphone.emit(loudPcm());
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(counterText('$count'), findsOneWidget);
  }

  /// The dialog's entry or exit (the balls never settle).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  testWidgets('alerts count up; Cancel keeps them; Reset → 0; a new session '
      'starts at 0', (tester) async {
    final microphone = FakeMicrophoneService();
    final l10n = await open(tester, microphone);
    expect(counterText('0'), findsOneWidget);

    await loudUntil(tester, microphone, 1);
    await loudUntil(tester, microphone, 2);

    final reset = find.descendant(
      of: find.byType(AlertCounter),
      matching: find.byIcon(Icons.restart_alt_rounded),
    );
    await tester.tap(reset);
    await settle(tester);
    expect(find.text(l10n.alertCounterResetTitle), findsOneWidget);
    // Esc cancels on every platform.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(find.text(l10n.alertCounterResetTitle), findsNothing);
    expect(counterText('2'), findsOneWidget);

    await tester.tap(reset);
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byWidgetPredicate(
          (widget) => widget is CupertinoAlertDialog || widget is Dialog,
        ),
        matching: find.text(l10n.alertCounterResetConfirm),
      ),
    );
    await settle(tester);
    expect(find.text(l10n.alertCounterResetTitle), findsNothing);
    expect(counterText('0'), findsOneWidget);

    // Closed and opened again: nothing was kept.
    await loudUntil(tester, microphone, 1);
    await tester.pumpWidget(const SizedBox());
    await open(tester, FakeMicrophoneService());
    expect(counterText('0'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
