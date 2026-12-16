import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_leg.dart';
import '../../pet_sheet/rig/rig_painter.dart';
import '../../pet_sheet/rig/rig_point.dart';
import '../../pet_sheet/rig/rig_view.dart';
import 'fawn_sheet_colors.dart';
import 'fawn_sheet_eyes.dart';
import 'fawn_sheet_mouth.dart';
import 'fawn_sheet_pose.dart';

/// The Little fawn (plan 019, HU-01), a new pet made with the crear-mascota
/// skill from the sketch the user approved on 2026-12-15: a happy kawaii
/// fawn built, like the Little fox, bunny, elephant, panda and the kitten,
/// as a small 3D rig of balls and tapered capsules (a slender body with a
/// cream belly and white spots, a big head whose long muzzle is in one
/// outline with it, leaf ears and little forked antlers in depth, long slim
/// legs with dark hooves and a short raised tail), turned round its axis
/// and projected. In pure profile it shows one round eye, a dark nose at
/// the tip of the muzzle and a wide smile. For Christmas it wears a Santa
/// hat whose tip flops back, with a white pompom and a tiny bell, and holly
/// on its near antler. It trots; its tricks are catching a snowflake (the
/// gentle one), a pronk, shaking off snow and jingling its bell. None
/// turns it.
///
/// The sheet lives in `assets/pets/fawn/`; the fawn test checks that it is
/// the one this code draws.
class FawnSheetArt implements PetSheetArt {
  new();

  static const int _ground = 318;

  /// The outline round every part: drawn outside its fill.
  static const double _line = 5;
  static const double _hoof = 8;
  static const double _legR = 7;

  /// The frames of each row (milliseconds each), as in the sketch.
  static final Map<String, List<int>> _rows = {
    'walk': List.filled(8, 120),
    'idle': [3850, 150],
    'sad-enter': List.filled(4, 120),
    'sad': List.filled(8, 200),
    'sleep-enter': List.filled(6, 120),
    'sleep': List.filled(8, 400),
    'trick-catch-snowflake': List.filled(12, 167),
    'trick-pronk': List.filled(12, 120),
    'trick-shake-snow': List.filled(12, 140),
    'trick-jingle': List.filled(12, 150),
  };

