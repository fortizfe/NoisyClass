import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/fox/view_models/fox_pose.dart';
import 'package:noisyclass/ui/fox/widgets/fox_drawing.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';

/// The still preview of the "Little fox" theme in the theme picker
/// (HU-13): the happy fox, standing in the middle, on a small copy of its
/// landscape in [palette] (plan 002, HU-03: day or night).
class FoxPreviewPainter extends CustomPainter {
  const new({this.night = 0});

  /// 0: by day (light theme); 1: by night (dark theme).
  final double night;

  /// The landscape's palette at [night].
  LandscapePalette get palette => MountainScenery.landscape.palette(night);

  @override
  void paint(Canvas canvas, Size size) {
    LandscapePainter(
      landscape: MountainScenery.landscape,
      night: night,
    ).paint(canvas, size);
    final height = size.height * 0.8;
    final width = height * FoxDrawing.aspectRatio;
    FoxDrawing.paint(
      canvas,
      FoxPose(
        rect: Rect.fromLTWH(
          (size.width - width) / 2,
          size.height - height,
          width,
          height,
        ),
        facing: 1,
        turn: 1,
        lift: 0,
        stretch: 1,
        sit: 0,
        earDroop: 0,
        tailAngle: 0,
        activity: PetActivity.walking,
        eyeOpen: 1,
        armRaise: 0,
        tears: false,
        tearPhase: 0,
        heartPhase: null,
        snorePhase: null,
        breath: 1,
        shake: 0,
      ),
    );
  }

  @override
  bool shouldRepaint(FoxPreviewPainter oldDelegate) =>
      oldDelegate.night != night;
}
