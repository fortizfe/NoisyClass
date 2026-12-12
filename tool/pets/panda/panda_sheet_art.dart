import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import 'panda_sheet_colors.dart';
import 'panda_sheet_eyes.dart';
import 'panda_sheet_mouth.dart';
import 'panda_sheet_pose.dart';

/// The Little panda (plan 011, HU-06), redrawn in code as a pet sheet with
/// the crear-mascota skill (replace mode), from the sketch the user
/// approved on 2026-12-12: a kawaii cream-and-black panda in profile, its
/// face in three-quarter view (the far eye and patch narrower, one cheek),
/// a little muzzle, round ears, dark legs and shoulders and a white tail.
/// It waddles clumsily, rocking from side to side; its tricks are waving
/// its paw (the gentle one), eating bamboo, rolling over as a ball and
/// kicking its legs on its back.
///
/// The sheet lives in `assets/pets/panda/`; the panda test checks that it
/// is the one this code draws.
class PandaSheetArt implements PetSheetArt {
  new();

  static const int _ground = 318;
  static const double _line = 5;

  /// The frames of each row (milliseconds each), as in the sketch.
  static final Map<String, List<int>> _rows = {
    'walk': List.filled(8, 110),
    'idle': [3850, 150],
    'sad-enter': List.filled(4, 120),
    'sad': List.filled(8, 200),
    'sleep-enter': List.filled(6, 120),
    'sleep': List.filled(8, 400),
    'trick-paw-wave': List.filled(12, 167),
    'trick-eat-bamboo': List.filled(12, 160),
    'trick-roll': List.filled(11, 110),
    'trick-belly-up': List.filled(12, 140),
  };

