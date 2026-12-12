import 'dart:math' as math;

import 'panda_sheet_eyes.dart';
import 'panda_sheet_mouth.dart';

/// One leg: where it starts under the body and where its paw is.
typedef PandaSheetLeg = (double ax, double ay, double fx, double fy);

/// The Little panda's pose in one frame of its sheet. It depends only on
/// the state and the frame ([PandaSheetPose.of]): no clock, no random.
///
/// Lengths are in cell pixels (the cell is 312 × 338, the panda faces
/// right), angles in radians.
class PandaSheetPose {
  /// Standing on its four legs, as in `idle`: the pose the once rows start
  /// from.
  new standing();

  /// Head down, crying, as on the first frame of `sad`.
  factory sad() => PandaSheetPose.standing()
    ..bodyY = 242
    ..headX = 208
    ..headY = 188
    ..headTilt = 0.16
    ..eyes = PandaSheetEyes.sad
    ..mouth = PandaSheetMouth.sad
    ..tears = 1;

  /// Lying asleep on its belly, legs folded and head resting, as on the
  /// first frame of `sleep`.
  factory lying() => PandaSheetPose.standing()
    ..bodyX = 132
    ..bodyY = 278
    ..bodyRx = 84
    ..bodyRy = 36
    ..headX = 214
    ..headY = 262
    ..headR = 52
    ..headTilt = 0.15
    ..legs = [
      (98, 290, 104, 300),
      (114, 292, 120, 300),
      (160, 290, 168, 300),
      (176, 292, 184, 300),
    ]
    ..eyes = PandaSheetEyes.closed
    ..mouth = PandaSheetMouth.none;

  /// Sitting up, its body upright and its front paws on its lap.
  factory sitting() => PandaSheetPose.standing()
    ..bodyX = 130
    ..bodyY = 252
    ..bodyRx = 58
    ..bodyRy = 54
    ..bodyTilt = -1.1
    ..headX = 150
    ..headY = 164
    ..headTilt = -0.04
    ..legs = [
      (108, 288, 150, _paw),
      (122, 292, 168, _paw),
      (146, 214, 150, 258),
      (158, 218, 164, 262),
    ];

  /// On its back, its four legs up, happy.
  factory onItsBack() => PandaSheetPose.standing()
    ..bodyX = 140
    ..bodyY = 280
    ..bodyRx = 78
    ..bodyRy = 34
    ..headX = 224
    ..headY = 264
    ..headR = 50
    ..headTilt = -0.5
    ..legs = [
      (100, 260, 96, 216),
      (114, 256, 112, 210),
      (164, 258, 170, 214),
      (178, 254, 188, 208),
    ]
    ..eyes = PandaSheetEyes.happy
    ..mouth = PandaSheetMouth.open;

  /// Head tucked down, about to curl into a ball (or just out of it).
  factory crouching() => PandaSheetPose.standing()
    ..bodyY = 248
    ..headX = 206
    ..headY = 214
    ..headTilt = 0.55
    ..legs = [
      (96, 266, 96, _paw),
      (112, 270, 112, _paw),
      (164, 266, 160, _paw),
      (180, 270, 176, _paw),
    ]
    ..eyes = PandaSheetEyes.closed;

  /// Frame [frame] of the [frames] of [state].
  ///
  /// Loop rows take `t = frame / frames`, a whole period without repeating
  /// the first frame. Once rows take `u = frame / (frames - 1)`: they start
  /// standing, tricks end standing, and `sad-enter` and `sleep-enter` end
  /// on the first frame of `sad` and `sleep`.
  factory of(String state, int frame, int frames) {
    final t = frame / frames;
    final u = frames > 1 ? frame / (frames - 1) : 0.0;
    final ends = frame == 0 || frame == frames - 1;
    switch (state) {
      case 'walk':
        return PandaSheetPose._step(t);
      case 'idle':
        return PandaSheetPose.standing()
          ..eyes = frame == 1 ? PandaSheetEyes.blink : PandaSheetEyes.open;
      case 'sad-enter':
        return PandaSheetPose._blend(
          PandaSheetPose.standing(),
          PandaSheetPose.sad(),
          _ease(u),
        );
      case 'sad':
        // Crying, with a soft sob (±2 px): the paws stay down.
        final sob = 2 * math.sin(2 * _tau * t);
        return PandaSheetPose.sad()
          ..bodyY += sob
          ..headY += sob
          ..tearPhase = t;
      case 'sleep-enter':
        return PandaSheetPose._blend(
          PandaSheetPose.standing(),
          PandaSheetPose.lying(),
          _ease(u),
        );
      case 'sleep':
        return PandaSheetPose.lying()..breathe = math.sin(_tau * t);
      case 'trick-paw-wave':
        // The gentle trick: it sits and waves its near front paw in front
        // of its chest; no jump, no turn.
        final p = PandaSheetPose._blend(
          PandaSheetPose.standing(),
          PandaSheetPose.sitting(),
          _ease(_sit[frame]),
        );
        if (frame >= 2 && frame <= 9) {
          final a = -0.45 + 0.28 * math.sin((frame - 2) / 7 * math.pi * 3);
          p
            ..legs[3] = (
              172,
              224,
              172 + math.cos(a) * 50,
              224 + math.sin(a) * 50,
            )
            ..wave = true
            ..mouth = PandaSheetMouth.open;
        }
        return p;
      case 'trick-eat-bamboo':
        // Sits, holds its bamboo stalk in both paws and nibbles it.
        final s = _sit[frame];
        final chew = frame >= 2 && frame <= 9 ? frame % 2 : 0;
        final p = PandaSheetPose._blend(
          PandaSheetPose.standing(),
          PandaSheetPose.sitting(),
          _ease(s),
        )..bamboo = s;
        if (s > 0.6) {
          p
            ..legs[2] = (146, 214, 176, 232)
            ..legs[3] = (158, 218, 186, 222)
            ..eyes = PandaSheetEyes.happy;
        }
        return p
          ..mouth = chew == 1 ? PandaSheetMouth.open : PandaSheetMouth.smile
          ..headY += chew * 2;
      case 'trick-roll':
        // Tucks its head, rolls over once as a ball where it is, and
        // stands up.
        if (ends) return PandaSheetPose.standing();
        if (frame == 1 || frame == frames - 2) {
          return PandaSheetPose.crouching();
        }
        return PandaSheetPose.standing()
          ..ball = true
          ..spin = (frame - 2) / 7 * _tau;
      case 'trick-belly-up':
        // Drops onto its back and kicks its legs, happy; stands up again.
        if (ends) return PandaSheetPose.standing();
        if (frame == 1 || frame == frames - 2) {
          return PandaSheetPose._blend(
            PandaSheetPose.standing(),
            PandaSheetPose.onItsBack(),
            0.45,
          );
        }
        final k = (frame - 2) / 7;
        final p = PandaSheetPose.onItsBack();
        return p
          ..legs = [
            for (var i = 0; i < 4; i++)
              (
                p.legs[i].$1,
                p.legs[i].$2,
                p.legs[i].$3 + 6 * math.sin(k * math.pi * 6 + i * 1.6),
                p.legs[i].$4 + 9 * math.sin(k * math.pi * 6 + i * 1.6 + 1),
              ),
          ]
          ..bodyY += 1.5 * math.sin(k * math.pi * 6);
    }
    throw ArgumentError.value(state, 'state', 'not a state of the panda');
  }

