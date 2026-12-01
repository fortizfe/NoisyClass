import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/data/services/alert_sound_player.dart';
import 'package:noisyclass/data/services/microphone_service.dart';
import 'package:noisyclass/data/services/tilt_service.dart';
import 'package:noisyclass/data/services/window_minimum_size.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // HU-10: on desktop, never smaller than the compact layout needs.
  keepMinimumWindowSize(const Size(420, 600));
  // Read before the first frame: no flash of the default settings.
  final settings = await SettingsRepository.load();
  runApp(
    App(
      microphone: MicrophoneService(),
      settings: settings,
      tilt: TiltService(),
      sounds: AlertSoundPlayer(),
    ),
  );
}
