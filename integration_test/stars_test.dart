import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoAlertDialog;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/stars/view_models/stars_view_model.dart';
import 'package:noisyclass/ui/stars/widgets/star_counter.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';
import 'package:provider/provider.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/fakes/pcm.dart';

/// Plan 005, HU-01 end to end, in real time: the stars are wired to the
/// microphone and the alert. Earning a star takes 5 minutes; the widget
/// and view model tests earn them with a fake clock.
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
        // Short times so the alert fires quickly.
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

  StarsViewModel stars(WidgetTester tester) =>
      tester.element(find.byType(StarCounter)).read<StarsViewModel>();

  Finder starText(String text) =>
      find.descendant(of: find.byType(StarCounter), matching: find.text(text));

  /// [seconds] of real time with [loud] or silent samples every 100 ms.
  Future<void> sound(
    WidgetTester tester,
    FakeMicrophoneService microphone,
    double seconds, {
    bool loud = false,
  }) async {
    final stopwatch = Stopwatch()..start();
    while (stopwatch.elapsedMilliseconds < seconds * 1000) {
      microphone.emit(loud ? loudPcm() : silentPcm());
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// The dialog's entry or exit (the balls never settle).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  testWidgets('0 at the start; calm moves the ring, an alert puts it back; '
      'Reset → 0; a new session starts at 0', (tester) async {
    final microphone = FakeMicrophoneService();
    final l10n = await open(tester, microphone);
    expect(starText('0'), findsOneWidget);
    expect(stars(tester).progress.value, 0);

    await sound(tester, microphone, 2);
    final calm = stars(tester).progress.value;
    expect(calm, greaterThan(0));

    await sound(tester, microphone, 2, loud: true);
    expect(stars(tester).progress.value, lessThan(calm));

    await sound(tester, microphone, 1);
    await tester.tap(
      find.descendant(
        of: find.byType(StarCounter),
        matching: find.byIcon(Icons.restart_alt_rounded),
      ),
    );
    await settle(tester);
    expect(find.text(l10n.starCounterResetTitle), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byWidgetPredicate(
          (widget) => widget is CupertinoAlertDialog || widget is Dialog,
        ),
        matching: find.text(l10n.starCounterResetConfirm),
      ),
    );
    await settle(tester);
    expect(find.text(l10n.starCounterResetTitle), findsNothing);
    expect(stars(tester).canReset, isFalse);
    expect(starText('0'), findsOneWidget);

    // Closed and opened again: nothing was kept.
    await sound(tester, microphone, 1);
    await tester.pumpWidget(const SizedBox());
    await open(tester, FakeMicrophoneService());
    expect(starText('0'), findsOneWidget);
    expect(stars(tester).progress.value, 0);
    await tester.pumpWidget(const SizedBox());
  });
}
