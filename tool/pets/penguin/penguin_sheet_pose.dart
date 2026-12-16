import 'dart:math' as math;

import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_point.dart';
import 'penguin_sheet_eyes.dart';

/// A flipper of the Little penguin: its shoulder, how far it swings
/// forward from hanging down (`swing`, radians; negative is back) and how
/// far it opens out from the body (`open`, radians).
typedef PenguinFlipper = ({RigPoint sh, double swing, double open});

/// A leg of the Little penguin: its hip inside the body, its heel and how
/// far its foot's toes point down (`toe`, radians; negative is up).
typedef PenguinFoot = ({RigPoint hip, RigPoint heel, double toe});

/// The little fish of `trick-fish`: in its beak when `at` is null, else
/// up in the air at `at`; `angle` turns it (null: along the beak).
typedef PenguinFish = ({RigPoint? at, double? angle});

/// The Little penguin's pose in one frame of its sheet (plan 021, HU-01):
/// where each part of its rig is, in its own frame (cell pixels, facing
/// right, see [RigPoint]). It depends only on the state and the frame
/// ([PenguinSheetPose.of]): no clock, no random.
class PenguinSheetPose {
  /// Standing in profile, cheerful: its chin a little up, its beak a
  /// little open in a smile and its flippers a little out, as in `idle`:
  /// the pose the once rows start from.
  new standing();

  /// Head down, beak shut, flippers hugging its belly, crying, as on the
  /// first frame of `sad`.
  factory sad() => PenguinSheetPose.standing()
    ..head = (c: (174, 134, 0), r: 54, yaw: 0, pitch: 0.3)
    ..chest = (160, 190, 0)
    ..flips = [
      for (final f in PenguinSheetPose.standing().flips)
        (sh: f.sh + (0, 6, 0), swing: 0.12, open: 0),
    ]
    ..eyes = PenguinSheetEyes.sad
    ..tears = 1
    ..beak = 0;

  /// Asleep, sitting down on its belly, its feet out in front and its head
  /// tucked, as on the first frame of `sleep`.
  factory sitting() {
    final p = PenguinSheetPose.standing().._move((0, 16, 0));
    return p
      ..head = (c: (176, 146, 0), r: 54, yaw: 0, pitch: 0.34)
      ..flips = [for (final f in p.flips) (sh: f.sh, swing: -0.05, open: 0)]
      ..feet = [
        (hip: p.feet[0].hip, heel: (160, footY, -1), toe: -0.25),
        (hip: p.feet[1].hip, heel: (174, footY, 1), toe: -0.25),
      ]
      ..eyes = PenguinSheetEyes.closed
      ..beak = 0;
  }

  /// Frame [frame] of the [frames] of [state].
  ///
  /// Loop rows take `t = frame / frames`, a whole period without repeating
  /// the first frame. Once rows start standing; tricks end standing, and
  /// `sad-enter` and `sleep-enter` end on the first frame of `sad` and
  /// `sleep`.
  factory of(String state, int frame, int frames) {
    final t = frame / frames;
    final u = frames > 1 ? frame / (frames - 1) : 0.0;
    switch (state) {
      case 'walk':
        return PenguinSheetPose._waddle(t);
      case 'idle':
        return PenguinSheetPose.standing()
          ..eyes = frame == 1 ? PenguinSheetEyes.blink : PenguinSheetEyes.open;
      case 'sad-enter':
        return PenguinSheetPose._blend(
          PenguinSheetPose.standing(),
          PenguinSheetPose.sad(),
          _ease(u),
        );
      case 'sad':
        // Crying with its head low, a soft sob (±2 px): the feet stay down.
        final sob = 2 * math.sin(2 * _tau * t);
        final p = PenguinSheetPose.sad()..tearPhase = t;
        return p
          ..chest += (0, sob, 0)
          ..head = p._headAt(p.head.c + (0, sob, 0), p.head.pitch)
          ..flips = [
            for (final f in p.flips)
              (sh: f.sh + (0, sob, 0), swing: f.swing, open: f.open),
          ];
      case 'sleep-enter':
        return PenguinSheetPose._blend(
          PenguinSheetPose.standing(),
          PenguinSheetPose.sitting(),
          _ease(u),
        );
      case 'sleep':
        return PenguinSheetPose.sitting()..breathe = math.sin(_tau * t);
      case 'trick-wave':
        return PenguinSheetPose._wave(frame);
      case 'trick-belly-slide':
        return PenguinSheetPose._bellySlide(frame);
      case 'trick-flap':
        return PenguinSheetPose._flap(frame);
      case 'trick-fish':
        return PenguinSheetPose._fish(frame);
    }
    throw ArgumentError.value(state, 'state', 'not a row of the penguin');
  }

