import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/ball_art_colors.dart';

/// The paints of a face drawn on a ball of radius [r] (ink line 8 % of
/// the radius).
class FacePens {
  new(this.r);

  final double r;

  late final Paint line = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 0.08 * r
    ..color = AppColors.ballInk;

  late final Paint thinLine = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 0.05 * r
    ..color = AppColors.ballInk;

  late final Paint fill = Paint()
    ..isAntiAlias = true
    ..color = AppColors.ballInk;

  late final Paint tongue = Paint()
    ..isAntiAlias = true
    ..color = BallArtColors.faceTongue;

  /// The point ([x], [y]) radii from the centre.
  Offset at(double x, double y) => Offset(x * r, y * r);
}