  @override
  final PetSheetManifest manifest = PetSheetManifest(
    id: 'fawn',
    name: (es: 'Cervatillo', en: 'Little fawn'),
    semantics: (
      es:
          'Un cervatillo con gorro de Papá Noel pasea por el bosque '
          'nevado. El nivel de ruido se lee en el medidor.',
      en:
          'A little fawn in a Santa hat walks through the snowy forest. '
          'The noise level is shown on the meter.',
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
          gentle: state == 'trick-catch-snowflake',
        ),
    ],
  );

  @override
  void paint(Canvas canvas, String state, int frame) {
    final p = FawnSheetPose.of(state, frame, _rows[state]!.length);
    // Always in profile, facing right: the far side is z < 0. No row
    // turns it, so it never needs another view.
    final view = RigView(0);
    final body = _body(canvas, view, p);
    // Far to near: each part with its depth; ties keep this order. The
    // head goes after the body, so that the neck never crosses it.
    RigPainter.farToNear([
      _tail(canvas, view, p, body: body.$1),
      body,
      for (final (i, leg) in p.legs.indexed)
        _leg(canvas, view, leg, hind: i.isOdd, far: leg.hip.$3 < 0),
      if (p.flake >= 0) _flake(canvas, view, p),
      _head(canvas, view, p, after: body.$1),
    ]);
  }

  /// The grown body: breathing, it grows upwards, its belly stays on the
  /// ground.
  static (RigPoint, double, RigPoint, double) _barrel(FawnSheetPose p) {
    final grow = 1 + 0.03 * p.breathe;
    final rumpR = p.rumpR * grow;
    final chestR = p.chestR * grow;
    return (
      p.rump + (0, -(rumpR - p.rumpR), 0),
      rumpR,
      p.chest + (0, -(chestR - p.chestR), 0),
      chestR,
    );
  }

  /// The body and the neck in one outline, with its cream belly and white
  /// spots inside it, and the snow on its back when some has settled.
  (double, void Function()) _body(
    Canvas canvas,
    RigView view,
    FawnSheetPose p,
  ) {
    final (rump, rumpR, chest, chestR) = _barrel(p);
    final grow = 1 + 0.03 * p.breathe;
    final neck = p.head.point((-0.35, 0.55, 0));
    final body = <RigShape>[
      (rump, rumpR, chest, chestR),
      (p.belly, p.bellyR * grow, p.belly, p.bellyR * grow),
      (chest, chestR * 0.8, neck, 21),
    ];
    RigPoint along(double t) => rump.lerpTo(chest, t);
    double radius(double t) => rumpR + (chestR - rumpR) * t;
    return (
      (view.depth(rump) + view.depth(chest)) / 2,
      () {
        _rig(canvas, view)
          ..group(body, FawnSheetColors.body)
          ..fillInside(body, [
            (chest + (12, 22, 0), 20, p.belly + (-4, 24, 0), 16),
          ], FawnSheetColors.cream);
        // Fawn spots in two rows along its back.
        canvas
          ..save()
          ..clipPath(view.path(body));
        final spot = Paint()..color = FawnSheetColors.spot;
        for (final (t, dy, s) in const [
          (0.08, 0.62, 5.0),
          (0.28, 0.7, 6.0),
          (0.48, 0.64, 5.5),
          (0.68, 0.7, 5.0),
          (0.18, 0.36, 4.5),
          (0.4, 0.4, 5.0),
          (0.6, 0.36, 4.5),
        ]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: view.project(along(t) + (0, -radius(t) * dy, 0)),
              width: 2.5 * s,
              height: 2 * s,
            ),
            spot,
          );
        }
        canvas.restore();
        if (p.snow > 0.02) {
          for (final (t, s) in const [(0.2, 1.0), (0.5, 1.2), (0.78, 0.9)]) {
            final at = view.project(along(t) + (0, -radius(t) + 2, 0));
            _blob(
              canvas,
              at + Offset(0, -4 * p.snow),
              17 * s * p.snow,
              8 * s * p.snow,
              FawnSheetColors.snow,
            );
          }
        }
      },
    );
  }

  /// The short tail raised behind the rump, cream underneath, just behind
  /// the body ([body] is the body's depth).
  (double, void Function()) _tail(
    Canvas canvas,
    RigView view,
    FawnSheetPose p, {
    required double body,
  }) {
    final tail = <RigShape>[(p.tail[0], 11, p.tail[1], 8)];
    return (
      body - 1,
      () => _rig(canvas, view)
        ..group(tail, FawnSheetColors.body)
        ..fillInside(tail, [
          (p.tail[1] + (-6, 2, 0), 6, p.tail[1] + (-6, 2, 0), 6),
        ], FawnSheetColors.cream),
    );
  }

  /// A long slim leg ending in a dark hoof: a front one straight from the
  /// shoulder through the knee; a [hind] one from a round haunch, its knee
  /// forward and its hock back. The far ones a shade darker.
  (double, void Function()) _leg(
    Canvas canvas,
    RigView view,
    RigLeg leg, {
    required bool hind,
    required bool far,
  }) => (
    (view.depth(leg.hip) + view.depth(leg.foot)) / 2,
    () {
      final fill = far ? FawnSheetColors.bodyFar : FawnSheetColors.body;
      final RigPoint low;
      final List<RigShape> shapes;
      if (!hind) {
        final knee = leg.hip.lerpTo(leg.foot, 0.52) + (leg.bend, 0, 0);
        low = knee;
        shapes = [
          (leg.hip + (0, -10, 0), _legR + 5, knee, _legR),
          (knee, _legR, leg.foot, _hoof - 1),
        ];
      } else {
        final knee = leg.hip.lerpTo(leg.foot, 0.36) + (9 + leg.bend, 0, 0);
        final hock =
            leg.hip.lerpTo(leg.foot, 0.66) + (-7 + 0.5 * leg.bend, 0, 0);
        low = hock;
        shapes = [
          (leg.hip + (-2, -8, 0), _legR + 12, knee, _legR + 1),
          (knee, _legR + 1, hock, _legR - 1),
          (hock, _legR - 1, leg.foot, _hoof - 1),
        ];
      }
      _rig(canvas, view)
        ..group(shapes, fill)
        ..fillInside(shapes, [
          (
            low.lerpTo(leg.foot, 0.82),
            _hoof + 2,
            leg.foot + (0, 8, 0),
            _hoof + 2,
          ),
        ], FawnSheetColors.hoof);
    },
  );

  /// The snowflake of the catch trick (part of the figure): it drifts down
  /// from above its muzzle to its tongue, always inside the cell.
  (double, void Function()) _flake(
    Canvas canvas,
    RigView view,
    FawnSheetPose p,
  ) {
    final to = view.project(p.head.point((1.26, 0.48, 0)));
    final fromX = math.min(to.dx + 4, 284).toDouble();
    const fromY = 30.0;
    final k = _ease(p.flake);
    final at = Offset(
      math.min(fromX + (to.dx - fromX) * k + 6 * math.sin(p.flake * 7), 284),
      fromY + (to.dy - 8 - fromY) * k,
    );
    return (
      999,
      () {
        canvas
          ..save()
          ..translate(at.dx, at.dy);
        for (final (width, color) in const [
          (6.5, FawnSheetColors.outline),
          (3.0, FawnSheetColors.snow),
        ]) {
          final arms = Path();
          for (var i = 0; i < 6; i++) {
            final a = i * math.pi / 3;
            arms
              ..moveTo(0, 0)
              ..lineTo(12 * math.cos(a), 12 * math.sin(a));
          }
          canvas.drawPath(arms, _stroke(color, width));
        }
        canvas.restore();
      },
    );
  }

  /// The head: the far antler and ear behind the skull, the skull with its
  /// long muzzle, the cream muzzle and cheek, nose, eye, mouth and tear,
  /// then the near ear, the Santa hat on the crown over it, the near
  /// antler and its holly. It goes after the part at depth [after].
  (double, void Function()) _head(
    Canvas canvas,
    RigView view,
    FawnSheetPose p, {
    required double after,
  }) {
    final h = p.head;
    final r = h.r;
    Offset at(RigPoint q) => view.project(h.point(q));
    return (
      math.max(view.depth(h.c), after) + 1,
      () {
        _antler(canvas, view, h, far: true);
        _ear(canvas, view, at, p.ears, r, far: true);
        final skull = <RigShape>[
          (h.c, r, h.c, r),
          (
            h.point((0.5, 0.24, 0)),
            r * 0.4,
            h.point((1.04, 0.32, 0)),
            r * 0.27,
          ),
        ];
        _rig(canvas, view).group(skull, FawnSheetColors.body);
        final muzzle = at((1, 0.46, 0));
        canvas
          ..save()
          ..clipPath(view.path(skull))
          ..save()
          ..translate(muzzle.dx, muzzle.dy)
          ..rotate(h.pitch)
          ..drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: 0.72 * r,
              height: 0.4 * r,
            ),
            Paint()..color = FawnSheetColors.cream,
          )
          ..restore()
          ..drawOval(
            Rect.fromCenter(
              center: at((0.4, 0.34, 0.8)),
              width: 22,
              height: 14,
            ),
            Paint()..color = FawnSheetColors.blush,
          )
          ..restore();
        final nose = at((1.23, 0.2, 0));
        canvas
          ..save()
          ..translate(nose.dx, nose.dy)
          ..rotate(h.pitch)
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 14, height: 11),
            Paint()..color = FawnSheetColors.nose,
          )
          ..restore();
        final eyeAt = at((0.4, -0.06, 0.9).scaled(0.95));
        _eye(canvas, p.eyes, eyeAt, 0.88, r / 50);
        _mouth(canvas, p.mouth, at);
        if (p.tears > 0.05) {
          final drop = 6 * math.sin(p.tearPhase * 2 * math.pi);
          _tear(
            canvas,
            eyeAt + const Offset(2, 12),
            math.max(0, drop).toDouble(),
            p.tears,
          );
        }
        _ear(canvas, view, at, p.ears, r, far: false);
        _hat(canvas, view, p);
        _antler(canvas, view, h, far: false);
        _holly(canvas, at);
      },
    );
  }

  /// A leaf ear in the head's frame, out of the side of the head and back
  /// up when perked (0), hanging when [droop] is 1, flicked up below 0.
  /// The [far] one sits further back, a shade darker, with no pink.
  void _ear(
    Canvas canvas,
    RigView view,
    Offset Function(RigPoint) at,
    double droop,
    double r, {
    required bool far,
  }) {
    final back = far ? -0.16 : 0.0;
    final up = far ? -0.06 : 0.0;
    final side = far ? -1.0 : 1.0;
    final d = droop.clamp(-0.5, 1).toDouble();
    double l(double a, double b) => a + (b - a) * d;
    final b1 = (-0.4 + back, -0.5 + up, 0.6 * side);
    final b2 = (-0.64 + back, -0.16 + up, 0.6 * side);
    final tip = (
      l(-1.58, -1.12) + back,
      l(-0.86, 0.1) + up + (d < 0 ? 0.4 * d : 0),
      0.7 * side,
    );
    final c1 = (l(-1, -0.8) + back, l(-1.04, -0.42) + up, 0.7 * side);
    final c2 = (l(-1.36, -0.84) + back, l(-0.4, 0.16) + up, 0.7 * side);
    final q = [b1, c1, tip, c2, b2].map(at).toList();
    final ear = Path()
      ..moveTo(q[0].dx, q[0].dy)
      ..quadraticBezierTo(q[1].dx, q[1].dy, q[2].dx, q[2].dy)
      ..quadraticBezierTo(q[3].dx, q[3].dy, q[4].dx, q[4].dy)
      ..close();
    _rig(
      canvas,
      view,
    ).outlined(ear, far ? FawnSheetColors.bodyFar : FawnSheetColors.body);
    if (far) return;
    final m = at(b1.lerpTo(b2, 0.5).lerpTo(tip, 0.45));
    final angle = (q[2] - q[0]).direction;
    canvas
      ..save()
      ..clipPath(ear)
      ..translate(m.dx, m.dy)
      ..rotate(angle)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: 0.6 * r, height: 0.2 * r),
        Paint()..color = FawnSheetColors.innerEar,
      )
      ..restore();
  }

  /// A little forked antler on the forehead: a beam with one tine forward.
  /// The [far] one a little further back and a shade darker.
  void _antler(Canvas canvas, RigView view, RigHead h, {required bool far}) {
    final (du, dv) = far ? (-0.24, -0.04) : (0.0, 0.0);
    final z = far ? -0.35 : 0.35;
    // Drawn 25 % bigger than first sketched, from its root (sketch v3).
    RigPoint point(double u, double v) =>
        h.point((0.3 + (u - 0.3) * 1.25 + du, -0.8 + (v + 0.8) * 1.25 + dv, z));
    final r = h.r;
    final root = point(0.3, -0.8);
    final mid = point(0.26, -1.22);
    _rig(canvas, view, line: _line - 1).group([
      (root, r * 0.14, mid, r * 0.115),
      (mid, r * 0.115, point(0.14, -1.66), r * 0.09),
      (mid, r * 0.1, point(0.56, -1.46), r * 0.08),
    ], far ? FawnSheetColors.antlerFar : FawnSheetColors.antler);
  }

  /// The Santa hat on the back of the crown, 20 % bigger than first
  /// sketched (v3): red, its tip flopping back and swinging with
  /// [FawnSheetPose.tassel], with a white fur band, a white pompom and a
  /// tiny golden bell under it; a little snow on it when some has settled.
  void _hat(Canvas canvas, RigView view, FawnSheetPose p) {
    final h = p.head;
    final r = h.r;
    Offset at(RigPoint q) => view.project(h.point(q));
    final s = p.tassel.clamp(-1, 1).toDouble();
    RigPoint big(double u, double v) =>
        (-0.35 + (u + 0.35) * 1.2, -0.73 + (v + 0.73) * 1.2, 0);
    final a = at(big(-0.86, -0.48));
    final b = at(big(0.16, -0.98));
    final k = at(big(-0.18, -2));
    final tip = at(big(-1.2 + 0.22 * s, -1.12 + 0.1 * s.abs()));
    final k2 = at(big(-0.72, -1.1));
    final hat = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..quadraticBezierTo(k.dx, k.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(k2.dx, k2.dy, a.dx, a.dy)
      ..close();
    _rig(canvas, view, line: _line - 1).outlined(hat, FawnSheetColors.hat);
    _rig(canvas, view, line: 3).group([
      (h.point(big(-0.86, -0.48)), r * 0.2, h.point(big(0.16, -0.98)), r * 0.2),
    ], FawnSheetColors.fur);
    final bell = tip + Offset(2, r * 0.26);
    _blob(canvas, bell, r * 0.1, r * 0.1, FawnSheetColors.bell);
    canvas.drawLine(
      bell + const Offset(-2, 1),
      bell + const Offset(2, 1),
      _stroke(FawnSheetColors.outline, 1.5),
    );
    _blob(canvas, tip, r * 0.2, r * 0.2, FawnSheetColors.fur, width: 6);
    if (p.snow > 0.02) {
      _blob(
        canvas,
        at((-0.36, -1.42, 0)),
        12 * p.snow,
        6 * p.snow,
        FawnSheetColors.snow,
        rotation: -0.5,
      );
    }
  }

  /// Two holly leaves and three berries at the root of the near antler.
  void _holly(Canvas canvas, Offset Function(RigPoint) at) {
    _blob(
      canvas,
      at((0.5, -1, 0.35)),
      9,
      4.5,
      FawnSheetColors.holly,
      width: 2.5,
      rotation: -0.5,
    );
    _blob(
      canvas,
      at((0.16, -1.04, 0.35)),
      9,
      4.5,
      FawnSheetColors.holly,
      width: 2.5,
      rotation: 0.5,
    );
    for (final (u, v) in const [(0.32, -1.0), (0.4, -0.92), (0.24, -0.92)]) {
      _blob(
        canvas,
        at((u, v, 0.35)),
        3.6,
        3.6,
        FawnSheetColors.berry,
        width: 2,
      );
    }
  }

  /// The eye at its centre, with its horizontal squash and its size: big,
  /// round and dark with two shines, or an arc or a line when closed.
  void _eye(
    Canvas canvas,
    FawnSheetEyes eyes,
    Offset at,
    double squash,
    double size,
  ) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(squash * size, size);
    final line = _stroke(FawnSheetColors.eye, 4);
    switch (eyes) {
      case FawnSheetEyes.closed:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, -3), radius: 9),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          line,
        );
      case FawnSheetEyes.happy:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 6), radius: 9),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          line,
        );
      case FawnSheetEyes.blink:
        canvas.drawLine(const Offset(-9, 1), const Offset(9, 1), line);
      case FawnSheetEyes.open || FawnSheetEyes.sad:
        final shine = Paint()..color = FawnSheetColors.shine;
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 20, height: 25),
            Paint()..color = FawnSheetColors.eye,
          )
          ..drawCircle(const Offset(3.5, -4.5), 3.6, shine)
          ..drawCircle(const Offset(-2.5, 5), 1.8, shine);
        if (eyes == FawnSheetEyes.sad) {
          canvas.drawLine(
            const Offset(-10, -22),
            const Offset(9, -27),
            _stroke(FawnSheetColors.outline, 3.5),
          );
        }
    }
    canvas.restore();
  }

  /// The mouth under the nose ([at] takes points of the head's frame): a
  /// wide smile curling up at the back, a sad curve, the tongue out to
  /// catch a snowflake, or a small open mouth with its tongue.
  void _mouth(
    Canvas canvas,
    FawnSheetMouth mouth,
    Offset Function(RigPoint) at,
  ) {
    final ink = _stroke(FawnSheetColors.outline, 2.6);
    final corner = at((0.98, 0.42, 0));
    switch (mouth) {
      case FawnSheetMouth.none:
        return;
      case FawnSheetMouth.sad:
        final end = at((0.8, 0.52, 0));
        final c = at((0.9, 0.42, 0));
        canvas.drawPath(
          Path()
            ..moveTo(corner.dx, corner.dy)
            ..quadraticBezierTo(c.dx, c.dy, end.dx, end.dy),
          ink,
        );
      case FawnSheetMouth.smile:
        final a = at((1.04, 0.4, 0));
        final c = at((0.92, 0.62, 0));
        final end = at((0.74, 0.42, 0));
        final curl = at((0.72, 0.36, 0));
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..quadraticBezierTo(c.dx, c.dy, end.dx, end.dy)
            ..lineTo(curl.dx, curl.dy),
          _stroke(FawnSheetColors.outline, 3),
        );
      case FawnSheetMouth.lick:
        final a = at((1.06, 0.44, 0));
        final b = at((1.2, 0.36, 0));
        final mid = (a + b) / 2;
        final tongue = Rect.fromCenter(
          center: Offset.zero,
          width: 14,
          height: 9,
        );
        canvas
          ..save()
          ..translate(mid.dx, mid.dy)
          ..rotate((b - a).direction)
          ..drawOval(tongue, Paint()..color = FawnSheetColors.tongue)
          ..drawOval(tongue, _stroke(FawnSheetColors.outline, 2))
          ..restore();
      case FawnSheetMouth.open:
        final low = at((0.9, 0.56, 0));
        final back = at((0.8, 0.46, 0));
        final shape = Path()
          ..moveTo(corner.dx, corner.dy)
          ..quadraticBezierTo(low.dx + 4, low.dy + 2, low.dx, low.dy)
          ..quadraticBezierTo(back.dx, low.dy, back.dx, back.dy)
          ..close();
        canvas
          ..drawPath(shape, Paint()..color = FawnSheetColors.outline)
          ..save()
          ..clipPath(shape)
          ..drawOval(
            Rect.fromCenter(center: low, width: 10, height: 7),
            Paint()..color = FawnSheetColors.tongue,
          )
          ..restore()
          ..drawPath(shape, ink);
    }
  }

  /// A tear stuck under the eye, bobbing down by [drop].
  void _tear(Canvas canvas, Offset at, double drop, double alpha) {
    final Offset(dx: x, dy: y) = at;
    final path = Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(x + 7, y + 9 + drop, x, y + 14 + drop)
      ..quadraticBezierTo(x - 7, y + 9 + drop, x, y)
      ..close();
    canvas
      ..drawPath(
        path,
        Paint()..color = FawnSheetColors.tear.withValues(alpha: alpha),
      )
      ..drawPath(path, _stroke(FawnSheetColors.outline, 2.5));
  }

  /// An ellipse at [at] with its outline ([width] wide, half of it showing
  /// outside), then its fill.
  static void _blob(
    Canvas canvas,
    Offset at,
    double rx,
    double ry,
    Color fill, {
    double width = 3,
    double rotation = 0,
  }) {
    final oval = Rect.fromCenter(
      center: Offset.zero,
      width: 2 * rx,
      height: 2 * ry,
    );
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(rotation)
      ..drawOval(oval, _stroke(FawnSheetColors.outline, width))
      ..drawOval(oval, Paint()..color = fill)
      ..restore();
  }

  /// The rig's painter for this frame: every part outlined in
  /// [FawnSheetColors.outline], [line] wide.
  static RigPainter _rig(Canvas canvas, RigView view, {double line = _line}) =>
      RigPainter(canvas, view, outline: FawnSheetColors.outline, line: line);

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  static double _ease(double t) =>
      t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
}
