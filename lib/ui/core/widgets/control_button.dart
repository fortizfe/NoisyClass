import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/pressable.dart';

/// Round 48×48 icon button of the control bar (design.md §3). The tooltip is
/// its accessible label.
class ControlButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;

  /// Null disables it: dimmed, no taps, no focus, announced as disabled.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    const radius = BorderRadius.all(Radius.circular(AppSpacing.minTarget / 2));

    return Tooltip(
      message: label,
      // The label goes on the button node itself (merged by Pressable).
      excludeFromSemantics: true,
      child: Pressable(
        onPressed: onPressed,
        borderRadius: radius,
        child: Semantics(
          label: label,
          child: AnimatedOpacity(
            opacity: onPressed == null ? AppColors.disabledOpacity : 1,
            duration: MotionTokens.fade,
            curve: MotionTokens.fadeCurve,
            child: SizedBox.square(
              dimension: AppSpacing.minTarget,
              child: Icon(
                icon,
                size: AppSpacing.controlIcon,
                color: colors.accent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
