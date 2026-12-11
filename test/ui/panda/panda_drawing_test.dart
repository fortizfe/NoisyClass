import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/theme/panda_art_colors.dart';
import 'package:noisyclass/ui/panda/view_models/panda_pose.dart';
import 'package:noisyclass/ui/panda/widgets/panda_drawing.dart';
import 'package:noisyclass/ui/panda/widgets/panda_preview_painter.dart';

/// The drawing of the panda (plan 008, HU-01): the approved sketch, and
/// every pose inside its own box.
void main() {
  /// The panda's box in the middle of a 400 × 300 image: a point (x, y)
  /// of the sketch is at (x + 100, y).
  const box = Rect.fromLTWH(100, 60, 200, 176);

  PandaPose pose({
    Rect rect = box,
    int facing = 1,
    double sway = 0,
    double bob = 0,
    List<double> legLift = const [0, 0, 0, 0],
    double sit = 0,
    double tuck = 0,
    double rollAngle = 0,
    double rollShift = 0,
    double back = 0,
    double kick = 0,
    double curl = 0,
    double earDroop = 0,
    double stalk = 0,
    double? chew,
    double pawRaise = 0,
    PetActivity activity = PetActivity.walking,
    bool smile = false,
    bool tears = false,
    double? snorePhase,
    double breath = 1,
    double shake = 0,
  }) => PandaPose(
    rect: rect,
    facing: facing,
    sway: sway,
    bob: bob,
    legLift: legLift,
    sit: sit,
    tuck: tuck,
    rollAngle: rollAngle,
    rollShift: rollShift,
    back: back,
    kick: kick,
    curl: curl,
    earDroop: earDroop,
    stalk: stalk,
    chew: chew,
    pawRaise: pawRaise,
    activity: activity,
    eyeOpen: 1,
    smile: smile,
    tears: tears,
    tearPhase: 0.4,
    snorePhase: snorePhase,
    breath: breath,
    shake: shake,
  );

  Future<ui.Image> image(PandaPose pose) {
    final recorder = ui.PictureRecorder();
    PandaDrawing.paint(Canvas(recorder), pose);
    return recorder.endRecording().toImage(400, 300);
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

  /// The pixels painted outside [rect], as "x,y".
  Future<List<String>> outside(ui.Image image, Rect rect) async {
    final bytes = (await image.toByteData())!;
    return [
      for (var y = 0; y < image.height; y++)
        for (var x = 0; x < image.width; x++)
          if (bytes.getUint8(4 * (y * image.width + x) + 3) > 0 &&
              !rect.contains(Offset(x + 0.5, y + 0.5)))
            '$x,$y',
    ];
  }

  test('off-white on its forehead, charcoal on an eye patch, the shine of '
      'the eye over it, the floor under its feet', () async {
    final picture = await image(pose());
    expect(await pixel(picture, 200, 92), PandaArtColors.fur);
    expect(await pixel(picture, 178, 130), PandaArtColors.patch);
    expect(await pixel(picture, 186, 115), PandaArtColors.eyeShine);
    expect(await pixel(picture, 164, 84), PandaArtColors.patch, reason: 'ear');
    expect((await pixel(picture, 192, 233)).a, 1, reason: 'its feet');
    expect((await pixel(picture, 200, 238)).a, 0, reason: 'nothing below');
  });

  test('sitting with its stalk: the bamboo in its paws', () async {
    final eating = await image(
      pose(sit: 1, stalk: 1, chew: 0.3, activity: PetActivity.trick),
    );
    final standing = await image(pose());
    // Along the stalk, in front of its head.
    expect(await pixel(eating, 238, 126), PandaArtColors.bamboo);
    expect(await pixel(standing, 238, 126), PandaArtColors.fur);
  });

  test('asleep: curled up, lower than standing', () async {
    final standing = await image(pose());
    final curled = await image(
      pose(curl: 1, activity: PetActivity.sleeping, snorePhase: 0.3),
    );
    // The top of the head (100, 80) goes down.
    expect((await pixel(standing, 200, 80)).a, 1);
    expect((await pixel(curled, 200, 80)).a, 0);
  });

  test('the ball: round, and rolling it does not change its outline', () async {
    final still = await image(pose(tuck: 1, activity: PetActivity.trick));
    final turned = await image(
      pose(tuck: 1, rollAngle: 2.2, activity: PetActivity.trick),
    );
    for (final (x, y) in [(200, 128), (148, 180), (252, 180), (200, 232)]) {
      expect((await pixel(still, x, y)).a, 1, reason: 'still $x,$y');
      expect((await pixel(turned, x, y)).a, 1, reason: 'turned $x,$y');
    }
    expect((await pixel(still, 200, 100)).a, 0, reason: 'no head above');
  });

  group('every pose stays inside its box', () {
    final poses = <String, PandaPose Function(int facing)>{
      'waddling': (f) => pose(
        facing: f,
        sway: MotionTokens.pandaSway * (f > 0 ? 1 : -1),
        bob: 1,
        legLift: const [
          MotionTokens.pandaStepHeight,
          0,
          MotionTokens.pandaStepHeight,
          0,
        ],
      ),
      'sad': (f) => pose(
        facing: f,
        sit: 1,
        earDroop: 1,
        tears: true,
        activity: PetActivity.sad,
      ),
      'eating': (f) => pose(
        facing: f,
        sit: 1,
        stalk: 1,
        chew: 0.5,
        smile: true,
        activity: PetActivity.trick,
      ),
      'waving': (f) => pose(
        facing: f,
        sit: 1,
        pawRaise: 1,
        smile: true,
        activity: PetActivity.trick,
      ),
      for (final angle in [0.0, 0.8, 1.6, 2.4, 3.2, 4.0, 4.8, 5.6])
        'rolling at $angle': (f) => pose(
          facing: f,
          tuck: 1,
          rollAngle: angle,
          rollShift: MotionTokens.pandaRollShift,
          smile: true,
          activity: PetActivity.trick,
        ),
      for (final kick in [-1.0, 1.0])
        'belly up, kicking $kick': (f) => pose(
          facing: f,
          back: 1,
          kick: kick,
          smile: true,
          activity: PetActivity.trick,
        ),
      'asleep': (f) => pose(
        facing: f,
        curl: 1,
        breath: 1.03,
        activity: PetActivity.sleeping,
      ),
    };
    for (final MapEntry(key: name, value: make) in poses.entries) {
      for (final facing in [1, -1]) {
        test('$name, facing $facing', () async {
          final picture = await image(make(facing));
          expect(await outside(picture, box), isEmpty);
        });
      }
    }
  });

  test('paints every mix of poses, both ways, with every extra, without '
      'throwing', () async {
    for (final activity in PetActivity.values) {
      for (final facing in [1, -1]) {
        await image(
          pose(
            activity: activity,
            facing: facing,
            sway: 0.05,
            bob: 0.5,
            legLift: const [2, 0, 2, 0],
            sit: 0.5,
            tuck: 0.3,
            rollAngle: 1,
            rollShift: 5,
            back: 0.4,
            kick: 0.5,
            curl: 0.3,
            earDroop: 0.5,
            stalk: 0.5,
            chew: 0.2,
            pawRaise: 0.6,
            smile: true,
            tears: true,
            snorePhase: 0.6,
          ),
        );
      }
    }
  });

  test('the drawing sits in the panda rect, moved by the shake', () {
    expect(PandaDrawing.bounds(pose()), box);
    expect(PandaDrawing.bounds(pose(shake: 4)), box.translate(4, 0));
  });

  test("its box is the sketch's: 200 wide, from y 60 to the floor at "
      'y 236', () {
    expect(PandaDrawing.aspectRatio, closeTo(200 / 176, 1e-9));
  });

  test('the still pose is the happy panda of the sketch, standing in its '
      'rect', () async {
    const still = PandaPose.still(box);
    expect(still.rect, box);
    expect(still.facing, 1);
    expect(still.activity, PetActivity.walking);
    final a = await (await image(still)).toByteData();
    final b = await (await image(pose())).toByteData();
    expect(a!.buffer.asUint8List(), b!.buffer.asUint8List());
  });

  test('the preview paints the landscape and a happy panda, and only '
      'repaints for a new night', () async {
    final recorder = ui.PictureRecorder();
    const PandaPreviewPainter().paint(Canvas(recorder), const Size(120, 64));
    final picture = await recorder.endRecording().toImage(120, 64);
    expect(await pixel(picture, 60, 8), isNot(const Color(0x00000000)));
    expect(await pixel(picture, 60, 40), PandaArtColors.fur, reason: 'panda');
    const day = PandaPreviewPainter(night: 0);
    expect(day.shouldRepaint(const PandaPreviewPainter()), isFalse);
    expect(day.shouldRepaint(const PandaPreviewPainter(night: 1)), isTrue);
  });
}
