import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import '../../pet_sheet/rig/rig_curve.dart';
import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_leg.dart';
import '../../pet_sheet/rig/rig_painter.dart';
import '../../pet_sheet/rig/rig_point.dart';
import '../../pet_sheet/rig/rig_view.dart';
import 'kitten_sheet_colors.dart';
import 'kitten_sheet_eyes.dart';
import 'kitten_sheet_mouth.dart';
import 'kitten_sheet_pose.dart';

/// The Kitten, redone from scratch in pure profile with the crear-mascota
/// skill (redo mode), from the sketch the user approved on 2026-12-14: a
/// kawaii orange tabby built, like the Little fox, bunny, elephant and
/// panda, as a small 3D rig of balls and tapered capsules (a slender body
/// with a cream chest and tabby stripes, a big head whose short muzzle is
/// in one outline with it, pointed ears in depth, slender legs with a
/// cat's haunch, and a long round tail along a Bézier curve), turned round
/// its axis and projected. In profile it shows one eye, a pink nose at the
/// tip of the muzzle and its whiskers; the far ear peeks out behind, and
/// the legs go by pairs, each far one beside its near one and a shade
/// darker. It stalks; its tricks are washing its face (the gentle one),
/// kneading, batting its ball of yarn and pouncing. None turns it.
///
/// The sheet lives in `assets/pets/kitten/`; the kitten test checks that
/// it is the one this code draws.
class KittenSheetArt implements PetSheetArt {
  new();

  static const int _ground = 318;

  /// The outline round every part: drawn outside its fill.
  static const double _line = 5;
  static const double _foot = 10;
  static const double _legR = 10;

  /// How many straight bits draw the tail's curve: enough for it to look
  /// round.
  static const int _tailBits = 24;

  /// The frames of each row (milliseconds each), as in the sketch.
  static final Map<String, List<int>> _rows = {
    'walk': List.filled(8, 130),
    'idle': [3850, 150],
    'sad-enter': List.filled(4, 120),
    'sad': List.filled(8, 200),
    'sleep-enter': List.filled(6, 120),
    'sleep': List.filled(8, 400),
    'trick-wash-face': List.filled(12, 160),
    'trick-knead': List.filled(12, 170),
    'trick-chase-yarn': List.filled(12, 140),
    'trick-pounce': List.filled(12, 130),
  };

  @override
  final PetSheetManifest manifest = PetSheetManifest(
    id: 'kitten',
    name: (es: 'Gatito', en: 'Kitten'),
    semantics: (
      es:
          'Animación decorativa: un gatito que pasea feliz y llora '
          'cuando hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a kitten that walks happily and cries '
          'when it is too noisy. The level is on the meter.',
    ),
    image: 'sheet.png',
    cellWidth: PetSheetFormat.defaultCellWidth,
    cellHeight: PetSheetFormat.defaultCellHeight,
    groundLine: _ground,
    author: 'NoisyClass contributors',
    license: 'Own art, drawn in code (see ASSETS_LICENSES.md)',
    rows: [
      for (final MapEntry(key: state, value: durations) in _rows.entries)
        PetSheetRow(
          state: state,
          durations: durations,
          mode: PetSheetFormat.modeOf(state)!,
          gentle: state == 'trick-wash-face',
        ),
    ],
  );

  @override
  void paint(Canvas canvas, String state, int frame) {
    final p = KittenSheetPose.of(state, frame, _rows[state]!.length);
    // Always in profile, facing right: the far side is z < 0. No row
    // turns it, so it never needs another view.
    final view = RigView(0);
    final body = _body(canvas, view, p);
    // Far to near: each part with its depth; ties keep this order. The
    // head goes after the body, so that the neck never crosses it.
    RigPainter.farToNear([
      body,
      _tail(canvas, view, p, body: body.$1),
      for (final (i, leg) in p.legs.indexed)
        _leg(canvas, view, leg, hind: i.isOdd, far: leg.hip.$3 < 0),
      if (p.yarn > 0.01) _yarn(canvas, view, p),
      _head(canvas, view, p, after: body.$1),
    ]);
  }

