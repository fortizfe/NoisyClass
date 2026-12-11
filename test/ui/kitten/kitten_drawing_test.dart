import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/core/theme/kitten_art_colors.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_pose.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_drawing.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_preview_painter.dart';

/// The drawing of the kitten (plan 009, HU-01): the approved sketch, and
/// every pose inside its own box.
void main() {
  /// The kitten's box in the middle of a 400 × 300 image: a point (x, y)
  /// of the sketch is at (x + 100, y).
  const box = Rect.fromLTWH(100, 60, 200, 176);

  KittenPose pose({
    Rect rect = box,
    int facing = 1,
    double bob = 0,
    List<double> legLift = const [0, 0, 0, 0],
    double tailSwing = 0,
    double sit = 0,
    double stretch = 0,
    double curl = 0,
    double chase = 0,
    double turn = 0,
    double earDroop = 0,
    double yarn = 0,
    double yarnShift = 0,
    double yarnSpin = 0,
    double bat = 0,
    double wash = 0,
    double rub = 0,
    bool lick = false,
    double yawn = 0,
    PetActivity activity = PetActivity.walking,
    bool smile = false,
    bool tears = false,
    double? snorePhase,
    double breath = 1,
    double shake = 0,
  }) => KittenPose(
    rect: rect,
    facing: facing,
    bob: bob,
    legLift: legLift,
    tailSwing: tailSwing,
    sit: sit,
    stretch: stretch,
    curl: curl,
    chase: chase,
    turn: turn,
    earDroop: earDroop,
    yarn: yarn,
    yarnShift: yarnShift,
    yarnSpin: yarnSpin,
    bat: bat,
    wash: wash,
    rub: rub,
    lick: lick,
    yawn: yawn,
    activity: activity,
    eyeOpen: 1,
    smile: smile,
    tears: tears,
    tearPhase: 0.4,
    snorePhase: snorePhase,
    breath: breath,
    shake: shake,
  );

  Future<ui.Image> image(KittenPose pose) {
    final recorder = ui.PictureRecorder();
    KittenDrawing.paint(Canvas(recorder), pose);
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

  test('orange fur on its head, a stripe on its forehead, the eye, its '
      'cream muzzle, the floor under its feet', () async {
    final picture = await image(pose());
    expect(await pixel(picture, 220, 100), KittenArtColors.fur);
    expect(await pixel(picture, 200, 82), KittenArtColors.stripe);
    expect(await pixel(picture, 182, 117), KittenArtColors.eye);
    expect(await pixel(picture, 212, 135), KittenArtColors.cream);
    expect((await pixel(picture, 192, 233)).a, 1, reason: 'its feet');
    expect((await pixel(picture, 200, 238)).a, 0, reason: 'nothing below');
  });

  test('its yarn by its front paw, only while it plays', () async {
    final playing = await image(
      pose(yarn: 1, bat: 0.5, smile: true, activity: PetActivity.trick),
    );
    final walking = await image(pose());
    expect(await pixel(playing, 266, 224), KittenArtColors.yarn);
    expect((await pixel(walking, 266, 224)).a, 0);
  });

  test('asleep: curled up, lower than standing', () async {
    final standing = await image(pose());
    final curled = await image(
      pose(curl: 1, activity: PetActivity.sleeping, snorePhase: 0.3),
    );
    expect((await pixel(standing, 200, 80)).a, 1);
    expect((await pixel(curled, 200, 80)).a, 0);
  });

  test('turning round, it gets narrower on the middle of its box', () async {
    final front = await image(pose(chase: 1, activity: PetActivity.trick));
    final side = await image(
      pose(chase: 1, turn: 1.2, activity: PetActivity.trick),
    );
    expect((await pixel(front, 156, 184)).a, 1);
    expect((await pixel(side, 156, 184)).a, 0);
    expect((await pixel(side, 200, 184)).a, 1);
  });

  group('every pose stays inside its box', () {
    final poses = <String, KittenPose Function(int facing)>{
      for (final swing in [-1.0, 1.0])
        'trotting, tail at $swing': (f) => pose(
          facing: f,
          bob: 1,
          legLift: const [
            MotionTokens.kittenStepHeight,
            0,
            MotionTokens.kittenStepHeight,
            0,
          ],
          tailSwing: swing * MotionTokens.kittenTailSwing,
        ),
      'sad': (f) => pose(
        facing: f,
        sit: 1,
        earDroop: 1,
        tears: true,
        activity: PetActivity.sad,
      ),
      for (final rub in [-1.0, 1.0])
        'washing, rub $rub': (f) => pose(
          facing: f,
          sit: 1,
          wash: 1,
          rub: rub,
          lick: true,
          smile: true,
          tailSwing: MotionTokens.kittenTailSwing,
          activity: PetActivity.trick,
        ),
      for (final spin in [0.0, 1.5, 3.0])
        'batting its yarn, spin $spin': (f) => pose(
          facing: f,
          yarn: 1,
          yarnShift: MotionTokens.kittenYarnRoll,
          yarnSpin: spin,
          bat: 1,
          tailSwing: MotionTokens.kittenTailSwing,
          smile: true,
          activity: PetActivity.trick,
        ),
      'stretching': (f) => pose(
        facing: f,
        stretch: 1,
        yawn: 1,
        tailSwing: -MotionTokens.kittenTailSwing,
        smile: true,
        activity: PetActivity.trick,
      ),
      for (final turn in [0.0, 0.8, 1.6, 2.4, 3.2, 4.0])
        'chasing its tail at $turn': (f) => pose(
          facing: f,
          chase: 1,
          turn: turn,
          tailSwing: MotionTokens.kittenTailSwing,
          smile: true,
          activity: PetActivity.trick,
        ),
      'asleep': (f) => pose(
        facing: f,
        curl: 1,
        breath: 1.03,
        snorePhase: 0.5,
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
            bob: 0.5,
            legLift: const [2, 0, 2, 0],
            tailSwing: 0.05,
            sit: 0.4,
            stretch: 0.3,
            curl: 0.3,
            chase: 0.3,
            turn: 1,
            earDroop: 0.5,
            yarn: 0.5,
            yarnShift: 5,
            yarnSpin: 1,
            bat: 0.5,
            wash: 0.6,
            rub: 0.3,
            lick: true,
            yawn: 0.6,
            smile: true,
            tears: true,
            snorePhase: 0.6,
          ),
        );
      }
    }
  });

  test('the drawing sits in the kitten rect, moved by the shake', () {
    expect(KittenDrawing.bounds(pose()), box);
    expect(KittenDrawing.bounds(pose(shake: 4)), box.translate(4, 0));
  });

  test("its box is the sketch's: 200 wide, from y 60 to the floor at "
      'y 236', () {
    expect(KittenDrawing.aspectRatio, closeTo(200 / 176, 1e-9));
  });

  test('the still pose is the happy kitten of the sketch, standing in its '
      'rect', () async {
    const still = KittenPose.still(box);
    expect(still.rect, box);
    expect(still.facing, 1);
    expect(still.activity, PetActivity.walking);
    final a = await (await image(still)).toByteData();
    final b = await (await image(pose())).toByteData();
    expect(a!.buffer.asUint8List(), b!.buffer.asUint8List());
  });

  test('the preview paints the landscape and a happy kitten, and only '
      'repaints for a new night', () async {
    final recorder = ui.PictureRecorder();
    const KittenPreviewPainter().paint(Canvas(recorder), const Size(120, 64));
    final picture = await recorder.endRecording().toImage(120, 64);
    expect(await pixel(picture, 60, 8), isNot(const Color(0x00000000)));
    expect(await pixel(picture, 63, 40), KittenArtColors.fur, reason: 'cat');
    const day = KittenPreviewPainter(night: 0);
    expect(day.shouldRepaint(const KittenPreviewPainter()), isFalse);
    expect(day.shouldRepaint(const KittenPreviewPainter(night: 1)), isTrue);
  });
}
