import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/manual/widgets/manual_screen.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/helpers/ball_settings.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('plan 020: the guide opens from the start screen, jumps to a '
      'section and closes back there', (tester) async {
    final microphone = FakeMicrophoneService();
    await tester.pumpWidget(
      App(
        microphone: microphone,
        settings: ballSettingsRepository(),
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
      ),
    );
    await tester.pumpAndSettle();

    // The app follows the system language: read the texts from it.
    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    await tester.tap(find.text(l10n.manualOpen));
    await tester.pumpAndSettle();
    expect(find.byType(ManualScreen), findsOneWidget);

    // The last entry of the index may be below the fold of a small window.
    final entry = find.text(l10n.manualTroubleTitle).first;
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.text(l10n.manualTroubleTitle).last.hitTestable(), findsOne);

    await tester.tap(find.text(l10n.settingsClose));
    await tester.pumpAndSettle();
    expect(find.byType(ManualScreen), findsNothing);
    expect(find.byType(StartScreen), findsOneWidget);
    expect(microphone.permissionRequests, 0);
  });
}
