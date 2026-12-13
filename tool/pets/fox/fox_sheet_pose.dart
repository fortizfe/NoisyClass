import 'dart:math' as math;

import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_point.dart';
import 'fox_sheet_eyes.dart';
import 'fox_sheet_leg.dart';
import 'fox_sheet_mouth.dart';

/// The Little fox's pose in one frame of its sheet: where each part of its
/// rig is, in its own frame (cell pixels, facing right, see [RigPoint]),
/// and how much it is turned. It depends only on the state and the frame
/// ([FoxSheetPose.of]): no clock, no random.
class FoxSheetPose {
  /// Standing still in profile, as in `idle`: the pose the once rows start
  /// from.
  new standing();

  /// Sitting up, as in `trick-sit-wag`.
  factory sitting() => FoxSheetPose.standing()
    ..rump = (120, 276, 0)
    ..chest = (166, 224, 0)
    ..chestR = 31
    ..head = (c: (198, 150, 0), r: 50, yaw: 0, pitch: 0)
    ..legs = [
      _leg((166, 236, -13), (170, feet, -13), 34, 35, hind: false),
      _leg((134, 282, -15), (162, feet, -15), 14, 18, hind: true),
      _leg((176, 236, 13), (182, feet, 13), 34, 35, hind: false),
      _leg((124, 282, 15), (154, feet, 15), 14, 18, hind: true),
    ]
    ..tail = [(94, 284, -6), (58, 288, -6), (38, 280, -6), (48, 238, -6)];

  /// Sitting and crying, the head low and the ears back, as on the first
  /// frame of `sad`.
  factory sad() => FoxSheetPose.sitting()
    ..head = (c: (194, 164, 0), r: 50, yaw: 0, pitch: 0.18)
    ..earDroop = 1
    ..eyes = FoxSheetEyes.sad
    ..mouth = FoxSheetMouth.sad
    ..tears = 1;

