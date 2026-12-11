import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_pose.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_drawing.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_view.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';

/// The still preview of the "Kitten" theme in the theme picker (plan 009,
/// HU-01): the happy kitten, standing in the middle, on a small copy of its
/// landscape ([night]: day or night).
class KittenPreviewPainter extends CustomPainter {
  const new({this.night = 0});

  /// 0: by day (light theme); 1: by night (dark theme).
  final double night;

  /// The landscape's palette at [night].
  LandscapePalette get palette => KittenView.landscape.palette(night);

  @override
  void paint(Canvas canvas, Size size) {
    LandscapePainter(
      landscape: KittenView.landscape,
      night: night,
    ).paint(canvas, size);
    final height = size.height * 0.8;
    final width = height * KittenDrawing.aspectRatio;
    KittenDrawing.paint(
      canvas,
      KittenPose.still(
        Rect.fromLTWH(
          (size.width - width) / 2,
          size.height - height,
          width,
          height,
        ),
      ),
    );
  }

  @override
  bool shouldRepaint(KittenPreviewPainter oldDelegate) =>
      oldDelegate.night != night;
}
