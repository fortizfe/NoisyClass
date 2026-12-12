import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import 'fox_sheet_colors.dart';
import 'fox_sheet_eyes.dart';
import 'fox_sheet_mouth.dart';
import 'fox_sheet_pose.dart';

/// The Little fox (plan 011, HU-03), redrawn in code as a pet sheet with
/// the crear-mascota skill (replace mode), from the sketch the user
/// approved on 2026-12-12: a kawaii orange fox in profile, its face in
/// three-quarter view (the snout forward and low, the far eye smaller, one
/// cheek), with a cream chest and tail tip and dark socks. It trots; its
/// tricks are waving (the gentle one), a turn on the spot, sitting and
/// wagging its tail, and chasing its tail.
///
/// The sheet lives in `assets/pets/fox/`; the fox test checks that it is
/// the one this code draws.
class FoxSheetArt implements PetSheetArt {
  new();

  static const int _ground = 318;

  /// Where the bottom of the feet's fill sits: the outline's half width
  /// and a pixel above the ground line, so the figure stands on it.
  static const double _feet = 314;
  static const double _line = 5;

  /// The middle of the cell, the axis it turns round.
  static const double _middle = 156;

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
    canvas
      ..save()
      ..translate(_middle, 0)
      ..scale(p.turn, 1)
      ..translate(-_middle, 0);

