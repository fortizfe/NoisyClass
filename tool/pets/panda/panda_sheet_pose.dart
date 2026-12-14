import 'dart:math' as math;

import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_leg.dart';
import '../../pet_sheet/rig/rig_point.dart';
import 'panda_sheet_eyes.dart';
import 'panda_sheet_mouth.dart';

/// The Little panda's pose in one frame of its sheet: where each part of
/// its rig is, in its own frame (cell pixels, facing right, see
/// [RigPoint]). It depends only on the state and the frame
/// ([PandaSheetPose.of]): no clock, no random.
class PandaSheetPose {
  /// Standing still in profile, as in `idle`: the pose the once rows start
  /// from.
  new standing();

  /// Head down, crying, as on the first frame of `sad`.
  factory sad() => PandaSheetPose.standing()
    ..head = (c: (214, 184, 0), r: 50, yaw: 0, pitch: 0.2)
    ..eyes = PandaSheetEyes.sad
    ..mouth = PandaSheetMouth.sad
    ..tears = 1;

  /// Lying asleep, its legs folded forward and its head on its paws, as on
  /// the first frame of `sleep`.
  factory lying() => PandaSheetPose.standing()
    ..rump = (112, 266, 0)
    ..rumpR = 44
    ..chest = (170, 270, 0)
    ..chestR = 40
    ..belly = (140, 272, 0)
    ..bellyR = 40
    ..head = (c: (220, 252, 0), r: 48, yaw: 0, pitch: 0.08)
    ..legs = [
      (hip: (176, 290, -16), foot: (208, feet, -16), bend: 0),
      (hip: (120, 290, -16), foot: (146, feet, -16), bend: 0),
      (hip: (184, 292, 16), foot: (220, feet, 16), bend: 0),
      (hip: (106, 292, 16), foot: (134, feet, 16), bend: 0),
    ]
    ..tail = (64, 262, 0)
    ..eyes = PandaSheetEyes.closed
    ..mouth = PandaSheetMouth.none;

  /// Sitting upright on its bottom, its hind legs forward on the ground and
  /// its front paws on its belly: the pose of its sitting tricks.
  factory sitting() => PandaSheetPose.standing()
    ..rump = (116, 262, 0)
    ..rumpR = 50
    ..chest = (140, 196, 0)
    ..chestR = 44
    ..belly = (148, 250, 0)
    ..bellyR = 48
    ..head = (c: (164, 128, 0), r: 50, yaw: 0, pitch: -0.04)
    ..legs = [
      (hip: (150, 210, -16), foot: (172, 250, -16), bend: 0),
      (hip: (128, 282, -16), foot: (188, feet, -16), bend: 0),
      (hip: (160, 212, 16), foot: (186, 248, 16), bend: 0),
      (hip: (118, 284, 16), foot: (174, feet, 16), bend: 0),
    ]
    ..tail = (66, 284, 0);

