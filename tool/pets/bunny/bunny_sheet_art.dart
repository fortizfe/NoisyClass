import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import 'bunny_sheet_colors.dart';
import 'bunny_sheet_eyes.dart';
import 'bunny_sheet_mouth.dart';
import 'bunny_sheet_pose.dart';

/// The Little bunny (plan 011, HU-04), redrawn in code as a pet sheet with
/// the crear-mascota skill (replace mode), from the sketch the user
/// approved on 2026-12-12: a kawaii cream bunny in profile, its face in
/// three-quarter view (a soft muzzle forward and low, the far eye smaller,
/// one cheek), long pink ears, a white belly and cotton tail. It hops in
/// short quick hops; its tricks are waving (the gentle one), a binky with
/// a turn, washing its face, and wiggling its ears and nose.
///
/// The sheet lives in `assets/pets/bunny/`; the bunny test checks that it
/// is the one this code draws.
class BunnySheetArt implements PetSheetArt {
  new();

  static const int _ground = 318;

  /// Where the bottom of the feet's fill sits: the outline's half width
  /// and a pixel above the ground line, so the figure stands on it.
  static const double _feet = 314;

  /// The centre of a front paw standing.
  static const double _pawY = 303;
  static const double _line = 5;

  /// The middle of the cell, the axis it turns round.
  static const double _middle = 156;

  /// A front leg's length, from the shoulder to the paw standing: waving
  /// or washing, it turns at this length and never stretches.
  static final double _frontLength = () {
    final p = BunnySheetPose.standing();
    final shoulderY =
        p.bodyY +
        p.bodyRx * 0.62 * math.sin(p.bodyTilt) -
        p.bodyRy * 0.05 * math.cos(p.bodyTilt);
    return _pawY - shoulderY;
  }();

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
    canvas
      ..save()
      ..translate(_middle, 0)
      ..scale(p.turn, 1)
      ..translate(-_middle, 0)
      ..translate(0, -p.lift);