  /// The waddle: short steps, one foot then the other, each in the air for
  /// three frames with its toes down; the body rocks forward and back and
  /// bobs, the flippers a little out.
  factory _waddle(double t) {
    final p = PenguinSheetPose.standing();
    const start = [0.5, 0.0];
    const swing = 0.45;
    p.feet = [
      for (final (i, f) in p.feet.indexed)
        () {
          final s = (t - start[i] + 1) % 1;
          if (s >= swing) {
            final dx = _lerp(7, -7, (s - swing) / (1 - swing));
            return (hip: f.hip, heel: f.heel + (dx, 0, 0), toe: 0.0);
          }
          final k = s / swing;
          final lift = 10 * math.sin(math.pi * k);
          return (
            hip: f.hip,
            heel: f.heel + (_lerp(-7, 7, _ease(k)), -lift, 0),
            toe: 0.3 * math.sin(math.pi * k),
          );
        }(),
    ];
    final bob = math.sin(_tau * t).abs();
    p
      .._lean(0.05 * math.sin(_tau * t), (146, footY, 0))
      .._move((0, -4.5 * bob, 0));
    p
      ..head = p._headAt(p.head.c, p.head.pitch - 0.05 * bob)
      ..flips = [
        for (final (i, f) in p.flips.indexed)
          (
            sh: f.sh,
            swing: f.swing - 0.12 + 0.14 * math.sin(_tau * t + i * math.pi),
            open: 0.4,
          ),
      ];
    return p;
  }

  /// The gentle trick: it raises its near flipper forward and waves it up
  /// and down, its eyes happy and its beak open; no hop, no turn.
  factory _wave(int frame) {
    final k = _ramp[frame];
    final e = _ease(k);
    final w = k == 1 ? const [0, 0, 0, 1, -1, 1, -1, 1, -1, 0, 0, 0][frame] : 0;
    final p = PenguinSheetPose.standing();
    final near = p.flips[1];
    p
      ..flips[1] = (
        sh: near.sh,
        swing: _lerp(-0.3, 1.75, e) + 0.28 * w,
        open: 0.2 * e,
      )
      ..head = p._headAt(p.head.c, -0.06 * e);
    if (k > 0.5) {
      p
        ..eyes = PenguinSheetEyes.happy
        ..beak = 0.6;
    }
    return p;
  }

  /// It tips forward over its belly (the head forward, the feet back),
  /// slides forward a little with its flippers back and its head up, and
  /// pushes itself up where it was. It never turns.
  factory _bellySlide(int frame) {
    const tip = [0, 0.15, 0.5, 0.9, 0.9, 0.9, 0.9, 0.9, 0.9, 0.5, 0.15, 0];
    const slide = [0, 0, -12, -30, -27, -23, -19, -16, -15, -7, -1, 0];
    final a = tip[frame].toDouble();
    final dx = slide[frame].toDouble();
    final lie = a / 0.9;
    final p = PenguinSheetPose.standing();
    // The head tucks in towards the body while it lies.
    p
      ..head = p._headAt(p.head.c + (-4 * lie, 18 * lie, 0), p.head.pitch)
      .._lean(a, (146, 234, 0), feetToo: true)
      .._move((dx, 16 * lie, 0), feetToo: true);
    if (lie > 0.9) {
      p
        ..head = p._headAt(p.head.c, -0.25)
        ..flips = [for (final f in p.flips) (sh: f.sh, swing: -2, open: 0.3)]
        ..eyes = PenguinSheetEyes.happy
        ..beak = frame >= 4 && frame <= 7 ? 0.5 : 0.2;
    }
    return p.._onGround();
  }

