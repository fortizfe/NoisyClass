import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_pose.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_drawing.dart';
import 'package:noisyclass/ui/bunny/widgets/meadow_scenery.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';

/// The still preview of the "Little bunny" theme in the theme picker
/// (plan 003, HU-01): the happy bunny, sitting up in the middle, on a small
/// copy of its meadow (plan 003, HU-02) ([night]: day or night).
class BunnyPreviewPainter extends CustomPainter {
  const new({this.night = 0});

  /// 0: by day (light theme); 1: by night (dark theme).
  final double night;

  /// The landscape's palette at [night].
  LandscapePalette get palette => MeadowScenery.landscape.palette(night);

  @override
  void paint(Canvas canvas, Size size) {
    LandscapePainter(
      landscape: MeadowScenery.landscape,
      night: night,
    ).paint(canvas, size);
    final height = size.height * 0.85;
    final width = height * BunnyDrawing.aspectRatio;
    BunnyDrawing.paint(
      canvas,
      BunnyPose(
        rect: Rect.fromLTWH(
          (size.width - width) / 2,
          size.height - height,
          width,
          height,
        ),
        facing: 1,
        lift: 0,
        stretch: 1,
        twist: 0,
        sit: 0,
        leftEar: 0,
        rightEar: 0,
        noseTwitch: 1,
        pawsToFace: 0,
        rub: 0,
        armRaise: 0,
        activity: PetActivity.walking,
        eyeOpen: 1,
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
  bool shouldRepaint(BunnyPreviewPainter oldDelegate) =>
      oldDelegate.night != night;
}
