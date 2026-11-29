import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/start/widgets/ball_row_painter.dart';

/// Static row of coloured balls along the bottom of the start screen.
class DecorativeBallRow extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox(
        height: AppSpacing.xxl,
        width: double.infinity,
        child: CustomPaint(
          painter: BallRowPainter(palette: AppColors.ballPalette),
        ),
      ),
    );
  }
}
