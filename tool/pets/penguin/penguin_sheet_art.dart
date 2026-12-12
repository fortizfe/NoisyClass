import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import 'penguin_sheet_colors.dart';
import 'penguin_sheet_eyes.dart';
import 'penguin_sheet_pose.dart';

/// The Little penguin (plan 010, HU-03), drawn in code as a pet sheet with
/// the crear-mascota skill, from the sketch the user approved on
/// 2026-12-12: kawaii, with a very light slate back, a white belly and
/// face, an orange beak and feet and pink cheeks. It waddles; its tricks
/// are a belly slide, flapping, waving (the gentle one) and a hop with a
/// turn.
///
/// The sheet lives in `assets/pets/penguin/`; the penguin test checks
/// that it is the one this code draws.
class PenguinSheetArt implements PetSheetArt {
  new();

  static const int _ground = 318;

  /// It is drawn in a 384 × 416 cell (ground line 392.3) and scaled down
  /// to the format's default cell, 312 × 338.
  static const double _scale = 312 / 384;
  static const double _line = 5;

  /// How far above the ground line the feet rest.
  static const double _clearance = 1.5;

  /// The frames of each row (milliseconds each), as in the sketch.
  static const Map<String, List<int>> _rows = {
    'walk': [112, 112, 112, 112, 112, 112, 112, 112],
    'idle': [3850, 150],
    'sad-enter': [120, 120, 120, 120],
    'sad': [200, 200, 200, 200, 200, 200, 200, 200],
    'sleep-enter': [120, 120, 120, 120, 120, 120],
    'sleep': [400, 400, 400, 400, 400, 400, 400, 400],
    'trick-belly-slide': [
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
    'trick-flap': [120, 120, 120, 120, 120, 120, 120, 120, 120, 120],
    'trick-wave': [167, 167, 167, 167, 167, 167, 167, 167, 167, 167, 167, 167],
    'trick-hop-spin': [120, 120, 120, 120, 120, 120, 120, 120, 120, 120],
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
    canvas
      ..save()
      ..scale(_scale)
      // The point between its feet, just above the ground line (the
      // outline included): the ground line is the first row below the feet.
      ..translate(
        manifest.cellWidth / _scale / 2 + p.shiftX,
        _ground / _scale - _line / 2 - _clearance - p.lift,
      );
    if (p.lie > 0) {
      // Lying: it turns forward round its middle, onto its belly.
      canvas
        ..translate(0, 43 * p.lie)
        ..translate(0, -138)
        ..rotate(1.45 * p.lie)
        ..translate(0, 138);
    }
    canvas
      ..rotate(p.tilt)
      ..scale(math.cos(p.spin), 1)
      ..scale(1 + (1 - p.squash) * 0.6, p.squash);

    // Feet, behind the belly; tucked in when sitting or lying.
    final foot = p.lie > 0 ? 0.0 : 1 - p.sit;
    if (foot > 0.4) {
      for (final (x, up) in [(-26.0, p.feet.$1), (26.0, p.feet.$2)]) {
        _oval(
          canvas,
          Offset(x + 10, -9 * foot - up),
          22 * foot,
          9 * foot,
          PenguinSheetColors.feet,
          stroke: _line * math.max(foot, 0.5),
        );
      }
    }
    canvas.translate(0, 12 * p.sit);

    _wing(canvas, const Offset(-76, -150), p.wingFar, -1);
    // Body, with its white belly.
    final bodyWidth = 88 * (1 + 0.05 * p.sit);
    const bodyCentre = Offset(0, -112);
    _oval(canvas, bodyCentre, bodyWidth, 100, PenguinSheetColors.body);
    canvas
      ..save()
      ..clipPath(_ovalPath(bodyCentre, bodyWidth - 2, 98));
    _oval(
      canvas,
      const Offset(18, -100),
      64,
      84,
      PenguinSheetColors.belly,
      stroke: 0,
    );
    canvas.restore();

    _head(canvas, p);
    _wing(canvas, const Offset(80, -150), p.wingNear, 1);
    canvas.restore();
  }

  void _head(Canvas canvas, PenguinSheetPose p) {
    canvas
      ..save()
      ..translate(8, -206 + p.headDy)
      // Lying, the face still looks ahead.
      ..rotate(p.headTilt - 1.25 * p.lie);
    _oval(canvas, Offset.zero, 76, 70, PenguinSheetColors.body);
    // The white face: two lobes round the eyes and the chin.
    canvas
      ..save()
      ..clipPath(_ovalPath(Offset.zero, 74, 68));
    for (final (x, y, rx, ry) in [
      (8.0, 10.0, 40.0, 42.0),
      (48.0, 10.0, 36.0, 40.0),
      (28.0, 34.0, 44.0, 30.0),
    ]) {
      _oval(canvas, Offset(x, y), rx, ry, PenguinSheetColors.belly, stroke: 0);
    }
    canvas.restore();
    _oval(
      canvas,
      const Offset(-6, 30),
      12,
      8,
      PenguinSheetColors.cheeks,
      stroke: 0,
    );
    _oval(
      canvas,
      const Offset(66, 30),
      11,
      8,
      PenguinSheetColors.cheeks,
      stroke: 0,
    );
    _eye(canvas, const Offset(6, 4), p.eyes, inner: 1);
    _eye(canvas, const Offset(50, 4), p.eyes, inner: -1);
    final beak = Path()
      ..moveTo(18, 22)
      ..quadraticBezierTo(28, 14, 40, 20)
      ..quadraticBezierTo(48, 26, 40, 30)
      ..quadraticBezierTo(28, 38, 18, 22)
      ..close();
    _fill(canvas, beak, PenguinSheetColors.beak, _line * 0.8);
    if (p.tear case final tear?) {
      // The tear runs down the cheek, stuck to the face.
      final y = 18 + tear * 24;
      const x = 2.0;
      final drop = Path()
        ..moveTo(x, y - 9)
        ..quadraticBezierTo(x + 7, y, x, y + 6)
        ..quadraticBezierTo(x - 7, y, x, y - 9)
        ..close();
      _fill(canvas, drop, PenguinSheetColors.tear, _line * 0.6);
    }
    canvas.restore();
  }

  /// A flipper hanging from the shoulder at [shoulder], [angle] out from
  /// the body; [side] −1 is the far one, 1 the near one.
  void _wing(Canvas canvas, Offset shoulder, double angle, double side) {
    canvas
      ..save()
      ..translate(shoulder.dx, shoulder.dy)
      ..rotate(-side * angle)
      ..translate(side * 6, 34)
      ..rotate(side * 0.12);
    _oval(canvas, Offset.zero, 17, 40, PenguinSheetColors.body);
    canvas.restore();
  }

  /// An eye; [inner] says which way the middle of the face is (1 right).
  void _eye(
    Canvas canvas,
    Offset at,
    PenguinSheetEyes eyes, {
    required double inner,
  }) {
    final ink = _stroke(_line * 0.9);
    final Offset(dx: x, dy: y) = at;
    switch (eyes) {
      case PenguinSheetEyes.open || PenguinSheetEyes.sad:
        _oval(canvas, at, 11, 13, PenguinSheetColors.eye, stroke: 0);
        _oval(
          canvas,
          Offset(x + 3.5, y - 5),
          4.5,
          4.5,
          PenguinSheetColors.shine,
          stroke: 0,
        );
        _oval(
          canvas,
          Offset(x - 3.5, y + 5),
          2,
          2,
          PenguinSheetColors.shine,
          stroke: 0,
        );
        if (eyes == PenguinSheetEyes.sad) {
          // The brow goes up towards the middle: sad, not cross.
          canvas.drawLine(
            Offset(x - inner * 10, y - 15),
            Offset(x + inner * 8, y - 22),
            _stroke(_line * 0.7),
          );
        }
      case PenguinSheetEyes.blink:
        canvas.drawLine(Offset(x - 10, y + 1), Offset(x + 10, y + 1), ink);
      case PenguinSheetEyes.sleep:
        canvas.drawArc(
          Rect.fromCircle(center: Offset(x, y - 2), radius: 9),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case PenguinSheetEyes.happy:
        canvas.drawArc(
          Rect.fromCircle(center: Offset(x, y + 6), radius: 9),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
    }
  }

  static Path _ovalPath(Offset centre, double rx, double ry) => Path()
    ..addOval(Rect.fromCenter(center: centre, width: 2 * rx, height: 2 * ry));

  static void _oval(
    Canvas canvas,
    Offset centre,
    double rx,
    double ry,
    Color colour, {
    double stroke = _line,
  }) => _fill(canvas, _ovalPath(centre, rx, ry), colour, stroke);

  static void _fill(Canvas canvas, Path path, Color colour, double stroke) {
    canvas.drawPath(path, Paint()..color = colour);
    if (stroke > 0) canvas.drawPath(path, _stroke(stroke));
  }

  static Paint _stroke(double width) => Paint()
    ..color = PenguinSheetColors.outline
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
}
