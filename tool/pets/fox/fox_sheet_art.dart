import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import 'fox_sheet_colors.dart';
import 'fox_sheet_eyes.dart';
import 'fox_sheet_head.dart';
import 'fox_sheet_leg.dart';
import 'fox_sheet_mouth.dart';
import 'fox_sheet_point.dart';
import 'fox_sheet_pose.dart';
import 'fox_sheet_view.dart';

/// The Little fox, redrawn in pure profile with the crear-mascota skill
/// (redo mode), from the sketch the user approved on 2026-12-13: a kawaii
/// orange fox built as a small 3D rig of balls and tapered capsules
/// (body, neck, head with its snout, cone ears, two-part legs with a
/// teardrop thigh, a Bézier tail), turned round its axis and projected. In
/// profile it shows one eye, the snout grows out of the head, the far ear
/// peeks out behind the near one and the far legs sit apart and a shade
/// darker; turning, it goes through three-quarter, front and back views.
/// It trots; its tricks are waving (the gentle one), a turn on the spot,
/// sitting and wagging its tail, and chasing its tail.
///
/// The sheet lives in `assets/pets/fox/`; the fox test checks that it is
/// the one this code draws.
class FoxSheetArt implements PetSheetArt {
  new();

  static const int _ground = 318;

  /// The outline round every part: drawn outside its fill.
  static const double _line = 5;
  static const double _paw = 9;

  /// The frames of each row (milliseconds each), as in the sketch.
  static const Map<String, List<int>> _rows = {
    'walk': [100, 100, 100, 100, 100, 100, 100, 100],
    'idle': [3850, 150],
    'sad-enter': [120, 120, 120, 120],
    'sad': [200, 200, 200, 200, 200, 200, 200, 200],
    'sleep-enter': [120, 120, 120, 120, 120, 120],
    'sleep': [400, 400, 400, 400, 400, 400, 400, 400],
    'trick-wave': [167, 167, 167, 167, 167, 167, 167, 167, 167, 167, 167, 167],
    'trick-spin': [120, 120, 120, 120, 120, 120, 120, 120, 120, 120],
    'trick-sit-wag': [
      150,
      150,
      150,
      150,
      150,
      150,
      150,
      150,
      150,
      150,
      150,
      150,
    ],
    'trick-chase-tail': [
      110,
      110,
      110,
      110,
      110,
      110,
      110,
      110,
      110,
      110,
      110,
      110,
    ],
  };

  /// The ears, in the head's frame: base, tip up, tip laid back, and the
  /// side (−1 far, 1 near). The far one sits further back, so it peeks out
  /// behind the near one in profile.
  static const List<(FoxPoint, FoxPoint, FoxPoint, double)> _ears = [
    ((-0.42, -0.64, -0.48), (-0.66, -1.62, -0.6), (-1.42, -0.92, -0.7), -1),
    ((0, -0.74, 0.48), (-0.16, -1.74, 0.6), (-1.12, -1.1, 0.7), 1),
  ];

