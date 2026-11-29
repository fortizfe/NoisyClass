import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/data/services/microphone_service.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:provider/provider.dart';

/// Wires services → repositories → view models (the only place that does).
class AppDependencies extends StatelessWidget {
  const new({required this.microphone, required this.child, super.key});

  final MicrophoneService microphone;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<MicrophoneService>(
          create: (_) => microphone,
          dispose: (_, microphone) => microphone.dispose(),
        ),
        Provider<NoiseLevelRepository>(
          create: (context) => NoiseLevelRepository(
            microphone: context.read<MicrophoneService>(),
          ),
        ),
        ChangeNotifierProvider<ListeningViewModel>(
          create: (context) => ListeningViewModel(
            repository: context.read<NoiseLevelRepository>(),
          ),
        ),
      ],
      child: child,
    );
  }
}