  /// The clumsy waddle at [t]: short steps in diagonal pairs (two paws
  /// always down) while the whole panda rocks from side to side, its head
  /// following.
  factory _step(double t) {
    // Far back, near back, far front, near front.
    const phase = [0.5, 0.0, 0.0, 0.5];
    final p = PandaSheetPose.standing();
    final bob = 2 * (1 - math.sin(_tau * t).abs());
    return p
      ..legs = [
        for (var i = 0; i < 4; i++)
          () {
            final a = _tau * (t + phase[i]);
            final (ax, ay, fx, fy) = p.legs[i];
            return (
              ax,
              ay,
              fx - 8 * math.cos(a),
              fy - math.max(0, math.sin(a)) * 8,
            );
          }(),
      ]
      ..bodyY += bob
      ..headY += bob
      ..rock = 0.05 * math.sin(_tau * t)
      ..headTilt = 0.06 * math.sin(_tau * t + 0.6);
  }

  /// Linear blend from [a] to [b]; eyes and mouth switch halfway.
  factory _blend(PandaSheetPose a, PandaSheetPose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return PandaSheetPose.standing()
      ..bodyX = l(a.bodyX, b.bodyX)
      ..bodyY = l(a.bodyY, b.bodyY)
      ..bodyRx = l(a.bodyRx, b.bodyRx)
      ..bodyRy = l(a.bodyRy, b.bodyRy)
      ..bodyTilt = l(a.bodyTilt, b.bodyTilt)
      ..headX = l(a.headX, b.headX)
      ..headY = l(a.headY, b.headY)
      ..headR = l(a.headR, b.headR)
      ..headTilt = l(a.headTilt, b.headTilt)
      ..legs = [
        for (var i = 0; i < 4; i++)
          (
            l(a.legs[i].$1, b.legs[i].$1),
            l(a.legs[i].$2, b.legs[i].$2),
            l(a.legs[i].$3, b.legs[i].$3),
            l(a.legs[i].$4, b.legs[i].$4),
          ),
      ]
      ..rock = l(a.rock, b.rock)
      ..eyes = t < 0.5 ? a.eyes : b.eyes
      ..mouth = t < 0.5 ? a.mouth : b.mouth
      ..tears = l(a.tears, b.tears)
      ..tearPhase = l(a.tearPhase, b.tearPhase)
      ..breathe = l(a.breathe, b.breathe);
  }

  static const double _tau = 2 * math.pi;

  /// Where a standing leg ends: its paw then sits on the ground line.
  static const double _paw = 299;

  /// How far it has sat down in each frame of the sitting tricks.
  static const List<double> _sit = [0, 0.5, 1, 1, 1, 1, 1, 1, 1, 1, 0.5, 0];

  /// The body: its centre, radii and tilt.
  double bodyX = 136;
  double bodyY = 240;
  double bodyRx = 76;
  double bodyRy = 54;
  double bodyTilt = 0;

  /// The head: its centre, radius and tilt.
  double headX = 210;
  double headY = 172;
  double headR = 56;
  double headTilt = 0;

  /// The legs: far back, near back, far front, near front.
  List<PandaSheetLeg> legs = [
    (96, 260, 92, _paw),
    (112, 264, 110, _paw),
    (164, 258, 166, _paw),
    (180, 262, 184, _paw),
  ];

  /// The waddle: how far the whole panda rocks on the ground.
  double rock = 0;

  PandaSheetEyes eyes = PandaSheetEyes.open;
  PandaSheetMouth mouth = PandaSheetMouth.smile;

  /// 0 no tears, 1 crying; where the drops are in their bob (0 to 1).
  double tears = 0;
  double tearPhase = 0;

  /// The breath of the sleeping panda, −1 to 1.
  double breathe = 0;

  /// How much of its bamboo stalk shows (0 to 1).
  double bamboo = 0;

  /// Curled into a ball, and how far the ball has turned.
  bool ball = false;
  double spin = 0;

  /// Waving: its near front paw is raised in front of its chin.
  bool wave = false;

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
