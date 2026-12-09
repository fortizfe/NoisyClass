import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/settings/widgets/settings_value_row.dart';

/// A slider setting: name and value on top, the slider below. Screen
/// readers hear "[label], [semanticValue]" (value with its unit) as one
/// slider; the arrow keys move it one step.
class SettingsSliderRow extends StatelessWidget {
  const new({
    required this.label,
    required this.valueText,
    required this.semanticValue,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.onChangeEnd,
    this.step = 1,
    super.key,
  });

  final String label;

  /// The value as shown ("2 s").
  final String valueText;

  /// The value as read for any slider position ("2 seconds").
  final String Function(double value) semanticValue;
  final double value;
  final double min;
  final double max;

  /// The value moves in steps of this size from [min] to [max].
  final double step;

  /// Every step while the slider moves: shown at once, not saved.
  final ValueChanged<double> onChanged;

  /// The slider is let go (or moved by a key): the value is saved.
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: SettingsValueRow(label: label, value: valueText),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
          child: MergeSemantics(
            child: Semantics(
              label: label,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: colors.accent,
                  inactiveTrackColor: colors.meterTrackHighContrast,
                  thumbColor: colors.accent,
                  // Steps without dots: the value next to the name says it.
                  tickMarkShape: SliderTickMarkShape.noTickMark,
                ),
                child: Slider(
                  value: value.clamp(min, max),
                  min: min,
                  max: max,
                  divisions: ((max - min) / step).round(),
                  semanticFormatterCallback: semanticValue,
                  onChanged: onChanged,
                  onChangeEnd: onChangeEnd,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
