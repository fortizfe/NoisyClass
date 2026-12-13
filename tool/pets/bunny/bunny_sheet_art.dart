import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_point.dart';
import '../../pet_sheet/rig/rig_view.dart';
import 'bunny_sheet_colors.dart';
import 'bunny_sheet_eyes.dart';
import 'bunny_sheet_front_leg.dart';
import 'bunny_sheet_hind_leg.dart';
import 'bunny_sheet_mouth.dart';
import 'bunny_sheet_pose.dart';

/// The Little bunny, redrawn in pure profile with the crear-mascota skill
/// (redo mode), from the sketch the user approved on 2026-12-13: a kawaii
/// cream bunny built, like the Little fox, as a small 3D rig of balls and
/// tapered capsules (a big rump, neck, head with a round muzzle, long
/// ears, short front legs, a teardrop thigh with a long foot, a cotton
/// tail), turned round its axis and projected. In profile it shows one
/// eye, the muzzle grows out of the head, the far ear stands behind and
/// back from the near one and the far legs sit apart and a shade darker;
/// leaping round in its binky, it goes through three-quarter, front and
/// back views. It hops; its tricks are waving (the gentle one), a binky,
/// washing its face, and wiggling its ears and nose.
///
/// The sheet lives in `assets/pets/bunny/`; the bunny test checks that it
/// is the one this code draws.
class BunnySheetArt implements PetSheetArt {
  new();

  static const int _ground = 318;

  /// The outline round every part: drawn outside its fill.
  static const double _line = 5;
  static const double _paw = 8;
  static const double _heel = 9;

  /// The frames of each row (milliseconds each), as in the sketch.
  static final Map<String, List<int>> _rows = {
    'walk': List.filled(8, 80),
    'idle': [3850, 150],
    'sad-enter': List.filled(4, 120),
    'sad': List.filled(8, 200),
    'sleep-enter': List.filled(6, 120),
    'sleep': List.filled(8, 400),
    'trick-wave': List.filled(12, 167),
    'trick-binky': List.filled(10, 110),
    'trick-face-wash': List.filled(12, 150),
    'trick-ears-nose': List.filled(12, 130),
  };

  /// The ears, in the head's frame: base, middle and tip standing up,
  /// middle and tip laid on its back, and the side (−1 far, 1 near). The
  /// far one stands further back, so it peeks out behind the near one in
  /// profile.
  static const List<(RigPoint, RigPoint, RigPoint, RigPoint, RigPoint, double)>
  _ears = [
    (
      (-0.4, -0.72, -0.36),
      (-0.64, -1.6, -0.42),
      (-0.86, -2.36, -0.44),
      (-1.05, -0.9, -0.5),
      (-1.85, -0.42, -0.52),
      -1,
    ),
    (
      (-0.1, -0.84, 0.36),
      (-0.2, -1.75, 0.42),
      (-0.3, -2.56, 0.44),
      (-0.95, -1.05, 0.5),
      (-1.72, -0.62, 0.52),
      1,
    ),
  ];

