import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/pressable.dart';

/// A row that goes somewhere: an optional [icon] in the accent, the
/// [title] and a chevron, at least 48 high, read as a button labelled by
/// its title (the icons are decorative). The settings' "User guide" row
/// and the entries of the guide's index.
class ChevronRow extends StatelessWidget {
  const new({
    required this.title,
    required this.onPressed,
    this.icon,
    this.textStyle,
    super.key,
  });

  final String title;
  final VoidCallback onPressed;
  final IconData? icon;

  /// Defaults to `titleMedium`, like the other settings rows.
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Pressable(
      onPressed: onPressed,
      borderRadius: const BorderRadius.all(Radius.circular(AppRadii.control)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              if (icon case final icon?) ...[
                ExcludeSemantics(
                  child: Icon(
                    icon,
                    size: AppSpacing.controlIcon,
                    color: colors.accent,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Text(
                  title,
                  style: textStyle ?? Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              ExcludeSemantics(
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: AppSpacing.controlIcon,
                  color: colors.labelSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