  /// It beats both flippers up and back (the far one peeks out, darker)
  /// and hops in place, as if it wanted to fly.
  factory _flap(int frame) {
    const up = [0, 0, 0, 8, 14, 16, 14, 8, 0, 0, 0, 0];
    const crouch = [0, 1, 0.4, 0, 0, 0, 0, 0, 0.8, 0.3, 0, 0];
    const stroke = [0, 0, 1, 0.4, 1, 0.4, 1, 0.4, 1, 0.4, 0, 0];
    final lift = up[frame].toDouble();
    final s = stroke[frame].toDouble();
    final p = PenguinSheetPose.standing()
      .._move((0, 6 * crouch[frame] - lift, 0));
    if (lift > 0) {
      p.feet = [
        for (final (i, f) in p.feet.indexed)
          (hip: f.hip, heel: f.heel + (i == 1 ? 2 : -2, -lift, 0), toe: 0.35),
      ];
    }
    p.flips = [
      for (final (i, f) in p.flips.indexed)
        (
          sh: i == 0 ? f.sh + (-6, -6, 0) : f.sh,
          swing: _lerp(-0.3, -2.05 - (i == 0 ? 0.22 : 0), s),
          open: 0.3 * s,
        ),
    ];
    if (frame >= 2 && frame <= 9) {
      p
        ..eyes = PenguinSheetEyes.happy
        ..beak = 0.45;
    }
    return p;
  }

  /// It takes a little fish from its belly with its beak, tosses it up
  /// with a flick of its head, follows it and swallows it, puffed up and
  /// happy. The fish is part of the figure.
  factory _fish(int frame) {
    const pitch = [
      0,
      0.5,
      0.42,
      -0.15,
      -0.5,
      -0.55,
      -0.6,
      -0.62,
      -0.58,
      -0.1,
      0,
      0,
    ];
    const beak = [0, 0.3, 0, 0, 0.6, 0.35, 0.5, 0.95, 0.85, 0, 0.2, 0];
    const fish = <PenguinFish?>[
      null,
      null,
      (at: null, angle: null),
      (at: null, angle: null),
      (at: (246, 86, 0), angle: -1.2),
      (at: (240, 52, 0), angle: -2.4),
      (at: (236, 38, 0), angle: -3.4),
      (at: (240, 62, 0), angle: -4.4),
      (at: null, angle: -1.57),
      null,
      null,
      null,
    ];
    final a = pitch[frame].toDouble();
    final p = PenguinSheetPose.standing();
    p
      ..head = p._headAt(p.head.c + (0, a > 0 ? 6 * a : 0, 0), a)
      ..beak = beak[frame].toDouble()
      ..fish = fish[frame];
    if (frame == 9 || frame == 10) p.eyes = PenguinSheetEyes.happy;
    if (frame == 9) p.puff = 1;
    if (frame >= 4 && frame <= 8) {
      final near = p.flips[1];
      p.flips[1] = (sh: near.sh, swing: -0.6, open: near.open);
    }
    return p;
  }

  /// Linear blend from [a] to [b]; the eyes switch halfway.
  factory _blend(PenguinSheetPose a, PenguinSheetPose b, double t) {
    double l(double x, double y) => x + (y - x) * t;
    return PenguinSheetPose.standing()
      ..belly = a.belly.lerpTo(b.belly, t)
      ..bellyR = l(a.bellyR, b.bellyR)
      ..chest = a.chest.lerpTo(b.chest, t)
      ..chestR = l(a.chestR, b.chestR)
      ..head = a.head.lerpTo(b.head, t)
      ..flips = [
        for (var i = 0; i < 2; i++)
          (
            sh: a.flips[i].sh.lerpTo(b.flips[i].sh, t),
            swing: l(a.flips[i].swing, b.flips[i].swing),
            open: l(a.flips[i].open, b.flips[i].open),
          ),
      ]
      ..feet = [
        for (var i = 0; i < 2; i++)
          (
            hip: a.feet[i].hip.lerpTo(b.feet[i].hip, t),
            heel: a.feet[i].heel.lerpTo(b.feet[i].heel, t),
            toe: l(a.feet[i].toe, b.feet[i].toe),
          ),
      ]
      ..tail = [for (var i = 0; i < 2; i++) a.tail[i].lerpTo(b.tail[i], t)]
      ..eyes = t < 0.5 ? a.eyes : b.eyes
      ..beak = l(a.beak, b.beak)
      ..tears = l(a.tears, b.tears)
      ..tearPhase = l(a.tearPhase, b.tearPhase)
      ..breathe = l(a.breathe, b.breathe);
  }