  /// Lying curled up asleep, the chin down and the tail round its front,
  /// as on the first frame of `sleep`.
  factory curled() => FoxSheetPose.standing()
    ..rump = (130, 282, 0)
    ..rumpR = 29
    ..chest = (172, 284, 0)
    ..chestR = 27
    ..head = (c: (222, 264, 10), r: 46, yaw: 0, pitch: 0.2)
    ..earDroop = 0.5
    ..legs = [
      _leg((180, 292, -13), (204, feet, -13), 14, 14, hind: false),
      _leg((136, 294, -13), (160, feet, -13), 14, 14, hind: true),
      _leg((186, 292, 13), (210, feet, 13), 14, 14, hind: false),
      _leg((128, 294, 13), (154, feet, 13), 14, 14, hind: true),
    ]
    ..tail = [(100, 276, -6), (44, 292, 16), (110, 290, 50), (196, 286, 42)]
    ..fluff = 0.74
    ..eyes = FoxSheetEyes.closed
    ..mouth = FoxSheetMouth.none;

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
        // Crying, with a soft sob (±2 px): the feet and the rump stay down.
        final sob = 2 * math.sin(2 * _tau * t);
        final p = FoxSheetPose.sad()..tearPhase = t;
        return p
          ..chest += (0, sob, 0)
          ..head = (
            c: p.head.c + (0, sob, 0),
            r: p.head.r,
            yaw: p.head.yaw,
            pitch: p.head.pitch,
          );
      case 'sleep-enter':
        return FoxSheetPose._blend(
          FoxSheetPose.standing(),
          FoxSheetPose.curled(),
          _ease(u),
        );
      case 'sleep':
        return FoxSheetPose.curled()..breathe = math.sin(_tau * t);
      case 'trick-wave':
        // The gentle trick: the near front paw comes up and forward from
        // the shoulder and waves three times; no hop, no turn.
        final p = FoxSheetPose.standing();
        if (ends) return p;
        final up = math.sin(math.pi * u);
        final k = math.min(1, up * 1.6).toDouble();
        final angle = math.pi / 2 + (-0.95 - math.pi / 2) * k;
        final wave = angle + 0.3 * k * math.sin(3 * _tau * u);
        final leg = p.legs[2];
        final (hx, hy, hz) = leg.hip;
        p.legs[2] = leg.withPaw((
          hx + 44 * math.cos(wave),
          hy + 44 * math.sin(wave),
          hz + 4 * k,
        ));
        return p
          ..mouth = FoxSheetMouth.open
          ..head = (c: p.head.c, r: p.head.r, yaw: 0, pitch: -0.08 * up);
      case 'trick-spin':
        // A whole turn on the spot, trotting, through every view.
        if (ends) return FoxSheetPose.standing();
        return FoxSheetPose._trot(2 * u)..yaw = _tau * u;
      case 'trick-sit-wag':
        // Sits, wags its tail four times, stands up.
        final s = u < 0.2
            ? _ease(u / 0.2)
            : u > 0.8
            ? _ease((1 - u) / 0.2)
            : 1.0;
        final happy = FoxSheetPose.sitting()..mouth = FoxSheetMouth.open;
        final p = FoxSheetPose._blend(FoxSheetPose.standing(), happy, s);
        final w = s * math.sin(4 * _tau * u);
        p.tail[3] += (16 * w, -8 * w, 0);
        p.tail[2] += (7 * w, 0, 0);
        return p;
      case 'trick-chase-tail':
        // Turns its head back to its tail, which swings forward on its near
        // side, and goes round twice after it.
        if (ends) return FoxSheetPose.standing();
        final k = math.sin(math.pi * u);
        final p = FoxSheetPose._trot(3 * u)..yaw = 2 * _tau * u;
        p
          ..head = (
            c: p.head.c.lerpTo((178, 196, 44), k),
            r: p.head.r,
            yaw: 2.3 * k,
            pitch: 0.25 * k,
          )
          ..tail[1] = p.tail[1].lerpTo((70, 236, 30), k)
          ..tail[2] = p.tail[2].lerpTo((86, 214, 60), k)
          ..tail[3] = p.tail[3].lerpTo((124, 214, 74), k);
        return p;
    }
    throw ArgumentError.value(state, 'state', 'not a state of the fox');
  }

  /// The trot at phase [t] (one stride is 1): the legs move in diagonal
  /// pairs, a lifted paw swinging forward, the other pair on the ground.
  factory _trot(double t) {
    final ph = _tau * t;
    final a = math.max(0, math.sin(ph)).toDouble();
    final b = math.max(0, -math.sin(ph)).toDouble();
    final swing = 10 * math.cos(ph);
    final bob = 4 * math.sin(ph).abs();
    final p = FoxSheetPose.standing();
    FoxSheetLeg step(FoxSheetLeg leg, double lift, double dx) =>
        leg.moved(hip: (0, -bob, 0), paw: (dx, -12 * lift, 0));
    // Front near and hind far together, then front far and hind near.
    p.legs = [
      step(p.legs[0], b, swing),
      step(p.legs[1], a, -swing),
      step(p.legs[2], a, -swing),
      step(p.legs[3], b, swing),
    ];
    p
      ..rump += (0, -bob, 0)
      ..chest += (0, -bob, 0)
      ..head = (
        c: p.head.c + (0, -bob, 0),
        r: p.head.r,
        yaw: 0,
        pitch: 0.03 * math.sin(ph),
      )
      ..mouth = FoxSheetMouth.open;
    p.tail[3] += (0, 6 * math.sin(ph), 0);
    p.tail[2] += (0, 3 * math.sin(ph), 0);
    return p;
  }

  /// Linear blend from [a] to [b]; eyes and mouth switch halfway.
  factory _blend(FoxSheetPose a, FoxSheetPose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return FoxSheetPose.standing()
      ..yaw = l(a.yaw, b.yaw)
      ..rump = a.rump.lerpTo(b.rump, t)
      ..rumpR = l(a.rumpR, b.rumpR)
      ..chest = a.chest.lerpTo(b.chest, t)
      ..chestR = l(a.chestR, b.chestR)
      ..head = a.head.lerpTo(b.head, t)
      ..earDroop = l(a.earDroop, b.earDroop)
      ..legs = [for (var i = 0; i < 4; i++) a.legs[i].lerpTo(b.legs[i], t)]
      ..tail = [for (var i = 0; i < 4; i++) a.tail[i].lerpTo(b.tail[i], t)]
      ..fluff = l(a.fluff, b.fluff)
      ..eyes = t < 0.5 ? a.eyes : b.eyes
      ..mouth = t < 0.5 ? a.mouth : b.mouth
      ..tears = l(a.tears, b.tears)
      ..tearPhase = l(a.tearPhase, b.tearPhase)
      ..breathe = l(a.breathe, b.breathe);
  }

  /// The centre of a paw on the ground: its 9 px and its 5 px outline end
  /// one pixel above the ground line (318).
  static const double feet = 303;

  static const double _tau = 2 * math.pi;

  /// Turned round the middle of the cell: 0 facing right, π/2 facing the
  /// viewer.
  double yaw = 0;

  /// The body: a capsule from the rump to the chest.
  RigPoint rump = (114, 250, 0);
  double rumpR = 34;
  RigPoint chest = (180, 246, 0);
  double chestR = 36;

  RigHead head = (c: (214, 170, 0), r: 50, yaw: 0, pitch: 0);

  /// 0 ears up, 1 ears laid back.
  double earDroop = 0;

  /// Front far, hind far, front near, hind near. The far legs sit a little
  /// apart from the near ones, so both show in profile.
  List<FoxSheetLeg> legs = [
    _leg((172, 262, -13), (175, feet, -13), 24, 24, hind: false),
    _leg((128, 262, -13), (127, feet, -13), 22, 24, hind: true),
    _leg((186, 262, 13), (189, feet, 13), 24, 24, hind: false),
    _leg((114, 262, 13), (112, feet, 13), 22, 24, hind: true),
  ];

  /// The tail's spine: a cubic Bézier from its root on the rump, and how
  /// bushy it is (1 standing).
  List<RigPoint> tail = [
    (92, 244, -6),
    (52, 240, -6),
    (34, 196, -6),
    (48, 142, -6),
  ];
  double fluff = 1;

  FoxSheetEyes eyes = FoxSheetEyes.open;
  FoxSheetMouth mouth = FoxSheetMouth.smile;

  /// 0 no tears, 1 crying; where the drops are in their bob (0 to 1).
  double tears = 0;
  double tearPhase = 0;

  /// The breath of the sleeping fox, −1 to 1.
  double breathe = 0;

  static FoxSheetLeg _leg(
    RigPoint hip,
    RigPoint paw,
    double l1,
    double l2, {
    required bool hind,
  }) => (hip: hip, paw: paw, l1: l1, l2: l2, hind: hind);

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