    final frontDown = p.hideFront <= 0 && p.wash < 0.01;
    // The cotton tail, behind the body.
    _oval(
      canvas,
      _local(p, -p.bodyRx * 0.9, -p.bodyRy * 0.25),
      18,
      17,
      BunnySheetColors.belly,
    );
    _hindFoot(canvas, p.hind[0], far: true);
    if (frontDown) _standingLeg(canvas, p, far: true);
    _body(canvas, p);
    _hindFoot(canvas, p.hind[1], far: false);
    if (frontDown && p.paw <= 0.01) _standingLeg(canvas, p, far: false);
    _head(canvas, p);
    // Waving or washing, the paws go in front of the face.
    if (p.paw > 0.01) {
      _turnedLeg(
        canvas,
        p,
        _lerp(math.pi / 2, -1.2, p.paw) + p.pawAngle,
        far: false,
      );
    }
    if (p.wash > 0.01) {
      for (final far in [true, false]) {
        final base = _lerp(math.pi / 2, far ? -0.55 : -0.35, p.wash);
        final rub = math.sin(p.washAngle + (far ? math.pi : 0));
        _turnedLeg(canvas, p, base + p.wash * 0.28 * rub, far: far);
      }
    }
    canvas.restore();
  }

  /// A point of the body's own frame (its centre, turned with it).
  static Offset _local(BunnySheetPose p, double x, double y) {
    final c = math.cos(p.bodyTilt);
    final s = math.sin(p.bodyTilt);
    return Offset(p.bodyX + x * c - y * s, p.bodyY + x * s + y * c);
  }

  /// A long flat hind foot, heel to toe.
  void _hindFoot(Canvas canvas, BunnySheetFoot foot, {required bool far}) {
    final (x, lift, swing) = foot;
    _oval(
      canvas,
      Offset(x + swing + 4, _feet - 9.5 - lift),
      32,
      9.5,
      far ? BunnySheetColors.bodyShade : BunnySheetColors.body,
    );
  }

  Offset _shoulder(BunnySheetPose p, {required bool far}) =>
      _local(p, p.bodyRx * 0.62, -p.bodyRy * 0.05) - Offset(far ? 10 : 0, 0);

  /// A front leg standing: from the shoulder down to its paw.
  void _standingLeg(Canvas canvas, BunnySheetPose p, {required bool far}) {
    final shoulder = _shoulder(p, far: far);
    final lift = far ? p.frontLift.$1 : p.frontLift.$2;
    final paw = Offset(
      shoulder.dx + p.frontSwing + (far ? 0 : 2),
      _pawY - lift,
    );
    _leg(canvas, shoulder, paw, far: far);
  }

  /// A front leg turned from the shoulder at its own length.
  void _turnedLeg(
    Canvas canvas,
    BunnySheetPose p,
    double angle, {
    required bool far,
  }) {
    final shoulder = _shoulder(p, far: far);
    _leg(
      canvas,
      shoulder,
      shoulder + Offset(math.cos(angle), math.sin(angle)) * _frontLength,
      far: far,
    );
  }

  void _leg(Canvas canvas, Offset from, Offset to, {required bool far}) {
    final fur = far ? BunnySheetColors.bodyShade : BunnySheetColors.body;
    canvas
      ..drawLine(from, to, _stroke(20 + _line))
      ..drawLine(
        from,
        to,
        Paint()
          ..color = fur
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20
          ..strokeCap = StrokeCap.round,
      );
    _oval(canvas, to + const Offset(3, 1), 12, 9, fur);
  }

  void _body(Canvas canvas, BunnySheetPose p) {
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
    canvas
      ..drawOval(body, Paint()..color = BunnySheetColors.body)
      ..drawOval(body, _stroke(_line))
      ..save()
      ..clipPath(Path()..addOval(body))
      ..drawOval(
        Rect.fromCenter(
          center: Offset(p.bodyRx * 0.5, p.bodyRy * 0.35),
          width: p.bodyRx * 0.8,
          height: p.bodyRy * 1.1,
        ),
        Paint()..color = BunnySheetColors.belly,
      )
      ..restore();
    // The near haunch.
    _rotatedOval(
      canvas,
      Offset(-p.bodyRx * 0.3, p.bodyRy * 0.12),
      p.bodyRx * 0.5,
      p.bodyRy * 0.58,
      -0.3,
      BunnySheetColors.body,
    );
    canvas.restore();
  }

  void _head(Canvas canvas, BunnySheetPose p) {
    final r = p.headR;
    canvas
      ..save()
      ..translate(p.headX, p.headY)
      ..rotate(p.headTilt);
    _ear(
      canvas,
      Offset(-r * 0.3, -r * 0.72),
      -0.42 + p.earFar - p.earDroop * 1.05,
      far: true,
    );
    _ear(
      canvas,
      Offset(r * 0.05, -r * 0.82),
      -0.14 + p.earNear - p.earDroop * 1.15,
      far: false,
    );
    // The head and its muzzle (forward and low, three-quarter view) share
    // one outline.
    final head = Path()
      ..addOval(
        Rect.fromCenter(center: Offset.zero, width: 2 * r, height: r * 1.84),
      )
      ..addOval(
        Rect.fromCenter(
          center: Offset(r * 0.82, r * 0.3),
          width: r * 0.56,
          height: r * 0.48,
        ),
      );
    final fur = Paint()..color = BunnySheetColors.body;
    canvas
      ..drawPath(head, fur)
      ..drawPath(head, _stroke(_line))
      ..drawPath(head, fur);
    // The white whisker pads, the nose at the tip.
    final pads = Paint()..color = BunnySheetColors.belly;
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: Offset(r * 0.8, r * 0.36),
          width: r * 0.3,
          height: r * 0.26,
        ),
        pads,
      )
      ..drawCircle(Offset(r * 0.96, r * 0.34), r * 0.12, pads)
      ..save()
      ..translate(r * 1.04, r * 0.2)
      ..scale(p.nose, p.nose);
    final nose = Path()
      ..moveTo(-6, -3)
      ..quadraticBezierTo(0, -7, 6, -3)
      ..quadraticBezierTo(2, 5, 0, 5)
      ..quadraticBezierTo(-2, 5, -6, -3)
      ..close();
    canvas
      ..drawPath(nose, Paint()..color = BunnySheetColors.nose)
      ..drawPath(nose, _stroke(2.5))
      ..restore()
      // The whiskers, from the muzzle forward.
      ..save()
      ..translate(r * 1.06, r * 0.34)
      ..rotate(p.whiskers);
    final whisker = _stroke(2.5)..color = BunnySheetColors.whisker;
    canvas
      ..drawLine(const Offset(0, -2), Offset(r * 0.34, -r * 0.12), whisker)
      ..drawLine(const Offset(0, 3), Offset(r * 0.36, r * 0.06), whisker)
      ..restore();
    // Only the near cheek.
    _rotatedOval(
      canvas,
      Offset(r * 0.18, r * 0.36),
      9,
      6.5,
      -0.2,
      BunnySheetColors.blush,
      stroke: false,
    );
    // The far eye nearer the profile, smaller and narrower; the near one
    // centred and full size.
    final near = (Offset(r * 0.2, -r * 0.04), 1.0, 1.0);
    final far = (Offset(r * 0.66, -r * 0.1), 0.8, 0.6);
    _eye(canvas, p.eyes, far);
    _eye(canvas, p.eyes, near);
    _mouth(canvas, p.mouth, Offset(r * 1.02, r * 0.3));
    if (p.tears > 0.05) {
      final k = 6 * math.sin(p.tearPhase * 2 * math.pi);
      final tear = BunnySheetColors.tear.withValues(
        alpha: p.tears.clamp(0, 1).toDouble(),
      );
      _tear(canvas, near.$1 + const Offset(0, 15), math.max(0, k), 1, tear);
      _tear(canvas, far.$1 + const Offset(0, 12), math.max(0, -k), 0.7, tear);
    }
    canvas.restore();
  }

  void _ear(Canvas canvas, Offset at, double angle, {required bool far}) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle);
    final outer = Path()
      ..moveTo(-12, 6)
      ..cubicTo(-21, -40, -14, -92, 0, -96)
      ..cubicTo(14, -92, 21, -40, 12, 6)
      ..close();
    final inner = Path()
      ..moveTo(-6, -2)
      ..cubicTo(-11, -36, -8, -76, 0, -82)
      ..cubicTo(8, -76, 11, -36, 6, -2)
      ..close();
    canvas
      ..drawPath(
        outer,
        Paint()
          ..color = far ? BunnySheetColors.bodyShade : BunnySheetColors.body,
      )
      ..drawPath(outer, _stroke(_line))
      ..drawPath(inner, Paint()..color = BunnySheetColors.earInner)
      ..restore();
  }

  /// An eye at its centre, size and horizontal squash (perspective).
  void _eye(Canvas canvas, BunnySheetEyes eyes, (Offset, double, double) e) {
    final (at, s, squash) = e;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(squash, 1);
    final ink = _stroke(4.5)..color = BunnySheetColors.ink;
    switch (eyes) {
      case BunnySheetEyes.closed:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 2), radius: 9 * s),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case BunnySheetEyes.happy:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 6), radius: 9 * s),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case BunnySheetEyes.blink:
        canvas.drawLine(Offset(-9 * s, 2), Offset(9 * s, 2), ink);
      case BunnySheetEyes.open || BunnySheetEyes.sad:
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 23 * s, height: 28 * s),
            Paint()..color = BunnySheetColors.ink,
          )
          ..drawCircle(
            Offset(3.5 * s, -5 * s),
            4.6 * s,
            Paint()..color = BunnySheetColors.shine,
          )
          ..drawCircle(
            Offset(-3.5 * s, 5 * s),
            2.2 * s,
            Paint()..color = BunnySheetColors.shine,
          );
        if (eyes == BunnySheetEyes.sad) {
          canvas.drawLine(
            Offset(-12 * s, -18 * s),
            Offset(9 * s, -23 * s),
            _stroke(4)..color = BunnySheetColors.ink,
          );
        }
    }
    canvas.restore();
  }

  /// The mouth under the nose, at [at]: a little «ω», with two buck teeth
  /// when it smiles.
  void _mouth(Canvas canvas, BunnySheetMouth mouth, Offset at) {
    final Offset(dx: x, dy: y) = at;
    final ink = _stroke(3)..color = BunnySheetColors.ink;
    switch (mouth) {
      case BunnySheetMouth.smile:
        final teeth = RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 8, y + 6, 12, 9),
          const Radius.circular(2),
        );
        canvas
          ..drawRRect(teeth, Paint()..color = BunnySheetColors.belly)
          ..drawRRect(teeth, _stroke(2.5))
          ..drawLine(Offset(x - 2, y + 6), Offset(x - 2, y + 15), _stroke(2.5));
      case BunnySheetMouth.open:
        final open = Rect.fromCenter(
          center: Offset(x - 3, y + 12),
          width: 13,
          height: 15,
        );
        canvas
          ..drawOval(open, Paint()..color = BunnySheetColors.tongue)
          ..drawOval(open, ink);
      case BunnySheetMouth.sad:
        canvas
          ..drawLine(Offset(x, y - 2), Offset(x, y + 4), ink)
          ..drawPath(
            Path()
              ..moveTo(x - 9, y + 12)
              ..quadraticBezierTo(x, y + 2, x + 9, y + 12),
            ink,
          );
        return;
      case BunnySheetMouth.none:
        return;
    }
    canvas
      ..drawLine(Offset(x, y - 2), Offset(x, y + 3), ink)
      ..drawPath(
        Path()
          ..moveTo(x - 9, y + 4)
          ..quadraticBezierTo(x - 5, y + 9, x, y + 3)
          ..quadraticBezierTo(x + 5, y + 9, x + 9, y + 4),
        ink,
      );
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

  void _oval(Canvas canvas, Offset c, double rx, double ry, Color fill) {
    final rect = Rect.fromCenter(center: c, width: 2 * rx, height: 2 * ry);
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
    bool stroke = true,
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
    ..color = BunnySheetColors.outline
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
