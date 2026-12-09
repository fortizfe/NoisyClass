import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/fox/fox_activity.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/fox/view_models/fox_view_model.dart';
import 'package:noisyclass/ui/fox/widgets/fox_view.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';
import 'package:provider/provider.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/fakes/pcm.dart';

/// HU-13 end to end, in real time: with the "Little fox" theme an alert
/// makes the fox sad, it stays sad while the noise goes on, and a second
/// of quiet makes it happy; a tap makes it do a trick; the microphone off
/// puts it to sleep. The fox never stops moving, so nothing settles.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('alert → sad while loud → happy after 1 s of quiet', (
    tester,
  ) async {
    final microphone = FakeMicrophoneService();
    final settings = SettingsRepository(
      initial: const AppSettings(themeId: BallThemeId.fox, sustainSeconds: 1),
    );
    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: microphone,
        settings: settings,
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    await tester.tap(find.text(l10n.startButton));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.byType(FoxView), findsOneWidget);
    final fox = Provider.of<FoxViewModel>(
      tester.element(find.byType(MainScreen)),
      listen: false,
    );
    expect(fox.activity, FoxActivity.walking);

    /// [seconds] of loud or silent chunks, one every 100 ms.
    Future<void> sound(double seconds, {required bool loud}) async {
      for (var i = 0; i < (seconds * 10).round(); i++) {
        microphone.emit(loud ? loudPcm() : silentPcm());
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await sound(2, loud: true);
    expect(fox.activity, FoxActivity.sad);
    await sound(4, loud: true);
    expect(fox.activity, FoxActivity.sad, reason: 'still loud');

    await sound(2, loud: false);
    expect(fox.activity, FoxActivity.walking);

    // A tap on the fox: a trick.
    final area = tester.getTopLeft(find.byType(FoxView));
    await tester.tapAt(area + fox.foxRect.center);
    await tester.pump(const Duration(milliseconds: 100));
    expect(fox.activity, FoxActivity.trick);

    // Microphone off: asleep.
    await tester.tap(find.bySemanticsLabel(l10n.micTurnOff));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(fox.activity, FoxActivity.sleeping);
  });
}
