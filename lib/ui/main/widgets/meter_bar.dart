import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';

/// Horizontal bar filled in proportion to the level (shape, not only
/// colour). The fill glides between samples.
class MeterBar extends StatelessWidget {
  const new({required this.value, required this.thickness, super.key});

  /// 0–100; null shows an empty bar.
  final int? value;
  final double thickness;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radius = BorderRadius.circular(thickness / 2);
    return SizedBox(
      height: thickness,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: MediaQuery.highContrastOf(context)
              ? colors.meterTrackHighContrast
              : colors.meterTrack,
          borderRadius: radius,
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: (value ?? 0) / 100),
          duration: MotionTokens.meterFollow,
          curve: MotionTokens.meterFollowCurve,
          builder: (context, fraction, _) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: fraction,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: radius,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
