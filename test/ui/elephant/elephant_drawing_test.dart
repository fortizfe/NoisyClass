import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/core/theme/elephant_art_colors.dart';
import 'package:noisyclass/ui/elephant/view_models/elephant_pose.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_drawing.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_preview_painter.dart';

void main() {
  ElephantPose pose({
    Rect rect = const Rect.fromLTWH(0, 66, 200, 170),
    int facing = 1,
    double sway = 0,
    double trunkSwing = 0,
    double trunkRaise = 0,
    double trunkHang = 0,
    double trunkCurl = 0,
    double earSpread = 0,
    double earDroop = 0,
    double sit = 0,
    double lie = 0,
    double rear = 0,
    List<double> legLift = const [0, 0, 0, 0],
    PetActivity activity = PetActivity.walking,
    bool smile = false,
    bool tears = false,
    double? sprayPhase,
    double? snorePhase,
  }) => ElephantPose(
    rect: rect,
    facing: facing,
    sway: sway,
    bob: 0.5,
    trunkSwing: trunkSwing,
    trunkRaise: trunkRaise,
    trunkHang: trunkHang,
    trunkCurl: trunkCurl,
    earSpread: earSpread,
    earDroop: earDroop,
    sit: sit,
    lie: lie,
    rear: rear,
    legLift: legLift,
    activity: activity,
    eyeOpen: 1,
    smile: smile,
    tears: tears,
    tearPhase: 0.4,
    sprayPhase: sprayPhase,
    snorePhase: snorePhase,
    breath: 1,
    shake: 0,
  );

  /// [pose] painted alone on a transparent 200 × 240 image. With the
  /// default rect, a point (x, y) of the sketch is at (x, y).
  Future<ui.Image> image(ElephantPose pose) {
    final recorder = ui.PictureRecorder();
    ElephantDrawing.paint(Canvas(recorder), pose);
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

  test('grey-blue skin on its forehead, a pink ear, the floor under its '
      'feet', () async {
    final picture = await image(pose());
    expect(await pixel(picture, 100, 90), ElephantArtColors.skin);
    expect(await pixel(picture, 36, 118), ElephantArtColors.earInner);
    expect((await pixel(picture, 100, 234)).a, 1, reason: 'its feet');
    expect((await pixel(picture, 100, 238)).a, 0, reason: 'nothing below');
  });

  test('trunk up: raised on its side, over the ear', () async {
    final down = await image(pose());
    final up = await image(pose(trunkRaise: 1));
    // Along the raised trunk (153, 100), over the pink of the ear.
    expect(await pixel(up, 153, 100), ElephantArtColors.skin);
    expect(await pixel(down, 153, 100), ElephantArtColors.earInner);
  });

  test('asleep: lying down, lower than standing', () async {
    final standing = await image(pose());
    final lying = await image(pose(lie: 1, activity: PetActivity.sleeping));
    // The top of the head (100, 76) goes down.
    expect((await pixel(standing, 100, 76)).a, 1);
    expect((await pixel(lying, 100, 76)).a, 0);
  });

  test('paints every look, both ways, with every extra, without '
      'throwing', () async {
    for (final activity in PetActivity.values) {
      for (final facing in [1, -1]) {
        await image(
          pose(
            activity: activity,
            facing: facing,
            sway: 0.04,
            trunkSwing: 0.2,
            trunkRaise: 0.5,
            trunkHang: 0.3,
            trunkCurl: 0.2,
            earSpread: 0.7,
            earDroop: 0.4,
            sit: 0.5,
            lie: 0.3,
            rear: 0.6,
            legLift: const [3, 0, 3, 0],
            smile: true,
            tears: true,
            sprayPhase: 0.5,
            snorePhase: 0.2,
          ),
        );
      }
    }
  });

  test('the drawing sits in the elephant rect, moved by the shake', () {
    final standing = pose();
    expect(ElephantDrawing.bounds(standing), standing.rect);
  });

  test('the preview paints the landscape and a happy elephant, and only '
      'repaints for a new night', () {
    final recorder = ui.PictureRecorder();
    const ElephantPreviewPainter().paint(Canvas(recorder), const Size(120, 64));
    recorder.endRecording().dispose();
    const day = ElephantPreviewPainter(night: 0);
    expect(day.shouldRepaint(const ElephantPreviewPainter()), isFalse);
    expect(day.shouldRepaint(const ElephantPreviewPainter(night: 1)), isTrue);
  });
}
