import 'dart:math' as math;

import 'elephant_sheet_eyes.dart';
import 'elephant_sheet_mouth.dart';

/// One leg: its x, how high it is lifted and how far it swings forward.
typedef ElephantSheetLeg = (double x, double lift, double swing);

/// The Little elephant's pose in one frame of its sheet. It depends only on
/// the state and the frame ([ElephantSheetPose.of]): no clock, no random.
///
/// Lengths are in cell pixels (the cell is 312 × 338, the elephant faces
/// right), angles in radians.
class ElephantSheetPose {
  /// Standing on its four legs, as in `idle`: the pose the once rows start
  /// from.
  new standing();

  /// Head, ears and trunk down, crying, as on the first frame of `sad`.
  factory sad() => ElephantSheetPose.standing()
    ..bodyY = 236
    ..headX = 212
    ..headY = 190
    ..headTilt = 0.16
    ..earDroop = 1
    ..trunk = -0.25
    ..eyes = ElephantSheetEyes.sad
    ..mouth = ElephantSheetMouth.sad
    ..tears = 1;

  /// Lying asleep, its legs folded and its trunk resting on the grass, as
  /// on the first frame of `sleep`.
  factory lying() => ElephantSheetPose.standing()
    ..bodyX = 122
    ..bodyY = 270
    ..bodyRx = 90
    ..bodyRy = 44
    ..headX = 204
    ..headY = 246
    ..headR = 50
    ..headTilt = 0.1
    ..legLength = 0
    ..earDroop = 0.8
    ..rest = 1
    ..curl = 1
    ..eyes = ElephantSheetEyes.closed
    ..mouth = ElephantSheetMouth.none;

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
        return ElephantSheetPose._step(t);
      case 'idle':
        return ElephantSheetPose.standing()
          ..eyes = frame == 1
              ? ElephantSheetEyes.blink
              : ElephantSheetEyes.open;
      case 'sad-enter':
        return ElephantSheetPose._blend(
          ElephantSheetPose.standing(),
          ElephantSheetPose.sad(),
          _ease(u),
        );
      case 'sad':
        // Crying, with a soft sob (±2 px): the feet stay down.
        final sob = 2 * math.sin(2 * _tau * t);
        return ElephantSheetPose.sad()
          ..bodyY += sob
          ..headY += sob
          ..tearPhase = t;
      case 'sleep-enter':
        return ElephantSheetPose._blend(
          ElephantSheetPose.standing(),
          ElephantSheetPose.lying(),
          _ease(u),
        );
      case 'sleep':
        return ElephantSheetPose.lying()..breathe = math.sin(_tau * t);
      case 'trick-trunk-wave':
        // The gentle trick: it raises its trunk and waves it side to side;
        // no jump, no turn.
        final up = math.sin(math.pi * u);
        return ElephantSheetPose.standing()
          ..trunk = ends ? 0 : math.min(1, up * 1.5)
          ..trunkWave = ends ? 0 : 0.8 * math.sin(3 * _tau * u)
          ..mouth = ends ? ElephantSheetMouth.smile : ElephantSheetMouth.open
          ..headTilt = -0.05 * up;
      case 'trick-ear-flap':
        // Opens and flaps its big ears three times, happy.
        return ElephantSheetPose.standing()
          ..ear = ends ? 0 : 0.5 + 0.5 * math.sin(3 * _tau * u - math.pi / 2)
          ..eyes = ends ? ElephantSheetEyes.open : ElephantSheetEyes.happy
          ..mouth = ends ? ElephantSheetMouth.smile : ElephantSheetMouth.open
          ..trunk = ends ? 0 : 0.2;
      case 'trick-rear-up':
        // Rears up on its back legs (they stay planted), the front ones
        // tucked and the trunk up; holds it; comes down.
        const up = [0.0, 0.25, 0.6, 0.9, 1, 1, 1, 1, 0.9, 0.6, 0.25, 0];
        final k = up[frame].toDouble();
        final p = ElephantSheetPose.standing()
          ..rear = 0.3 * _ease(k)
          ..trunk = 0.6 * k
          ..headTilt = -0.05 * k
          ..ear = 0.3 * k
          ..eyes = k > 0.5 ? ElephantSheetEyes.happy : ElephantSheetEyes.open
          ..mouth = k > 0.3
              ? ElephantSheetMouth.open
              : ElephantSheetMouth.smile;
        p.legs[2] = (164, 26 * k, 10 * k);
        p.legs[3] = (184, 30 * k, 14 * k);
        return p;
      case 'trick-trumpet':
        // Head and trunk up high, eyes closed, a happy trumpet: the body
        // stretches and the ears open. No drops, waves or notes.
        const up = [0.0, 0.4, 0.8, 1, 1, 1, 1, 1, 1, 0.8, 0.4, 0];
        final k = up[frame].toDouble();
        final blow = frame >= 3 && frame <= 8
            ? math.sin((frame - 3) / 5 * math.pi)
            : 0.0;
        final p = ElephantSheetPose.standing();
        return p
          ..trunk = 1.1 * k
          ..trunkWave = 0.3 * blow
          ..headTilt = -0.14 * k
          ..bodyY -= 2 * blow
          ..headY -= 6 * k
          ..ear = 0.35 * blow
          ..bodyTilt = -0.05 * k
          ..eyes = k > 0.5 ? ElephantSheetEyes.closed : ElephantSheetEyes.open
          ..mouth = k > 0.3
              ? ElephantSheetMouth.open
              : ElephantSheetMouth.smile;
    }
    throw ArgumentError.value(state, 'state', 'not a state of the elephant');
  }

  /// Heavy steps at [t] of the walk: the legs move in diagonal pairs (near
  /// back with far front, then the others), so two feet are always down;
  /// the body sinks a little on each step and the trunk, ears and tail
  /// sway.
  factory _step(double t) {
    // Far back, near back, far front, near front.
    const phase = [0.5, 0.0, 0.0, 0.5];
    final p = ElephantSheetPose.standing();
    final legs = [
      for (var i = 0; i < 4; i++)
        () {
          final a = _tau * (t + phase[i]);
          return (
            p.legs[i].$1,
            math.max(0, math.sin(a)) * 12.0,
            -10 * math.cos(a),
          );
        }(),
    ];
    final sink = 3 * (1 - math.sin(_tau * t).abs());
    return p
      ..legs = legs
      ..bodyY += sink
      ..headY += sink + 1.5 * math.sin(_tau * t)
      ..bodyTilt = 0.025 * math.sin(_tau * t)
      ..trunkWave = 0.5 * math.sin(_tau * t)
      ..ear = 0.12 * math.sin(_tau * t + 1)
      ..sway = t;
  }

  /// Linear blend from [a] to [b]; eyes and mouth switch halfway.
  factory _blend(ElephantSheetPose a, ElephantSheetPose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return ElephantSheetPose.standing()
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
          ),
      ]
      ..legLength = l(a.legLength, b.legLength)
      ..rest = l(a.rest, b.rest)
      ..ear = l(a.ear, b.ear)
      ..earDroop = l(a.earDroop, b.earDroop)
      ..trunk = l(a.trunk, b.trunk)
      ..trunkWave = l(a.trunkWave, b.trunkWave)
      ..curl = l(a.curl, b.curl)
      ..eyes = t < 0.5 ? a.eyes : b.eyes
      ..mouth = t < 0.5 ? a.mouth : b.mouth
      ..tears = l(a.tears, b.tears)
      ..tearPhase = l(a.tearPhase, b.tearPhase)
      ..rear = l(a.rear, b.rear)
      ..breathe = l(a.breathe, b.breathe)
      ..sway = l(a.sway, b.sway);
  }

  static const double _tau = 2 * math.pi;

  /// The body: its centre, radii and tilt.
  double bodyX = 128;
  double bodyY = 232;
  double bodyRx = 86;
  double bodyRy = 58;
  double bodyTilt = 0;

  /// The head: its centre, radius and tilt.
  double headX = 214;
  double headY = 172;
  double headR = 54;
  double headTilt = 0;

  /// The legs: far back, near back, far front, near front.
  List<ElephantSheetLeg> legs = [
    (76, 0, 0),
    (96, 0, 0),
    (164, 0, 0),
    (184, 0, 0),
  ];

  /// 1 the legs standing, 0 folded under the body (lying down).
  double legLength = 1;

  /// 0 the trunk hangs, 1 it rests forward on the grass (lying down).
  double rest = 0;

  /// The ears opened (flapping, 0 to 1) and laid down (0 up, 1 down).
  double ear = 0;
  double earDroop = 0;

  /// The trunk raised (0 hanging, 1 up, negative limp), its wave side to
  /// side and how curled its tip is.
  double trunk = 0;
  double trunkWave = 0;
  double curl = 0;

  ElephantSheetEyes eyes = ElephantSheetEyes.open;
  ElephantSheetMouth mouth = ElephantSheetMouth.smile;

  /// 0 no tears, 1 crying; where the drops are in their bob (0 to 1).
  double tears = 0;
  double tearPhase = 0;

  /// Rearing up: how far the body turns up around the hip.
  double rear = 0;

  /// The breath of the sleeping elephant, −1 to 1.
  double breathe = 0;

  /// The tail's swing, 0 to 1 over the walk.
  double sway = 0;

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
