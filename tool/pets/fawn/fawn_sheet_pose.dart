import 'dart:math' as math;

import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_leg.dart';
import '../../pet_sheet/rig/rig_point.dart';
import 'fawn_sheet_eyes.dart';
import 'fawn_sheet_mouth.dart';

/// The Little fawn's pose in one frame of its sheet: where each part of its
/// rig is, in its own frame (cell pixels, facing right, see [RigPoint]). It
/// depends only on the state and the frame ([FawnSheetPose.of]): no clock,
/// no random.
class FawnSheetPose {
  /// Standing still in profile, happy: its ears perked up and back, its
  /// chin a little up and its tail raised, as in `idle`: the pose the once
  /// rows start from.
  new standing();

  /// Head down and hunched, its ears and the tip of its hat drooping,
  /// crying, as on the first frame of `sad`.
  factory sad() => FawnSheetPose.standing()
    ..head = (c: (214, 156, 0), r: 46, yaw: 0, pitch: 0.28)
    ..chest = (178, 216, 0)
    ..tail = [(86, 202, 0), (80, 216, 0)]
    ..ears = 1
    ..eyes = FawnSheetEyes.sad
    ..mouth = FawnSheetMouth.sad
    ..tears = 1
    ..tassel = 0.6;

  /// Lying down asleep, its legs folded under and its head low in front,
  /// as on the first frame of `sleep`.
  factory lying() => FawnSheetPose.standing()
    ..rump = (118, 276, 0)
    ..rumpR = 32
    ..chest = (176, 278, 0)
    ..chestR = 30
    ..belly = (146, 282, 0)
    ..bellyR = 28
    ..head = (c: (226, 240, 0), r: 46, yaw: 0, pitch: 0.12)
    ..legs = [
      (hip: (168, 294, -10), foot: (198, feet, -10), bend: 0),
      (hip: (122, 294, -10), foot: (144, feet, -10), bend: 0),
      (hip: (178, 294, 10), foot: (210, feet, 10), bend: 0),
      (hip: (108, 294, 10), foot: (134, feet, 10), bend: 0),
    ]
    ..tail = [(90, 262, 0), (80, 254, 0)]
    ..ears = 0.5
    ..eyes = FawnSheetEyes.closed
    ..mouth = FawnSheetMouth.none
    ..tassel = 0.4;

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
        return FawnSheetPose._trot(t);
      case 'idle':
        return FawnSheetPose.standing()
          ..eyes = frame == 1 ? FawnSheetEyes.blink : FawnSheetEyes.open;
      case 'sad-enter':
        return FawnSheetPose._blend(
          FawnSheetPose.standing(),
          FawnSheetPose.sad(),
          _ease(u),
        );
      case 'sad':
        // Crying with its head low, a soft sob (±2 px): the hooves stay
        // down.
        final sob = 2 * math.sin(2 * _tau * t);
        final p = FawnSheetPose.sad()..tearPhase = t;
        return p
          ..chest += (0, sob, 0)
          ..head = p._headAt(p.head.c + (0, sob, 0), p.head.pitch);
      case 'sleep-enter':
        return FawnSheetPose._blend(
          FawnSheetPose.standing(),
          FawnSheetPose.lying(),
          _ease(u),
        );
      case 'sleep':
        return FawnSheetPose.lying()..breathe = math.sin(_tau * t);
      case 'trick-catch-snowflake':
        // The gentle trick: it raises its head slowly, a snowflake drifts
        // down to its tongue (frames 1–7) and it eats it with happy eyes;
        // no hop, no turn.
        final e = _ease(_ramp[frame]);
        final p = FawnSheetPose.standing();
        p
          ..head = p._headAt(p.head.c + (-4 * e, -4 * e, 0), -0.06 - 0.36 * e)
          ..flake = frame >= 1 && frame <= 7 ? (frame - 1) / 6 : -1
          ..tassel = -0.3 * e;
        if (frame >= 6 && frame <= 7) p.mouth = FawnSheetMouth.lick;
        if (frame == 8 || frame == 9) p.eyes = FawnSheetEyes.happy;
        return p;
      case 'trick-pronk':
        // Crouches (1–2), jumps in its place with all four legs stiff at
        // once (3–6), lands softly (7–8) and stands (9–11). It never turns.
        const crouches = <double>[
          0,
          0.6,
          1,
          0,
          0,
          0,
          0,
          0.8,
          0.5,
          0.25,
          0.1,
          0,
        ];
        const ups = <double>[0, 0, 0, 13, 23, 23, 13, 0, 0, 0, 0, 0];
        final crouch = crouches[frame];
        final up = ups[frame];
        final p = FawnSheetPose.standing().._shift((0, 12 * crouch - up, 0));
        p.legs = [
          for (final (i, l) in p.legs.indexed)
            (
              hip: l.hip,
              foot: up > 0 ? l.foot + (i.isOdd ? 10 : -8, -up + 4, 0) : l.foot,
              bend: (i.isOdd ? -1 : 1) * 10 * crouch,
            ),
        ];
        if (up == 0) return p;
        return p
          ..eyes = FawnSheetEyes.happy
          ..mouth = FawnSheetMouth.open
          ..ears = -0.4
          ..tassel = frame < 5 ? 0.8 : -0.8
          ..tail = [for (final (i, q) in p.tail.indexed) q + (0, -6.0 * i, 0)];
      case 'trick-shake-snow':
        // A little snow settles on its back and hat (1–3) and it shakes it
        // off from head to tail (4–9), its eyes shut. The snow is part of
        // the figure: no loose flakes.
        const snows = <double>[0, 0.4, 0.8, 1, 1, 0.8, 0.6, 0.4, 0.2, 0, 0, 0];
        final p = FawnSheetPose.standing()..snow = snows[frame];
        if (frame < 4 || frame > 9) return p;
        final w = frame.isOdd ? 1.0 : -1.0;
        return p
          ..head = p._headAt(p.head.c + (0, 3 * w, 0), -0.06 + 0.08 * w)
          ..chest += (0, -2 * w, 0)
          ..rump += (0, 2 * w, 0)
          ..ears = w > 0 ? 0.6 : -0.3
          ..tassel = 0.9 * w
          ..eyes = FawnSheetEyes.closed
          ..tail = [for (final (i, q) in p.tail.indexed) q + (4 * w * i, 0, 0)];
      case 'trick-jingle':
        // Nods its head up and down, and the pompom of its hat, with its
        // tiny bell, swings from side to side (no sound).
        final k = _ramp[frame];
        const nods = <double>[0, 0, 0, -1, 1, -1, 1, -1, 1, 0, 0, 0];
        final nod = k == 1 ? nods[frame] : 0.0;
        final p = FawnSheetPose.standing();
        p
          ..head = p._headAt(p.head.c + (0, 4 * nod, 0), -0.06 + 0.16 * nod)
          ..tassel = -0.9 * nod;
        if (k <= 0.5) return p;
        return p
          ..eyes = FawnSheetEyes.happy
          ..mouth = nod != 0 ? FawnSheetMouth.open : FawnSheetMouth.smile;
    }
    throw ArgumentError.value(state, 'state', 'not a state of the fawn');
  }

  /// The trot at [t] (0 to 1): diagonal pairs move together (near front
  /// with far hind, far front with near hind), springy, the tip of its hat
  /// swaying. A swing takes 0.42 of the stride, so every hoof shows in the
  /// air in three frames; the knee bends as the hoof lifts.
  factory _trot(double t) {
    final p = FawnSheetPose.standing();
    // When each leg (far front, far hind, near front, near hind) lifts.
    const start = <double>[0.5, 0, 0, 0.5];
    const swing = 0.42;
    final bob = 2.5 * math.sin(_tau * t).abs();
    p
      ..legs = [
        for (final (i, l) in p.legs.indexed)
          () {
            final s = (t - start[i] + 1) % 1;
            var lift = 0.0;
            double dx;
            if (s < swing) {
              final k = s / swing;
              dx = -12 + 24 * _ease(k);
              lift = 14 * math.sin(math.pi * k);
            } else {
              dx = 12 - 24 * (s - swing) / (1 - swing);
            }
            return (
              hip: l.hip,
              foot: l.foot + (dx, -lift, 0),
              bend: (i.isOdd ? -0.7 : 0.7) * lift,
            );
          }(),
      ]
      .._shift((0, -bob, 0))
      ..tassel = 0.35 * math.sin(_tau * t);
    return p;
  }

  /// Linear blend from [a] to [b]; eyes and mouth switch halfway.
  factory _blend(FawnSheetPose a, FawnSheetPose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return FawnSheetPose.standing()
      ..rump = a.rump.lerpTo(b.rump, t)
      ..rumpR = l(a.rumpR, b.rumpR)
      ..chest = a.chest.lerpTo(b.chest, t)
      ..chestR = l(a.chestR, b.chestR)
      ..belly = a.belly.lerpTo(b.belly, t)
      ..bellyR = l(a.bellyR, b.bellyR)
      ..head = a.head.lerpTo(b.head, t)
      ..legs = [for (var i = 0; i < 4; i++) a.legs[i].lerpTo(b.legs[i], t)]
      ..tail = [for (var i = 0; i < 2; i++) a.tail[i].lerpTo(b.tail[i], t)]
      ..ears = l(a.ears, b.ears)
      ..eyes = t < 0.5 ? a.eyes : b.eyes
      ..mouth = t < 0.5 ? a.mouth : b.mouth
      ..tears = l(a.tears, b.tears)
      ..tearPhase = l(a.tearPhase, b.tearPhase)
      ..breathe = l(a.breathe, b.breathe)
      ..tassel = l(a.tassel, b.tassel);
  }

  /// The centre of a hoof on the ground: its 8 px and its 5 px outline end
  /// one pixel above the ground line (318).
  static const double feet = 304;

  static const double _tau = 2 * math.pi;

  /// In and out of a trick, frame by frame (12 frames).
  static const List<double> _ramp = [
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
  RigPoint rump = (112, 214, 0);
  double rumpR = 32;
  RigPoint chest = (180, 210, 0);
  double chestR = 33;
  RigPoint belly = (146, 222, 0);
  double bellyR = 28;

  /// Its chin a little up: a happy fawn.
  RigHead head = (c: (224, 130, 0), r: 46, yaw: 0, pitch: -0.06);

  /// Far front, far hind, near front, near hind: by pairs, each far leg
  /// just beside its near one, with a clear gap between the hind and front
  /// pairs.
  List<RigLeg> legs = [
    (hip: (170, 232, -10), foot: (170, feet, -10), bend: 0),
    (hip: (122, 232, -10), foot: (122, feet, -10), bend: 0),
    (hip: (184, 234, 10), foot: (184, feet, 10), bend: 0),
    (hip: (106, 234, 10), foot: (106, feet, 10), bend: 0),
  ];

  /// The short tail, from its root on the rump to its tip.
  List<RigPoint> tail = [(86, 196, 0), (74, 182, 0)];

  /// 0 the ears perked up and back, 1 drooping (sad), below 0 flicked up.
  double ears = 0;

  FawnSheetEyes eyes = FawnSheetEyes.open;
  FawnSheetMouth mouth = FawnSheetMouth.smile;

  /// 0 no tears, 1 crying; where the drop is in its bob (0 to 1).
  double tears = 0;
  double tearPhase = 0;

  /// The breath of the sleeping fawn, −1 to 1.
  double breathe = 0;

  /// The swing of the tip of its hat, −1 forward to 1 back.
  double tassel = 0;

  /// How much snow has settled on it (0 none, 1 all).
  double snow = 0;

  /// Where the snowflake it catches is on its way down, 0 high above its
  /// muzzle to 1 at its tongue; below 0, no snowflake.
  double flake = -1;

  RigHead _headAt(RigPoint c, double pitch) =>
      (c: c, r: head.r, yaw: head.yaw, pitch: pitch);

  /// Moves the body, the head, the tail and the hips by [d]; the hooves
  /// stay where they are.
  void _shift(RigPoint d) {
    rump += d;
    chest += d;
    belly += d;
    head = _headAt(head.c + d, head.pitch);
    tail = [for (final q in tail) q + d];
    legs = [for (final l in legs) (hip: l.hip + d, foot: l.foot, bend: l.bend)];
  }

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
