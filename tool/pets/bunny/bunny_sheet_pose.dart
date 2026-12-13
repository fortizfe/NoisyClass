import 'dart:math' as math;

import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_point.dart';
import 'bunny_sheet_eyes.dart';
import 'bunny_sheet_front_leg.dart';
import 'bunny_sheet_hind_leg.dart';
import 'bunny_sheet_mouth.dart';

/// The Little bunny's pose in one frame of its sheet: where each part of
/// its rig is, in its own frame (cell pixels, facing right, see
/// [RigPoint]), how much it is turned and how high it leaps. It depends
/// only on the state and the frame ([BunnySheetPose.of]): no clock, no
/// random.
class BunnySheetPose {
  /// Standing still in profile, as in `idle`: the pose the once rows start
  /// from.
  new standing();

  /// Sitting up on its haunches, as while washing its face.
  factory sittingUp() => BunnySheetPose.standing()
    ..rump = (124, 266, 0)
    ..chest = (150, 214, 0)
    ..head = (c: (176, 150, 0), r: 48, yaw: 0, pitch: 0.06)
    ..front = [
      (shoulder: (156, 228, -11), paw: (172, 252, -11)),
      (shoulder: (166, 226, 11), paw: (182, 250, 11)),
    ]
    ..hind = [
      (
        thigh: (128, 280, -15),
        thighR: 24,
        heel: (110, heel, -15),
        toe: (160, feet, -15),
      ),
      (
        thigh: (118, 282, 15),
        thighR: 25,
        heel: (96, heel, 15),
        toe: (146, feet, 15),
      ),
    ]
    ..tail = (80, 284, 4);

  /// Hunched and crying, its ears laid on its back, as on the first frame
  /// of `sad`.
  factory sad() => BunnySheetPose.standing()
    ..rump = (122, 264, 0)
    ..chest = (172, 274, 0)
    ..chestR = 29
    ..head = (c: (198, 200, 0), r: 48, yaw: 0, pitch: 0.14)
    ..front = [
      (shoulder: (166, 276, -11), paw: (174, feet, -11)),
      (shoulder: (178, 276, 11), paw: (188, feet, 11)),
    ]
    ..droop = 1
    ..eyes = BunnySheetEyes.sad
    ..mouth = BunnySheetMouth.sad
    ..tears = 1;

