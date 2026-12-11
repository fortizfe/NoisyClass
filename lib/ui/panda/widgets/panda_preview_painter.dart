import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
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
      PandaPose(
        rect: Rect.fromLTWH(
          (size.width - width) / 2,
          size.height - height,
          width,
          height,
        ),
        facing: 1,
        sway: 0,
        bob: 0,
        legLift: const [0, 0, 0, 0],
        sit: 0,
        tuck: 0,
        rollAngle: 0,
        rollShift: 0,
        back: 0,
        kick: 0,
        curl: 0,
        earDroop: 0,
        stalk: 0,
        chew: null,
        pawRaise: 0,
        activity: PetActivity.walking,
        eyeOpen: 1,
        smile: false,
        tears: false,
        tearPhase: 0,
        snorePhase: null,
        breath: 1,
        shake: 0,
      ),
    );
  }

  @override
  bool shouldRepaint(PandaPreviewPainter oldDelegate) =>
      oldDelegate.night != night;
}
