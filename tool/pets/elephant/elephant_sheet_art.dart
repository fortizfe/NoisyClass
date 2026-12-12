import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import 'elephant_sheet_colors.dart';
import 'elephant_sheet_eyes.dart';
import 'elephant_sheet_mouth.dart';
import 'elephant_sheet_pose.dart';

/// The Little elephant (plan 011, HU-05), redrawn in code as a pet sheet
/// with the crear-mascota skill (replace mode), from the sketch the user
/// approved on 2026-12-12: a kawaii blue-grey elephant in profile, its face
/// in three-quarter view (the far eye smaller, one cheek), a big pink ear,
/// a ringed trunk, a tuft of hair and four pillar legs with toenails. It
/// walks in heavy swaying steps; its tricks are waving its trunk (the
/// gentle one), flapping its ears, rearing up and a happy trumpet.
///
/// The sheet lives in `assets/pets/elephant/`; the elephant test checks
/// that it is the one this code draws.
class ElephantSheetArt implements PetSheetArt {
  new();

  static const int _ground = 318;

  /// Where the bottom of the feet's fill sits: the outline's half width
  /// above the ground line, so the figure stands on it.
  static const double _feet = 315;
  static const double _line = 5;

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
    canvas.save();
    // The back legs stay planted; rearing up, the rest turns up around
    // the hip.
    _leg(canvas, p, p.legs[0], far: true);
    _leg(canvas, p, p.legs[1], far: false);
    if (p.rear != 0) {
      final hip = Offset(p.bodyX - 40, p.bodyY + 20);
      canvas
        ..translate(hip.dx, hip.dy)
        ..rotate(-p.rear)
        ..translate(-hip.dx, -hip.dy);
    }
    _tail(canvas, p);
    _leg(canvas, p, p.legs[2], far: true);
    _leg(canvas, p, p.legs[3], far: false);
    _body(canvas, p);
    _head(canvas, p);
    canvas.restore();
  }

  /// A thin tail with a tuft, swinging as it walks.
  void _tail(Canvas canvas, ElephantSheetPose p) {
    canvas
      ..save()
      ..translate(p.bodyX - p.bodyRx * 0.96, p.bodyY - p.bodyRy * 0.2)
      ..rotate(0.35 + 0.12 * math.sin(p.sway * 2 * math.pi))
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-10, 18, -6, 38),
        _stroke(5),
      );
    _rotatedOval(
      canvas,
      const Offset(-6, 42),
      5,
      8,
      0.2,
      ElephantSheetColors.outline,
      stroke: false,
    );
    canvas.restore();
  }

  /// A pillar leg from under the body down to the ground, with two
  /// toenails; folded (lying down), a short stump.
  void _leg(
    Canvas canvas,
    ElephantSheetPose p,
    ElephantSheetLeg leg, {
    required bool far,
  }) {
    final (x, lift, swing) = leg;
    const width = 32.0;
    final top = p.bodyY + p.bodyRy * 0.2;
    final bottom = _lerp(top + 22, _feet, p.legLength) - lift;
    final left = x + swing - width / 2;
    final pillar = RRect.fromLTRBAndCorners(
      left,
      top,
      left + width,
      bottom,
      topLeft: const Radius.circular(4),
      topRight: const Radius.circular(4),
      bottomRight: const Radius.circular(12),
      bottomLeft: const Radius.circular(12),
    );
    canvas
      ..drawRRect(
        pillar,
        Paint()
          ..color = far
              ? ElephantSheetColors.bodyShade
              : ElephantSheetColors.body,
      )
      ..drawRRect(pillar, _stroke(_line));
    if (p.legLength <= 0.5) return;
    for (final k in [-8.0, 2.0]) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(x + swing + k + 3, bottom - 4),
          width: 9,
          height: 7,
        ),
        math.pi,
        math.pi,
        true,
        Paint()..color = ElephantSheetColors.toenail,
      );
    }
  }

  void _body(Canvas canvas, ElephantSheetPose p) {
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
      ..drawOval(body, Paint()..color = ElephantSheetColors.body)
      ..drawOval(body, _stroke(_line))
      ..save()
      ..clipPath(Path()..addOval(body))
      ..drawOval(
        Rect.fromCenter(
          center: Offset(p.bodyRx * 0.15, p.bodyRy * 0.95),
          width: p.bodyRx * 1.5,
          height: p.bodyRy * 0.84,
        ),
        Paint()..color = ElephantSheetColors.belly,
      )
      ..restore()
      ..restore();
  }

  void _head(Canvas canvas, ElephantSheetPose p) {
    final r = p.headR;
    canvas
      ..save()
      ..translate(p.headX, p.headY)
      ..rotate(p.headTilt)
      // The far ear peeks out behind the head.
      ..save()
      ..translate(r * 0.35, -r * 0.55)
      ..rotate(0.5 + p.earDroop * 0.4 - p.ear * 0.4);
    _oval(
      canvas,
      Offset.zero,
      r * 0.38,
      r * 0.5,
      ElephantSheetColors.bodyShade,
    );
    canvas.restore();
    _oval(canvas, Offset.zero, r, r * 0.94, ElephantSheetColors.body);
    _trunk(canvas, p);
    // The near ear: a big rounded flap behind the eye; flapping opens it.
    canvas
      ..save()
      ..translate(-r * 0.42, r * 0.02)
      ..rotate(-0.15 - p.ear * 0.55 + p.earDroop * 0.35)
      ..scale(1 + p.ear * 0.18, 1);
    _oval(
      canvas,
      Offset(-r * 0.25, r * 0.1),
      r * 0.62,
      r * 0.8,
      ElephantSheetColors.body,
    );
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: Offset(-r * 0.28, r * 0.12),
          width: r * 0.84,
          height: r * 1.2,
        ),
        Paint()..color = ElephantSheetColors.earInner,
      )
      ..restore();
    // The tuft of hair on top.
    for (final k in [-1.0, 0.0, 1.0]) {
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(r * 0.05 + k * 9, -r * 0.94 - 5),
          radius: 5,
        ),
        0.9 * math.pi,
        1.2 * math.pi,
        false,
        _stroke(4),
      );
    }
    // Only the near cheek.
    _rotatedOval(
      canvas,
      Offset(r * 0.28, r * 0.42),
      10,
      7,
      -0.2,
      ElephantSheetColors.blush,
      stroke: false,
    );
    // The far eye nearer the profile, smaller and narrower; the near one
    // centred and full size.
    final near = (Offset(r * 0.3, -r * 0.08), 1.0, 1.0);
    final far = (Offset(r * 0.72, -r * 0.14), 0.8, 0.6);
    _eye(canvas, p.eyes, far);
    _eye(canvas, p.eyes, near);
    _mouth(canvas, p.mouth, Offset(r * 0.62, r * 0.62));
    if (p.tears > 0.05) {
      final k = 6 * math.sin(p.tearPhase * 2 * math.pi);
      final tear = ElephantSheetColors.tear.withValues(
        alpha: p.tears.clamp(0, 1).toDouble(),
      );
      _tear(canvas, near.$1 + const Offset(0, 15), math.max(0, k), 1, tear);
      _tear(canvas, far.$1 + const Offset(0, 12), math.max(0, -k), 0.7, tear);
    }
    canvas.restore();
  }

  /// The trunk, from the face forward and down, or raised: a skin-coloured
  /// tube with three rings and its tip. Lying down it rests on the grass.
  void _trunk(Canvas canvas, ElephantSheetPose p) {
    final r = p.headR;
    final up = math.max(0, p.trunk).toDouble();
    final limp = math.min(0, p.trunk).toDouble();
    final start = Offset(r * 0.72, r * 0.32);
    var end = Offset(
      r * (1.12 + 0.1 * up + 0.12 * p.trunkWave) - limp * r * 0.25,
      _lerp(r * 1.5, -r * 1.05, up) - limp * r * 0.15,
    );
    var control = Offset(r * (1.32 + 0.22 * up), _lerp(r * 0.62, r * 0.05, up));
    end = Offset.lerp(end, Offset(r * 1.5, r * 0.86), p.rest)!;
    control = Offset.lerp(control, Offset(r * 1.1, r), p.rest)!;
    final tube = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    canvas
      ..drawPath(tube, _stroke(30 + _line))
      ..drawPath(tube, _stroke(30)..color = ElephantSheetColors.body);
    // Its rings.
    final ring = _stroke(2.5)
      ..color = ElephantSheetColors.outline.withValues(alpha: 0.45);
    for (final k in [0.45, 0.62, 0.78]) {
      final at =
          start * ((1 - k) * (1 - k)) +
          control * (2 * (1 - k) * k) +
          end * (k * k);
      final along =
          (control - start) * (2 * (1 - k)) + (end - control) * (2 * k);
      final a = math.atan2(along.dy, along.dx) + math.pi / 2;
      final half = Offset(math.cos(a), math.sin(a)) * 9;
      canvas.drawLine(at - half, at + half, ring);
    }
    // The tip, its end a little curled when it rests.
    canvas
      ..save()
      ..translate(end.dx, end.dy)
      ..rotate(math.atan2(end.dy - control.dy, end.dx - control.dx));
    final tip = Rect.fromCenter(
      center: const Offset(2, 0),
      width: 18,
      height: 2 * (16 - p.curl * 3),
    );
    canvas
      ..drawOval(tip, Paint()..color = ElephantSheetColors.body)
      ..drawOval(tip, _stroke(4))
      ..drawOval(
        Rect.fromCenter(center: const Offset(4, 0), width: 6, height: 12),
        Paint()..color = ElephantSheetColors.outline,
      )
      ..restore();
  }

  /// An eye at its centre, size and horizontal squash (perspective).
  void _eye(Canvas canvas, ElephantSheetEyes eyes, (Offset, double, double) e) {
    final (at, s, squash) = e;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(squash, 1);
    final ink = _stroke(4.5)..color = ElephantSheetColors.ink;
    switch (eyes) {
      case ElephantSheetEyes.closed:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 2), radius: 9 * s),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case ElephantSheetEyes.happy:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 6), radius: 9 * s),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case ElephantSheetEyes.blink:
        canvas.drawLine(Offset(-9 * s, 2), Offset(9 * s, 2), ink);
      case ElephantSheetEyes.open || ElephantSheetEyes.sad:
        final shine = Paint()..color = ElephantSheetColors.shine;
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 22 * s, height: 27 * s),
            Paint()..color = ElephantSheetColors.ink,
          )
          ..drawCircle(Offset(3.5 * s, -5 * s), 4.4 * s, shine)
          ..drawCircle(Offset(-3.5 * s, 5 * s), 2.1 * s, shine);
        if (eyes == ElephantSheetEyes.sad) {
          canvas.drawLine(
            Offset(-12 * s, -17 * s),
            Offset(9 * s, -22 * s),
            _stroke(4)..color = ElephantSheetColors.ink,
          );
        }
    }
    canvas.restore();
  }

  /// The mouth under the trunk, at [at].
  void _mouth(Canvas canvas, ElephantSheetMouth mouth, Offset at) {
    final ink = _stroke(3.5)..color = ElephantSheetColors.ink;
    switch (mouth) {
      case ElephantSheetMouth.smile:
        canvas.drawArc(
          Rect.fromCircle(center: at + const Offset(0, -6), radius: 9),
          0.2 * math.pi,
          0.6 * math.pi,
          false,
          ink,
        );
      case ElephantSheetMouth.open:
        final open = Rect.fromCenter(center: at, width: 16, height: 18);
        canvas
          ..drawOval(open, Paint()..color = ElephantSheetColors.tongue)
          ..drawOval(open, ink);
      case ElephantSheetMouth.sad:
        canvas.drawArc(
          Rect.fromCircle(center: at + const Offset(0, 6), radius: 8),
          1.2 * math.pi,
          0.6 * math.pi,
          false,
          ink,
        );
      case ElephantSheetMouth.none:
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
    ..color = ElephantSheetColors.outline
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