  @override
  final PetSheetManifest manifest = PetSheetManifest(
    id: 'fox',
    name: (es: 'Zorrito', en: 'Little fox'),
    semantics: (
      es:
          'Animación decorativa: un zorrito que pasea feliz y llora cuando '
          'hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a little fox that walks happily and cries '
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
          gentle: state == 'trick-wave',
        ),
    ],
  );

  @override
  void paint(Canvas canvas, String state, int frame) {
    final p = FoxSheetPose.of(state, frame, _rows[state]!.length);
    final view = FoxSheetView(p.yaw);
    // A leg on the side of the body turned away from the viewer is the far
    // one, a shade darker (facing left, the legs swap sides).
    // Far to near: each part with its depth; ties keep this order.
    final parts = <(double, void Function())>[
      _body(canvas, view, p),
      for (final leg in p.legs)
        _leg(canvas, view, leg, far: view.facing((0, 0, leg.hip.$3)) < 0),
      _tail(canvas, view, p),
      _head(canvas, view, p),
    ];
    final order = [for (var i = 0; i < parts.length; i++) i]
      ..sort((a, b) {
        final byDepth = parts[a].$1.compareTo(parts[b].$1);
        return byDepth != 0 ? byDepth : a.compareTo(b);
      });
    for (final i in order) {
      parts[i].$2();
    }
  }

  (double, void Function()) _body(
    Canvas canvas,
    FoxSheetView view,
    FoxSheetPose p,
  ) {
    // Breathing, it grows upwards: its belly stays on the ground.
    final grow = 1 + 0.035 * p.breathe;
    final rumpR = p.rumpR * grow;
    final chestR = p.chestR * grow;
    final rump = p.rump + (0, -(rumpR - p.rumpR), 0);
    final chest = p.chest + (0, -(chestR - p.chestR), 0);
    final h = p.head;
    final body = <FoxSheetShape>[
      (rump, rumpR, chest, chestR),
      (chest + (6, -16, 0), 22, h.point((-0.1, 0.55, 0)), 22),
    ];
    return (
      (view.depth(rump) + view.depth(chest)) / 2,
      () {
        _group(canvas, view, body, FoxSheetColors.body);
        // The cream throat and chest, unless it shows its back.
        if (view.facing((1, 0, 0)) > -0.35) {
          _fillInside(canvas, view, body, [
            (chest + (16, 14, 0), 20, h.point((0.1, 0.75, 0)), 14),
          ], FoxSheetColors.cream);
        }
      },
    );
  }

  (double, void Function()) _leg(
    Canvas canvas,
    FoxSheetView view,
    FoxSheetLeg leg, {
    required bool far,
  }) {
    final knee = _knee(leg);
    final sock = knee.lerpTo(leg.paw, 0.45);
    final toe = leg.paw + (7, 1, 0);
    // The hind leg grows from a teardrop thigh; the front one from the
    // elbow.
    final top = leg.hind
        ? (leg.hip + (2, -10, leg.hip.$3.sign * 3), 18.0)
        : (leg.hip + (0, -4, 0), 12.5);
    return (
      (view.depth(leg.hip) + view.depth(leg.paw)) / 2,
      () {
        _group(canvas, view, [
          (top.$1, top.$2, knee, 9.5),
          (knee, 9.5, sock, 9),
        ], far ? FoxSheetColors.bodyShade : FoxSheetColors.body);
        _group(canvas, view, [
          (sock, 9, leg.paw, _paw),
          (leg.paw, _paw, toe, 8.5),
        ], far ? FoxSheetColors.socksShade : FoxSheetColors.socks);
      },
    );
  }

  /// Where the knee bends, backwards, for the leg to reach its paw; the leg
  /// straight if it cannot, or if the knee would go under the paw.
  static FoxPoint _knee(FoxSheetLeg leg) {
    final (hx, hy, hz) = leg.hip;
    final (px, py, pz) = leg.paw;
    final dx = px - hx;
    final dy = py - hy;
    final d = math.sqrt(dx * dx + dy * dy);
    final z = (hz + pz) / 2;
    final straight = (
      hx + dx * leg.l1 / (leg.l1 + leg.l2),
      hy + dy * leg.l1 / (leg.l1 + leg.l2),
      z,
    );
    if (d >= leg.l1 + leg.l2 - 0.01) return straight;
    final a = math.atan2(dy, dx);
    final cosA =
        (leg.l1 * leg.l1 + d * d - leg.l2 * leg.l2) /
        (2 * leg.l1 * math.max(d, 0.01));
    final bend = a + math.acos(cosA.clamp(-1, 1));
    final knee = (
      hx + leg.l1 * math.cos(bend),
      hy + leg.l1 * math.sin(bend),
      z,
    );
    return knee.$2 > py - 3 ? straight : knee;
  }

  /// The bushy tail along its Bézier, thickest a third of the way, the last
  /// third cream.
  (double, void Function()) _tail(
    Canvas canvas,
    FoxSheetView view,
    FoxSheetPose p,
  ) {
    const n = 14;
    final points = [for (var i = 0; i < n; i++) _bezier(p.tail, i / (n - 1))];
    double radius(int i) =>
        p.fluff * (8 + 16 * math.sin(math.pi * (0.1 + 0.85 * i / (n - 1))));
    final segments = [
      for (var i = 0; i < n - 1; i++)
        (points[i], radius(i), points[i + 1], radius(i + 1)),
    ];
    final tip = [
      for (final (i, s) in segments.indexed)
        if (i >= n * 0.68) s,
    ];
    final depth = points.fold<double>(0, (sum, q) => sum + view.depth(q)) / n;
    return (
      depth,
      () {
        _group(canvas, view, segments, FoxSheetColors.body);
        _fillInside(canvas, view, segments, tip, FoxSheetColors.cream);
      },
    );
  }

  static FoxPoint _bezier(List<FoxPoint> c, double t) {
    final m = 1 - t;
    return c[0].scaled(m * m * m) +
        c[1].scaled(3 * m * m * t) +
        c[2].scaled(3 * m * t * t) +
        c[3].scaled(t * t * t);
  }

  /// The head with its ears behind it, the cream lower face, and the eyes,
  /// cheeks, nose, mouth and tears that face the viewer.
  (double, void Function()) _head(
    Canvas canvas,
    FoxSheetView view,
    FoxSheetPose p,
  ) {
    final h = p.head;
    final r = h.r;
    final forward = view.facing(h.direction((1, 0, 0)));
    return (
      view.depth(h.c) + 1,
      () {
        final ears = [..._ears]
          ..sort(
            (a, b) => view
                .facing(h.direction(a.$1))
                .compareTo(view.facing(h.direction(b.$1))),
          );
        for (final (base, up, back, side) in ears) {
          _ear(
            canvas,
            view,
            p,
            h.point(base),
            h.point(up.lerpTo(back, p.earDroop)),
            side,
          );
        }
        final head = <FoxSheetShape>[
          (h.c, r, h.c, r),
          (
            h.point((0.45, 0.28, 0)),
            0.36 * r,
            h.point((1.18, 0.34, 0)),
            0.17 * r,
          ),
        ];
        _group(canvas, view, head, FoxSheetColors.body);
        if (forward > -0.5) {
          _fillInside(canvas, view, head, [
            (
              h.point((0.1, 0.64, 0)),
              0.5 * r,
              h.point((1.22, 0.44, 0)),
              0.15 * r,
            ),
          ], FoxSheetColors.cream);
        }
        // Each cheek and eye only where it faces the viewer.
        for (final side in [1.0, -1.0]) {
          final n = (0.32, 0.42, 0.85 * side);
          final v = view.facing(h.direction(n));
          if (v > 0.15) {
            canvas.drawOval(
              Rect.fromCenter(
                center: view.project(h.point(n.scaled(0.95))),
                width: 18 * math.sqrt(v),
                height: 12,
              ),
              Paint()..color = FoxSheetColors.blush,
            );
          }
        }
        final eyes = [
          for (final side in [1.0, -1.0])
            if (view.facing(h.direction((0.5, -0.1, 0.86 * side))) case final v
                when v > 0.12)
              (view.project(h.point((0.45, -0.09, 0.774 * side))), v),
        ];
        for (final (at, v) in eyes) {
          _eye(canvas, p.eyes, at, math.max(0.35, math.sqrt(v)), r / 50);
        }
        if (forward > -0.3) {
          canvas.drawOval(
            Rect.fromCenter(
              center: view.project(h.point((1.33, 0.27, 0))),
              width: 15,
              height: 13,
            ),
            Paint()..color = FoxSheetColors.outline,
          );
          _mouth(
            canvas,
            p.mouth,
            (q) => view.project(h.point(q)),
            front: forward > 0.6,
          );
        }
        if (p.tears > 0.05) {
          final k = 6 * math.sin(p.tearPhase * 2 * math.pi);
          for (final (i, (at, v)) in eyes.indexed) {
            _tear(
              canvas,
              at + const Offset(0, 13),
              math.max(0, i == 0 ? k : -k).toDouble(),
              math.sqrt(v),
              p.tears,
            );
          }
        }
      },
    );
  }

  /// A cone ear from [base] to [tip], with the inside showing as much as
  /// its opening faces the viewer.
  void _ear(
    Canvas canvas,
    FoxSheetView view,
    FoxSheetPose p,
    FoxPoint base,
    FoxPoint tip,
    double side,
  ) {
    final h = p.head;
    _group(canvas, view, [(base, 0.34 * h.r, tip, 3)], FoxSheetColors.body);
    final v = view.facing(h.direction((1, 0, 0.35 * side)));
    if (v <= 0.05) return;
    final inner = base.lerpTo(tip, 0.2) + h.direction((0.07 * h.r, 0, 0));
    final width = 0.34 * h.r * 0.55 * math.min(1, v * 1.4 + 0.25);
    canvas.drawPath(
      view.path([(inner, width, base.lerpTo(tip, 0.82), 1.5)]),
      Paint()..color = FoxSheetColors.earInner,
    );
  }

  /// An eye at its centre, its horizontal squash (it turns away) and its
  /// size.
  void _eye(
    Canvas canvas,
    FoxSheetEyes eyes,
    Offset at,
    double squash,
    double size,
  ) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(squash * size, size);
    final ink = _ink(4.5);
    switch (eyes) {
      case FoxSheetEyes.closed:
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: 9),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case FoxSheetEyes.blink:
        canvas.drawLine(const Offset(-9, 2), const Offset(9, 2), ink);
      case FoxSheetEyes.open || FoxSheetEyes.sad:
        final shine = Paint()..color = FoxSheetColors.shine;
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 21, height: 26),
            Paint()..color = FoxSheetColors.outline,
          )
          ..drawCircle(const Offset(3, -4.5), 4.2, shine)
          ..drawCircle(const Offset(-3, 4.5), 2, shine);
        if (eyes == FoxSheetEyes.sad) {
          canvas.drawLine(
            const Offset(-11, -18),
            const Offset(9, -22),
            _ink(4),
          );
        }
    }
    canvas.restore();
  }

  /// The mouth, on the underside of the snout: in profile it follows the
  /// jaw ([at] takes points of the head's frame); facing the viewer, a
  /// small mouth under the nose.
  void _mouth(
    Canvas canvas,
    FoxSheetMouth mouth,
    Offset Function(FoxPoint) at, {
    required bool front,
  }) {
    if (mouth == FoxSheetMouth.none) return;
    final ink = _ink(3.5);
    if (front) {
      final c = at((1.2, 0.46, 0));
      switch (mouth) {
        case FoxSheetMouth.smile:
          canvas.drawArc(
            Rect.fromCircle(center: c + const Offset(0, -4), radius: 5),
            0.15 * math.pi,
            0.7 * math.pi,
            false,
            ink,
          );
        case FoxSheetMouth.sad:
          canvas.drawArc(
            Rect.fromCircle(center: c + const Offset(0, 3), radius: 5),
            1.15 * math.pi,
            0.7 * math.pi,
            false,
            ink,
          );
        case FoxSheetMouth.open:
          final rect = Rect.fromCenter(center: c, width: 9, height: 11);
          canvas
            ..drawOval(rect, Paint()..color = FoxSheetColors.tongue)
            ..drawOval(rect, ink);
        case FoxSheetMouth.none:
      }
      return;
    }
    switch (mouth) {
      case FoxSheetMouth.smile || FoxSheetMouth.sad:
        final a = at((0.74, 0.44, 0));
        final b = at((1.06, 0.43, 0));
        final c = at(
          mouth == FoxSheetMouth.smile ? (0.86, 0.5, 0) : (0.9, 0.38, 0),
        );
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..quadraticBezierTo(c.dx, c.dy, b.dx, b.dy),
          ink,
        );
      case FoxSheetMouth.open:
        // A small wedge along the jaw, dark inside, the tongue at its floor.
        final a = at((0.72, 0.42, 0));
        final b = at((1.1, 0.4, 0));
        final d = at((0.98, 0.52, 0));
        final e = at((0.8, 0.52, 0));
        final wedge = Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..quadraticBezierTo(d.dx, d.dy, e.dx, e.dy)
          ..close();
        canvas
          ..drawPath(wedge, Paint()..color = FoxSheetColors.outline)
          ..save()
          ..clipPath(wedge)
          ..drawOval(
            Rect.fromCenter(center: at((0.9, 0.52, 0)), width: 18, height: 10),
            Paint()..color = FoxSheetColors.tongue,
          )
          ..restore()
          ..drawPath(wedge, ink);
      case FoxSheetMouth.none:
    }
  }

  /// A tear stuck under an eye, bobbing down by [drop].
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
        Paint()..color = FoxSheetColors.tear.withValues(alpha: alpha),
      )
      ..drawPath(path, _ink(2.5));
  }

  /// [shapes] as one part: an outline round their union, then the fill, so
  /// they show no seams between them.
  static void _group(
    Canvas canvas,
    FoxSheetView view,
    List<FoxSheetShape> shapes,
    Color fill,
  ) {
    final path = view.path(shapes);
    canvas
      ..drawPath(path, _ink(2 * _line))
      ..drawPath(path, Paint()..color = fill);
  }

  /// [shapes] filled with [fill], only inside [within].
  static void _fillInside(
    Canvas canvas,
    FoxSheetView view,
    List<FoxSheetShape> within,
    List<FoxSheetShape> shapes,
    Color fill,
  ) {
    canvas
      ..save()
      ..clipPath(view.path(within))
      ..drawPath(view.path(shapes), Paint()..color = fill)
      ..restore();
  }

  static Paint _ink(double width) => Paint()
    ..color = FoxSheetColors.outline
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
}
