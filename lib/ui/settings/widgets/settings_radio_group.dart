import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';

/// A list of mutually exclusive [options] (value, label) with [value]
/// chosen: one tab stop, the arrow keys move between them. Used by the
/// alert sound, appearance and language pickers.
class SettingsRadioGroup<T> extends StatelessWidget {
  const new({
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium;
    final colors = context.appColors;
    return RadioGroup<T>(
      groupValue: value,
      onChanged: (choice) {
        if (choice != null) onChanged(choice);
      },
      child: Column(
        children: [
          for (final (option, label) in options)
            // Material on every platform: the unselected Cupertino radio is
            // too faint over the grouped fill (< 3:1).
            RadioListTile<T>(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
              ),
              fillColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? colors.accent
                    : colors.labelSecondary,
              ),
              value: option,
              title: Text(label, style: style),
            ),
        ],
      ),
    );
  }
}