  /// Frame [frame] of the [frames] of [state].
  ///
  /// Loop rows take `t = frame / frames`, a whole period without repeating
  /// the first frame. Once rows take `u = frame / (frames - 1)`: they start
  /// standing, tricks end standing, and `sad-enter` and `sleep-enter` end
  /// on the first frame of `sad` and `sleep`.
  factory of(String state, int frame, int frames) {
    final t = frame / frames;
    final u = frames > 1 ? frame / (frames - 1) : 0.0;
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
        // Crying with its head low, a soft sob (±2 px): the feet stay down.
        final sob = 2 * math.sin(2 * _tau * t);
        final p = PandaSheetPose.sad()..tearPhase = t;
        return p
          ..chest += (0, sob, 0)
          ..head = p._headAt(p.head.c + (0, sob, 0));
      case 'sleep-enter':
        return PandaSheetPose._blend(
          PandaSheetPose.standing(),
          PandaSheetPose.lying(),
          _ease(u),
        );
      case 'sleep':
        return PandaSheetPose.lying()..breathe = math.sin(_tau * t);
      case 'trick-sit-wave':
        // The gentle trick: sits down sideways and waves its near front
        // paw twice in front of its chest; no hop, no turn. The paw rises
        // as it sits (by k), so it never jumps from one frame to the next.
        final k = _sitRamp[frame];
        final p = PandaSheetPose._sitAt(k);
        final w = k == 1 ? math.sin((frame - 3) / 5 * 2 * _tau) : 0.0;
        final l = p.legs[2];
        p.legs[2] = (
          hip: l.hip,
          foot: l.foot.lerpTo(l.hip + (60 + 5 * w, -28 - 7 * w, 0), k),
          bend: -10 * k,
        );
        if (k < 1) return p;
        return p
          ..eyes = PandaSheetEyes.happy
          ..mouth = PandaSheetMouth.open;
      case 'trick-eat-bamboo':
        // Sits down, takes out a bamboo cane and nibbles it, happy.
        final k = _sitRamp[frame];
        final p = PandaSheetPose._sitAt(k)
          ..bamboo = math.max(0, (k - 0.5) * 2).toDouble();
        final near = p.legs[2];
        final far = p.legs[0];
        p
          ..legs[2] = (
            hip: near.hip,
            foot: near.foot.lerpTo(p.head.c + (44, 54, 16), k),
            bend: near.bend,
          )
          ..legs[0] = (
            hip: far.hip,
            foot: far.foot.lerpTo(p.head.c + (38, 76, -16), k),
            bend: far.bend,
          );
        if (k < 1) return p;
        return p
          ..mouth = frame.isOdd ? PandaSheetMouth.chew : PandaSheetMouth.open
          ..eyes = PandaSheetEyes.happy
          ..bambooBite = (frame - 3) / 5;
      case 'trick-back-scratch':
        // Stands up on its planted hind legs and wiggles its back as if
        // scratching it, its eyes shut with delight.
        const up = <double>[0, 0.3, 0.7, 1, 1, 1, 1, 1, 1, 0.7, 0.3, 0];
        final k = up[frame];
        final wiggle = k == 1 ? math.sin((frame - 3) / 5 * 2.5 * _tau) : 0.0;
        final p = PandaSheetPose.standing()
          .._tilt(-0.62 * _ease(k) + 0.06 * wiggle);
        for (final (i, side) in [(0, -1.0), (2, 1.0)]) {
          final l = p.legs[i];
          p.legs[i] = (
            hip: l.hip,
            foot: l.foot.lerpTo(l.hip + (14, 26 + 4 * wiggle * side, 0), k),
            bend: 10 * k,
          );
        }
        return p
          ..eyes = k == 1 ? PandaSheetEyes.closed : PandaSheetEyes.open
          ..mouth = k > 0.5 ? PandaSheetMouth.open : PandaSheetMouth.smile;
      case 'trick-yawn-stretch':
        // Stretches its front legs forward, chest down and rump up, and
        // yawns; slow, no hop.
        const out = <double>[0, 0.3, 0.65, 0.9, 1, 1, 1, 1, 0.9, 0.65, 0.3, 0];
        final k = out[frame];
        final e = _ease(k);
        final p = PandaSheetPose.standing();
        p
          ..chest += (6 * e, 20 * e, 0)
          ..rump += (0, -4 * e, 0)
          ..belly += (0, 8 * e, 0)
          ..head = (
            c: p.head.c + (6 * e, 40 * e, 0),
            r: p.head.r,
            yaw: 0,
            pitch: -0.12 * e,
          );
        for (final i in [0, 2]) {
          final l = p.legs[i];
          p.legs[i] = (
            hip: l.hip + (6 * e, 18 * e, 0),
            foot: l.foot + (34 * e, 0, 0),
            bend: l.bend,
          );
        }
        if (k >= 0.9) {
          p
            ..eyes = PandaSheetEyes.closed
            ..mouth = PandaSheetMouth.yawn;
        }
        return p;
    }
    throw ArgumentError.value(state, 'state', 'not a state of the panda');
  }

  /// The waddle at [t] (0 to 1): a slow lateral sequence like a bear's,
  /// one foot up at a time (hind near, front near, hind far, front far),
  /// the body rocking: rump and shoulders go up and down in turn and the
  /// head nods. A swing takes 0.3 of the stride, so every foot shows in the
  /// air in two frames and three stay down; the knee comes forward as the
  /// foot lifts.
  factory _step(double t) {
    final p = PandaSheetPose.standing();
    // When each leg (far front, far hind, near front, near hind) lifts.
    const start = <double>[0.75, 0.5, 0.25, 0];
    const swing = 0.3;
    final rock = math.sin(2 * _tau * t);
    p.legs = [
      for (final (i, l) in p.legs.indexed)
        () {
          final s = (t - start[i] + 1) % 1;
          var lift = 0.0;
          double dx;
          if (s < swing) {
            final k = s / swing;
            dx = -9 + 18 * _ease(k);
            lift = 13 * math.sin(math.pi * k);
          } else {
            dx = 9 - 18 * (s - swing) / (1 - swing);
          }
          // Front legs (0, 2) go with the shoulders, hind ones with the
          // rump.
          final rise = i.isEven ? 2.5 * rock : -2.5 * rock;
          return (
            hip: l.hip + (0, rise, 0),
            foot: l.foot + (dx, -lift, 0),
            bend: 0.7 * lift,
          );
        }(),
    ];
    return p
      ..rump += (0, -2.5 * rock, 0)
      ..chest += (0, 2.5 * rock, 0)
      ..head = (
        c: p.head.c + (0, 2 * rock, 0),
        r: p.head.r,
        yaw: 0,
        pitch: 0.05 * math.sin(2 * _tau * t + 0.6),
      );
  }

  /// Standing ([k] 0) to sitting ([k] 1), eased.
  factory _sitAt(double k) => PandaSheetPose._blend(
    PandaSheetPose.standing(),
    PandaSheetPose.sitting(),
    _ease(k),
  );

  /// Linear blend from [a] to [b]; eyes and mouth switch halfway.
  factory _blend(PandaSheetPose a, PandaSheetPose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return PandaSheetPose.standing()
      ..rump = a.rump.lerpTo(b.rump, t)
      ..rumpR = l(a.rumpR, b.rumpR)
      ..chest = a.chest.lerpTo(b.chest, t)
      ..chestR = l(a.chestR, b.chestR)
      ..belly = a.belly.lerpTo(b.belly, t)
      ..bellyR = l(a.bellyR, b.bellyR)
      ..head = a.head.lerpTo(b.head, t)
      ..legs = [for (var i = 0; i < 4; i++) a.legs[i].lerpTo(b.legs[i], t)]
      ..tail = a.tail.lerpTo(b.tail, t)
      ..eyes = t < 0.5 ? a.eyes : b.eyes
      ..mouth = t < 0.5 ? a.mouth : b.mouth
      ..tears = l(a.tears, b.tears)
      ..tearPhase = l(a.tearPhase, b.tearPhase)
      ..breathe = l(a.breathe, b.breathe);
  }

  /// The centre of a paw on the ground: its 13 px and its 5 px outline end
  /// one pixel above the ground line (318).
  static const double feet = 299;

  static const double _tau = 2 * math.pi;

  /// In and out of a sitting trick, frame by frame (12 frames).
  static const List<double> _sitRamp = [
    0,
    0.35,
    0.75,
    1,
    1,
    1,
    1,
    1,
    1,
    0.75,
    0.35,
    0,
  ];

  /// The body: a barrel from the rump to the chest, round at the belly.
  RigPoint rump = (110, 240, 0);
  double rumpR = 48;
  RigPoint chest = (172, 238, 0);
  double chestR = 48;
  RigPoint belly = (141, 244, 0);
  double bellyR = 46;

  RigHead head = (c: (222, 168, 0), r: 50, yaw: 0, pitch: 0);

  /// Far front, far hind, near front, near hind: by pairs, each far leg
  /// just beside its near one (peeking out behind the front one and ahead
  /// of the hind one), with a clear gap between the hind and front pairs.
  List<RigLeg> legs = [
    (hip: (162, 264, -16), foot: (162, feet, -16), bend: 0),
    (hip: (116, 266, -16), foot: (116, feet, -16), bend: 0),
    (hip: (176, 266, 16), foot: (176, feet, 16), bend: 0),
    (hip: (102, 268, 16), foot: (102, feet, 16), bend: 0),
  ];

  /// The little white tail, behind the rump.
  RigPoint tail = (62, 226, 0);

  PandaSheetEyes eyes = PandaSheetEyes.open;
  PandaSheetMouth mouth = PandaSheetMouth.smile;

  /// 0 no tears, 1 crying; where the drops are in their bob (0 to 1).
  double tears = 0;
  double tearPhase = 0;

  /// The breath of the sleeping panda, −1 to 1.
  double breathe = 0;

  /// How much of the bamboo cane is out (0 none, 1 all), and how far it
  /// has been bitten down (0 to 1).
  double bamboo = 0;
  double bambooBite = 0;

  /// Turns the body, and all that hangs from it, [angle] radians round
  /// the hind feet (negative: standing up). The feet stay where they are.
  void _tilt(double angle) {
    const pivot = (110.0, 296.0);
    final c = math.cos(angle);
    final s = math.sin(angle);
    RigPoint turn(RigPoint q) {
      final dx = q.$1 - pivot.$1;
      final dy = q.$2 - pivot.$2;
      return (pivot.$1 + dx * c - dy * s, pivot.$2 + dx * s + dy * c, q.$3);
    }

    rump = turn(rump);
    chest = turn(chest);
    belly = turn(belly);
    tail = turn(tail);
    head = (c: turn(head.c), r: head.r, yaw: 0, pitch: head.pitch + angle);
    legs = [
      for (final l in legs) (hip: turn(l.hip), foot: l.foot, bend: l.bend),
    ];
  }

  RigHead _headAt(RigPoint c) =>
      (c: c, r: head.r, yaw: head.yaw, pitch: head.pitch);

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
