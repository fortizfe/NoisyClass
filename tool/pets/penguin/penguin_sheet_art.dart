import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_painter.dart';
import '../../pet_sheet/rig/rig_point.dart';
import '../../pet_sheet/rig/rig_view.dart';
import 'penguin_sheet_colors.dart';
import 'penguin_sheet_eyes.dart';
import 'penguin_sheet_pose.dart';

/// The Little penguin, redone from scratch in pure profile with the
/// crear-mascota skill (redo mode, plan 021, HU-01), from the sketch the
/// user approved on 2026-12-16: a cheerful kawaii penguin built, like the
/// other pets, as a small 3D rig of balls and tapered capsules (a round
/// belly and chest with the big head on them in one outline, a beak of two
/// rounded mandibles coming out of that same outline, flippers, short legs
/// with webbed feet and a little pointed tail), seen from its side. It
/// shows one eye and one cheek, its white face and belly; the far flipper
/// and the far foot sit behind, a shade darker, the far foot peeking out
/// beside the near one. It waddles; its tricks are waving (the gentle
/// one), a belly slide, flapping and catching a fish. None turns it.
///
/// The sheet lives in `assets/pets/penguin/`; the penguin test checks that
/// it is the one this code draws.
class PenguinSheetArt implements PetSheetArt {
  new();

  static const int _ground = 318;
  static const double _line = PenguinSheetPose.line;

  /// The frames of each row (milliseconds each), as in the sketch.
  static final Map<String, List<int>> _rows = {
    'walk': List.filled(8, 112),
    'idle': [3850, 150],
    'sad-enter': List.filled(4, 120),
    'sad': List.filled(8, 200),
    'sleep-enter': List.filled(6, 120),
    'sleep': List.filled(8, 400),
    'trick-wave': List.filled(12, 167),
    'trick-belly-slide': List.filled(12, 150),
    'trick-flap': List.filled(12, 130),
    'trick-fish': List.filled(12, 150),
  };

