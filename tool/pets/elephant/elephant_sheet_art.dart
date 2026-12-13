import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import '../../pet_sheet/rig/rig_curve.dart';
import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_painter.dart';
import '../../pet_sheet/rig/rig_point.dart';
import '../../pet_sheet/rig/rig_view.dart';
import 'elephant_sheet_colors.dart';
import 'elephant_sheet_eyes.dart';
import 'elephant_sheet_leg.dart';
import 'elephant_sheet_mouth.dart';
import 'elephant_sheet_pose.dart';

/// The Little elephant, redrawn in pure profile with the crear-mascota
/// skill (redo mode), from the sketch the user approved on 2026-12-13: a
/// kawaii blue-grey elephant built, like the Little fox and the Little
/// bunny, as a small 3D rig of balls and tapered capsules (a barrel body,
/// a big head whose trunk is capsules along a curve, in one outline with
/// it, flat fan ears hinged at their front edge, thick legs with three
/// toenails, a thin tail with its tuft), turned round its axis and
/// projected. In profile it shows one eye, the near ear is a fan behind
/// it, the far ear peeks out behind, and the legs go by pairs, each far
/// one beside its near one and a shade darker. It walks slowly, one foot
/// up at a time; its tricks are waving its trunk (the gentle one),
/// flapping its ears, rearing up and trumpeting.
///
/// The sheet lives in `assets/pets/elephant/`; the elephant test checks
/// that it is the one this code draws.
class ElephantSheetArt implements PetSheetArt {
  new();

  static const int _ground = 318;

  /// The outline round every part: drawn outside its fill.
  static const double _line = 5;
  static const double _foot = 14;

  /// The frames of each row (milliseconds each), as in the sketch.
  static final Map<String, List<int>> _rows = {
    'walk': List.filled(8, 130),
    'idle': [3850, 150],
    'sad-enter': List.filled(4, 120),
    'sad': List.filled(8, 200),
    'sleep-enter': List.filled(6, 120),
    'sleep': List.filled(8, 400),
    'trick-trunk-wave': List.filled(12, 167),
    'trick-ear-flap': List.filled(10, 110),
    'trick-rear-up': List.filled(12, 130),
    'trick-trumpet': List.filled(12, 140),
  };

  /// The trunk's spine in the head's frame: hanging, raised and resting on
  /// the ground.
  static const List<RigPoint> _trunkDown = [
    (0.8, 0.22, 0),
    (1.22, 0.5, 0),
    (1.2, 1.05, 0),
    (1.08, 1.42, 0),
  ];
  static const List<RigPoint> _trunkUp = [
    (0.8, 0.22, 0),
    (1.32, 0.1, 0),
    (1.52, -0.4, 0),
    (1.36, -0.88, 0),
  ];
  static const List<RigPoint> _trunkRest = [
    (0.8, 0.22, 0),
    (1.18, 0.6, 0),
    (1.4, 0.98, 0),
    (1.68, 0.98, 0),
  ];
  static const int _trunkSegments = 12;

  /// The fan ear's outline in the head's side plane (u forward, v down),
  /// its front edge at u = −0.05.
  static const List<(double, double)> _earOutline = [
    (-0.05, -0.55),
    (-0.5, -0.74),
    (-0.95, -0.36),
    (-0.9, 0.28),
    (-0.5, 0.86),
    (-0.12, 0.5),
  ];