    final legTop = p.bodyY + p.bodyRy * 0.25;
    if (p.curl < 0.5) _tail(canvas, p);
    _leg(canvas, p, p.legs[0], legTop, far: true);
    _leg(canvas, p, p.legs[2], legTop, far: true);
    _body(canvas, p);
    if (p.curl >= 0.5) _tail(canvas, p);
    _leg(canvas, p, p.legs[1], legTop, far: false);
    if (p.paw <= 0.01) _leg(canvas, p, p.legs[3], legTop, far: false);
    _head(canvas, p);
    // Waving, the paw goes in front of the face.
    if (p.paw > 0.01) _wavingPaw(canvas, p);
    canvas.restore();
  }

  /// The bushy tail: a chain of circles along a curve from the back of the
  /// body, the last third cream.
  void _tail(Canvas canvas, FoxSheetPose p) {
    const n = 16;
    final length = 105 * p.tailLength;
    var x = p.bodyX - p.bodyRx * 0.82 * math.cos(p.bodyTilt);
    var y = p.bodyY - 6 - p.bodyRx * 0.82 * math.sin(p.bodyTilt);
    var angle = math.pi + p.tailAngle;
    final points = <Offset>[];
    for (var i = 0; i < n; i++) {
      points.add(Offset(x, y));
      angle -= p.tailBend * 0.12;
      x += math.cos(angle) * length / n;
      y -= math.sin(angle) * length / n;
    }
    double radius(int i) =>
        13 +
        11 *
            math.sin(math.pi * math.min(1, (i + 2) / n)) *
            (i < n * 0.8 ? 1 : 0.8);
    for (final (i, c) in points.indexed) {
      canvas.drawCircle(
        c,
        radius(i) + _line / 2,
        Paint()..color = FoxSheetColors.outline,
      );
    }
    for (final (i, c) in points.indexed) {
      canvas.drawCircle(
        c,
        radius(i),
        Paint()
          ..color = i > n * 0.68 ? FoxSheetColors.cream : FoxSheetColors.body,
      );
    }
  }

  /// A leg standing on the ground (or lifted by its lift), with its sock.
  void _leg(
    Canvas canvas,
    FoxSheetPose p,
    FoxSheetLeg leg,
    double legTop, {
    required bool far,
  }) {
    final (hip, lift, swing, length) = leg;
    if (length < 0.08) return;
    final top = legTop + (p.sit > 0 ? (hip < 150 ? 18 : -10) : 0);
    final foot = _feet - lift;
    final x = hip + swing;
    final y = foot - (foot - top) * length;
    final path = Path()
      ..moveTo(hip - 9, y)
      ..lineTo(x - 9, foot - 6)
      ..quadraticBezierTo(x - 9, foot, x - 3, foot)
      ..lineTo(x + 5, foot)
      ..quadraticBezierTo(x + 11, foot, x + 11, foot - 6)
      ..lineTo(hip + 9, y)
      ..close();
    canvas
      ..drawPath(
        path,
        Paint()..color = far ? FoxSheetColors.bodyShade : FoxSheetColors.body,
      )
      ..save()
      ..clipPath(path)
      ..drawRect(
        Rect.fromLTWH(x - 14, foot - 16, 30, 20),
        Paint()..color = FoxSheetColors.socks,
      )
      ..restore()
      ..drawPath(path, _stroke(_line));
  }

  void _body(Canvas canvas, FoxSheetPose p) {
    // Breathing, it grows upwards: its belly stays on the ground.
    final grow = 1 + p.breathe * 0.035;
    canvas
      ..save()
      ..translate(p.bodyX, p.bodyY)
      ..rotate(p.bodyTilt);
    final body = Rect.fromCenter(
      center: Offset(0, -p.bodyRy * (grow - 1)),
      width: 2 * p.bodyRx * grow,
      height: 2 * p.bodyRy * grow,
    );
    _oval(canvas, body, FoxSheetColors.body);
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: Offset(p.bodyRx * 0.38, p.bodyRy * 0.35),
          width: p.bodyRx * 0.84,
          height: p.bodyRy,
        ),
        Paint()..color = FoxSheetColors.cream,
      )
      ..restore();
  }

  /// The near front leg, turned up from the shoulder at its own length.
  void _wavingPaw(Canvas canvas, FoxSheetPose p) {
    final shoulder = Offset(p.legs[3].$1 + 2, p.bodyY - 8);
    final length = _feet - 10 - shoulder.dy;
    final angle = _lerp(math.pi / 2, -1.25, p.paw) + p.pawAngle;
    final paw = shoulder + Offset(math.cos(angle), math.sin(angle)) * length;
    canvas
      ..drawLine(
        shoulder,
        paw,
        _stroke(18 + _line)..strokeCap = StrokeCap.round,
      )
      ..drawLine(
        shoulder,
        paw,
        Paint()
          ..color = FoxSheetColors.body
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.round,
      );
    _circle(canvas, paw, 12, FoxSheetColors.socks);
  }

  void _head(Canvas canvas, FoxSheetPose p) {
    final r = p.headR;
    canvas
      ..save()
      ..translate(p.headX, p.headY)
      ..rotate(p.headTilt);
    _ear(canvas, p, Offset(-26, -r * 0.62), -0.28);
    _ear(canvas, p, Offset(22, -r * 0.7), 0.22);
    _oval(
      canvas,
      Rect.fromCenter(center: Offset.zero, width: r * 2.04, height: r * 1.8),
      FoxSheetColors.body,
    );
    // Three-quarter view: the cream lower face, then the snout forward from
    // the lower half of the head, the nose at its tip.
    _rotatedOval(
      canvas,
      Offset(r * 0.42, r * 0.5),
      r * 0.58,
      r * 0.34,
      -0.08,
      FoxSheetColors.cream,
      stroke: false,
    );
    _rotatedOval(
      canvas,
      Offset(r * 0.98, r * 0.42),
      r * 0.38,
      r * 0.22,
      0.04,
      FoxSheetColors.cream,
      stroke: true,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(r * 1.31, r * 0.35),
        width: 15,
        height: 13,
      ),
      Paint()..color = FoxSheetColors.outline,
    );
    // Only the near cheek, under the near eye, narrowed for perspective.
    _rotatedOval(
      canvas,
      Offset(r * 0.12, r * 0.34),
      8.5,
      6.5,
      -0.2,
      FoxSheetColors.blush,
      stroke: false,
    );
    // The far eye nearer the profile, smaller and narrower; the near one
    // centred and full size.
    final near = (Offset(r * 0.12, -r * 0.02), 1.0, 1.0);
    final far = (Offset(r * 0.6, -r * 0.09), 0.82, 0.62);
    _eye(canvas, p.eyes, far);
    _eye(canvas, p.eyes, near);
    _mouth(canvas, p.mouth, r);
    if (p.tears > 0.05) {
      final k = 6 * math.sin(p.tearPhase * 2 * math.pi);
      _tear(canvas, near.$1 + const Offset(0, 14), math.max(0, k), 1);
      _tear(canvas, far.$1 + const Offset(0, 12), math.max(0, -k), 0.7);
    }
    canvas.restore();
  }

  void _ear(Canvas canvas, FoxSheetPose p, Offset at, double lean) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(lean + p.earDroop * (lean < 0 ? -0.9 : 0.9));
    final outer = Path()
      ..moveTo(-20, 10)
      ..quadraticBezierTo(-8, -52, 2, -58)
      ..quadraticBezierTo(14, -40, 22, 8)
      ..close();
    final inner = Path()
      ..moveTo(-10, 4)
      ..quadraticBezierTo(-3, -32, 2, -40)
      ..quadraticBezierTo(9, -26, 12, 4)
      ..close();
    canvas
      ..drawPath(outer, Paint()..color = FoxSheetColors.body)
      ..drawPath(outer, _stroke(_line))
      ..drawPath(inner, Paint()..color = FoxSheetColors.earInner)
      ..restore();
  }

  /// An eye at its centre, size and horizontal squash (perspective).
  void _eye(Canvas canvas, FoxSheetEyes eyes, (Offset, double, double) e) {
    final (at, s, squash) = e;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(squash, 1);
    final ink = _stroke(4.5);
    switch (eyes) {
      case FoxSheetEyes.closed:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 2), radius: 9 * s),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case FoxSheetEyes.blink:
        canvas.drawLine(Offset(-9 * s, 2), Offset(9 * s, 2), ink);
      case FoxSheetEyes.open || FoxSheetEyes.sad:
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 21 * s, height: 26 * s),
            Paint()..color = FoxSheetColors.outline,
          )
          ..drawCircle(
            Offset(3 * s, -4.5 * s),
            4.2 * s,
            Paint()..color = FoxSheetColors.shine,
          )
          ..drawCircle(
            Offset(-3 * s, 4.5 * s),
            2 * s,
            Paint()..color = FoxSheetColors.shine,
          );
        if (eyes == FoxSheetEyes.sad) {
          canvas.drawLine(
            Offset(-11 * s, -17 * s),
            Offset(9 * s, -21 * s),
            _stroke(4),
          );
        }
    }
    canvas.restore();
  }

  /// The mouth, under the snout.
  void _mouth(Canvas canvas, FoxSheetMouth mouth, double r) {
    final ink = _stroke(3.5);
    switch (mouth) {
      case FoxSheetMouth.smile:
        canvas.drawArc(
          Rect.fromCircle(center: Offset(r * 1.08, r * 0.55), radius: 6.5),
          0.1 * math.pi,
          0.8 * math.pi,
          false,
          ink,
        );
      case FoxSheetMouth.open:
        final mouthRect = Rect.fromCenter(
          center: Offset(r * 1.06, r * 0.62),
          width: 13,
          height: 15,
        );
        canvas
          ..drawOval(mouthRect, Paint()..color = FoxSheetColors.tongue)
          ..drawOval(mouthRect, ink);
      case FoxSheetMouth.sad:
        canvas.drawArc(
          Rect.fromCircle(center: Offset(r * 1.06, r * 0.7), radius: 6.5),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case FoxSheetMouth.none:
    }
  }

  /// A tear stuck under an eye, bobbing down by [drop].
  void _tear(Canvas canvas, Offset at, double drop, double width) {
    final Offset(dx: x, dy: y) = at;
    final path = Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(x + 7 * width, y + 9 + drop, x, y + 14 + drop)
      ..quadraticBezierTo(x - 7 * width, y + 9 + drop, x, y)
      ..close();
    canvas
      ..drawPath(path, Paint()..color = FoxSheetColors.tear)
      ..drawPath(path, _stroke(2.5));
  }

  void _oval(Canvas canvas, Rect rect, Color fill) {
    canvas
      ..drawOval(rect, Paint()..color = fill)
      ..drawOval(rect, _stroke(_line));
  }

  void _rotatedOval(
    Canvas canvas,
    Offset centre,
    double rx,
    double ry,
    double angle,
    Color fill, {
    required bool stroke,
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
    if (stroke) {
      _oval(canvas, rect, fill);
    } else {
      canvas.drawOval(rect, Paint()..color = fill);
    }
    canvas.restore();
  }

  void _circle(Canvas canvas, Offset c, double r, Color fill) {
    canvas
      ..drawCircle(c, r, Paint()..color = fill)
      ..drawCircle(c, r, _stroke(_line));
  }

  static Paint _stroke(double width) => Paint()
    ..color = FoxSheetColors.outline
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
