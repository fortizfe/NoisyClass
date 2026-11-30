import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/data/services/microphone_service.dart';

void main() {
  runApp(App(microphone: MicrophoneService(), settings: SettingsRepository()));
}