  /// Lying like a loaf asleep, its ears on its back, as on the first frame
  /// of `sleep`.
  factory curled() => BunnySheetPose.standing()
    ..rump = (124, 271, 0)
    ..rumpR = 40
    ..chest = (180, 281, 0)
    ..chestR = 27
    ..head = (c: (220, 263, 0), r: 46, yaw: 0, pitch: 0.12)
    ..front = [
      (shoulder: (190, 288, -11), paw: (206, feet, -11)),
      (shoulder: (196, 288, 11), paw: (214, feet, 11)),
    ]
    ..hind = [
      (
        thigh: (128, 282, -15),
        thighR: 22,
        heel: (112, heel, -15),
        toe: (152, feet, -15),
      ),
      (
        thigh: (118, 284, 15),
        thighR: 23,
        heel: (98, heel, 15),
        toe: (140, feet, 15),
      ),
    ]
    ..tail = (82, 258, 4)
    ..droop = 1.08
    ..eyes = BunnySheetEyes.closed
    ..mouth = BunnySheetMouth.none;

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
        // Two hops a loop, four frames each.
        return BunnySheetPose._hop(frame % 4);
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
        // Crying, with a soft sob (±2 px): the feet and the rump stay down.
        final sob = 2 * math.sin(2 * _tau * t);
        final p = BunnySheetPose.sad()..tearPhase = t;
        return p
          ..chest += (0, sob, 0)
          ..head = p._headAt(p.head.c + (0, sob, 0));
      case 'sleep-enter':
        return BunnySheetPose._blend(
          BunnySheetPose.standing(),
          BunnySheetPose.curled(),
          _ease(u),
        );
      case 'sleep':
        return BunnySheetPose.curled()..breathe = math.sin(_tau * t);
      case 'trick-wave':
        // The gentle trick: the near front paw comes up and forward from
        // the shoulder and waves three times; no hop, no turn.
        final p = BunnySheetPose.standing();
        if (ends) return p;
        final up = math.sin(math.pi * u);
        final k = math.min(1, up * 1.6).toDouble();
        final angle = math.pi / 2 + (-0.9 - math.pi / 2) * k;
        final wave = angle + 0.35 * k * math.sin(3 * _tau * u);
        final (sx, sy, sz) = p.front[1].shoulder;
        p.front[1] = (
          shoulder: p.front[1].shoulder,
          paw: (sx + 40 * math.cos(wave), sy + 40 * math.sin(wave), sz + 4 * k),
        );
        return p
          ..mouth = BunnySheetMouth.open
          ..head = p._headPitched(-0.06 * up);
      case 'trick-binky':
        // Crouches, leaps happily with a whole turn in the air, kicking,
        // lands crouched and stands: every view of the turn is drawn.
        if (ends) return BunnySheetPose.standing();
        if (frame == 1 || frame == frames - 2) {
          return BunnySheetPose.standing()
            .._torso(6, 0.04)
            ..earNear = -0.1
            ..earFar = -0.1;
        }
        const lift = <double>[8, 16, 20, 20, 16, 8];
        final k = (frame - 2) / 5;
        final p = BunnySheetPose.standing()
          .._torso(0, -0.14 + 0.2 * math.sin(_tau * k));
        p
          ..front = [
            for (final l in p.front)
              (shoulder: l.shoulder, paw: l.shoulder + (12, 22, 0)),
          ]
          ..hind = [
            for (final l in p.hind)
              (
                thigh: l.thigh,
                thighR: l.thighR,
                heel: l.thigh + (-24, 14, 0),
                toe: l.thigh + (-52, 4, 0),
              ),
          ]
          ..lift = lift[frame - 2]
          ..yaw = _tau * k
          ..eyes = BunnySheetEyes.happy
          ..mouth = BunnySheetMouth.open
          ..earNear = -0.3
          ..earFar = -0.36;
        return p;
      case 'trick-face-wash':
        // Sits up on its haunches, rubs its face twice with both front
        // paws, sits down.
        const up = <double>[0, 0.5, 1, 1, 1, 1, 1, 1, 1, 1, 0.5, 0];
        final s = up[frame];
        final p = BunnySheetPose._blend(
          BunnySheetPose.standing(),
          BunnySheetPose.sittingUp(),
          _ease(s),
        );
        if (s == 1) {
          final a = _tau * 2 * (frame - 2) / 8;
          p.head = p._headPitched(0.2);
          RigPoint rub(RigPoint local, double phase) =>
              p.head.point(local) +
              (5 * math.cos(a + phase), 6 * math.sin(a + phase), 0);
          p.front = [
            (
              shoulder: p.front[0].shoulder,
              paw: rub((0.72, 0.62, -0.35), math.pi),
            ),
            (shoulder: p.front[1].shoulder, paw: rub((0.6, 0.7, 0.35), 0)),
          ];
        }
        return p
          ..eyes = s > 0.6 ? BunnySheetEyes.happy : BunnySheetEyes.open
          ..mouth = BunnySheetMouth.smile;
      case 'trick-ears-nose':
        // Wiggles its ears in turn and twitches its nose (the whiskers
        // follow it).
        final k = ends ? 0.0 : 1.0;
        final p = BunnySheetPose.standing()
          ..earNear = k * 0.3 * math.sin(2 * _tau * u)
          ..earFar = k * 0.3 * math.sin(2 * _tau * u + math.pi)
          ..nose = 1 + k * 0.28 * math.sin(3 * _tau * u).abs()
          ..whiskers = k * 0.14 * math.sin(3 * _tau * u);
        return p..head = p._headPitched(k * 0.05 * math.sin(_tau * u));
    }
    throw ArgumentError.value(state, 'state', 'not a state of the bunny');
  }

  /// One of the four keyframes of a hop. Every one keeps a foot on the
  /// ground, as a looping row must: gathered, pushing off, stretched long
  /// and gathering the hind feet forward in the air.
  factory _hop(int step) {
    final p = BunnySheetPose.standing()..mouth = BunnySheetMouth.open;
    BunnySheetHindLeg foot(BunnySheetHindLeg l, RigPoint heel, RigPoint toe) =>
        (thigh: l.thigh, thighR: l.thighR, heel: heel, toe: toe);
    BunnySheetFrontLeg paw(BunnySheetFrontLeg l, RigPoint paw) =>
        (shoulder: l.shoulder, paw: paw);
    switch (step) {
      case 0:
        return p
          .._torso(3, 0)
          ..earNear = -0.05
          ..earFar = -0.05;
      case 1:
        p._torso(-9, -0.16);
        return p
          ..hind = [
            foot(p.hind[0], (100, 288, -15), (118, feet, -15)),
            foot(p.hind[1], (88, 288, 15), (104, feet, 15)),
          ]
          ..front = [
            paw(p.front[0], (202, 288, -11)),
            paw(p.front[1], (212, 282, 11)),
          ]
          ..earNear = -0.16
          ..earFar = -0.2;
      case 2:
        p
          .._torso(-6, 0.04)
          ..chest += (8, 0, 0)
          ..head = p._headAt(p.head.c + (8, 0, 0));
        return p
          ..hind = [
            foot(p.hind[0], (88, 292, -15), (104, feet, -15)),
            foot(p.hind[1], (76, 292, 15), (90, feet, 15)),
          ]
          ..front = [
            (shoulder: p.front[0].shoulder + (8, 0, 0), paw: (202, feet, -11)),
            (shoulder: p.front[1].shoulder + (8, 0, 0), paw: (214, feet, 11)),
          ]
          ..earNear = -0.26
          ..earFar = -0.3;
      default:
        p._torso(-4, 0.13);
        return p
          ..hind = [
            foot(p.hind[0], (122, 290, -15), (164, 294, -15)),
            foot(p.hind[1], (110, 290, 15), (150, 294, 15)),
          ]
          ..front = [
            paw(p.front[0], (188, feet, -11)),
            paw(p.front[1], (200, feet, 11)),
          ]
          ..earNear = -0.1
          ..earFar = -0.12;
    }
  }

  /// Linear blend from [a] to [b]; eyes and mouth switch halfway.
  factory _blend(BunnySheetPose a, BunnySheetPose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return BunnySheetPose.standing()
      ..yaw = l(a.yaw, b.yaw)
      ..lift = l(a.lift, b.lift)
      ..rump = a.rump.lerpTo(b.rump, t)
      ..rumpR = l(a.rumpR, b.rumpR)
      ..chest = a.chest.lerpTo(b.chest, t)
      ..chestR = l(a.chestR, b.chestR)
      ..head = a.head.lerpTo(b.head, t)
      ..droop = l(a.droop, b.droop)
      ..earNear = l(a.earNear, b.earNear)
      ..earFar = l(a.earFar, b.earFar)
      ..front = [for (var i = 0; i < 2; i++) a.front[i].lerpTo(b.front[i], t)]
      ..hind = [for (var i = 0; i < 2; i++) a.hind[i].lerpTo(b.hind[i], t)]
      ..tail = a.tail.lerpTo(b.tail, t)
      ..eyes = t < 0.5 ? a.eyes : b.eyes
      ..mouth = t < 0.5 ? a.mouth : b.mouth
      ..tears = l(a.tears, b.tears)
      ..tearPhase = l(a.tearPhase, b.tearPhase)
      ..breathe = l(a.breathe, b.breathe)
      ..nose = l(a.nose, b.nose)
      ..whiskers = l(a.whiskers, b.whiskers);
  }

  /// The centre of a paw or toe on the ground: its 8 px and its 5 px
  /// outline end one pixel above the ground line (318).
  static const double feet = 304;

  /// The centre of a heel on the ground (9 px).
  static const double heel = 303;

  static const double _tau = 2 * math.pi;

  /// Turned round the middle of the cell: 0 facing right, π/2 facing the
  /// viewer.
  double yaw = 0;

  /// How high the whole bunny leaps off the ground, in pixels.
  double lift = 0;

  /// The body: a capsule from the big rump to the chest.
  RigPoint rump = (120, 260, 0);
  double rumpR = 42;
  RigPoint chest = (174, 268, 0);
  double chestR = 30;

  RigHead head = (c: (204, 180, 0), r: 48, yaw: 0, pitch: 0);

  /// 0 ears up, 1 ears laid on its back.
  double droop = 0;

  /// How far each ear turns round its base (negative: back).
  double earNear = 0;
  double earFar = 0;

  /// Far, near. The far legs sit a little apart from the near ones, so
  /// both show in profile.
  List<BunnySheetFrontLeg> front = [
    (shoulder: (170, 272, -11), paw: (180, feet, -11)),
    (shoulder: (182, 272, 11), paw: (194, feet, 11)),
  ];
  List<BunnySheetHindLeg> hind = [
    (
      thigh: (126, 270, -15),
      thighR: 24,
      heel: (114, heel, -15),
      toe: (156, feet, -15),
    ),
    (
      thigh: (114, 272, 15),
      thighR: 25,
      heel: (96, heel, 15),
      toe: (140, feet, 15),
    ),
  ];

  /// The cotton tail's centre.
  RigPoint tail = (74, 240, 4);

  BunnySheetEyes eyes = BunnySheetEyes.open;
  BunnySheetMouth mouth = BunnySheetMouth.smile;

  /// 0 no tears, 1 crying; where the drops are in their bob (0 to 1).
  double tears = 0;
  double tearPhase = 0;

  /// The breath of the sleeping bunny, −1 to 1.
  double breathe = 0;

  /// The nose's size (1 at rest) and the whiskers' turn, in radians.
  double nose = 1;
  double whiskers = 0;

  /// Turns the torso, and all that hangs from it, [angle] radians round
  /// the rump (positive: the nose down), then moves it [dy] down.
  void _torso(double dy, double angle) {
    final (ox, oy, _) = rump;
    final c = math.cos(angle);
    final s = math.sin(angle);
    RigPoint turn(RigPoint q) {
      final dx = q.$1 - ox;
      final dyy = q.$2 - oy;
      return (ox + dx * c - dyy * s, oy + dx * s + dyy * c + dy, q.$3);
    }

    rump = turn(rump);
    chest = turn(chest);
    tail = turn(tail);
    head = (
      c: turn(head.c),
      r: head.r,
      yaw: head.yaw,
      pitch: head.pitch + angle * 0.6,
    );
    front = [for (final l in front) (shoulder: turn(l.shoulder), paw: l.paw)];
    hind = [
      for (final l in hind)
        (thigh: turn(l.thigh), thighR: l.thighR, heel: l.heel, toe: l.toe),
    ];
  }

  RigHead _headAt(RigPoint c) =>
      (c: c, r: head.r, yaw: head.yaw, pitch: head.pitch);

  RigHead _headPitched(double pitch) =>
      (c: head.c, r: head.r, yaw: head.yaw, pitch: pitch);

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
