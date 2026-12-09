import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/fox/fox_activity.dart';
import 'package:noisyclass/ui/fox/view_models/fox_pose.dart';
import 'package:noisyclass/ui/fox/widgets/fox_drawing.dart';

/// The still preview of the "Little fox" theme in the theme picker
/// (HU-13): the happy fox, standing in the middle, filling the height.
class FoxPreviewPainter extends CustomPainter {
  const new();

  @override
  void paint(Canvas canvas, Size size) {
    final height = size.height * 0.95;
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
        activity: FoxActivity.walking,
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
  bool shouldRepaint(FoxPreviewPainter oldDelegate) => false;
}
