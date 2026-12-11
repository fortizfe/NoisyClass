import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/panda/view_models/panda_pose.dart';
import 'package:noisyclass/ui/panda/widgets/panda_drawing.dart';
import 'package:noisyclass/ui/panda/widgets/panda_view.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';

/// The still preview of the "Little panda" theme in the theme picker (plan
/// 008, HU-01): the happy panda, standing in the middle, on a small copy of
/// its landscape ([night]: day or night).
class PandaPreviewPainter extends CustomPainter {
  const new({this.night = 0});

  /// 0: by day (light theme); 1: by night (dark theme).
  final double night;

  /// The landscape's palette at [night].
  LandscapePalette get palette => PandaView.landscape.palette(night);

  @override
  void paint(Canvas canvas, Size size) {
    LandscapePainter(
      landscape: PandaView.landscape,
      night: night,
    ).paint(canvas, size);
    final height = size.height * 0.8;
    final width = height * PandaDrawing.aspectRatio;
    PandaDrawing.paint(
      canvas,
      PandaPose.still(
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
  bool shouldRepaint(PandaPreviewPainter oldDelegate) =>
      oldDelegate.night != night;
}
