import 'dart:math' as math;

import 'bunny_sheet_eyes.dart';
import 'bunny_sheet_mouth.dart';

/// One hind foot: the x of its heel, how high it is lifted and how far it
/// swings forward.
typedef BunnySheetFoot = (double x, double lift, double swing);

/// The Little bunny's pose in one frame of its sheet. It depends only on
/// the state and the frame ([BunnySheetPose.of]): no clock, no random.
///
/// Lengths are in cell pixels (the cell is 312 × 338, the bunny faces
/// right), angles in radians.
class BunnySheetPose {
  /// Sitting on its feet, as in `idle`: the pose the once rows start from.
  new standing();

  /// Hunched and crying, as on the first frame of `sad`.
  factory sad() => BunnySheetPose.standing()
    ..bodyY = 261
    ..bodyRy = 51
    ..headX = 198
    ..headY = 200
    ..headTilt = 0.12
    ..earDroop = 1
    ..eyes = BunnySheetEyes.sad
    ..mouth = BunnySheetMouth.sad
    ..tears = 1;

  /// Lying like a loaf asleep, its ears on its back, as on the first frame
  /// of `sleep`.
  factory curled() => BunnySheetPose.standing()
    ..bodyX = 150
    ..bodyY = 282
    ..bodyRx = 74
    ..bodyRy = 32
    ..bodyTilt = 0
    ..headX = 216
    ..headY = 262
    ..headR = 52
    ..headTilt = 0.18
    ..earDroop = 1.1
    ..hideFront = 1
    ..hind = [(118, 0, 0), (132, 0, 0)]
    ..eyes = BunnySheetEyes.closed
    ..mouth = BunnySheetMouth.none;

