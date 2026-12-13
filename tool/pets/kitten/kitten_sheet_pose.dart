import 'dart:math' as math;

import 'kitten_sheet_eyes.dart';
import 'kitten_sheet_mouth.dart';

/// One leg: where it starts under the body and where its paw is.
typedef KittenSheetLeg = (double ax, double ay, double fx, double fy);

/// The tail: a curve from its start on the body, through its control point,
/// to its tip.
typedef KittenSheetTail = (
  double sx,
  double sy,
  double cx,
  double cy,
  double ex,
  double ey,
);

/// The Kitten's pose in one frame of its sheet. It depends only on the
/// state and the frame ([KittenSheetPose.of]): no clock, no random.
///
/// Lengths are in cell pixels (the cell is 312 × 338, the kitten faces
/// right), angles in radians.
class KittenSheetPose {
  /// Standing on its four legs with its tail up, as in `idle`: the pose the
  /// once rows start from.
  new standing();

  /// Head down, ears back and tail low, crying, as on the first frame of
  /// `sad`.
  factory sad() => KittenSheetPose.standing()
    ..bodyY = 242
    ..headX = 204
    ..headY = 186
    ..headTilt = 0.16
    ..ears = 1
    ..tail = (80, 232, 40, 270, 34, 300)
    ..eyes = KittenSheetEyes.sad
    ..mouth = KittenSheetMouth.sad
    ..tears = 1;

  /// Lying asleep, its tail curled round in front, as on the first frame of
  /// `sleep`.
  factory lying() => KittenSheetPose.standing()
    ..bodyX = 140
    ..bodyY = 282
    ..bodyRx = 72
    ..bodyRy = 30
    ..headX = 212
    ..headY = 266
    ..headR = 46
    ..headTilt = 0.12
    ..ears = 0.3
    ..legs = [
      (110, 294, 116, _paw),
      (124, 296, 130, _paw),
      (160, 294, 168, _paw),
      (176, 296, 184, _paw),
    ]
    ..tail = (74, 290, 120, 312, 196, 302)
    ..tailFront = true
    ..eyes = KittenSheetEyes.closed
    ..mouth = KittenSheetMouth.none;

  /// Sitting up, its tail round its front paws.
  factory sitting() => KittenSheetPose.standing()
    ..bodyX = 134
    ..bodyY = 256
    ..bodyRx = 52
    ..bodyRy = 44
    ..bodyTilt = -1.15
    ..headX = 158
    ..headY = 166
    ..headTilt = -0.04
    ..legs = [
      (112, 290, 150, _paw),
      (126, 292, 166, _paw),
      (150, 222, 158, _paw),
      (164, 226, 176, _paw),
    ]
    ..tail = (104, 296, 150, 312, 204, 300)
    ..tailFront = true;

