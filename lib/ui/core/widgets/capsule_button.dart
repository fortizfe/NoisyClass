import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/pressable.dart';

/// Primary action: filled accent capsule, 56 high, that grows with the text.
/// A null [onPressed] shows it disabled (dimmed).
class CapsuleButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.autofocus = false,
    this.focusNode,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Takes the focus when first shown.
  final bool autofocus;

  /// To move the focus here from outside.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radius = BorderRadius.circular(AppSpacing.capsuleButtonHeight / 2);

    return Pressable(
      onPressed: onPressed,
      borderRadius: radius,
      autofocus: autofocus,
      focusNode: focusNode,
      child: AnimatedOpacity(
        opacity: onPressed == null ? AppColors.disabledOpacity : 1,
        duration: MotionTokens.fade,
        curve: MotionTokens.fadeCurve,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.capsuleButtonHeight,
            minWidth: AppSpacing.capsuleButtonHeight,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.accent,
              borderRadius: radius,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.sm,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium!
                      .copyWith(color: colors.onAccent),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