  /// Sitting up on its haunches, as while washing its face.
  factory sittingUp() => BunnySheetPose.standing()
    ..bodyX = 128
    ..bodyY = 256
    ..bodyRx = 60
    ..bodyRy = 46
    ..bodyTilt = -1.05
    ..headX = 176
    ..headY = 168
    ..headTilt = -0.06
    ..hind = [(104, 0, 0), (118, 0, 0)];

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
        return BunnySheetPose._hop(frame % 4)..mouth = BunnySheetMouth.open;
      case 'idle':
        return BunnySheetPose.standing()
          ..eyes = frame == 1 ? BunnySheetEyes.blink : BunnySheetEyes.open;
      case 'sad-enter':
        return BunnySheetPose._blend(
          BunnySheetPose.standing(),
          BunnySheetPose.sad(),
          _ease(u),
        );
      case 'sad':
        // Crying, with a soft sob (±2 px): the feet stay down.
        final sob = 2 * math.sin(2 * _tau * t);
        return BunnySheetPose.sad()
          ..bodyY += sob
          ..headY += sob
          ..tearPhase = t;
      case 'sleep-enter':
        return BunnySheetPose._blend(
          BunnySheetPose.standing(),
          BunnySheetPose.curled(),
          _ease(u),
        );
      case 'sleep':
        return BunnySheetPose.curled()..breathe = math.sin(_tau * t);
      case 'trick-wave':
        // The gentle trick: the near front paw turns up from the shoulder,
        // in front of the face, and waves three times; no hop, no turn.
        final up = math.sin(math.pi * u);
        return BunnySheetPose.standing()
          ..paw = ends ? 0 : math.min(1, up * 1.6)
          ..pawAngle = 0.35 * math.sin(3 * _tau * u)
          ..mouth = ends ? BunnySheetMouth.smile : BunnySheetMouth.open
          ..headTilt = -0.06 * up;
      case 'trick-binky':
        // Crouch · a happy leap with a whole turn in the air, kicking ·
        // land crouched · stand.
        const lift = [0.0, 0, 10, 20, 26, 26, 20, 10, 0, 0];
        if (frame == 1 || frame == 8) {
          return BunnySheetPose._hop(0)
            ..bodyY = 263
            ..headY = 190;
        }
        if (frame < 2 || frame > 7) return BunnySheetPose.standing();
        final k = (frame - 2) / 5;
        return BunnySheetPose.standing()
          ..lift = lift[frame].toDouble()
          ..bodyRx = 70
          ..bodyTilt = -0.2 + 0.22 * math.sin(_tau * k)
          ..frontLift = (6, 8)
          ..frontSwing = 10
          ..hind = [(112, 10, -14), (126, 12, -14)]
          ..turn = _turn(math.cos(_tau * k))
          ..eyes = BunnySheetEyes.happy
          ..mouth = BunnySheetMouth.open
          ..earFar = -0.3
          ..earNear = -0.25;
      case 'trick-face-wash':
        // Sits up, rubs its face twice with both front paws, sits down.
        const up = [0.0, 0.5, 1, 1, 1, 1, 1, 1, 1, 1, 0.5, 0];
        final s = up[frame].toDouble();
        return BunnySheetPose._blend(
            BunnySheetPose.standing(),
            BunnySheetPose.sittingUp(),
            _ease(s),
          )
          ..wash = s
          ..washAngle = 2 * _tau * math.max(0, frame - 2) / 8.0
          ..eyes = s > 0.6 ? BunnySheetEyes.happy : BunnySheetEyes.open
          ..mouth = BunnySheetMouth.smile;
      case 'trick-ears-nose':
        // Wiggles its ears in turn and twitches its nose (the whiskers
        // follow it).
        final k = ends ? 0.0 : 1.0;
        return BunnySheetPose.standing()
          ..earFar = k * 0.3 * math.sin(2 * _tau * u)
          ..earNear = k * 0.3 * math.sin(2 * _tau * u + math.pi)
          ..nose = 1 + k * 0.28 * math.sin(3 * _tau * u).abs()
          ..whiskers = k * 0.12 * math.sin(3 * _tau * u)
          ..headTilt = k * 0.05 * math.sin(_tau * u);
    }
    throw ArgumentError.value(state, 'state', 'not a state of the bunny');
  }

  /// One of the four frames of a hop (`walk` takes two hops): gathered ·
  /// pushing (front paws up and forward) · landing on the front paws, the
  /// hind feet coming forward · hind feet down ahead. Some foot is always
  /// on the ground.
  factory _hop(int step) {
    final p = BunnySheetPose.standing();
    switch (step) {
      case 0:
        return p
          ..bodyY = 262
          ..headY = 186
          ..bodyRy = 51;
      case 1:
        return p
          ..bodyY = 254
          ..headY = 172
          ..bodyRx = 72
          ..bodyTilt = -0.24
          ..hind = [(112, 0, -8), (126, 0, -8)]
          ..frontLift = (13, 15)
          ..frontSwing = 12
          ..earFar = -0.12
          ..earNear = -0.1;
      case 2:
        return p
          ..bodyY = 256
          ..headY = 178
          ..bodyRx = 70
          ..bodyTilt = -0.04
          ..hind = [(112, 12, 2), (126, 13, 2)]
          ..frontSwing = 14
          ..earFar = -0.18
          ..earNear = -0.16;
      default:
        return p
          ..bodyY = 261
          ..headY = 183
          ..bodyRx = 67
          ..bodyTilt = -0.1
          ..hind = [(112, 3, 12), (126, 3, 12)]
          ..frontSwing = 8
          ..earFar = -0.06
          ..earNear = -0.05;
    }
  }

  /// Linear blend from [a] to [b]; eyes and mouth switch halfway.
  factory _blend(BunnySheetPose a, BunnySheetPose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return BunnySheetPose.standing()
      ..bodyX = l(a.bodyX, b.bodyX)
      ..bodyY = l(a.bodyY, b.bodyY)
      ..bodyRx = l(a.bodyRx, b.bodyRx)
      ..bodyRy = l(a.bodyRy, b.bodyRy)
      ..bodyTilt = l(a.bodyTilt, b.bodyTilt)
      ..headX = l(a.headX, b.headX)
      ..headY = l(a.headY, b.headY)
      ..headR = l(a.headR, b.headR)
      ..headTilt = l(a.headTilt, b.headTilt)
      ..earFar = l(a.earFar, b.earFar)
      ..earNear = l(a.earNear, b.earNear)
      ..earDroop = l(a.earDroop, b.earDroop)
      ..nose = l(a.nose, b.nose)
      ..whiskers = l(a.whiskers, b.whiskers)
      ..hind = [
        for (var i = 0; i < 2; i++)
          (
            l(a.hind[i].$1, b.hind[i].$1),
            l(a.hind[i].$2, b.hind[i].$2),
            l(a.hind[i].$3, b.hind[i].$3),
          ),
      ]
      ..frontLift = (
        l(a.frontLift.$1, b.frontLift.$1),
        l(a.frontLift.$2, b.frontLift.$2),
      )
      ..frontSwing = l(a.frontSwing, b.frontSwing)
      ..hideFront = l(a.hideFront, b.hideFront)
      ..eyes = t < 0.5 ? a.eyes : b.eyes
      ..mouth = t < 0.5 ? a.mouth : b.mouth
      ..tears = l(a.tears, b.tears)
      ..tearPhase = l(a.tearPhase, b.tearPhase)
      ..paw = l(a.paw, b.paw)
      ..pawAngle = l(a.pawAngle, b.pawAngle)
      ..wash = l(a.wash, b.wash)
      ..washAngle = l(a.washAngle, b.washAngle)
      ..turn = l(a.turn, b.turn)
      ..lift = l(a.lift, b.lift)
      ..breathe = l(a.breathe, b.breathe);
  }

  static const double _tau = 2 * math.pi;

  /// The body: its centre, radii and tilt.
  double bodyX = 140;
  double bodyY = 262;
  double bodyRx = 66;
  double bodyRy = 50;
  double bodyTilt = -0.12;

  /// The head: its centre, radius and tilt.
  double headX = 204;
  double headY = 184;
  double headR = 58;
  double headTilt = 0;

  /// Each ear turned forward (positive) or back, and both laid back on the
  /// body (0 up, 1 down).
  double earFar = 0;
  double earNear = 0;
  double earDroop = 0;

  /// The nose's size (1 is still) and the whiskers' turn.
  double nose = 1;
  double whiskers = 0;

  /// The hind feet, far and near.
  List<BunnySheetFoot> hind = [(112, 0, 0), (126, 0, 0)];

  /// How high each front paw is lifted (far, near), how far both swing
  /// forward, and 1 to hide them (lying down).
  (double, double) frontLift = (0, 0);
  double frontSwing = 0;
  double hideFront = 0;

  BunnySheetEyes eyes = BunnySheetEyes.open;
  BunnySheetMouth mouth = BunnySheetMouth.smile;

  /// 0 no tears, 1 crying; where the drops are in their bob (0 to 1).
  double tears = 0;
  double tearPhase = 0;

  /// 0 the near front paw on the ground, 1 raised to wave; its wave.
  double paw = 0;
  double pawAngle = 0;

  /// 0 the front paws on the ground, 1 at the face; where they are in
  /// their rub.
  double wash = 0;
  double washAngle = 0;

  /// Turning round: the horizontal scale, 1 facing right, −1 facing left.
  double turn = 1;

  /// Up from the ground (the binky).
  double lift = 0;

  /// The breath of the sleeping bunny, −1 to 1.
  double breathe = 0;

  /// Never quite edge-on while turning, so the figure never vanishes.
  static double _turn(double scale) =>
      scale.abs() < 0.18 ? (scale < 0 ? -0.18 : 0.18) : scale;

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