  /// Stretching: front legs out, chest down, tail high, yawning.
  factory stretching() => KittenSheetPose.standing()
    ..bodyX = 136
    ..bodyY = 246
    ..bodyTilt = 0.22
    ..headX = 228
    ..headY = 236
    ..headTilt = 0.1
    ..ears = 0.2
    ..legs = [
      (94, 236, 92, _paw),
      (110, 240, 110, _paw),
      (176, 270, 238, _paw),
      (190, 274, 256, _paw),
    ]
    ..tail = (76, 210, 52, 140, 78, 96)
    ..eyes = KittenSheetEyes.closed
    ..mouth = KittenSheetMouth.yawn;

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
        return KittenSheetPose._step(t);
      case 'idle':
        return KittenSheetPose.standing()
          ..eyes = frame == 1 ? KittenSheetEyes.blink : KittenSheetEyes.open;
      case 'sad-enter':
        return KittenSheetPose._blend(
          KittenSheetPose.standing(),
          KittenSheetPose.sad(),
          _ease(u),
        );
      case 'sad':
        // Crying, with a soft sob (±2 px): the paws stay down.
        final sob = 2 * math.sin(2 * _tau * t);
        return KittenSheetPose.sad()
          ..bodyY += sob
          ..headY += sob
          ..tearPhase = t;
      case 'sleep-enter':
        return KittenSheetPose._blend(
          KittenSheetPose.standing(),
          KittenSheetPose.lying(),
          _ease(u),
        );
      case 'sleep':
        return KittenSheetPose.lying()..breathe = math.sin(_tau * t);
      case 'trick-wash-face':
        // The gentle trick: it sits, licks its paw and rubs its face with
        // it; no jump, no turn.
        final p = KittenSheetPose._blend(
          KittenSheetPose.standing(),
          KittenSheetPose.sitting(),
          _ease(_sit[frame]),
        );
        if (frame < 2 || frame > 9) return p;
        p
          ..paw = true
          ..eyes = KittenSheetEyes.closed;
        if (frame <= 5) {
          return p
            ..legs[3] = (170, 226, 194, 196 + (frame % 2) * 3.0)
            ..mouth = KittenSheetMouth.lick;
        }
        final rub = math.sin((frame - 6) / 3 * math.pi);
        return p
          ..legs[3] = (170, 226, 184 - 6 * rub, 178 - 14 * rub)
          ..headTilt = 0.1 * rub;
      case 'trick-chase-yarn':
        // Takes out its ball of yarn and bats it twice: the ball rolls a
        // little out and back.
        const xs = <double>[
          236,
          236,
          236,
          236,
          252,
          266,
          266,
          256,
          244,
          236,
          236,
          236,
        ];
        final p = KittenSheetPose.standing()
          ..yarn = _sit[frame]
          ..yarnX = xs[frame]
          ..yarnSpin = (xs[frame] - 236) / 17;
        if (frame < 2 || frame > 9) return p;
        final (sx, sy, cx, cy, ex, ey) = p.tail;
        p
          ..headY += 10
          ..headX += 4
          ..headTilt = 0.22
          ..mouth = KittenSheetMouth.open
          ..tail = (sx, sy, cx, cy, ex + (frame.isOdd ? 8 : -8), ey);
        if (frame == 3 || frame == 8) {
          p.legs[3] = (180, 254, xs[frame] - 20, 288);
        }
        return p;
      case 'trick-stretch':
        // Stretches its front legs out, chest down and tail high, and
        // yawns with its eyes closed.
        const s = <double>[0, 0.4, 0.8, 1, 1, 1, 1, 1, 1, 0.8, 0.4, 0];
        final p = KittenSheetPose._blend(
          KittenSheetPose.standing(),
          KittenSheetPose.stretching(),
          _ease(s[frame]),
        );
        if (s[frame] < 1) p.mouth = KittenSheetMouth.smile;
        return p;
      case 'trick-chase-tail':
        // Turns round where it is after its tail: two half turns, never
        // edge-on, facing left in the middle frames.
        if (ends) return KittenSheetPose.standing();
        const turn = <double>[1, 1, 0.55, -0.55, -1, -1, -1, -0.55, 0.55, 1, 1];
        return KittenSheetPose.standing()
          ..turn = turn[frame]
          ..headTilt = -0.12
          ..eyes = KittenSheetEyes.happy
          ..mouth = KittenSheetMouth.open
          ..tail = (80, 226, 40, 190, 70, 150);
    }
    throw ArgumentError.value(state, 'state', 'not a state of the kitten');
  }

  /// The light trot at [t]: steps in diagonal pairs (two paws always down),
  /// a little bounce on each step and the tail up, swaying.
  factory _step(double t) {
    // Far back, near back, far front, near front.
    const phase = [0.5, 0.0, 0.0, 0.5];
    final p = KittenSheetPose.standing();
    final lift = 3 * math.sin(_tau * t).abs();
    final sway = 8 * math.sin(_tau * t);
    final (sx, sy, cx, cy, ex, ey) = p.tail;
    return p
      ..legs = [
        for (var i = 0; i < 4; i++)
          () {
            final a = _tau * (t + phase[i]);
            final (ax, ay, fx, fy) = p.legs[i];
            return (
              ax,
              ay - lift,
              fx - 10 * math.cos(a),
              fy - math.max(0, math.sin(a)) * 9,
            );
          }(),
      ]
      ..bodyY -= lift
      ..headY -= lift
      ..tail = (sx, sy - lift, cx + sway * 0.4, cy, ex + sway, ey)
      ..headTilt = 0.03 * math.sin(2 * _tau * t);
  }

  /// Linear blend from [a] to [b]; eyes, mouth and where the tail goes
  /// switch halfway.
  factory _blend(KittenSheetPose a, KittenSheetPose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    final (a1, a2, a3, a4, a5, a6) = a.tail;
    final (b1, b2, b3, b4, b5, b6) = b.tail;
    return KittenSheetPose.standing()
      ..bodyX = l(a.bodyX, b.bodyX)
      ..bodyY = l(a.bodyY, b.bodyY)
      ..bodyRx = l(a.bodyRx, b.bodyRx)
      ..bodyRy = l(a.bodyRy, b.bodyRy)
      ..bodyTilt = l(a.bodyTilt, b.bodyTilt)
      ..headX = l(a.headX, b.headX)
      ..headY = l(a.headY, b.headY)
      ..headR = l(a.headR, b.headR)
      ..headTilt = l(a.headTilt, b.headTilt)
      ..ears = l(a.ears, b.ears)
      ..legs = [
        for (var i = 0; i < 4; i++)
          (
            l(a.legs[i].$1, b.legs[i].$1),
            l(a.legs[i].$2, b.legs[i].$2),
            l(a.legs[i].$3, b.legs[i].$3),
            l(a.legs[i].$4, b.legs[i].$4),
          ),
      ]
      ..tail = (
        l(a1, b1),
        l(a2, b2),
        l(a3, b3),
        l(a4, b4),
        l(a5, b5),
        l(a6, b6),
      )
      ..tailFront = t < 0.5 ? a.tailFront : b.tailFront
      ..eyes = t < 0.5 ? a.eyes : b.eyes
      ..mouth = t < 0.5 ? a.mouth : b.mouth
      ..tears = l(a.tears, b.tears)
      ..tearPhase = l(a.tearPhase, b.tearPhase)
      ..breathe = l(a.breathe, b.breathe);
  }

  static const double _tau = 2 * math.pi;

  /// Where a standing leg ends: its paw then sits on the ground line.
  static const double _paw = 302;

  /// How far it has sat down (or how much of its yarn shows) in each frame
  /// of those tricks.
  static const List<double> _sit = [0, 0.5, 1, 1, 1, 1, 1, 1, 1, 1, 0.5, 0];

  /// The body: its centre, radii and tilt.
  double bodyX = 138;
  double bodyY = 238;
  double bodyRx = 66;
  double bodyRy = 40;
  double bodyTilt = 0;

  /// The head: its centre, radius and tilt.
  double headX = 206;
  double headY = 170;
  double headR = 50;
  double headTilt = 0;

  /// 0 the ears up, 1 laid back.
  double ears = 0;

  /// The legs: far back, near back, far front, near front.
  List<KittenSheetLeg> legs = [
    (100, 250, 98, _paw),
    (116, 254, 116, _paw),
    (164, 250, 164, _paw),
    (180, 254, 182, _paw),
  ];

  KittenSheetTail tail = (80, 226, 26, 214, 48, 138);

  /// Whether the tail goes in front of the body (curled round it).
  bool tailFront = false;

  KittenSheetEyes eyes = KittenSheetEyes.open;
  KittenSheetMouth mouth = KittenSheetMouth.smile;

  /// 0 no tears, 1 crying; where the drops are in their bob (0 to 1).
  double tears = 0;
  double tearPhase = 0;

  /// The breath of the sleeping kitten, −1 to 1.
  double breathe = 0;

  /// Turning round: 1 facing right, −1 facing left.
  double turn = 1;

  /// How much of its ball of yarn shows (0 to 1), where it is and how far
  /// it has rolled.
  double yarn = 0;
  double yarnX = 236;
  double yarnSpin = 0;

  /// Its near front paw raised in front of its face (washing).
  bool paw = false;

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
