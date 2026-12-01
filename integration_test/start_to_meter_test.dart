import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/fakes/pcm.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('start → permission → the meter rises with sound', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final microphone = FakeMicrophoneService();
    await tester.pumpWidget(
      App(
        microphone: microphone,
        settings: SettingsRepository(),
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
      ),
    );
    await tester.pumpAndSettle();

    // The app follows the system language: read the texts from it.
    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    await tester.tap(find.text(l10n.startButton));
    await tester.pumpAndSettle();
    expect(find.byType(MainScreen), findsOneWidget);
    expect(microphone.isCapturing, isTrue);

    for (var i = 0; i < 10; i++) {
      microphone.emit(loudPcm());
      await tester.pump(const Duration(milliseconds: 100));
    }
    // The balls keep bouncing while the level is up: wait for the meter's
    // animation only.
    await tester.pump(const Duration(milliseconds: 300));

    final value = tester.widget<MeterBar>(find.byType(MeterBar)).value;
    expect(value, isNotNull);
    expect(value, greaterThan(0));
    expect(find.text('$value'), findsOneWidget);

    // By its accessible label: same in the compact (icon) and expanded
    // (icon + text) layouts, whatever the window size of the runner.
    await tester.tap(find.bySemanticsLabel(l10n.micTurnOff));
    await tester.pumpAndSettle();
    expect(microphone.isCapturing, isFalse);
    expect(find.text(l10n.meterMicOff), findsOneWidget);
    semantics.dispose();
  });
}
