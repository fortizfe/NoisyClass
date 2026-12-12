import 'dart:math' as math;

import 'fox_sheet_eyes.dart';
import 'fox_sheet_mouth.dart';

/// One leg: its hip's x, how high its foot is lifted, how far the foot
/// swings forward of the hip, and its length (1 is the whole leg; less is
/// tucked in towards the body).
typedef FoxSheetLeg = (double hip, double lift, double swing, double length);

/// The Little fox's pose in one frame of its sheet. It depends only on the
/// state and the frame ([FoxSheetPose.of]): no clock, no random.
///
/// Lengths are in cell pixels (the cell is 312 × 338, the fox faces right),
/// angles in radians.
class FoxSheetPose {
  /// Standing still, as in `idle`: the pose the once rows start from.
  new standing();

  /// Sitting, as in the `trick-sit-wag`.
  factory sitting() => FoxSheetPose.standing()
    ..bodyX = 142
    ..bodyY = 262
    ..bodyTilt = -0.55
    ..headX = 196
    ..headY = 178
    ..tailAngle = -0.35
    ..tailBend = 0.75
    ..tailLength = 0.72
    ..legs = [
      (118, 0, 6, 0.45),
      (128, 0, 10, 0.45),
      (176, 0, -4, 1.05),
      (188, 0, -4, 1.05),
    ]
    ..sit = 1;

  /// Sitting and crying, as on the first frame of `sad`.
  factory sad() => FoxSheetPose.sitting()
    ..headY = 190
    ..headX = 192
    ..headTilt = 0.12
    ..earDroop = 1
    ..eyes = FoxSheetEyes.sad
    ..mouth = FoxSheetMouth.sad
    ..tears = 1;

