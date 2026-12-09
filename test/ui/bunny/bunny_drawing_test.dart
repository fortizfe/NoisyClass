import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_pose.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_drawing.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_preview_painter.dart';
import 'package:noisyclass/ui/core/theme/bunny_art_colors.dart';
import 'package:noisyclass/ui/core/theme/bunny_landscape_colors.dart';

void main() {
  BunnyPose pose({
    Rect rect = const Rect.fromLTWH(10, 20, 150, 177),
    int facing = 1,
    double lift = 0,
    double twist = 0,
    double sit = 0,
    double leftEar = 0,
    double rightEar = 0,
    double pawsToFace = 0,
    double armRaise = 0,
    PetActivity activity = PetActivity.walking,
    double eyeOpen = 1,
    bool tears = false,
    double? heartPhase,
    double? snorePhase,
  }) => BunnyPose(
    rect: rect,
    facing: facing,
    lift: lift,
    stretch: 1,
    twist: twist,
    sit: sit,
    leftEar: leftEar,
    rightEar: rightEar,
    noseTwitch: 1.1,
    pawsToFace: pawsToFace,
    rub: 0.3,
    armRaise: armRaise,
    activity: activity,
    eyeOpen: eyeOpen,
    tears: tears,
    tearPhase: 0.4,
    heartPhase: heartPhase,
    snorePhase: snorePhase,
    breath: 1,
    shake: 0,
  );

  /// [pose] painted alone on a transparent 200 × 240 image.
  Future<ui.Image> image(BunnyPose pose) {
    final recorder = ui.PictureRecorder();
    BunnyDrawing.paint(Canvas(recorder), pose);
    return recorder.endRecording().toImage(200, 240);
  }

  Future<Color> pixel(ui.Image image, int x, int y) async {
    final bytes = (await image.toByteData())!;
    final i = 4 * (y * image.width + x);
    return Color.fromARGB(
      bytes.getUint8(i + 3),
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }

  final standing = pose(rect: const Rect.fromLTWH(0, 4, 200, 236));

  test('cream fur in the middle of its head, a pink ear, the floor under '
      'its feet', () async {
    final picture = await image(standing);
    // Head centre (100, 122 + 4), between the eyes and above the nose.
    expect(await pixel(picture, 100, 108), BunnyArtColors.fur);
    // Inside the left ear (80, 66 + 4).
    expect(await pixel(picture, 80, 70), BunnyArtColors.earInner);
    expect((await pixel(picture, 100, 239)).a, 0, reason: 'nothing below');
  });

  test('sad: the ears droop to the sides, out of the space over the '
      'head', () async {
    final up = await image(standing);
    final down = await image(
      pose(
        rect: const Rect.fromLTWH(0, 4, 200, 236),
        activity: PetActivity.sad,
        sit: 1,
        leftEar: -1.83,
        rightEar: 1.83,
        tears: true,
      ),
    );
    expect((await pixel(up, 80, 40)).a, greaterThan(0));
    expect((await pixel(down, 80, 40)).a, 0);
  });

  test('paints every look, both ways, with every extra, without '
      'throwing', () async {
    for (final activity in PetActivity.values) {
      for (final facing in [1, -1]) {
        await image(
          pose(
            activity: activity,
            facing: facing,
            sit: 0.5,
            leftEar: 1,
            rightEar: 1.3,
            pawsToFace: 0.5,
            armRaise: 0.8,
            twist: 0.4,
            lift: 10,
            eyeOpen: 0.1,
            tears: true,
            heartPhase: 0.5,
            snorePhase: 0.2,
          ),
        );
      }
    }
  });

  test('the drawing is inside the bunny rect (plus its hop)', () {
    final standing = pose();
    final bounds = BunnyDrawing.bounds(standing);
    expect(bounds, standing.rect);
    expect(
      BunnyDrawing.bounds(pose(lift: 12)),
      standing.rect.translate(0, -12),
    );
  });

  test('the preview paints the landscape and a happy bunny, and only '
      'repaints for a new palette', () {
    final recorder = ui.PictureRecorder();
    const BunnyPreviewPainter(palette: BunnyLandscapeColors.day)
        .paint(Canvas(recorder), const Size(120, 64));
    recorder.endRecording().dispose();
    const day = BunnyPreviewPainter(palette: BunnyLandscapeColors.day);
    expect(
      day.shouldRepaint(
        const BunnyPreviewPainter(palette: BunnyLandscapeColors.day),
      ),
      isFalse,
    );
    expect(
      day.shouldRepaint(
        const BunnyPreviewPainter(palette: BunnyLandscapeColors.night),
      ),
      isTrue,
    );
  });
}
