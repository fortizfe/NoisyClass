import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';

/// An on/off setting (the platform's switch), with an optional [help]
/// line. A null [onChanged] shows it locked.
class SettingsSwitchRow extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.onChanged,
    this.help,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final help = this.help;
    return SwitchListTile.adaptive(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      title: Text(label, style: textTheme.titleMedium),
      subtitle: help == null
          ? null
          : Text(
              help,
              style: textTheme.bodySmall!.copyWith(
                color: context.appColors.labelSecondary,
              ),
            ),
      value: value,
      onChanged: onChanged,
    );
  }
}
