import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/pressable.dart';

/// Expanded-layout control: icon and visible label in a capsule, at least
/// 48 high. [semanticLabel], when the short visible label needs context for
/// screen readers, should start with it (WCAG 2.5.3).
class LabeledControlButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    super.key,
  });

  final IconData icon;
  final String label;

  /// Null disables it: dimmed, no taps, no focus, announced as disabled.
  final VoidCallback? onPressed;

  /// Accessible name instead of [label] (HU-05: "Reset" → "Reset counter").
  final String? semanticLabel;

  /// Width the button needs to show [label] whole in [context]: callers
  /// that switch to an icon-only button when short of room use it.
  static double widthFor(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: DefaultTextStyle.of(context).style
            .merge(Theme.of(context).textTheme.titleMedium),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final textWidth = painter.width;
    painter.dispose();
    return textWidth +
        AppSpacing.controlIcon +
        AppSpacing.xs +
        2 * AppSpacing.md;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    const radius = BorderRadius.all(Radius.circular(AppSpacing.minTarget / 2));

    return Pressable(
      onPressed: onPressed,
      borderRadius: radius,
      child: AnimatedOpacity(
        opacity: onPressed == null ? AppColors.disabledOpacity : 1,
        duration: MotionTokens.fade,
        curve: MotionTokens.fadeCurve,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: AppSpacing.controlIcon, color: colors.accent),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    label,
                    semanticsLabel: semanticLabel,
                    style: Theme.of(context).textTheme.titleMedium!
                        .copyWith(color: colors.accent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
