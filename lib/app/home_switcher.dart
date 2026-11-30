import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';
import 'package:provider/provider.dart';

/// Start screen until the microphone has been opened once, then the meter
/// screen. Cross-fades between them (instantly with reduced motion).
class HomeSwitcher extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<ListeningViewModel, ListeningStatus>(
      (listening) => listening.status,
    );
    final onMain = switch (status) {
      ListeningStatus.listening ||
      ListeningStatus.micOff ||
      ListeningStatus.paused ||
      ListeningStatus.disconnected => true,
      ListeningStatus.idle ||
      ListeningStatus.requesting ||
      ListeningStatus.denied ||
      ListeningStatus.noMicrophone ||
      ListeningStatus.unsupported => false,
    };

    return AnimatedSwitcher(
      duration: isReducedMotion(context) ? Duration.zero : MotionTokens.fade,
      switchInCurve: MotionTokens.fadeCurve,
      switchOutCurve: MotionTokens.fadeCurve,
      child: onMain
          ? const MainScreen(key: ValueKey('main'))
          : const StartScreen(key: ValueKey('start')),
    );
  }
}