  /// The body and the neck in one outline, with its cream chest and four
  /// tabby stripes down from its back, inside it.
  (double, void Function()) _body(
    Canvas canvas,
    RigView view,
    KittenSheetPose p,
  ) {
    // Breathing, it grows upwards: its belly stays on the ground.
    final grow = 1 + 0.03 * p.breathe;
    final rumpR = p.rumpR * grow;
    final chestR = p.chestR * grow;
    final rump = p.rump + (0, -(rumpR - p.rumpR), 0);
    final chest = p.chest + (0, -(chestR - p.chestR), 0);
    final neck = p.head.point((-0.3, 0.5, 0));
    final body = <RigShape>[
      (rump, rumpR, chest, chestR),
      (p.belly, p.bellyR * grow, p.belly, p.bellyR * grow),
      (chest, chestR * 0.85, neck, 26),
    ];
    return (
      (view.depth(rump) + view.depth(chest)) / 2,
      () {
        _rig(canvas, view)
          ..group(body, KittenSheetColors.body)
          ..fillInside(body, [
            (chest + (16, 20, 0), 22, p.belly + (6, 26, 0), 18),
          ], KittenSheetColors.cream);
        final stripe = _stroke(KittenSheetColors.stripe, 7);
        canvas
          ..save()
          ..clipPath(view.path(body));
        for (final t in [0.12, 0.34, 0.56, 0.78]) {
          final top = rump.lerpTo(chest, t);
          final r = rumpR + (chestR - rumpR) * t;
          canvas.drawLine(
            view.project(top + (-2, -r - 4, 0)),
            view.project(top + (4, -r * 0.35, 0)),
            stripe,
          );
        }
        canvas.restore();
      },
    );
  }

  /// The tail along its Bézier spine, thinning to its tip, with three
  /// stripes across it: behind the body when it rises from the rump, in
  /// front when it wraps round the near side. [body] is the body's depth.
  (double, void Function()) _tail(
    Canvas canvas,
    RigView view,
    KittenSheetPose p, {
    required double body,
  }) {
    final spine = [
      for (var i = 0; i <= _tailBits; i++) p.tail.bezier(i / _tailBits),
    ];
    double radius(int i) => 8.5 - 2 * i / _tailBits;
    final shapes = <RigShape>[
      for (var i = 0; i < _tailBits; i++)
        (spine[i], radius(i), spine[i + 1], radius(i + 1)),
    ];
    final nearest = spine.map(view.depth).reduce(math.max);
    return (
      nearest > 20 ? body + 30 : body - 1,
      () {
        _rig(canvas, view).group(shapes, KittenSheetColors.body);
        final stripe = _stroke(KittenSheetColors.stripe, 5);
        canvas
          ..save()
          ..clipPath(view.path(shapes));
        for (final i in [8, 13, 18]) {
          final a = spine[i];
          final b = spine[i + 1];
          final across = Offset(b.$2 - a.$2, -(b.$1 - a.$1));
          final n = across / (across.distance == 0 ? 1 : across.distance) * 10;
          canvas.drawLine(
            view.project(a + (n.dx, n.dy, 0)),
            view.project(a + (-n.dx, -n.dy, 0)),
            stripe,
          );
        }
        canvas.restore();
      },
    );
  }

  /// A slender leg: a front one straight from the shoulder through the
  /// elbow to the paw; a [hind] one from a round haunch, its knee forward
  /// and its hock back, like a cat's. The far ones a shade darker.
  (double, void Function()) _leg(
    Canvas canvas,
    RigView view,
    RigLeg leg, {
    required bool hind,
    required bool far,
  }) => (
    (view.depth(leg.hip) + view.depth(leg.foot)) / 2,
    () {
      final fill = far ? KittenSheetColors.bodyFar : KittenSheetColors.body;
      if (!hind) {
        final knee = leg.hip.lerpTo(leg.foot, 0.5) + (leg.bend, 0, 0);
        _rig(canvas, view).group([
          (leg.hip + (0, -12, 0), _legR + 4, knee, _legR),
          (knee, _legR, leg.foot, _foot),
        ], fill);
        return;
      }
      final knee = leg.hip.lerpTo(leg.foot, 0.4) + (10 + leg.bend, 0, 0);
      final hock = leg.hip.lerpTo(leg.foot, 0.78) + (-5 + 0.5 * leg.bend, 0, 0);
      _rig(canvas, view).group([
        (leg.hip + (-2, -6, 0), _legR + 11, knee, _legR + 1),
        (knee, _legR + 1, hock, _legR - 1),
        (hock, _legR - 1, leg.foot, _foot),
      ], fill);
    },
  );

