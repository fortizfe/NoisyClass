import 'dart:math' as math;

import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_leg.dart';
import '../../pet_sheet/rig/rig_point.dart';
import 'kitten_sheet_eyes.dart';
import 'kitten_sheet_mouth.dart';

/// The Kitten's pose in one frame of its sheet: where each part of its rig
/// is, in its own frame (cell pixels, facing right, see [RigPoint]). It
/// depends only on the state and the frame ([KittenSheetPose.of]): no
/// clock, no random.
class KittenSheetPose {
  /// Standing still in profile, its tail up like a "?", as in `idle`: the
  /// pose the once rows start from.
  new standing();

  /// Head down, ears back and tail low, crying, as on the first frame of
  /// `sad`.
  factory sad() => KittenSheetPose.standing()
    ..head = (c: (212, 178, 0), r: 50, yaw: 0, pitch: 0.2)
    ..tail = [(78, 228, 0), (44, 238, 0), (28, 272, 0), (34, 298, 0)]
    ..ears = 1
    ..eyes = KittenSheetEyes.sad
    ..mouth = KittenSheetMouth.sad
    ..tears = 1;

  /// Curled up asleep, its legs tucked under, its head down and its tail
  /// wrapped round the front on the near side, as on the first frame of
  /// `sleep`.
  factory lying() => KittenSheetPose.standing()
    ..rump = (116, 272, 0)
    ..rumpR = 34
    ..chest = (170, 276, 0)
    ..chestR = 30
    ..belly = (142, 278, 0)
    ..bellyR = 30
    ..head = (c: (218, 256, 0), r: 48, yaw: 0, pitch: 0.1)
    ..legs = [
      (hip: (170, 290, -12), foot: (196, feet, -12), bend: 0),
      (hip: (120, 292, -12), foot: (140, feet, -12), bend: 0),
      (hip: (178, 292, 12), foot: (206, feet, 12), bend: 0),
      (hip: (108, 292, 12), foot: (132, feet, 12), bend: 0),
    ]
    ..tail = [(84, 280, 0), (50, 304, 8), (112, 306, 40), (176, 300, 34)]
    ..ears = 0.3
    ..eyes = KittenSheetEyes.closed
    ..mouth = KittenSheetMouth.none;

