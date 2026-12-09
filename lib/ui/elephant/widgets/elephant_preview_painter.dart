import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/elephant/view_models/elephant_pose.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_drawing.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_view.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';

/// The still preview of the "Little elephant" theme in the theme picker
/// (plan 004, HU-02): the happy elephant, standing in the middle, on a
/// small copy of its landscape ([night]: day or night).
class ElephantPreviewPainter extends CustomPainter {
  const new({this.night = 0});

  /// 0: by day (light theme); 1: by night (dark theme).
  final double night;

  /// The landscape's palette at [night].
  LandscapePalette get palette => ElephantView.landscape.palette(night);

  @override
  void paint(Canvas canvas, Size size) {
    LandscapePainter(
      landscape: ElephantView.landscape,
      night: night,
    ).paint(canvas, size);
    final height = size.height * 0.8;
    final width = height * ElephantDrawing.aspectRatio;
    ElephantDrawing.paint(
      canvas,
      ElephantPose(
        rect: Rect.fromLTWH(
          (size.width - width) / 2,
          size.height - height,
          width,
          height,
        ),
        facing: 1,
        sway: 0,
        bob: 0,
        trunkSwing: 0,
        trunkRaise: 0,
        trunkHang: 0,
        trunkCurl: 0,
        earSpread: 0,
        earDroop: 0,
        sit: 0,
        lie: 0,
        rear: 0,
        legLift: const [0, 0, 0, 0],
        activity: PetActivity.walking,
        eyeOpen: 1,
        smile: false,
        tears: false,
        tearPhase: 0,
        sprayPhase: null,
        snorePhase: null,
        breath: 1,
        shake: 0,
      ),
    );
  }

  @override
  bool shouldRepaint(ElephantPreviewPainter oldDelegate) =>
      oldDelegate.night != night;
}
