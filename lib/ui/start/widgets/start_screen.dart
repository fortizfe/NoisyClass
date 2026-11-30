import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_breakpoints.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/start/widgets/start_compact_layout.dart';
import 'package:noisyclass/ui/start/widgets/start_expanded_layout.dart';
import 'package:provider/provider.dart';

/// First screen: the teacher decides when the microphone turns on.
class StartScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final listening = context.watch<ListeningViewModel>();
    final status = listening.status;
    final attempt = listening.failedAttempts;
    // Disabled while the permission is being asked: one request per tap.
    final onStart = listening.isStarting ? null : listening.start;

    return Scaffold(
      body: SafeArea(
        child: AppBreakpoints.isExpanded(context)
            ? StartExpandedLayout(
                status: status,
                attempt: attempt,
                onStart: onStart,
              )
            : StartCompactLayout(
                status: status,
                attempt: attempt,
                onStart: onStart,
              ),
      ),
    );
  }
}
