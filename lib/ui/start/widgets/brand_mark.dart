import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/start/widgets/brand_mark_painter.dart';

/// Decorative NoisyClass mark of the start screen.
class BrandMark extends StatelessWidget {
  const new({required this.width, super.key});

  final double width;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    const palette = AppColors.ballPalette;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(width, width * 0.42),
        painter: BrandMarkPainter(
          balls: [palette[0], palette[2], palette[5]],
          bar: colors.accent,
          tick: colors.labelPrimary,
        ),
      ),
    );
  }
}