  @override
  final PetSheetManifest manifest = PetSheetManifest(
    id: 'bunny',
    name: (es: 'Conejito', en: 'Little bunny'),
    semantics: (
      es:
          'Animación decorativa: un conejito que salta feliz y llora cuando '
          'hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a little bunny that hops happily and cries '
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
    final p = BunnySheetPose.of(state, frame, _rows[state]!.length);
    final view = RigView(p.yaw);
    final body = _body(canvas, view, p);
    // A leg on the side of the body turned away from the viewer is a shade
    // darker (facing left, the legs swap sides).
    bool far(RigPoint q) => view.facing((0, 0, q.$3)) < 0;
    // Far to near: each part with its depth; ties keep this order. The
    // head goes after the body even seen from behind, so that the neck
    // never crosses it.
    final parts = <(double, void Function())>[
      body,
      for (final leg in p.front)
        _frontLeg(canvas, view, leg, far: far(leg.shoulder)),
      for (final leg in p.hind)
        _hindLeg(canvas, view, leg, far: far(leg.thigh)),
      _tail(canvas, view, p),
      _head(canvas, view, p, after: body.$1),
    ];
    final order = [for (var i = 0; i < parts.length; i++) i]
      ..sort((a, b) {
        final byDepth = parts[a].$1.compareTo(parts[b].$1);
        return byDepth != 0 ? byDepth : a.compareTo(b);
      });
    canvas
      ..save()
      ..translate(0, -p.lift);
    for (final i in order) {
      parts[i].$2();
    }
    canvas.restore();
  }

  (double, void Function()) _body(
    Canvas canvas,
    RigView view,
    BunnySheetPose p,
  ) {
    // Breathing, it grows upwards: its belly stays on the ground.
    final grow = 1 + 0.035 * p.breathe;
    final rumpR = p.rumpR * grow;
    final chestR = p.chestR * grow;
    final rump = p.rump + (0, -(rumpR - p.rumpR), 0);
    final chest = p.chest + (0, -(chestR - p.chestR), 0);
    final h = p.head;
    final body = <RigShape>[
      (rump, rumpR, chest, chestR),
      (chest + (4, -18, 0), 22, h.point((-0.15, 0.6, 0)), 22),
    ];
    return (
      (view.depth(rump) + view.depth(chest)) / 2,
      () {
        _group(canvas, view, body, BunnySheetColors.body);
        // The white belly and throat, unless it shows its back.
        if (view.facing((1, 0, 0)) > -0.35) {
          _fillInside(canvas, view, body, [
            (chest + (10, 14, 0), 19, rump + (24, 34, 0), 12),
            (chest + (14, -6, 0), 13, h.point((0.15, 0.8, 0)), 12),
          ], BunnySheetColors.belly);
        }
      },
    );
  }

  (double, void Function()) _frontLeg(
    Canvas canvas,
    RigView view,
    BunnySheetFrontLeg leg, {
    required bool far,
  }) => (
    (view.depth(leg.shoulder) + view.depth(leg.paw)) / 2,
    () => _group(canvas, view, [
      (leg.shoulder + (0, -6, 0), 11, leg.paw, _paw),
      (leg.paw, _paw, leg.paw + (5, 0, 0), 7.5),
    ], far ? BunnySheetColors.bodyShade : BunnySheetColors.body),
  );

  /// The teardrop thigh down to the heel, and the long foot on to the toe.
  (double, void Function()) _hindLeg(
    Canvas canvas,
    RigView view,
    BunnySheetHindLeg leg, {
    required bool far,
  }) => (
    (view.depth(leg.thigh) + view.depth(leg.toe)) / 2,
    () => _group(canvas, view, [
      (leg.thigh, leg.thighR, leg.heel, 8.5),
      (leg.heel, _heel, leg.toe, 8),
    ], far ? BunnySheetColors.bodyShade : BunnySheetColors.body),
  );

  /// The cotton tail: three white puffs.
  (double, void Function()) _tail(
    Canvas canvas,
    RigView view,
    BunnySheetPose p,
  ) {
    final t = p.tail;
    return (
      view.depth(t),
      () => _group(canvas, view, [
        (t, 13, t, 13),
        (t + (-5, -6, 0), 10, t + (-5, -6, 0), 10),
        (t + (-6, 5, 0), 9, t + (-6, 5, 0), 9),
      ], BunnySheetColors.belly),
    );
  }

  /// The head with its ears behind it, the white muzzle, and the eyes,
  /// cheeks, whiskers, nose, mouth and tears that face the viewer. It goes
  /// after the part at depth [after].
  (double, void Function()) _head(
    Canvas canvas,
    RigView view,
    BunnySheetPose p, {
    required double after,
  }) {
    final h = p.head;
    final r = h.r;
    final forward = view.facing(h.direction((1, 0, 0)));
    return (
      math.max(view.depth(h.c), after) + 1,
      () {
        final ears = [..._ears]
          ..sort(
            (a, b) => view
                .facing(h.direction(a.$1))
                .compareTo(view.facing(h.direction(b.$1))),
          );
        for (final (base, mid, tip, midBack, tipBack, side) in ears) {
          final turn = side > 0 ? p.earNear : p.earFar;
          _ear(
            canvas,
            view,
            h,
            h.point(base),
            h.point(_turn(base, mid.lerpTo(midBack, p.droop), turn)),
            h.point(_turn(base, tip.lerpTo(tipBack, p.droop), turn)),
            view.facing(h.direction((0.3, 0, side))),
          );
        }
        final head = <RigShape>[
          (h.c, r, h.c, r),
          (h.point((0.32, 0.3, 0)), 0.42 * r, h.point((0.8, 0.28, 0)), 0.3 * r),
        ];
        _group(canvas, view, head, BunnySheetColors.body);
        if (forward > -0.5) {
          _fillInside(canvas, view, head, [
            (
              h.point((0.82, 0.46, 0)),
              0.24 * r,
              h.point((0.5, 0.62, 0)),
              0.2 * r,
            ),
          ], BunnySheetColors.belly);
        }
        // Each cheek, eye and set of whiskers only where it faces the
        // viewer.
        for (final side in [1.0, -1.0]) {
          final n = (0.28, 0.4, 0.86 * side);
          final v = view.facing(h.direction(n));
          if (v > 0.15) {
            canvas.drawOval(
              Rect.fromCenter(
                center: view.project(h.point(n.scaled(0.95))),
                width: 18 * math.sqrt(v),
                height: 12,
              ),
              Paint()..color = BunnySheetColors.blush,
            );
          }
        }
        final eyes = [
          for (final side in [1.0, -1.0])
            if (view.facing(h.direction((0.38, -0.08, 0.9 * side))) case final v
                when v > 0.12)
              (
                view.project(h.point((0.38, -0.08, 0.9 * side).scaled(0.92))),
                v,
              ),
        ];
        for (final (at, v) in eyes) {
          _eye(canvas, p.eyes, at, math.max(0.35, math.sqrt(v)), r / 48);
        }
        if (forward > -0.3) {
          _whiskers(canvas, view, p);
          _nose(canvas, view.project(h.point((1, 0.13, 0))), p.nose, forward);
          _mouth(
            canvas,
            p.mouth,
            (q) => view.project(h.point(q)),
            front: forward.abs() > 0.6,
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

  /// [q] of an ear turned [angle] radians round its [base] (negative:
  /// back), in the head's side plane.
  static RigPoint _turn(RigPoint base, RigPoint q, double angle) {
    final dx = q.$1 - base.$1;
    final dy = q.$2 - base.$2;
    final c = math.cos(angle);
    final s = math.sin(angle);
    return (base.$1 + dx * c + dy * s, base.$2 - dx * s + dy * c, q.$3);
  }

  /// A long ear from [base] through [mid] to [tip], widest in the middle,
  /// with its pink inside showing as much as its opening faces the viewer
  /// ([facing]).
  void _ear(
    Canvas canvas,
    RigView view,
    RigHead h,
    RigPoint base,
    RigPoint mid,
    RigPoint tip,
    double facing,
  ) {
    final r = h.r;
    _group(canvas, view, [
      (base, 0.17 * r, mid, 0.24 * r),
      (mid, 0.24 * r, tip, 0.14 * r),
    ], BunnySheetColors.body);
    if (facing <= 0.05) return;
    final w = math.min(1, facing * 1.4 + 0.2) * r;
    canvas.drawPath(
      view.path([
        (base.lerpTo(mid, 0.35), 0.08 * w, mid, 0.14 * w),
        (mid, 0.14 * w, mid.lerpTo(tip, 0.8), 0.06 * w),
      ]),
      Paint()..color = BunnySheetColors.earInner,
    );
  }

  /// Three whiskers on each side of the muzzle that faces the viewer,
  /// turned by the pose's twitch.
  void _whiskers(Canvas canvas, RigView view, BunnySheetPose p) {
    final h = p.head;
    final paint = Paint()
      ..color = BunnySheetColors.whisker
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final side in [1.0, -1.0]) {
      if (view.facing(h.direction((0.4, 0, side))) <= 0.05) continue;
      final root = h.point((0.86, 0.3, 0.22 * side));
      for (final dy in [-0.14, 0.04, 0.22]) {
        final a = dy + p.whiskers;
        final d = h.direction((
          0.72 * math.cos(a),
          0.72 * math.sin(a),
          0.7 * side,
        ));
        canvas.drawLine(
          view.project(root),
          view.project(root + d.scaled(30)),
          paint,
        );
      }
    }
  }

  /// The pink nose at the front of the muzzle, [size] 1 at rest, narrower
  /// as the head turns away.
  void _nose(Canvas canvas, Offset at, double size, double forward) {
    final nose = Path()
      ..moveTo(-6, -3)
      ..quadraticBezierTo(0, -6, 6, -3)
      ..quadraticBezierTo(4, 3, 0, 4)
      ..quadraticBezierTo(-4, 3, -6, -3)
      ..close();
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(size * math.sqrt(math.max(0.55, forward.abs())), size)
      ..drawPath(nose, Paint()..color = BunnySheetColors.nose)
      ..drawPath(nose, _stroke(BunnySheetColors.outline, 2))
      ..restore();
  }

  /// An eye at its centre, its horizontal squash (it turns away) and its
  /// size.
  void _eye(
    Canvas canvas,
    BunnySheetEyes eyes,
    Offset at,
    double squash,
    double size,
  ) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(squash * size, size);
    final ink = _stroke(BunnySheetColors.ink, 4.5);
    switch (eyes) {
      case BunnySheetEyes.closed:
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: 9),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case BunnySheetEyes.happy:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 4), radius: 9),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case BunnySheetEyes.blink:
        canvas.drawLine(const Offset(-9, 2), const Offset(9, 2), ink);
      case BunnySheetEyes.open || BunnySheetEyes.sad:
        final shine = Paint()..color = BunnySheetColors.shine;
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 20, height: 25),
            Paint()..color = BunnySheetColors.ink,
          )
          ..drawCircle(const Offset(3, -4.5), 4, shine)
          ..drawCircle(const Offset(-3, 4.5), 2, shine);
        if (eyes == BunnySheetEyes.sad) {
          canvas.drawLine(
            const Offset(-11, -18),
            const Offset(9, -22),
            _stroke(BunnySheetColors.ink, 4),
          );
        }
    }
    canvas.restore();
  }

  /// The mouth under the nose: in profile it runs down the front of the
  /// muzzle and back ([at] takes points of the head's frame); facing the
  /// viewer, a small «ω» under the nose.
  void _mouth(
    Canvas canvas,
    BunnySheetMouth mouth,
    Offset Function(RigPoint) at, {
    required bool front,
  }) {
    if (mouth == BunnySheetMouth.none) return;
    final ink = _stroke(BunnySheetColors.ink, 3);
    if (front) {
      final c = at((1, 0.3, 0));
      switch (mouth) {
        case BunnySheetMouth.smile:
          for (final dx in [-4.0, 4.0]) {
            canvas.drawArc(
              Rect.fromCircle(center: c + Offset(dx, 0), radius: 4),
              0.1 * math.pi,
              0.8 * math.pi,
              false,
              ink,
            );
          }
        case BunnySheetMouth.sad:
          canvas.drawArc(
            Rect.fromCircle(center: c + const Offset(0, 5), radius: 5),
            1.15 * math.pi,
            0.7 * math.pi,
            false,
            ink,
          );
        case BunnySheetMouth.open:
          final rect = Rect.fromCenter(
            center: c + const Offset(0, 3),
            width: 9,
            height: 11,
          );
          canvas
            ..drawOval(rect, Paint()..color = BunnySheetColors.tongue)
            ..drawOval(rect, ink);
        case BunnySheetMouth.none:
      }
      return;
    }
    final n = at((0.99, 0.19, 0));
    final m = at((0.97, 0.3, 0));
    switch (mouth) {
      case BunnySheetMouth.smile || BunnySheetMouth.sad:
        final e = at((0.8, 0.36, 0));
        final c = at(
          mouth == BunnySheetMouth.smile ? (0.9, 0.42, 0) : (0.88, 0.28, 0),
        );
        canvas.drawPath(
          Path()
            ..moveTo(n.dx, n.dy)
            ..lineTo(m.dx, m.dy)
            ..quadraticBezierTo(c.dx, c.dy, e.dx, e.dy),
          ink,
        );
      case BunnySheetMouth.open:
        // A small wedge under the nose, dark inside, the tongue at its
        // floor.
        final a = at((0.98, 0.3, 0));
        final b = at((0.76, 0.36, 0));
        final d = at((0.88, 0.5, 0));
        final wedge = Path()
          ..moveTo(n.dx, n.dy)
          ..lineTo(a.dx, a.dy)
          ..quadraticBezierTo(d.dx + 4, d.dy, d.dx, d.dy)
          ..quadraticBezierTo(b.dx + 2, b.dy + 4, b.dx, b.dy)
          ..close();
        canvas
          ..drawPath(wedge, Paint()..color = BunnySheetColors.ink)
          ..save()
          ..clipPath(wedge)
          ..drawOval(
            Rect.fromCenter(center: d, width: 16, height: 10),
            Paint()..color = BunnySheetColors.tongue,
          )
          ..restore()
          ..drawPath(wedge, ink);
      case BunnySheetMouth.none:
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
        Paint()..color = BunnySheetColors.tear.withValues(alpha: alpha),
      )
      ..drawPath(path, _stroke(BunnySheetColors.outline, 2.5));
  }

  /// [shapes] as one part: an outline round their union, then the fill, so
  /// they show no seams between them.
  static void _group(
    Canvas canvas,
    RigView view,
    List<RigShape> shapes,
    Color fill,
  ) {
    final path = view.path(shapes);
    canvas
      ..drawPath(path, _stroke(BunnySheetColors.outline, 2 * _line))
      ..drawPath(path, Paint()..color = fill);
  }

  /// [shapes] filled with [fill], only inside [within].
  static void _fillInside(
    Canvas canvas,
    RigView view,
    List<RigShape> within,
    List<RigShape> shapes,
    Color fill,
  ) {
    canvas
      ..save()
      ..clipPath(view.path(within))
      ..drawPath(view.path(shapes), Paint()..color = fill)
      ..restore();
  }

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
}
