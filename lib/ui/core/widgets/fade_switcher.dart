import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';

/// Fades between children (rows that show or hide with a switch); with
/// reduced motion the change is immediate. Give each child its own key.
class FadeSwitcher extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: isReducedMotion(context) ? Duration.zero : MotionTokens.fade,
    switchInCurve: MotionTokens.fadeCurve,
    switchOutCurve: MotionTokens.fadeCurve,
    child: child,
  );
}
