import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/fox/view_models/fox_pose.dart';
import 'package:noisyclass/ui/fox/widgets/fox_drawing.dart';
import 'package:noisyclass/ui/fox/widgets/fox_preview_painter.dart';

void main() {
  FoxPose pose({
    Rect rect = const Rect.fromLTWH(10, 20, 150, 159),
    int facing = 1,
    double turn = 1,
    double lift = 0,
    double sit = 0,
    double earDroop = 0,
    PetActivity activity = PetActivity.walking,
    double eyeOpen = 1,
    double armRaise = 0,
    bool tears = false,
    double? heartPhase,
    double? snorePhase,
  }) => FoxPose(
    rect: rect,
    facing: facing,
    turn: turn,
    lift: lift,
    stretch: 1,
    sit: sit,
    earDroop: earDroop,
    tailAngle: 0.1,
    activity: activity,
    eyeOpen: eyeOpen,
    armRaise: armRaise,
    tears: tears,
    tearPhase: 0.4,
    heartPhase: heartPhase,
    snorePhase: snorePhase,
    breath: 1,
    shake: 0,
  );

  void paint(FoxPose pose) {
    final recorder = ui.PictureRecorder();
    FoxDrawing.paint(Canvas(recorder), pose);
    recorder.endRecording().dispose();
  }

  test('paints every look, both ways, sitting or standing, with every '
      'extra', () {
    for (final activity in PetActivity.values) {
      for (final facing in [1, -1]) {
        paint(
          pose(
            activity: activity,
            facing: facing,
            sit: 1,
            earDroop: 1,
            armRaise: 1,
            tears: true,
            heartPhase: 0.5,
            snorePhase: 0.5,
          ),
        );
        paint(pose(activity: activity, facing: facing, eyeOpen: 0.1));
      }
    }
  });

  test('paints mid spin (no width) and at the extremes of its phases', () {
    paint(pose(turn: 0));
    for (final phase in [0.0, 0.999]) {
      paint(pose(tears: true, heartPhase: phase, snorePhase: phase));
    }
  });

  test('the drawing is inside the fox rect (plus its hop and the heart and '
      '"z" above it)', () {
    final standing = pose();
    final bounds = FoxDrawing.bounds(standing);
    expect(bounds.left, greaterThanOrEqualTo(standing.rect.left - 1));
    expect(bounds.right, lessThanOrEqualTo(standing.rect.right + 1));
    expect(bounds.bottom, lessThanOrEqualTo(standing.rect.bottom + 1));
  });

  test('the preview paints the landscape and a happy fox, and only repaints '
      'for a new palette', () {
    final recorder = ui.PictureRecorder();
    const FoxPreviewPainter(palette: FoxLandscapeColors.day)
        .paint(Canvas(recorder), const Size(120, 64));
    recorder.endRecording().dispose();
    const day = FoxPreviewPainter(palette: FoxLandscapeColors.day);
    expect(
      day.shouldRepaint(
        const FoxPreviewPainter(palette: FoxLandscapeColors.day),
      ),
      isFalse,
    );
    expect(
      day.shouldRepaint(
        const FoxPreviewPainter(palette: FoxLandscapeColors.night),
      ),
      isTrue,
    );
  });
}
