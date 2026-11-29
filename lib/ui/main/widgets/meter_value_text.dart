import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';

/// The level as a big number ("—" without a level). Always as wide as
/// "100", so nothing around it moves when the digits change.
class MeterValueText extends StatelessWidget {
  const new({required this.value, required this.style, super.key});

  final int? value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final textStyle = style.copyWith(color: context.appColors.labelPrimary);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTypography.numberMaxTextScale,
      child: Stack(
        alignment: AlignmentDirectional.centerEnd,
        children: [
          Visibility.maintain(
            visible: false,
            child: Text('100', style: textStyle),
          ),
          Text(value?.toString() ?? '—', style: textStyle),
        ],
      ),
    );
  }
}