  @override
  final PetSheetManifest manifest = PetSheetManifest(
    id: 'panda',
    name: (es: 'Pandita', en: 'Little panda'),
    semantics: (
      es:
          'Animación decorativa: un pandita que pasea feliz y llora '
          'cuando hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a little panda that walks happily and '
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
          gentle: state == 'trick-paw-wave',
        ),
    ],
  );

  @override
  void paint(Canvas canvas, String state, int frame) {
    final p = PandaSheetPose.of(state, frame, _rows[state]!.length);
    if (p.ball) {
      _ball(canvas, p);
      return;
    }
    // Waddling, the whole panda rocks on the ground.
    canvas
      ..save()
      ..translate(138, 316)
      ..rotate(p.rock)
      ..translate(-138, -316);
    _leg(canvas, p.legs[0], far: true);
    _leg(canvas, p.legs[1], far: false);
    _leg(canvas, p.legs[2], far: true);
    _body(canvas, p);
    // Sitting, the bamboo goes between its arms and its body.
    if (p.bamboo > 0.01) _bamboo(canvas, p);
    if (!p.wave) _leg(canvas, p.legs[3], far: false);
    _head(canvas, p);
    // The waving paw, raised in front of its chin.
    if (p.wave) _leg(canvas, p.legs[3], far: false);
    canvas.restore();
  }

  /// A leg: a dark capsule from under the body to its paw.
  void _leg(Canvas canvas, PandaSheetLeg leg, {required bool far}) {
    final (ax, ay, fx, fy) = leg;
    final colour = far ? PandaSheetColors.patchFar : PandaSheetColors.patch;
    final a = Offset(ax, ay);
    final f = Offset(fx, fy);
    canvas
      ..drawLine(a, f, _stroke(28 + _line))
      ..drawLine(a, f, _stroke(28)..color = colour);
    _oval(canvas, Offset(fx + 2, fy + 4), 15, 10, colour);
  }

  /// The cream body with its dark band over the shoulders and its little
  /// white tail.
  void _body(Canvas canvas, PandaSheetPose p) {
    // Breathing, it grows upwards: its belly stays on the ground.
    final grow = 1 + p.breathe * 0.03;
    canvas
      ..save()
      ..translate(p.bodyX, p.bodyY)
      ..rotate(p.bodyTilt);
    final body = Rect.fromCenter(
      center: Offset(0, -p.bodyRy * (grow - 1)),
      width: 2 * p.bodyRx * grow,
      height: 2 * p.bodyRy * grow,
    );
    canvas
      ..drawOval(body, Paint()..color = PandaSheetColors.body)
      ..save()
      ..clipPath(Path()..addOval(body))
      ..drawOval(
        Rect.fromCenter(
          center: Offset(p.bodyRx * 0.42, 0),
          width: p.bodyRx * 0.6,
          height: p.bodyRy * 2.6,
        ),
        Paint()..color = PandaSheetColors.patch,
      )
      ..restore()
      ..drawOval(body, _stroke(_line));
    _oval(
      canvas,
      Offset(-p.bodyRx * 0.98, -p.bodyRy * 0.35),
      10,
      9,
      PandaSheetColors.body,
    );
    canvas.restore();
  }

  /// Its bamboo stalk, from the ground up to its mouth: the cane with two
  /// rings and two leaves near the top. It fades in as it sits.
  void _bamboo(Canvas canvas, PandaSheetPose p) {
    final from = Offset(p.headX - 2, 300);
    final to = Offset(p.headX + p.headR * 1.1, p.headY + p.headR * 0.05);
    final alpha = math.min(1, p.bamboo * 2).toDouble();
    canvas
      ..saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, alpha))
      ..drawLine(from, to, _stroke(14 + _line))
      ..drawLine(from, to, _stroke(14)..color = PandaSheetColors.bamboo);
    final across = math.atan2(to.dy - from.dy, to.dx - from.dx) + math.pi / 2;
    final half = Offset(math.cos(across), math.sin(across)) * 8;
    for (final k in [0.3, 0.62]) {
      final at = Offset.lerp(from, to, k)!;
      canvas.drawLine(
        at - half,
        at + half,
        _stroke(3.5)..color = PandaSheetColors.bambooNode,
      );
    }
    final leaves = Offset.lerp(from, to, 0.8)!;
    for (final (turn, size) in [(-0.3, 1.0), (0.6, 0.8)]) {
      final leaf = Rect.fromCenter(
        center: Offset(16 * size, 0),
        width: 32 * size,
        height: 11 * size,
      );
      canvas
        ..save()
        ..translate(leaves.dx, leaves.dy)
        ..rotate(turn)
        ..drawOval(leaf, Paint()..color = PandaSheetColors.bambooLeaf)
        ..drawOval(leaf, _stroke(3))
        ..restore();
    }
    canvas.restore();
  }

  void _head(Canvas canvas, PandaSheetPose p) {
    final r = p.headR;
    canvas
      ..save()
      ..translate(p.headX, p.headY)
      ..rotate(p.headTilt);
    // Ears: the far one peeks out behind, the near one on top.
    _oval(
      canvas,
      Offset(r * 0.22, -r * 0.88),
      r * 0.26,
      r * 0.26,
      PandaSheetColors.patchFar,
    );
    _oval(
      canvas,
      Offset(-r * 0.58, -r * 0.7),
      r * 0.3,
      r * 0.3,
      PandaSheetColors.patch,
    );
    // The head and its little muzzle (forward and low) share one outline:
    // filled again over their strokes, so no line shows between them.
    final head = Rect.fromCenter(
      center: Offset.zero,
      width: 2 * r,
      height: 2 * r * 0.92,
    );
    final muzzle = Rect.fromCenter(
      center: Offset(r * 0.8, r * 0.3),
      width: 2 * r * 0.3,
      height: 2 * r * 0.24,
    );
    final fur = Paint()..color = PandaSheetColors.body;
    canvas
      ..drawOval(head, fur)
      ..drawOval(muzzle, fur)
      ..drawOval(head, _stroke(_line))
      ..drawOval(muzzle, _stroke(_line))
      ..drawOval(head, fur)
      ..drawOval(muzzle, fur);
    // Eye patches: the near one slanting down and out, the far one
    // narrower.
    _rotatedOval(
      canvas,
      Offset(r * 0.26, 0),
      15,
      21,
      -0.55,
      PandaSheetColors.patch,
    );
    canvas
      ..save()
      ..translate(r * 0.7, -r * 0.06)
      ..scale(0.6, 1);
    _rotatedOval(canvas, Offset.zero, 13, 19, -0.35, PandaSheetColors.patch);
    canvas.restore();
    // The nose at the muzzle's tip, and only the near cheek.
    _rotatedOval(
      canvas,
      Offset(r * 1.03, r * 0.18),
      8,
      6,
      0.2,
      PandaSheetColors.outline,
    );
    _rotatedOval(
      canvas,
      Offset(r * 0.08, r * 0.46),
      10,
      7,
      -0.2,
      PandaSheetColors.blush,
    );
    // The eyes inside their patches: the far one smaller and narrower.
    final near = (Offset(r * 0.3, -r * 0.04), 1.0, 1.0);
    final far = (Offset(r * 0.72, -r * 0.08), 0.8, 0.6);
    _eye(canvas, p.eyes, far);
    _eye(canvas, p.eyes, near);
    _mouth(canvas, p.mouth, Offset(r * 0.98, r * 0.3));
    if (p.tears > 0.05) {
      final k = 6 * math.sin(p.tearPhase * 2 * math.pi);
      final tear = PandaSheetColors.tear.withValues(
        alpha: p.tears.clamp(0, 1).toDouble(),
      );
      _tear(canvas, near.$1 + const Offset(2, 20), math.max(0, k), 1, tear);
      _tear(canvas, far.$1 + const Offset(0, 18), math.max(0, -k), 0.7, tear);
    }
    canvas.restore();
  }

  /// An eye at its centre, size and horizontal squash (perspective). Its
  /// closed and happy lines are white, so they read on the dark patch.
  void _eye(Canvas canvas, PandaSheetEyes eyes, (Offset, double, double) e) {
    final (at, s, squash) = e;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(squash, 1);
    final line = _stroke(4.5)..color = PandaSheetColors.shine;
    switch (eyes) {
      case PandaSheetEyes.closed:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 2), radius: 8 * s),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          line,
        );
      case PandaSheetEyes.happy:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 6), radius: 8 * s),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          line,
        );
      case PandaSheetEyes.blink:
        canvas.drawLine(Offset(-8 * s, 2), Offset(8 * s, 2), line);
      case PandaSheetEyes.open || PandaSheetEyes.sad:
        final eye = Rect.fromCenter(
          center: Offset.zero,
          width: 19 * s,
          height: 23 * s,
        );
        final shine = Paint()..color = PandaSheetColors.shine;
        canvas
          ..drawOval(eye, Paint()..color = PandaSheetColors.eye)
          ..drawOval(eye, _stroke(2)..color = PandaSheetColors.eyeRing)
          ..drawCircle(Offset(3 * s, -4 * s), 4 * s, shine)
          ..drawCircle(Offset(-3 * s, 4.5 * s), 1.9 * s, shine);
        if (eyes == PandaSheetEyes.sad) {
          canvas.drawLine(
            Offset(-11 * s, -19 * s),
            Offset(8 * s, -24 * s),
            _stroke(4),
          );
        }
    }
    canvas.restore();
  }

  /// The mouth under the nose, at [at]: a little «ω» when it smiles.
  void _mouth(Canvas canvas, PandaSheetMouth mouth, Offset at) {
    final Offset(dx: x, dy: y) = at;
    final ink = _stroke(3);
    switch (mouth) {
      case PandaSheetMouth.smile:
        canvas.drawPath(
          Path()
            ..moveTo(x - 9, y + 4)
            ..quadraticBezierTo(x - 5, y + 9, x, y + 3)
            ..quadraticBezierTo(x + 5, y + 9, x + 9, y + 4),
          ink,
        );
      case PandaSheetMouth.open:
        final open = Rect.fromCenter(
          center: Offset(x - 2, y + 10),
          width: 14,
          height: 16,
        );
        canvas
          ..drawOval(open, Paint()..color = PandaSheetColors.tongue)
          ..drawOval(open, ink);
      case PandaSheetMouth.sad:
        canvas.drawPath(
          Path()
            ..moveTo(x - 8, y + 11)
            ..quadraticBezierTo(x, y + 2, x + 8, y + 11),
          ink,
        );
      case PandaSheetMouth.none:
        return;
    }
  }

  /// A tear stuck under an eye, bobbing down by [drop].
  void _tear(
    Canvas canvas,
    Offset at,
    double drop,
    double width,
    Color colour,
  ) {
    final Offset(dx: x, dy: y) = at;
    final path = Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(x + 7 * width, y + 9 + drop, x, y + 14 + drop)
      ..quadraticBezierTo(x - 7 * width, y + 9 + drop, x, y)
      ..close();
    canvas
      ..drawPath(path, Paint()..color = colour)
      ..drawPath(path, _stroke(2.5));
  }

  /// Curled into a ball that rolls over where it is: its ears and two paws
  /// show, the dark band across it.
  void _ball(Canvas canvas, PandaSheetPose p) {
    const r = 58.0;
    canvas
      ..save()
      ..translate(156, 254)
      ..rotate(p.spin);
    _oval(
      canvas,
      const Offset(r * 0.4, -r * 0.69),
      14,
      14,
      PandaSheetColors.patch,
    );
    _oval(
      canvas,
      const Offset(r * 0.69, -r * 0.4),
      13,
      13,
      PandaSheetColors.patchFar,
    );
    final ball = Rect.fromCircle(center: Offset.zero, radius: r);
    canvas
      ..drawOval(ball, Paint()..color = PandaSheetColors.body)
      ..save()
      ..clipPath(Path()..addOval(ball));
    _rotatedOval(
      canvas,
      const Offset(-r * 0.2, 0),
      r * 0.26,
      r * 1.2,
      0.5,
      PandaSheetColors.patch,
    );
    canvas
      ..restore()
      ..drawOval(ball, _stroke(_line));
    _rotatedOval(
      canvas,
      const Offset(r * 0.45, r * 0.55),
      15,
      11,
      -0.6,
      PandaSheetColors.patch,
      stroke: true,
    );
    _rotatedOval(
      canvas,
      const Offset(r * 0.1, r * 0.78),
      15,
      11,
      -0.2,
      PandaSheetColors.patch,
      stroke: true,
    );
    canvas.restore();
  }

  void _oval(Canvas canvas, Offset c, double rx, double ry, Color fill) =>
      _rotatedOval(canvas, c, rx, ry, 0, fill, stroke: true);

  void _rotatedOval(
    Canvas canvas,
    Offset centre,
    double rx,
    double ry,
    double angle,
    Color fill, {
    bool stroke = false,
  }) {
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..rotate(angle);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: 2 * rx,
      height: 2 * ry,
    );
    canvas.drawOval(rect, Paint()..color = fill);
    if (stroke) canvas.drawOval(rect, _stroke(_line));
    canvas.restore();
  }

  static Paint _stroke(double width) => Paint()
    ..color = PandaSheetColors.outline
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
}