  /// Sitting upright on its haunches, its front legs straight and its tail
  /// round its feet: the pose of its sitting tricks.
  factory sitting() => KittenSheetPose.standing()
    ..rump = (118, 270, 0)
    ..rumpR = 38
    ..chest = (158, 206, 0)
    ..chestR = 32
    ..belly = (140, 252, 0)
    ..bellyR = 34
    ..head = (c: (182, 136, 0), r: 50, yaw: 0, pitch: -0.02)
    ..legs = [
      (hip: (156, 230, -12), foot: (164, feet, -12), bend: 0),
      (hip: (120, 282, -12), foot: (146, feet, -12), bend: 0),
      (hip: (166, 232, 12), foot: (176, feet, 12), bend: 0),
      (hip: (110, 284, 12), foot: (136, feet, 12), bend: 0),
    ]
    ..tail = [(86, 290, 0), (50, 306, 12), (92, 306, 34), (124, 292, 32)];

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
        // Crying with its head low, a soft sob (±2 px): the feet stay down.
        final sob = 2 * math.sin(2 * _tau * t);
        final p = KittenSheetPose.sad()..tearPhase = t;
        return p
          ..chest += (0, sob, 0)
          ..head = p._headAt(p.head.c + (0, sob, 0));
      case 'sleep-enter':
        return KittenSheetPose._blend(
          KittenSheetPose.standing(),
          KittenSheetPose.lying(),
          _ease(u),
        );
      case 'sleep':
        return KittenSheetPose.lying()..breathe = math.sin(_tau * t);
      case 'trick-wash-face':
        // The gentle trick: sits down, licks its near front paw (frames
        // 3–5) and rubs it over its cheek (6–8), its eyes shut; no hop, no
        // turn. The paw rises as it sits (by k), so it never jumps.
        final k = _sitRamp[frame];
        final p = KittenSheetPose._sitAt(k);
        final c = p.head.c;
        final target = switch (frame) {
          6 => c + (26, 18, 16),
          7 => c + (10, -6, 16),
          8 => c + (24, 22, 16),
          _ => c + (40, 46, 14),
        };
        final l = p.legs[2];
        p.legs[2] = (
          hip: l.hip + (0, -6 * k, 0),
          foot: l.foot.lerpTo(target, k),
          bend: 14 * k,
        );
        if (k < 1) return p;
        return p
          ..eyes = KittenSheetEyes.closed
          ..mouth = frame <= 5 && frame.isOdd
              ? KittenSheetMouth.lick
              : KittenSheetMouth.smile;
      case 'trick-knead':
        // Sits down and kneads, its front paws pressing down in turn, its
        // eyes half shut with delight.
        final k = _sitRamp[frame];
        final p = KittenSheetPose._sitAt(k);
        for (final i in [0, 2]) {
          final l = p.legs[i];
          var foot = l.foot + (12 * k, 0, 0);
          var bend = l.bend;
          if (k == 1) {
            final up = ((frame + (i == 2 ? 0 : 1)) % 2) * 18.0;
            foot += (4, -up, 0);
            bend = 0.7 * up;
          }
          p.legs[i] = (hip: l.hip, foot: foot, bend: bend);
        }
        if (k < 1) return p;
        return p
          ..eyes = KittenSheetEyes.happy
          ..mouth = KittenSheetMouth.smile
          ..head = (
            c: p.head.c,
            r: p.head.r,
            yaw: 0,
            pitch: 0.06 * math.sin(frame.toDouble()),
          );
      case 'trick-chase-yarn':
        // Takes out its ball of yarn, crouches a little to look at it and
        // bats it twice with its near paw; the ball rolls a bit.
        const out = <double>[0, 0.4, 0.8, 1, 1, 1, 1, 1, 1, 0.8, 0.4, 0];
        final k = out[frame];
        final e = _ease(k);
        final bat = switch (frame) {
          4 || 7 => 1.0,
          5 || 8 => 0.4,
          _ => 0.0,
        };
        final p = KittenSheetPose.standing()
          ..yarn = math.min(1, k * 1.25).toDouble()
          ..yarnAt =
              266.0 + (frame == 5 || frame == 6 ? 8 : (frame >= 8 ? 4 : 0))
          ..yarnSpin = frame * 0.6;
        p
          ..chest += (0, 8 * e, 0)
          ..head = (
            c: p.head.c + (4 * e, 14 * e, 0),
            r: p.head.r,
            yaw: 0,
            pitch: 0.16 * e,
          );
        final far = p.legs[0];
        final near = p.legs[2];
        p
          ..legs[0] = (hip: far.hip + (0, 8 * e, 0), foot: far.foot, bend: 0)
          ..legs[2] = (
            hip: near.hip + (0, 8 * e, 0),
            foot: near.foot + (40 * bat, -22 * bat, 0),
            bend: -10 * bat,
          )
          ..tail[3] += (0, 6 * math.sin(frame.toDouble()), 0);
        if (k < 1) return p;
        return p
          ..mouth = bat > 0 ? KittenSheetMouth.open : KittenSheetMouth.smile;
      case 'trick-pounce':
        // Crouches (1–2) wiggling its rump (3–5), hops forward (6–7),
        // lands (8) and steps back to its place (9–11). It never turns.
        const crouches = <double>[
          0,
          0.6,
          1,
          1,
          1,
          1,
          0.2,
          0,
          0.7,
          0.4,
          0.15,
          0,
        ];
        const hops = <double>[0, 0, 0, 0, 0, 0, 0.8, 1, 0, 0, 0, 0];
        const forward = <double>[0, 0, 0, 0, 0, 0, 8, 14, 12, 8, 3, 0];
        final crouch = crouches[frame];
        final hop = hops[frame];
        final fwd = forward[frame];
        final up = 34 * hop;
        final lift = (fwd, -up, 0.0);
        final p = KittenSheetPose.standing();
        final wiggle = switch (frame) {
          3 || 5 => 4.0,
          4 => -4.0,
          _ => 0.0,
        };
        p
          ..chest += (0, 22 * crouch, 0)
          ..belly += (0, 14 * crouch, 0)
          ..rump += (0, 8 * crouch - wiggle, 0)
          ..tail = [
            for (final (i, q) in p.tail.indexed) q + (wiggle * i / 1.5, 0, 0),
          ];
        p
          ..rump += lift
          ..chest += lift
          ..belly += lift
          ..tail = [for (final q in p.tail) q + lift]
          ..legs = [
            for (final (i, l) in p.legs.indexed)
              (
                hip: l.hip + (0, (i.isEven ? 20 : 8) * crouch, 0) + lift,
                foot:
                    l.foot +
                    (i.isEven ? 8 * crouch : 0, 0, 0) +
                    lift +
                    (
                      hop > 0 ? (i.isOdd ? -14 : 18) * hop : 0,
                      hop > 0 ? 4 : 0,
                      0,
                    ),
                bend: i.isOdd ? -10 * crouch : l.bend,
              ),
          ];
        final pitch = hop > 0 ? -0.1 : (crouch > 0.5 ? 0.1 : 0.0);
        p.head = (
          c: p.head.c + (6 * crouch, 30 * crouch, 0) + lift,
          r: p.head.r,
          yaw: 0,
          pitch: pitch,
        );
        if (hop > 0) p.mouth = KittenSheetMouth.open;
        return p;
    }
    throw ArgumentError.value(state, 'state', 'not a state of the kitten');
  }

  /// The stalk at [t] (0 to 1): a lateral sequence (hind near, front near,
  /// hind far, front far), soft steps, the head steady and the tail
  /// swaying high. A swing takes 0.3 of the stride, so every foot shows in
  /// the air in two frames; the knee bends as the foot lifts.
  factory _step(double t) {
    final p = KittenSheetPose.standing();
    // When each leg (far front, far hind, near front, near hind) lifts.
    const start = <double>[0.75, 0.5, 0.25, 0];
    const swing = 0.3;
    p.legs = [
      for (final (i, l) in p.legs.indexed)
        () {
          final s = (t - start[i] + 1) % 1;
          var lift = 0.0;
          double dx;
          if (s < swing) {
            final k = s / swing;
            dx = -10 + 20 * _ease(k);
            lift = 11 * math.sin(math.pi * k);
          } else {
            dx = 10 - 20 * (s - swing) / (1 - swing);
          }
          return (
            hip: l.hip,
            foot: l.foot + (dx, -lift, 0),
            bend: (i.isOdd ? -0.6 : 0.6) * lift,
          );
        }(),
    ];
    final bob = math.sin(2 * _tau * t);
    final sway = math.sin(_tau * t);
    p
      ..rump += (0, -1.2 * bob, 0)
      ..chest += (0, 1.2 * bob, 0)
      ..tail = [
        for (final (i, q) in p.tail.indexed) q + (4 * sway * i / 3, 0, 0),
      ];
    p.tail[3] += (3 * sway, 2 * sway, 0);
    return p;
  }

  /// Standing ([k] 0) to sitting ([k] 1), eased.
  factory _sitAt(double k) => KittenSheetPose._blend(
    KittenSheetPose.standing(),
    KittenSheetPose.sitting(),
    _ease(k),
  );

  /// Linear blend from [a] to [b]; eyes and mouth switch halfway.
  factory _blend(KittenSheetPose a, KittenSheetPose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return KittenSheetPose.standing()
      ..rump = a.rump.lerpTo(b.rump, t)
      ..rumpR = l(a.rumpR, b.rumpR)
      ..chest = a.chest.lerpTo(b.chest, t)
      ..chestR = l(a.chestR, b.chestR)
      ..belly = a.belly.lerpTo(b.belly, t)
      ..bellyR = l(a.bellyR, b.bellyR)
      ..head = a.head.lerpTo(b.head, t)
      ..legs = [for (var i = 0; i < 4; i++) a.legs[i].lerpTo(b.legs[i], t)]
      ..tail = [for (var i = 0; i < 4; i++) a.tail[i].lerpTo(b.tail[i], t)]
      ..ears = l(a.ears, b.ears)
      ..eyes = t < 0.5 ? a.eyes : b.eyes
      ..mouth = t < 0.5 ? a.mouth : b.mouth
      ..tears = l(a.tears, b.tears)
      ..tearPhase = l(a.tearPhase, b.tearPhase)
      ..breathe = l(a.breathe, b.breathe);
  }

  /// The centre of a paw on the ground: its 10 px and its 5 px outline end
  /// one pixel above the ground line (318).
  static const double feet = 302;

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

  /// The body: slender, from the rump to the chest, round at the belly.
  RigPoint rump = (110, 236, 0);
  double rumpR = 36;
  RigPoint chest = (178, 232, 0);
  double chestR = 36;
  RigPoint belly = (144, 242, 0);
  double bellyR = 32;

  RigHead head = (c: (220, 160, 0), r: 50, yaw: 0, pitch: 0);

  /// Far front, far hind, near front, near hind: by pairs, each far leg
  /// just beside its near one, with a clear gap between the hind and front
  /// pairs.
  List<RigLeg> legs = [
    (hip: (170, 254, -12), foot: (168, feet, -12), bend: 0),
    (hip: (120, 254, -12), foot: (118, feet, -12), bend: 0),
    (hip: (182, 256, 12), foot: (182, feet, 12), bend: 0),
    (hip: (104, 256, 12), foot: (104, feet, 12), bend: 0),
  ];

  /// The tail's spine, a cubic Bézier: its root on the rump, two handles
  /// and its tip.
  List<RigPoint> tail = [
    (80, 222, 0),
    (42, 198, 0),
    (40, 112, 0),
    (80, 120, 0),
  ];

  /// 0 the ears up, 1 flat back (sad).
  double ears = 0;

  KittenSheetEyes eyes = KittenSheetEyes.open;
  KittenSheetMouth mouth = KittenSheetMouth.smile;

  /// 0 no tears, 1 crying; where the drops are in their bob (0 to 1).
  double tears = 0;
  double tearPhase = 0;

  /// The breath of the sleeping kitten, −1 to 1.
  double breathe = 0;

  /// How much of its ball of yarn is out (0 none, 1 all), where it is
  /// along the ground and how far it has rolled round.
  double yarn = 0;
  double yarnAt = 266;
  double yarnSpin = 0;

  RigHead _headAt(RigPoint c) =>
      (c: c, r: head.r, yaw: head.yaw, pitch: head.pitch);

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
