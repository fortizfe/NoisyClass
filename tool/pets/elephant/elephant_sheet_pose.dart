import 'dart:math' as math;

import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_point.dart';
import 'elephant_sheet_eyes.dart';
import 'elephant_sheet_leg.dart';
import 'elephant_sheet_mouth.dart';

/// The Little elephant's pose in one frame of its sheet: where each part
/// of its rig is, in its own frame (cell pixels, facing right, see
/// [RigPoint]). It depends only on the state and the frame
/// ([ElephantSheetPose.of]): no clock, no random.
class ElephantSheetPose {
  /// Standing still in profile, as in `idle`: the pose the once rows start
  /// from.
  new standing();

  /// Head, ears and trunk down, crying, as on the first frame of `sad`.
  factory sad() => ElephantSheetPose.standing()
    ..head = (c: (212, 184, 0), r: 46, yaw: 0, pitch: 0.16)
    ..trunk = -0.35
    ..ear = 0
    ..eyes = ElephantSheetEyes.sad
    ..mouth = ElephantSheetMouth.sad
    ..tears = 1;

  /// Lying asleep, its legs folded forward and its trunk resting on the
  /// ground, as on the first frame of `sleep`.
  factory lying() => ElephantSheetPose.standing()
    ..rump = (114, 266, 0)
    ..rumpR = 44
    ..chest = (176, 270, 0)
    ..chestR = 42
    ..head = (c: (222, 238, 0), r: 44, yaw: 0, pitch: 0.12)
    ..trunk = -1
    ..ear = 0
    ..legs = [
      (hip: (180, 284, -16), foot: (204, feet, -16), bend: 0),
      (hip: (124, 286, -16), foot: (148, feet, -16), bend: 0),
      (hip: (190, 286, 16), foot: (218, feet, 16), bend: 0),
      (hip: (110, 288, 16), foot: (138, feet, 16), bend: 0),
    ]
    ..tail = [(70, 262, 0), (58, 274, 0), (50, 286, 0), (44, 296, 0)]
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
        // Crying with its head low, a soft sob (±2 px): the feet stay down.
        final sob = 2 * math.sin(2 * _tau * t);
        final p = ElephantSheetPose.sad()..tearPhase = t;
        return p
          ..chest += (0, sob, 0)
          ..head = p._headAt(p.head.c + (0, sob, 0));
      case 'sleep-enter':
        return ElephantSheetPose._blend(
          ElephantSheetPose.standing(),
          ElephantSheetPose.lying(),
          _ease(u),
        );
      case 'sleep':
        return ElephantSheetPose.lying()..breathe = math.sin(_tau * t);
      case 'trick-trunk-wave':
        // The gentle trick: raises its trunk and swings it forward and
        // back three times; no hop, no turn.
        final p = ElephantSheetPose.standing();
        if (ends) return p;
        final up = math.sin(math.pi * u);
        return p
          ..trunk = math.min(1, up * 1.5).toDouble()
          ..wave = 0.8 * math.sin(3 * _tau * u)
          ..mouth = ElephantSheetMouth.open
          ..head = p._headPitched(-0.05 * up);
      case 'trick-ear-flap':
        // Opens and closes its big ears three times, happy: they turn on
        // their front edge.
        final p = ElephantSheetPose.standing();
        if (ends) return p;
        return p
          ..ear =
              0.12 + 0.95 * (0.5 + 0.5 * math.sin(3 * _tau * u - math.pi / 2))
          ..eyes = ElephantSheetEyes.happy
          ..mouth = ElephantSheetMouth.open
          ..trunk = 0.2;
      case 'trick-rear-up':
        // Rears up on its planted hind legs, tucks the front ones and
        // raises its trunk; holds, and comes down.
        const up = <double>[0, 0.25, 0.6, 0.9, 1, 1, 1, 1, 0.9, 0.6, 0.25, 0];
        final k = up[frame];
        final p = ElephantSheetPose.standing().._tilt(-0.3 * _ease(k));
        for (final i in [0, 2]) {
          final l = p.legs[i];
          p.legs[i] = (
            hip: l.hip,
            foot: l.foot.lerpTo(l.hip + (6, 30, 0), k),
            bend: 12 * k,
          );
        }
        return p
          ..trunk = 0.6 * k
          ..ear = 0.12 + 0.3 * k
          ..eyes = k > 0.5 ? ElephantSheetEyes.happy : ElephantSheetEyes.open
          ..mouth = k > 0.3
              ? ElephantSheetMouth.open
              : ElephantSheetMouth.smile;
      case 'trick-trumpet':
        // Head and trunk up, eyes shut: a happy trumpet with its ears
        // spread. No notes, no waves.
        const up = <double>[0, 0.4, 0.8, 1, 1, 1, 1, 1, 1, 0.8, 0.4, 0];
        final k = up[frame];
        final blow = frame >= 3 && frame <= 8
            ? math.sin((frame - 3) / 5 * math.pi)
            : 0.0;
        final p = ElephantSheetPose.standing();
        return p
          ..trunk = k
          ..wave = 0.3 * blow
          ..head = (
            c: p.head.c + (0, -6 * k, 0),
            r: p.head.r,
            yaw: 0,
            pitch: -0.16 * k,
          )
          ..chest += (0, -2 * blow, 0)
          ..ear = 0.12 + 0.35 * blow
          ..eyes = k > 0.5 ? ElephantSheetEyes.closed : ElephantSheetEyes.open
          ..mouth = k > 0.3
              ? ElephantSheetMouth.open
              : ElephantSheetMouth.smile;
    }
    throw ArgumentError.value(state, 'state', 'not a state of the elephant');
  }

  /// The walk at [t] (0 to 1): a slow lateral sequence, one foot up at a
  /// time (hind near, front near, hind far, front far), the body bobbing,
  /// trunk and ears swaying. A swing takes 0.3 of the stride, so every
  /// foot shows in the air in two frames and three stay down; the knee
  /// comes forward as the foot lifts.
  factory _step(double t) {
    final p = ElephantSheetPose.standing();
    // When each leg (far front, far hind, near front, near hind) lifts.
    const start = <double>[0.75, 0.5, 0.25, 0];
    const swing = 0.3;
    final bob = 1.5 * math.sin(2 * _tau * t);
    p.legs = [
      for (final (i, l) in p.legs.indexed)
        () {
          final s = (t - start[i] + 1) % 1;
          var lift = 0.0;
          double dx;
          if (s < swing) {
            final k = s / swing;
            dx = -8 + 16 * _ease(k);
            lift = 12 * math.sin(math.pi * k);
          } else {
            dx = 8 - 16 * (s - swing) / (1 - swing);
          }
          return (
            hip: l.hip + (0, -bob, 0),
            foot: l.foot + (dx, -lift, 0),
            bend: 0.7 * lift,
          );
        }(),
    ];
    return p
      ..rump += (0, -bob, 0)
      ..chest += (0, -bob, 0)
      ..head = (
        c: p.head.c + (0, -bob, 0),
        r: p.head.r,
        yaw: 0,
        pitch: 0.03 * math.sin(2 * _tau * t),
      )
      ..wave = 0.25 * math.sin(_tau * t)
      ..ear = 0.12 + 0.1 * math.sin(_tau * t);
  }

  /// Linear blend from [a] to [b]; eyes and mouth switch halfway.
  factory _blend(ElephantSheetPose a, ElephantSheetPose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return ElephantSheetPose.standing()
      ..rump = a.rump.lerpTo(b.rump, t)
      ..rumpR = l(a.rumpR, b.rumpR)
      ..chest = a.chest.lerpTo(b.chest, t)
      ..chestR = l(a.chestR, b.chestR)
      ..head = a.head.lerpTo(b.head, t)
      ..trunk = l(a.trunk, b.trunk)
      ..wave = l(a.wave, b.wave)
      ..ear = l(a.ear, b.ear)
      ..legs = [for (var i = 0; i < 4; i++) a.legs[i].lerpTo(b.legs[i], t)]
      ..tail = [for (var i = 0; i < 4; i++) a.tail[i].lerpTo(b.tail[i], t)]
      ..eyes = t < 0.5 ? a.eyes : b.eyes
      ..mouth = t < 0.5 ? a.mouth : b.mouth
      ..tears = l(a.tears, b.tears)
      ..tearPhase = l(a.tearPhase, b.tearPhase)
      ..breathe = l(a.breathe, b.breathe);
  }

  /// The centre of a foot on the ground: its 14 px and its 5 px outline
  /// end one pixel above the ground line (318).
  static const double feet = 298;

  static const double _tau = 2 * math.pi;

  /// The body: a barrel from the rump to the chest.
  RigPoint rump = (110, 234, 0);
  double rumpR = 46;
  RigPoint chest = (174, 238, 0);
  double chestR = 46;

  RigHead head = (c: (218, 170, 0), r: 46, yaw: 0, pitch: 0);

  /// The trunk: 0 hanging, 1 raised, −1 resting on the ground; [wave]
  /// swings its tip forward (negative: back).
  double trunk = 0;
  double wave = 0;

  /// How far the ears open on their front edge, in radians.
  double ear = 0.12;

  /// Far front, far hind, near front, near hind: by pairs, each far leg
  /// just beside its near one (peeking out behind the front one and ahead
  /// of the hind one), with a clear gap between the hind and front pairs.
  List<ElephantSheetLeg> legs = [
    (hip: (172, 262, -16), foot: (172, feet, -16), bend: 0),
    (hip: (118, 262, -16), foot: (118, feet, -16), bend: 0),
    (hip: (188, 264, 16), foot: (188, feet, 16), bend: 0),
    (hip: (102, 264, 16), foot: (102, feet, 16), bend: 0),
  ];

  /// The thin tail's Bézier, from the rump to its tuft.
  List<RigPoint> tail = [
    (66, 226, 0),
    (54, 238, 0),
    (50, 252, 0),
    (52, 266, 0),
  ];

  ElephantSheetEyes eyes = ElephantSheetEyes.open;
  ElephantSheetMouth mouth = ElephantSheetMouth.smile;

  /// 0 no tears, 1 crying; where the drops are in their bob (0 to 1).
  double tears = 0;
  double tearPhase = 0;

  /// The breath of the sleeping elephant, −1 to 1.
  double breathe = 0;

  /// Turns the body, and all that hangs from it, [angle] radians round
  /// the hind feet (negative: rearing up). The feet stay where they are.
  void _tilt(double angle) {
    const pivot = (112.0, 262.0);
    final c = math.cos(angle);
    final s = math.sin(angle);
    RigPoint turn(RigPoint q) {
      final dx = q.$1 - pivot.$1;
      final dy = q.$2 - pivot.$2;
      return (pivot.$1 + dx * c - dy * s, pivot.$2 + dx * s + dy * c, q.$3);
    }

    rump = turn(rump);
    chest = turn(chest);
    tail = [for (final q in tail) turn(q)];
    head = (c: turn(head.c), r: head.r, yaw: 0, pitch: head.pitch + angle);
    legs = [
      for (final l in legs) (hip: turn(l.hip), foot: l.foot, bend: l.bend),
    ];
  }

  RigHead _headAt(RigPoint c) =>
      (c: c, r: head.r, yaw: head.yaw, pitch: head.pitch);

  RigHead _headPitched(double pitch) =>
      (c: head.c, r: head.r, yaw: head.yaw, pitch: pitch);

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