  /// Curled up asleep, the tail in front, as on the first frame of `sleep`.
  factory curled() => FoxSheetPose.standing()
    ..bodyY = 284
    ..bodyRx = 70
    ..bodyRy = 30
    ..headX = 208
    ..headY = 268
    ..headR = 50
    ..headTilt = 0.22
    ..earDroop = 0.6
    ..legs = [(112, 0, 0, 0), (124, 0, 0, 0), (172, 0, 0, 0), (186, 0, 0, 0)]
    ..tailAngle = -3.25
    ..tailBend = -0.25
    ..tailLength = 1.1
    ..eyes = FoxSheetEyes.closed
    ..mouth = FoxSheetMouth.none
    ..curl = 1;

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
        return FoxSheetPose._trot(t);
      case 'idle':
        return FoxSheetPose.standing()
          ..eyes = frame == 1 ? FoxSheetEyes.blink : FoxSheetEyes.open;
      case 'sad-enter':
        return FoxSheetPose._blend(
          FoxSheetPose.standing(),
          FoxSheetPose.sad(),
          _ease(u),
        );
      case 'sad':
        // Crying, with a soft sob (±2 px): the feet stay down.
        final sob = 2 * math.sin(2 * _tau * t);
        return FoxSheetPose.sad()
          ..bodyY += sob
          ..headY += sob
          ..tearPhase = t;
      case 'sleep-enter':
        return FoxSheetPose._blend(
          FoxSheetPose.standing(),
          FoxSheetPose.curled(),
          _ease(u),
        );
      case 'sleep':
        return FoxSheetPose.curled()..breathe = math.sin(_tau * t);
      case 'trick-wave':
        // The gentle trick: the near front paw turns up from the shoulder,
        // in front of the face, and waves three times; no hop, no turn.
        final up = math.sin(math.pi * u);
        return FoxSheetPose.standing()
          ..paw = ends ? 0 : math.min(1, up * 1.6)
          ..pawAngle = 0.35 * math.sin(3 * _tau * u)
          ..mouth = FoxSheetMouth.open
          ..headTilt = -0.06 * up;
      case 'trick-spin':
        // A whole turn on the spot, trotting.
        if (ends) return FoxSheetPose.standing();
        return FoxSheetPose._trot(2 * u)..turn = _turn(math.cos(_tau * u));
      case 'trick-sit-wag':
        // Sits, wags its tail four times, stands up.
        final s = u < 0.2
            ? _ease(u / 0.2)
            : u > 0.8
            ? _ease((1 - u) / 0.2)
            : 1.0;
        final happy = FoxSheetPose.sitting()..mouth = FoxSheetMouth.open;
        final p = FoxSheetPose._blend(FoxSheetPose.standing(), happy, s);
        return p..tailAngle += s * 0.45 * math.sin(4 * _tau * u);
      case 'trick-chase-tail':
        // Head down, two turns after its own tail.
        if (ends) return FoxSheetPose.standing();
        final k = math.sin(math.pi * u);
        final standing = FoxSheetPose.standing();
        return FoxSheetPose._trot(3 * u)
          ..turn = _turn(math.cos(2 * _tau * u))
          ..headX -= 10 * k
          ..headY += 18 * k
          ..headTilt = 0.35 * k
          ..tailAngle = standing.tailAngle + 0.5 * k
          ..tailBend = standing.tailBend - 1.6 * k
          // Shorter as it straightens, so it stays inside the cell.
          ..tailLength = standing.tailLength - 0.22 * k;
    }
    throw ArgumentError.value(state, 'state', 'not a state of the fox');
  }

  /// The trot at phase [t] (one stride is 1): the legs move in diagonal
  /// pairs, a lifted foot swinging forward, the other pair on the ground.
  factory _trot(double t) {
    final ph = _tau * t;
    final a = math.max(0, math.sin(ph)).toDouble();
    final b = math.max(0, -math.sin(ph)).toDouble();
    final bob = 4 * math.sin(ph).abs();
    final p = FoxSheetPose.standing();
    return p
      ..legs = [
        (112, 11 * a, -10 * math.cos(ph), 1),
        (124, 11 * b, 10 * math.cos(ph), 1),
        (172, 11 * b, 10 * math.cos(ph), 1),
        (186, 11 * a, -10 * math.cos(ph), 1),
      ]
      ..bodyY -= bob
      ..headY -= bob
      ..headTilt = 0.03 * math.sin(ph)
      ..tailAngle += 0.18 * math.sin(ph)
      ..mouth = FoxSheetMouth.open;
  }

  /// Linear blend from [a] to [b]; eyes and mouth switch halfway.
  factory _blend(FoxSheetPose a, FoxSheetPose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return FoxSheetPose.standing()
      ..bodyX = l(a.bodyX, b.bodyX)
      ..bodyY = l(a.bodyY, b.bodyY)
      ..bodyRx = l(a.bodyRx, b.bodyRx)
      ..bodyRy = l(a.bodyRy, b.bodyRy)
      ..bodyTilt = l(a.bodyTilt, b.bodyTilt)
      ..headX = l(a.headX, b.headX)
      ..headY = l(a.headY, b.headY)
      ..headR = l(a.headR, b.headR)
      ..headTilt = l(a.headTilt, b.headTilt)
      ..earDroop = l(a.earDroop, b.earDroop)
      ..legs = [
        for (var i = 0; i < 4; i++)
          (
            l(a.legs[i].$1, b.legs[i].$1),
            l(a.legs[i].$2, b.legs[i].$2),
            l(a.legs[i].$3, b.legs[i].$3),
            l(a.legs[i].$4, b.legs[i].$4),
          ),
      ]
      ..tailAngle = l(a.tailAngle, b.tailAngle)
      ..tailBend = l(a.tailBend, b.tailBend)
      ..tailLength = l(a.tailLength, b.tailLength)
      ..eyes = t < 0.5 ? a.eyes : b.eyes
      ..mouth = t < 0.5 ? a.mouth : b.mouth
      ..tears = l(a.tears, b.tears)
      ..tearPhase = l(a.tearPhase, b.tearPhase)
      ..paw = l(a.paw, b.paw)
      ..pawAngle = l(a.pawAngle, b.pawAngle)
      ..turn = l(a.turn, b.turn)
      ..curl = l(a.curl, b.curl)
      ..sit = l(a.sit, b.sit)
      ..breathe = l(a.breathe, b.breathe);
  }

  static const double _tau = 2 * math.pi;

  /// The body: its centre, radii and tilt.
  double bodyX = 150;
  double bodyY = 250;
  double bodyRx = 62;
  double bodyRy = 38;
  double bodyTilt = 0;

  /// The head: its centre, radius and tilt.
  double headX = 204;
  double headY = 168;
  double headR = 64;
  double headTilt = 0;

  /// 0 ears up, 1 ears down.
  double earDroop = 0;

  /// Back far, back near, front far, front near.
  List<FoxSheetLeg> legs = [
    (112, 0, 0, 1),
    (124, 0, 0, 1),
    (172, 0, 0, 1),
    (186, 0, 0, 1),
  ];

  /// The tail: its angle up from pointing back, how much it curls up, and
  /// its length (1 is 105 px).
  double tailAngle = -0.95;
  double tailBend = 0.55;
  double tailLength = 0.9;

  FoxSheetEyes eyes = FoxSheetEyes.open;
  FoxSheetMouth mouth = FoxSheetMouth.smile;

  /// 0 no tears, 1 crying; where the drops are in their bob (0 to 1).
  double tears = 0;
  double tearPhase = 0;

  /// 0 the near front paw on the ground, 1 raised to wave; its wave.
  double paw = 0;
  double pawAngle = 0;

  /// Turning round: the horizontal scale, 1 facing right, −1 facing left.
  double turn = 1;

  /// 0 standing, 1 curled up asleep (the tail goes in front).
  double curl = 0;

  /// 0 standing, 1 sitting (the back legs fold).
  double sit = 0;

  /// The breath of the sleeping fox, −1 to 1.
  double breathe = 0;

  /// Never quite edge-on while turning, so the figure never vanishes.
  static double _turn(double scale) =>
      scale.abs() < 0.18 ? (scale < 0 ? -0.18 : 0.18) : scale;

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