  /// The centre of a foot on the ground: its 8 px and its 5 px outline end
  /// one pixel above the ground line (318), with a pixel to spare.
  static const double footY = 303;

  /// The outline round every part, drawn outside its fill.
  static const double line = 5;

  /// A flipper's length, from its shoulder to its tip.
  static const double flipperLength = 72;

  /// A foot's length, from its heel to its toes.
  static const double footLength = 22;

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

  /// The body: a round belly and a chest, the head on it in one outline.
  RigPoint belly = (146, 234, 0);
  double bellyR = 62;
  RigPoint chest = (162, 184, 0);
  double chestR = 50;

  RigHead head = (c: (178, 122, 0), r: 54, yaw: 0, pitch: -0.1);

  /// Far, near: the far flipper a little behind its near one.
  List<PenguinFlipper> flips = [
    (sh: (150, 176, -1), swing: -0.42, open: 0.3),
    (sh: (160, 178, 1), swing: -0.42, open: 0.3),
  ];

  /// Far, near: the far foot just behind its near one, peeking out.
  List<PenguinFoot> feet = [
    (hip: (136, 280, -1), heel: (138, PenguinSheetPose.footY, -1), toe: 0),
    (hip: (150, 282, 1), heel: (152, PenguinSheetPose.footY, 1), toe: 0),
  ];

  /// The little pointed tail: its root on the rump and its tip.
  List<RigPoint> tail = [(96, 272, 0), (72, 292, 0)];

  PenguinSheetEyes eyes = PenguinSheetEyes.open;

  /// How far its beak is open: 0 shut, 1 wide.
  double beak = 0.42;

  /// 0 no tears, 1 crying; where the drops are in their bob (0 to 1).
  double tears = 0;
  double tearPhase = 0;

  /// The breath of the sleeping penguin, −1 to 1.
  double breathe = 0;

  /// 1 when its chest puffs up, swallowing the fish.
  double puff = 0;

  PenguinFish? fish;

  /// Moves the body by [d]; the feet too when [feetToo], else they stay
  /// where they stand.
  void _move(RigPoint d, {bool feetToo = false}) {
    belly += d;
    chest += d;
    head = _headAt(head.c + d, head.pitch);
    tail = [for (final q in tail) q + d];
    flips = [
      for (final f in flips) (sh: f.sh + d, swing: f.swing, open: f.open),
    ];
    feet = [
      for (final f in feet)
        (hip: f.hip + d, heel: feetToo ? f.heel + d : f.heel, toe: f.toe),
    ];
  }

  /// Rocks the body [a] radians (positive forward) round [o], in the side
  /// view; the feet too when [feetToo].
  void _lean(double a, RigPoint o, {bool feetToo = false}) {
    RigPoint turn(RigPoint q) {
      final dx = q.$1 - o.$1;
      final dy = q.$2 - o.$2;
      final c = math.cos(a);
      final s = math.sin(a);
      return (o.$1 + dx * c - dy * s, o.$2 + dx * s + dy * c, q.$3);
    }

    belly = turn(belly);
    chest = turn(chest);
    head = _headAt(turn(head.c), head.pitch + a);
    tail = [for (final q in tail) turn(q)];
    flips = [
      for (final f in flips) (sh: turn(f.sh), swing: f.swing - a, open: f.open),
    ];
    feet = [
      for (final f in feet)
        (
          hip: turn(f.hip),
          heel: feetToo ? turn(f.heel) : f.heel,
          toe: feetToo ? f.toe + a : f.toe,
        ),
    ];
  }

  /// Lifts a tipped-over pose so that nothing goes below the ground.
  void _onGround() {
    var low = belly.$2 + bellyR + line;
    for (final f in feet) {
      low = math.max(low, f.heel.$2 + 8 + line);
      low = math.max(low, f.heel.$2 + footLength * math.sin(f.toe) + 8 + line);
    }
    for (final q in tail) {
      low = math.max(low, q.$2 + 10 + line);
    }
    for (final f in flips) {
      final down = flipperLength * math.cos(f.swing) * math.cos(f.open);
      low = math.max(low, f.sh.$2 + down + 6 + line);
    }
    final d = low - 316;
    if (d > 0) _move((0, -d, 0), feetToo: true);
  }

  RigHead _headAt(RigPoint c, double pitch) =>
      (c: c, r: head.r, yaw: 0, pitch: pitch);

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