  @override
  final PetSheetManifest manifest = PetSheetManifest(
    id: 'penguin',
    name: (es: 'Pingüinito', en: 'Little penguin'),
    semantics: (
      es:
          'Animación decorativa: un pingüinito que pasea feliz y llora '
          'cuando hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a little penguin that walks happily and '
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
          gentle: state == 'trick-wave',
        ),
    ],
  );

  @override
  void paint(Canvas canvas, String state, int frame) {
    final p = PenguinSheetPose.of(state, frame, _rows[state]!.length);
    // Always in profile, facing right: no row turns it, so the parts go
    // from far to near in a fixed order.
    final view = RigView(0);
    final rig = RigPainter(
      canvas,
      view,
      outline: PenguinSheetColors.outline,
      line: _line,
    );
    _foot(canvas, rig, p.feet[0], far: true);
    _flipper(rig, p.flips[0], far: true);
    rig.group([(p.tail[0], 10, p.tail[1], 4)], PenguinSheetColors.body);
    _bodyAndHead(canvas, rig, p);
    _foot(canvas, rig, p.feet[1], far: false);
    _flipper(rig, p.flips[1], far: false);
    final fish = p.fish;
    if (fish != null && fish.at != null) _fish(canvas, fish.at!, fish.angle!);
  }

  /// The body, the head and the beak in one outline, with the white belly,
  /// face and cheek inside, then the open beak's mouth, the fish in the
  /// beak, the eye and the tears.
  void _bodyAndHead(Canvas canvas, RigPainter rig, PenguinSheetPose p) {
    final view = rig.view;
    final h = p.head;
    final r = h.r;
    RigPoint hp(double u, double v) => h.point((u, v, 0));
    Offset at(double u, double v) => view.project(hp(u, v));

    // Breathing, it grows upwards: its belly stays on the ground.
    final grow = 1 + 0.025 * p.breathe;
    final bellyR = p.bellyR * grow;
    final chestR = p.chestR * grow + 3 * p.puff;
    final belly = p.belly + (0, -(bellyR - p.bellyR), 0);
    final chest = p.chest;
    final body = <RigShape>[
      (belly, bellyR, chest, chestR),
      (chest, chestR, hp(-0.1, 0.55), r * 0.82),
    ];
    final skull = <RigShape>[(h.c, r, h.c, r)];

    // The beak: two rounded mandibles in the head's outline (no line at
    // their base); open, a smile with a pink tongue between them.
    final o = p.beak;
    final open = o > 0.02;
    final upper = (hp(0.88, 0.13), r * 0.15, hp(1.3, 0.17 - 0.1 * o), r * 0.05);
    final lower = (
      hp(0.9, 0.24),
      r * 0.1,
      hp(1.17, 0.26 + 0.34 * o),
      r * 0.045,
    );
    final gap = [
      at(0.94, 0.2),
      at(1.27, 0.21 - 0.1 * o),
      at(1.15, 0.24 + 0.34 * o),
    ];
    final mandibles = open
        ? <RigShape>[upper, lower]
        : <RigShape>[(hp(0.88, 0.17), r * 0.17, hp(1.3, 0.2), r * 0.055)];
    final beakPath = view.path(mandibles);
    if (open) beakPath.addPolygon(gap, true);
    rig.outlined(
      view.path([...body, ...skull])..addPath(beakPath, Offset.zero),
      PenguinSheetColors.body,
    );
    final white = Paint()..color = PenguinSheetColors.belly;
    canvas
      ..save()
      ..clipPath(view.path(body));
    _oval(
      canvas,
      view.project(belly + (16, 2, 0)),
      bellyR * 0.84,
      bellyR * 1.1,
      -0.18,
      white,
    );
    _oval(
      canvas,
      view.project(chest + (20, 4, 0)),
      chestR * 0.72,
      chestR * 1.1,
      -0.3,
      white,
    );
    canvas
      ..restore()
      ..save()
      ..clipPath(view.path(skull));
    _oval(canvas, at(0.42, 0.3), r * 0.8, r * 0.64, h.pitch, white);
    _oval(
      canvas,
      at(0.42, 0.38),
      12.5,
      8,
      h.pitch,
      Paint()..color = PenguinSheetColors.cheeks,
    );
    canvas.restore();
    final beak = Paint()..color = PenguinSheetColors.beak;
    if (open) {
      final mouth = Path()..addPolygon(gap, true);
      canvas
        ..save()
        ..clipPath(mouth)
        ..drawPath(mouth, Paint()..color = PenguinSheetColors.mouth);
      _oval(
        canvas,
        at(1.08, 0.3 + 0.2 * o),
        9,
        6,
        h.pitch + 0.3,
        Paint()..color = PenguinSheetColors.tongue,
      );
      final mandiblesPath = view.path(mandibles);
      canvas
        ..restore()
        ..save()
        ..clipPath(mandiblesPath)
        ..drawPath(mandiblesPath, beak)
        ..restore()
        // Where the mandibles meet the mouth, a thin line.
        ..drawPath(
          Path()
            ..moveTo(gap[1].dx, gap[1].dy)
            ..lineTo(gap[0].dx, gap[0].dy)
            ..lineTo(gap[2].dx, gap[2].dy),
          _stroke(PenguinSheetColors.outline, 2.5),
        );
    } else {
      canvas.drawPath(beakPath, beak);
    }
    final fish = p.fish;
    if (fish != null && fish.at == null) {
      final tip = at(1.36, 0.2);
      _fish(canvas, (
        tip.dx + 6,
        tip.dy + (fish.angle != null ? -14 : 2),
        0,
      ), fish.angle ?? h.pitch + 0.2);
    }
    final eye = at(0.4, -0.06);
    _eye(canvas, p.eyes, eye, r / 54);
    if (p.tears > 0.05) {
      final drop = math.max(0, 6 * math.sin(p.tearPhase * 2 * math.pi));
      _tear(canvas, eye + const Offset(2, 14), drop.toDouble(), p.tears);
    }
  }

  /// A short feathered leg from under the body to the heel, and the webbed
  /// foot with two toes; the far one a shade darker.
  void _foot(
    Canvas canvas,
    RigPainter rig,
    PenguinFoot f, {
    required bool far,
  }) {
    final dir = (math.cos(f.toe), math.sin(f.toe));
    RigPoint along(double k) =>
        f.heel +
        (
          dir.$1 * PenguinSheetPose.footLength * k,
          dir.$2 * PenguinSheetPose.footLength * k,
          0,
        );
    final leg = (f.heel.$1 - f.hip.$1, f.heel.$2 - f.hip.$2);
    if (math.sqrt(leg.$1 * leg.$1 + leg.$2 * leg.$2) > 2) {
      rig.group([
        (f.hip, 10, f.heel, 8),
      ], far ? PenguinSheetColors.bodyFar : PenguinSheetColors.body);
    }
    rig.group([
      (f.heel, 8, along(1), 8),
    ], far ? PenguinSheetColors.feetFar : PenguinSheetColors.feet);
    final ink = _stroke(PenguinSheetColors.outline, 2.5);
    for (final k in [0.55, 0.8]) {
      final a = rig.view.project(along(k));
      canvas.drawLine(
        a + Offset(-dir.$2 * 2, dir.$1 * 2),
        a + Offset(-dir.$2 * 8, dir.$1 * 8),
        ink,
      );
    }
  }

  /// A flipper from its shoulder: thick, then thinning to its round tip;
  /// the far one a shade darker.
  void _flipper(RigPainter rig, PenguinFlipper f, {required bool far}) {
    const l = PenguinSheetPose.flipperLength;
    final d = (
      math.sin(f.swing) * math.cos(f.open),
      math.cos(f.swing) * math.cos(f.open),
      0.0,
    );
    final tip = f.sh + d.scaled(l);
    final mid = f.sh + d.scaled(l * 0.45);
    rig.group([
      (f.sh, 14, mid, 13),
      (mid, 13, tip, 6),
    ], far ? PenguinSheetColors.bodyFar : PenguinSheetColors.body);
  }

  /// The eye, big and dark with two shines; closed, happy and blinking it
  /// is an arc or a line.
  void _eye(Canvas canvas, PenguinSheetEyes eyes, Offset at, double size) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(size, size);
    final line = _stroke(PenguinSheetColors.eye, 4);
    switch (eyes) {
      case PenguinSheetEyes.closed:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, -3), radius: 9),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          line,
        );
      case PenguinSheetEyes.happy:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 6), radius: 9),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          line,
        );
      case PenguinSheetEyes.blink:
        canvas.drawLine(const Offset(-9, 1), const Offset(9, 1), line);
      case PenguinSheetEyes.open || PenguinSheetEyes.sad:
        final shine = Paint()..color = PenguinSheetColors.shine;
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 19, height: 24),
            Paint()..color = PenguinSheetColors.eye,
          )
          ..drawCircle(const Offset(3.2, -4.5), 3.6, shine)
          ..drawCircle(const Offset(-2.5, 5), 1.8, shine);
        if (eyes == PenguinSheetEyes.sad) {
          canvas.drawLine(
            const Offset(-10, -21),
            const Offset(9, -26),
            _stroke(PenguinSheetColors.outline, 3.5),
          );
        }
    }
    canvas.restore();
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
        Paint()..color = PenguinSheetColors.tear.withValues(alpha: alpha),
      )
      ..drawPath(path, _stroke(PenguinSheetColors.outline, 2.5));
  }

  /// The little fish at [at], turned [angle]: an oval body, a forked tail,
  /// a fin and an eye, in the figure's outline.
  void _fish(Canvas canvas, RigPoint at, double angle) {
    final shape = Path()
      ..addOval(Rect.fromCenter(center: Offset.zero, width: 34, height: 18))
      ..moveTo(-13, 0)
      ..lineTo(-26, -9)
      ..lineTo(-23, 0)
      ..lineTo(-26, 9)
      ..close();
    canvas
      ..save()
      ..translate(at.$1, at.$2)
      ..rotate(angle)
      ..drawPath(shape, _stroke(PenguinSheetColors.outline, 6))
      ..drawPath(shape, Paint()..color = PenguinSheetColors.fish);
    _oval(
      canvas,
      const Offset(-2, 1),
      6,
      3,
      0.3,
      Paint()..color = PenguinSheetColors.fishFin,
    );
    canvas
      ..drawCircle(
        const Offset(9, -2),
        2.2,
        Paint()..color = PenguinSheetColors.outline,
      )
      ..restore();
  }

  /// An oval of radii [rx] and [ry] at [c], turned [angle].
  static void _oval(
    Canvas canvas,
    Offset c,
    double rx,
    double ry,
    double angle,
    Paint paint,
  ) {
    canvas
      ..save()
      ..translate(c.dx, c.dy)
      ..rotate(angle)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: 2 * rx, height: 2 * ry),
        paint,
      )
      ..restore();
  }

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
}
