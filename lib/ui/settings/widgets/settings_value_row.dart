import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';

/// A setting's name and its value on one line (two with large text), read
/// together.
class SettingsValueRow extends StatelessWidget {
  const new({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          0,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.xs,
          children: [
            Text(label, style: textTheme.titleMedium),
            Text(
              value,
              style: textTheme.bodyMedium!.copyWith(
                color: context.appColors.labelSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