  @override
  final PetSheetManifest manifest = PetSheetManifest(
    id: 'elephant',
    name: (es: 'Elefantito', en: 'Little elephant'),
    semantics: (
      es:
          'Animación decorativa: un elefantito que pasea feliz y llora '
          'cuando hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a little elephant that walks happily and '
          'cries when it is too noisy. The level is on the meter.',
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
          gentle: state == 'trick-trunk-wave',
        ),
    ],
  );

  @override
  void paint(Canvas canvas, String state, int frame) {
    final p = ElephantSheetPose.of(state, frame, _rows[state]!.length);
    final view = RigView(0);
    final body = _body(canvas, view, p);
    // A leg on the side turned away from the viewer is a shade darker.
    bool far(RigPoint q) => view.facing((0, 0, q.$3)) < 0;
    // Far to near: each part with its depth; ties keep this order. The
    // head goes after the body, so that the neck never crosses it.
    RigPainter.farToNear([
      body,
      _tail(canvas, view, p),
      for (final leg in p.legs) _leg(canvas, view, leg, far: far(leg.hip)),
      _head(canvas, view, p, after: body.$1),
    ]);
  }

  (double, void Function()) _body(
    Canvas canvas,
    RigView view,
    ElephantSheetPose p,
  ) {
    // Breathing, it grows upwards: its belly stays on the ground.
    final grow = 1 + 0.03 * p.breathe;
    final rumpR = p.rumpR * grow;
    final chestR = p.chestR * grow;
    final rump = p.rump + (0, -(rumpR - p.rumpR), 0);
    final chest = p.chest + (0, -(chestR - p.chestR), 0);
    final body = <RigShape>[
      (rump, rumpR, chest, chestR),
      (chest + (8, -14, 0), 30, p.head.point((-0.25, 0.45, 0)), 30),
    ];
    return (
      (view.depth(rump) + view.depth(chest)) / 2,
      () {
        _rig(canvas, view).group(body, ElephantSheetColors.body);
        // The pale belly, unless it shows its back.
        if (view.facing((1, 0, 0)) > -0.35) {
          _rig(canvas, view).fillInside(body, [
            (rump + (14, 40, 0), 22, chest + (-6, 40, 0), 22),
          ], ElephantSheetColors.belly);
        }
      },
    );
  }

  /// The thin tail, a line in the outline's colour, with a dark tuft.
  (double, void Function()) _tail(
    Canvas canvas,
    RigView view,
    ElephantSheetPose p,
  ) {
    const n = 10;
    final points = [
      for (var i = 0; i <= n; i++) view.project(p.tail.bezier(i / n)),
    ];
    return (
      view.depth(p.tail.first) - 1,
      () {
        canvas.drawPoints(
          PointMode.polygon,
          points,
          _stroke(ElephantSheetColors.outline, 4),
        );
        final end = points[n];
        final angle = (end - points[n - 1]).direction;
        canvas
          ..save()
          ..translate(end.dx, end.dy)
          ..rotate(angle - math.pi / 2)
          ..drawPath(
            Path()
              ..moveTo(-3, -2)
              ..quadraticBezierTo(-7, 8, 0, 11)
              ..quadraticBezierTo(7, 8, 3, -2)
              ..close(),
            Paint()..color = ElephantSheetColors.outline,
          )
          ..restore();
      },
    );
  }

  /// A thick pillar from the hip through the knee to the foot; the near
  /// ones show three toenails.
  (double, void Function()) _leg(
    Canvas canvas,
    RigView view,
    ElephantSheetLeg leg, {
    required bool far,
  }) => (
    (view.depth(leg.hip) + view.depth(leg.foot)) / 2,
    () {
      final knee = leg.hip.lerpTo(leg.foot, 0.5) + (leg.bend, 0, 0);
      _rig(canvas, view).group([
        (leg.hip + (0, -8, 0), 17, knee, 15.5),
        (knee, 15.5, leg.foot, _foot),
      ], far ? ElephantSheetColors.bodyShade : ElephantSheetColors.body);
      if (far) return;
      for (final dx in [-2.0, 5.0, 11.0]) {
        final nail = Rect.fromCenter(
          center: view.project(leg.foot + (dx, 8 - (dx - 4).abs() * 0.25, 0)),
          width: 6.4,
          height: 5.2,
        );
        canvas
          ..drawOval(nail, Paint()..color = ElephantSheetColors.toenail)
          ..drawOval(nail, _stroke(ElephantSheetColors.outline, 1.5));
      }
    },
  );

  /// The head: the far ear, the skull with its trunk, the near ear, and
  /// the cheeks, eyes, mouth and tears that face the viewer. It goes after
  /// the part at depth [after].
  (double, void Function()) _head(
    Canvas canvas,
    RigView view,
    ElephantSheetPose p, {
    required double after,
  }) {
    final h = p.head;
    final r = h.r;
    final forward = view.facing(h.direction((1, 0, 0)));
    return (
      math.max(view.depth(h.c), after) + 1,
      () {
        final sides = [1.0, -1.0]
          ..sort(
            (a, b) => view.facing((0, 0, a)).compareTo(view.facing((0, 0, b))),
          );
        _ear(canvas, view, p, sides.first);
        final spine = _trunkSpine(p);
        double radius(double t) => r * (0.3 + (0.14 - 0.3) * t);
        const n = _trunkSegments;
        final head = <RigShape>[
          (h.c, r, h.c, r),
          for (var i = 0; i < n; i++)
            (
              h.point(spine.bezier(i / n)),
              radius(i / n),
              h.point(spine.bezier((i + 1) / n)),
              radius((i + 1) / n),
            ),
        ];
        _rig(canvas, view).group(head, ElephantSheetColors.body);
        Offset along(double t) => view.project(h.point(spine.bezier(t)));
        // The trunk's rings, and the opening at its tip.
        final ring = _stroke(ElephantSheetColors.outline, 2.2);
        for (var i = 5; i < n; i += 2) {
          final t = i / n;
          final a = along(t);
          final across = (along(t + 0.01) - a).direction + math.pi / 2;
          final w = Offset.fromDirection(across, radius(t) * 0.75);
          canvas.drawLine(a - w, a + w, ring);
        }
        final tip = along(1);
        canvas
          ..save()
          ..translate(tip.dx, tip.dy)
          ..rotate((tip - along(0.97)).direction)
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 5, height: r * 0.24),
            Paint()..color = ElephantSheetColors.outline,
          )
          ..restore();
        // Three hairs on top.
        final hair = _stroke(ElephantSheetColors.outline, 2.5);
        for (final du in [-0.22, -0.08, 0.06]) {
          final a = view.project(h.point((du, -0.98, 0)));
          final b = view.project(h.point((du - 0.04, -1.2, 0)));
          canvas.drawPath(
            Path()
              ..moveTo(a.dx, a.dy)
              ..quadraticBezierTo(b.dx + 5, b.dy, b.dx, b.dy),
            hair,
          );
        }
        _ear(canvas, view, p, sides.last);
        // Each cheek and eye only where it faces the viewer.
        for (final side in [1.0, -1.0]) {
          final cheek = (0.5, 0.32, 0.8 * side);
          final v = view.facing(h.direction(cheek));
          if (v > 0.15) {
            canvas.drawOval(
              Rect.fromCenter(
                center: view.project(h.point(cheek.scaled(0.97))),
                width: 18 * math.sqrt(v),
                height: 12,
              ),
              Paint()..color = ElephantSheetColors.blush,
            );
          }
        }
        final eyes = [
          for (final side in [1.0, -1.0])
            if (view.facing(h.direction((0.46, -0.14, 0.88 * side)))
                case final v when v > 0.12)
              (
                view.project(h.point((0.46, -0.14, 0.88 * side).scaled(0.93))),
                v,
              ),
        ];
        for (final (at, v) in eyes) {
          _eye(canvas, p.eyes, at, math.max(0.35, math.sqrt(v)), r / 46);
        }
        if (forward > -0.3) {
          _mouth(canvas, p.mouth, (q) => view.project(h.point(q)));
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

  /// The trunk's spine for the pose, in the head's frame.
  static List<RigPoint> _trunkSpine(ElephantSheetPose p) {
    final k = p.trunk;
    final to = k >= 0 ? _trunkUp : _trunkRest;
    final spine = [
      for (var i = 0; i < 4; i++) _trunkDown[i].lerpTo(to[i], k.abs()),
    ];
    spine[2] += (0.16 * p.wave, 0, 0);
    spine[3] += (0.3 * p.wave, -0.1 * p.wave.abs(), 0);
    return spine;
  }

  /// The fan ear on [side] (1 near, −1 far), flat against the head and
  /// opened on its front edge; the far one sits a little further back.
  /// The near one is skin with its pink inside, the far one a shade
  /// darker.
  void _ear(Canvas canvas, RigView view, ElephantSheetPose p, double side) {
    final back = side < 0 ? 0.12 : 0.0;
    final c = math.cos(p.ear);
    final s = math.sin(p.ear);
    final points = [
      for (final (u, v) in _earOutline)
        () {
          final du = u + 0.05 - back;
          return view.project(
            p.head.point((
              -0.05 + du * c,
              v - back * 0.6,
              side * (0.8 - du * s),
            )),
          );
        }(),
    ];
    final near = view.facing((0, 0, side)) >= 0;
    _rig(canvas, view).outlined(
      _blob(points),
      near ? ElephantSheetColors.body : ElephantSheetColors.bodyShade,
    );
    if (!near) return;
    final centre = points.reduce((a, b) => a + b) / points.length.toDouble();
    canvas.drawPath(
      _blob([
        for (final q in points)
          Offset(
            centre.dx + (q.dx - centre.dx) * 0.62 + 2,
            centre.dy + (q.dy - centre.dy) * 0.66,
          ),
      ]),
      Paint()..color = ElephantSheetColors.earInner,
    );
  }

  /// A rounded closed outline through the midpoints of [points].
  static Path _blob(List<Offset> points) {
    final n = points.length;
    Offset mid(int i) => (points[i] + points[(i + 1) % n]) / 2;
    final start = mid(n - 1);
    final path = Path()..moveTo(start.dx, start.dy);
    for (var i = 0; i < n; i++) {
      final m = mid(i);
      path.quadraticBezierTo(points[i].dx, points[i].dy, m.dx, m.dy);
    }
    return path..close();
  }

  /// An eye at its centre, its horizontal squash (it turns away) and its
  /// size.
  void _eye(
    Canvas canvas,
    ElephantSheetEyes eyes,
    Offset at,
    double squash,
    double size,
  ) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(squash * size, size);
    final ink = _stroke(ElephantSheetColors.ink, 4.5);
    switch (eyes) {
      case ElephantSheetEyes.closed:
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: 9),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case ElephantSheetEyes.happy:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 4), radius: 9),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case ElephantSheetEyes.blink:
        canvas.drawLine(const Offset(-9, 2), const Offset(9, 2), ink);
      case ElephantSheetEyes.open || ElephantSheetEyes.sad:
        final shine = Paint()..color = ElephantSheetColors.shine;
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 20, height: 25),
            Paint()..color = ElephantSheetColors.ink,
          )
          ..drawCircle(const Offset(3, -4.5), 4, shine)
          ..drawCircle(const Offset(-3, 4.5), 2, shine);
        if (eyes == ElephantSheetEyes.sad) {
          canvas.drawLine(
            const Offset(-11, -18),
            const Offset(9, -22),
            _stroke(ElephantSheetColors.ink, 4),
          );
        }
    }
    canvas.restore();
  }

  /// The mouth under the root of the trunk ([at] takes points of the
  /// head's frame).
  void _mouth(
    Canvas canvas,
    ElephantSheetMouth mouth,
    Offset Function(RigPoint) at,
  ) {
    final ink = _stroke(ElephantSheetColors.ink, 3);
    switch (mouth) {
      case ElephantSheetMouth.none:
        return;
      case ElephantSheetMouth.smile || ElephantSheetMouth.sad:
        final a = at((0.5, 0.62, 0));
        final b = at((0.8, 0.58, 0));
        final c = at(
          mouth == ElephantSheetMouth.smile ? (0.64, 0.74, 0) : (0.66, 0.52, 0),
        );
        canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..quadraticBezierTo(c.dx, c.dy, b.dx, b.dy),
          ink,
        );
      case ElephantSheetMouth.open:
        // A small wedge under the trunk, dark inside, the tongue at its
        // floor.
        final a = at((0.48, 0.6, 0));
        final b = at((0.82, 0.56, 0));
        final d = at((0.66, 0.84, 0));
        final wedge = Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..quadraticBezierTo(d.dx + 6, d.dy, d.dx, d.dy)
          ..quadraticBezierTo(a.dx + 2, d.dy, a.dx, a.dy)
          ..close();
        canvas
          ..drawPath(wedge, Paint()..color = ElephantSheetColors.ink)
          ..save()
          ..clipPath(wedge)
          ..drawOval(
            Rect.fromCenter(center: d, width: 20, height: 12),
            Paint()..color = ElephantSheetColors.tongue,
          )
          ..restore()
          ..drawPath(wedge, ink);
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
        Paint()..color = ElephantSheetColors.tear.withValues(alpha: alpha),
      )
      ..drawPath(path, _stroke(ElephantSheetColors.outline, 2.5));
  }

  /// The rig's painter for this frame: every part outlined in
  /// [ElephantSheetColors.outline], [_line] wide.
  static RigPainter _rig(Canvas canvas, RigView view) => RigPainter(
    canvas,
    view,
    outline: ElephantSheetColors.outline,
    line: _line,
  );

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
}
