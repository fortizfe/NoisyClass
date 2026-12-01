import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_breakpoints.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_compact_layout.dart';
import 'package:noisyclass/ui/main/widgets/main_expanded_layout.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';
import 'package:provider/provider.dart';

/// The meter screen with the bouncing balls. Stops listening while the app,
/// tab or window is hidden and listens again when it is shown.
class MainScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => context.read<ListeningViewModel>().pause(),
      onShow: () => context.read<ListeningViewModel>().resume(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listening = context.watch<ListeningViewModel>();
    final status = listening.status;
    void onToggleMicrophone() => listening.toggleMicrophone();
    final onRetry = listening.isStarting ? null : listening.start;
    // Read, not watched: the balls repaint by themselves, never the screen.
    final playArea = PlaygroundView(
      viewModel: context.read<PlaygroundViewModel>(),
    );

    return Scaffold(
      body: SafeArea(
        child: AppBreakpoints.isExpanded(context)
            ? MainExpandedLayout(
                status: status,
                level: listening.level,
                onToggleMicrophone: onToggleMicrophone,
                attempt: listening.failedAttempts,
                onRetry: onRetry,
                playArea: playArea,
              )
            : MainCompactLayout(
                status: status,
                level: listening.level,
                onToggleMicrophone: onToggleMicrophone,
                attempt: listening.failedAttempts,
                onRetry: onRetry,
                playArea: playArea,
              ),
      ),
    );
  }
}