  /// Its ball of yarn on the ground in front of it, with a loose strand
  /// behind and its wound strands turning as it rolls.
  (double, void Function()) _yarn(
    Canvas canvas,
    RigView view,
    KittenSheetPose p,
  ) {
    final r = 15 * p.yarn;
    final at = (p.yarnAt, _ground - 1 - _line / 2 - r, 20.0);
    return (
      view.depth(at),
      () {
        final c = view.project(at);
        final strand = _stroke(KittenSheetColors.yarnStrand, 2.5);
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - r * 0.4, c.dy + r * 0.9)
            ..quadraticBezierTo(
              c.dx - r * 1.6,
              c.dy + r,
              c.dx - r * 2.2,
              c.dy + r * 0.95,
            ),
          strand,
        );
        final ball = Rect.fromCircle(center: c, radius: r);
        canvas
          ..drawOval(ball, Paint()..color = KittenSheetColors.yarn)
          ..drawOval(ball, _stroke(KittenSheetColors.outline, 3))
          ..save()
          ..clipPath(Path()..addOval(ball))
          ..translate(c.dx, c.dy)
          ..rotate(p.yarnSpin);
        final wound = _stroke(KittenSheetColors.yarnStrand, 2);
        for (final o in [-0.45, 0.0, 0.45]) {
          canvas
            ..save()
            ..translate(o * r, 0)
            ..rotate(0.5)
            ..drawOval(
              Rect.fromCenter(
                center: Offset.zero,
                width: r * 0.7,
                height: r * 2.2,
              ),
              wound,
            )
            ..restore();
        }
        canvas.restore();
      },
    );
  }

  /// The head: the pointed ears (far, then near) behind the skull, the
  /// skull with its short muzzle, the forehead stripes, the cream muzzle
  /// and cheek, then the nose, eye, mouth, whiskers and tear. It goes
  /// after the part at depth [after].
  (double, void Function()) _head(
    Canvas canvas,
    RigView view,
    KittenSheetPose p, {
    required double after,
  }) {
    final h = p.head;
    final r = h.r;
    Offset at(RigPoint q) => view.project(h.point(q));
    return (
      math.max(view.depth(h.c), after) + 1,
      () {
        final rig = _rig(canvas, view);
        // The far ear first, then the near one, each a triangle whose base
        // sits behind the skull.
        for (final side in [-1.0, 1.0]) {
          final ear = _ear(side, p.ears);
          rig.outlined(
            _triangle([for (final q in ear) at(q)]),
            side > 0 ? KittenSheetColors.body : KittenSheetColors.bodyFar,
          );
          if (side > 0) {
            final (base1, tip, base2) = (ear[0], ear[1], ear[2]);
            final inner = [
              base1.lerpTo(tip, 0.24),
              tip.lerpTo(((base1.$1 + base2.$1) / 2, -0.86, tip.$3), 0.28),
              base2.lerpTo(tip, 0.24),
            ];
            canvas.drawPath(
              _triangle([for (final q in inner) at(q)]),
              Paint()..color = KittenSheetColors.innerEar,
            );
          }
        }
        final skull = <RigShape>[
          (h.c, r, h.c, r),
          (
            h.point((0.62, 0.3, 0)),
            r * 0.34,
            h.point((0.78, 0.3, 0)),
            r * 0.26,
          ),
        ];
        rig.group(skull, KittenSheetColors.body);
        final skullPath = view.path(skull);
        final stripe = _stroke(KittenSheetColors.stripe, 6);
        const cheek = (0.36, 0.4, 0.8);
        final muzzle = at((0.8, 0.4, 0));
        canvas
          ..save()
          ..clipPath(skullPath);
        // The tabby "M" on its forehead, three short stripes from the side.
        for (final (a, b) in const [
          ((-0.05, -0.98, 0.2), (0.1, -0.7, 0.4)),
          ((-0.3, -0.92, 0.3), (-0.16, -0.66, 0.5)),
          ((-0.55, -0.78, 0.35), (-0.42, -0.55, 0.55)),
        ]) {
          canvas.drawLine(at(a), at(b), stripe);
        }
        canvas
          ..save()
          ..translate(muzzle.dx, muzzle.dy)
          ..rotate(h.pitch)
          ..drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: 0.6 * r,
              height: 0.44 * r,
            ),
            Paint()..color = KittenSheetColors.cream,
          )
          ..restore()
          ..drawOval(
            Rect.fromCenter(
              center: at(cheek.scaled(0.97)),
              width: 18 * math.sqrt(view.facing(h.direction(cheek))),
              height: 12,
            ),
            Paint()..color = KittenSheetColors.blush,
          )
          ..restore();
        _nose(canvas, at((0.98, 0.16, 0)), h);
        const eye = (0.46, -0.06, 0.86);
        final eyeAt = at(eye.scaled(0.95));
        final squash =
            math.max(0.35, math.sqrt(view.facing(h.direction(eye)))) * 0.85;
        _eye(canvas, p.eyes, eyeAt, squash, r / 50);
        canvas
          ..save()
          ..clipPath(skullPath);
        _mouth(canvas, p.mouth, at);
        canvas.restore();
        if (p.mouth == KittenSheetMouth.lick) _tongue(canvas, at);
        _whiskers(canvas, at);
        if (p.tears > 0.05) {
          final drop = 6 * math.sin(p.tearPhase * 2 * math.pi);
          _tear(
            canvas,
            eyeAt + const Offset(2, 12),
            math.max(0, drop).toDouble(),
            math.sqrt(view.facing(h.direction(eye))),
            p.tears,
          );
        }
      },
    );
  }

  /// An ear in the head's frame (base, tip, base) on its [side] (1 near,
  /// −1 far, further back), its tip falling back as it goes [flat].
  static List<RigPoint> _ear(double side, double flat) {
    final back = side > 0 ? 0.0 : -0.36;
    return [
      (-0.3 + back, -0.76, 0.56 * side),
      (0.02 + back + (-0.77) * flat, -1.58 + 0.48 * flat, 0.44 * side),
      (0.46 + back, -0.72, 0.24 * side),
    ];
  }

  static Path _triangle(List<Offset> q) => Path()
    ..moveTo(q[0].dx, q[0].dy)
    ..lineTo(q[1].dx, q[1].dy)
    ..lineTo(q[2].dx, q[2].dy)
    ..close();

  /// A small pink nose at the tip of the muzzle.
  void _nose(Canvas canvas, Offset at, RigHead h) {
    final s = h.r / 50;
    final nose = Path()
      ..moveTo(-6, -4)
      ..lineTo(3, -4)
      ..quadraticBezierTo(4, 2, -2, 4)
      ..quadraticBezierTo(-6, 2, -6, -4)
      ..close();
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(h.pitch)
      ..scale(s, s)
      ..drawPath(nose, Paint()..color = KittenSheetColors.nose)
      ..drawPath(nose, _stroke(KittenSheetColors.outline, 2))
      ..restore();
  }

  /// The eye at its centre, with its horizontal squash and its size: big
  /// and dark with two shines, or an arc or a line when closed.
  void _eye(
    Canvas canvas,
    KittenSheetEyes eyes,
    Offset at,
    double squash,
    double size,
  ) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(squash * size, size);
    final line = _stroke(KittenSheetColors.eye, 4);
    switch (eyes) {
      case KittenSheetEyes.closed:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, -3), radius: 9),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          line,
        );
      case KittenSheetEyes.happy:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 6), radius: 9),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          line,
        );
      case KittenSheetEyes.blink:
        canvas.drawLine(const Offset(-9, 1), const Offset(9, 1), line);
      case KittenSheetEyes.open || KittenSheetEyes.sad:
        final shine = Paint()..color = KittenSheetColors.shine;
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 20, height: 25),
            Paint()..color = KittenSheetColors.eye,
          )
          ..drawCircle(const Offset(3.5, -4.5), 3.6, shine)
          ..drawCircle(const Offset(-2.5, 5), 1.8, shine);
        if (eyes == KittenSheetEyes.sad) {
          canvas.drawLine(
            const Offset(-10, -22),
            const Offset(9, -27),
            _stroke(KittenSheetColors.outline, 3.5),
          );
        }
    }
    canvas.restore();
  }

  /// The mouth under the nose ([at] takes points of the head's frame): a
  /// short line down and a small curve back, or a small open mouth with
  /// its tongue. The caller clips it to the head.
  void _mouth(
    Canvas canvas,
    KittenSheetMouth mouth,
    Offset Function(RigPoint) at,
  ) {
    if (mouth == KittenSheetMouth.none) return;
    final ink = _stroke(KittenSheetColors.outline, 2.6);
    final corner = at((0.94, 0.34, 0));
    canvas.drawLine(at((0.96, 0.24, 0)), corner, ink);
    if (mouth != KittenSheetMouth.open) {
      final sad = mouth == KittenSheetMouth.sad;
      final end = at(sad ? (0.78, 0.44, 0) : (0.8, 0.36, 0));
      final c = at(sad ? (0.87, 0.33, 0) : (0.88, 0.46, 0));
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx, corner.dy)
          ..quadraticBezierTo(c.dx, c.dy, end.dx, end.dy),
        ink,
      );
      return;
    }
    final back = at((0.78, 0.37, 0));
    final low = at((0.85, 0.48, 0));
    final shape = Path()
      ..moveTo(corner.dx, corner.dy)
      ..quadraticBezierTo(low.dx + 6, low.dy, low.dx, low.dy)
      ..quadraticBezierTo(back.dx, low.dy, back.dx, back.dy)
      ..quadraticBezierTo(
        (back.dx + corner.dx) / 2,
        corner.dy + 2,
        corner.dx,
        corner.dy,
      )
      ..close();
    canvas
      ..drawPath(shape, Paint()..color = KittenSheetColors.outline)
      ..save()
      ..clipPath(shape)
      ..drawOval(
        Rect.fromCenter(center: low, width: 12, height: 8),
        Paint()..color = KittenSheetColors.tongue,
      )
      ..restore()
      ..drawPath(shape, ink);
  }

  /// The tip of its tongue out at the front, licking its paw.
  void _tongue(Canvas canvas, Offset Function(RigPoint) at) {
    final mid = (at((0.92, 0.36, 0)) + at((1.04, 0.42, 0))) / 2;
    final tip = Rect.fromCenter(center: Offset.zero, width: 12, height: 8);
    canvas
      ..save()
      ..translate(mid.dx, mid.dy)
      ..rotate(0.4)
      ..drawOval(tip, Paint()..color = KittenSheetColors.tongue)
      ..drawOval(tip, _stroke(KittenSheetColors.outline, 2))
      ..restore();
  }

  /// Two whiskers out of the muzzle, a little curved.
  void _whiskers(Canvas canvas, Offset Function(RigPoint) at) {
    final ink = _stroke(KittenSheetColors.outline, 2);
    for (final (from, to) in [(0.3, 0.16), (0.38, 0.4)]) {
      final a = at((0.7, from, 0.3));
      final b = at((1.28, to, 0.3));
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(
            (a.dx + b.dx) / 2,
            math.min(a.dy, b.dy) - 3,
            b.dx,
            b.dy,
          ),
        ink,
      );
    }
  }

  /// A tear stuck under the eye, bobbing down by [drop].
  void _tear(
    Canvas canvas,
    Offset at,
    double drop,
    double width,
    double alpha,
  ) {
    final Offset(dx: x, dy: y) = at;
    final path = Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(x + 7 * width, y + 9 + drop, x, y + 14 + drop)
      ..quadraticBezierTo(x - 7 * width, y + 9 + drop, x, y)
      ..close();
    canvas
      ..drawPath(
        path,
        Paint()..color = KittenSheetColors.tear.withValues(alpha: alpha),
      )
      ..drawPath(path, _stroke(KittenSheetColors.outline, 2.5));
  }

  /// The rig's painter for this frame: every part outlined in
  /// [KittenSheetColors.outline], [_line] wide.
  static RigPainter _rig(Canvas canvas, RigView view) =>
      RigPainter(canvas, view, outline: KittenSheetColors.outline, line: _line);

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
}
