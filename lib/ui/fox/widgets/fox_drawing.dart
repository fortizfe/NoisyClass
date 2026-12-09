import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/core/theme/fox_art_colors.dart';
import 'package:noisyclass/ui/fox/view_models/fox_pose.dart';

/// Draws the fox of the "Little fox" theme (HU-13) in a [FoxPose]: the
/// sketch the user approved on 2026-12-08, shape for shape. Own art, drawn
/// in code from circles, ellipses and curves in a 200 × 212 box whose
/// bottom edge is the floor; no images.
abstract final class FoxDrawing {
  /// The drawing's box: 200 wide, 212 high, feet at the bottom.
  static const double _boxWidth = 200;
  static const double _boxHeight = 212;

  /// Width over height of the fox: its rect must keep it.
  static const double aspectRatio = _boxWidth / _boxHeight;

  /// Width of every line of the face, in box units.
  static const double _line = 2.8;

  /// Where the fox is drawn on the canvas: its rect, raised by the hop and
  /// moved by the shake.
  static Rect bounds(FoxPose pose) =>
      pose.rect.translate(pose.shake, -pose.lift);

  static void paint(Canvas canvas, FoxPose pose) {
    final scale = pose.rect.height / _boxHeight;
    final feet = Offset(pose.rect.center.dx + pose.shake, pose.rect.bottom);
    canvas
      ..save()
      ..translate(feet.dx, feet.dy - pose.lift)
      ..scale(
        pose.facing * pose.turn * scale,
        scale * pose.stretch * pose.breath,
      )
      ..translate(-_boxWidth / 2, -_boxHeight);
    _paintFox(canvas, pose);

    // The heart and the "z" are never mirrored (a mirrored "z" reads wrong).
    canvas
      ..restore()
      ..save()
      ..translate(feet.dx, feet.dy - pose.lift)
      ..scale(scale)
      ..translate(-_boxWidth / 2, -_boxHeight);
    if (pose.heartPhase case final phase?) _paintHeart(canvas, phase);
    if (pose.snorePhase case final phase?) _paintSnore(canvas, phase);
    canvas.restore();
  }

  static Paint _fill(Color color) => Paint()
    ..color = color
    ..isAntiAlias = true;

  static final Paint _stroke = Paint()
    ..color = FoxArtColors.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = _line
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  static void _paintFox(Canvas canvas, FoxPose pose) {
    final sit = pose.sit;
    _paintTail(canvas, pose.tailAngle + 0.5 * sit);

    // Body and belly: a little wider and lower when sitting.
    final bodyY = 170 + 2 * sit;
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: Offset(100, bodyY),
          width: 2 * (34 + 2 * sit),
          height: 2 * (30 - 3 * sit),
        ),
        _fill(FoxArtColors.fur),
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(100, bodyY + 6),
          width: 40,
          height: 2 * (19 - 2 * sit),
        ),
        _fill(FoxArtColors.cream),
      );

    // Arms: hanging at the sides; folded in front when sitting; the right
    // one waves.
    _paintArm(canvas, const Offset(72, 158), 0.45 * sit);
    if (pose.armRaise == 0) {
      _paintArm(canvas, const Offset(128, 158), -0.45 * sit);
    }

    // Socks.
    for (final x in [_lerp(84, 80, sit), _lerp(116, 120, sit)]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, 198),
          width: 2 * _lerp(12, 13, sit),
          height: 14,
        ),
        _fill(FoxArtColors.socks),
      );
    }

    // Head, a little lower when sitting.
    canvas
      ..save()
      ..translate(0, 4 * sit);
    _paintEars(canvas, pose.earDroop);
    canvas
      ..drawOval(
        Rect.fromCenter(center: const Offset(100, 102), width: 112, height: 96),
        _fill(FoxArtColors.fur),
      )
      ..drawPath(
        Path()
          ..moveTo(100, 150)
          ..cubicTo(70, 150, 50, 134, 48, 114)
          ..cubicTo(62, 122, 80, 120, 100, 106)
          ..cubicTo(120, 120, 138, 122, 152, 114)
          ..cubicTo(150, 134, 130, 150, 100, 150)
          ..close(),
        _fill(FoxArtColors.cream),
      );
    _paintEyes(canvas, pose.activity, pose.eyeOpen);
    for (final x in [63.0, 137.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 120), width: 18, height: 10),
        _fill(FoxArtColors.blush),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(94, 117)
        ..quadraticBezierTo(100, 113, 106, 117)
        ..quadraticBezierTo(103, 123, 100, 123)
        ..quadraticBezierTo(97, 123, 94, 117)
        ..close(),
      _fill(FoxArtColors.ink),
    );
    _paintMouth(canvas, pose.activity);
    if (pose.tears) _paintTears(canvas, pose.tearPhase);
    canvas.restore();

    // The waving paw goes up beside the face, so it is drawn over the head.
    if (pose.armRaise > 0) _paintWave(canvas, pose.armRaise);
  }

  /// The right paw raised beside the face, leaning out by [raise]
  /// (0.5–1: the stroke of the wave).
  static void _paintWave(Canvas canvas, double raise) {
    canvas
      ..save()
      ..translate(132, 156)
      ..rotate(0.2 + 1.2 * (raise - 0.5))
      ..drawOval(
        Rect.fromCenter(center: const Offset(0, -16), width: 18, height: 32),
        _fill(FoxArtColors.fur),
      )
      ..restore();
  }

  static void _paintTail(Canvas canvas, double angle) {
    canvas
      ..save()
      ..translate(128, 170)
      ..rotate(angle)
      ..translate(-128, -170)
      ..drawPath(
        Path()
          ..moveTo(128, 176)
          ..cubicTo(172, 182, 194, 146, 180, 112)
          ..cubicTo(172, 94, 152, 102, 158, 120)
          ..cubicTo(162, 136, 150, 156, 128, 158)
          ..close(),
        _fill(FoxArtColors.fur),
      )
      ..drawPath(
        Path()
          ..moveTo(180, 112)
          ..cubicTo(172, 94, 152, 102, 158, 120)
          ..cubicTo(166, 118, 175, 116, 180, 112)
          ..close(),
        _fill(FoxArtColors.cream),
      )
      ..restore();
  }

  /// An arm hanging from [shoulder], turned by [angle] (clockwise).
  static void _paintArm(Canvas canvas, Offset shoulder, double angle) {
    canvas
      ..save()
      ..translate(shoulder.dx, shoulder.dy)
      ..rotate(angle)
      ..drawOval(
        Rect.fromCenter(center: const Offset(0, 10), width: 18, height: 26),
        _fill(FoxArtColors.fur),
      )
      ..restore();
  }

  /// Both ears, turned down and out by [droop] (0 up, 1 down).
  static void _paintEars(Canvas canvas, double droop) {
    for (final side in [-1.0, 1.0]) {
      canvas
        ..save()
        ..translate(100, 0)
        ..scale(side, 1)
        ..translate(-100, 0)
        // The left ear, pivoting on its base.
        ..translate(70, 70)
        ..rotate(-0.95 * droop)
        ..translate(-70, -70)
        ..drawPath(
          Path()
            ..moveTo(58, 80)
            ..lineTo(50, 24)
            ..quadraticBezierTo(55, 16, 62, 22)
            ..lineTo(94, 58)
            ..close(),
          _fill(FoxArtColors.fur),
        )
        ..drawPath(
          Path()
            ..moveTo(62, 70)
            ..lineTo(57, 34)
            ..lineTo(84, 60)
            ..close(),
          _fill(FoxArtColors.earInner),
        )
        ..restore();
    }
  }

  /// Open and shiny walking, smiling (∩) in a trick, closed downwards (∪)
  /// under sad brows crying, closed and relaxed asleep.
  static void _paintEyes(Canvas canvas, PetActivity activity, double open) {
    for (final x in [78.0, 122.0]) {
      switch (activity) {
        case PetActivity.walking:
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(x, 102),
              width: 18,
              height: 22 * open,
            ),
            _fill(FoxArtColors.ink),
          );
          if (open > 0.5) {
            canvas
              ..drawCircle(
                Offset(x + 3.5, 97.5),
                3.6,
                _fill(FoxArtColors.eyeShine),
              )
              ..drawCircle(
                Offset(x - 3, 106.5),
                1.7,
                _fill(FoxArtColors.eyeShine),
              );
          }
        case PetActivity.trick:
          canvas.drawPath(_arc(x, 104, -10), _stroke);
        case PetActivity.sad:
          canvas
            ..drawPath(_arc(x, 104, 6), _stroke)
            // Sad brows: higher towards the middle.
            ..drawLine(
              Offset(x < 100 ? 66 : 134, 92),
              Offset(x < 100 ? 86 : 114, 86),
              _stroke,
            );
        case PetActivity.sleeping:
          canvas.drawPath(_arc(x, 108, 7), _stroke);
      }
    }
  }

  /// A closed eye: a curve 18 wide at [y], bending by [bend] (down > 0).
  static Path _arc(double x, double y, double bend) => Path()
    ..moveTo(x - 9, y)
    ..quadraticBezierTo(x, y + bend, x + 9, y);

  /// A small "ω" walking, open and laughing in a trick, a wobbly frown
  /// crying, a tiny "o" asleep.
  static void _paintMouth(Canvas canvas, PetActivity activity) {
    switch (activity) {
      case PetActivity.walking:
        canvas.drawPath(
          Path()
            ..moveTo(92, 128)
            ..quadraticBezierTo(96, 133, 100, 128)
            ..quadraticBezierTo(104, 133, 108, 128),
          _stroke,
        );
      case PetActivity.trick:
        canvas
          ..drawPath(
            Path()
              ..moveTo(90, 127)
              ..quadraticBezierTo(100, 142, 110, 127)
              ..close(),
            _fill(FoxArtColors.ink),
          )
          ..drawPath(
            Path()
              ..moveTo(95, 133)
              ..quadraticBezierTo(100, 139, 105, 133)
              ..quadraticBezierTo(100, 131, 95, 133)
              ..close(),
            _fill(FoxArtColors.tongue),
          );
      case PetActivity.sad:
        canvas.drawPath(
          Path()
            ..moveTo(90, 136)
            ..quadraticBezierTo(95, 130, 100, 134)
            ..quadraticBezierTo(105, 130, 110, 136),
          _stroke,
        );
      case PetActivity.sleeping:
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(100, 135), width: 6, height: 7),
          _fill(FoxArtColors.ink),
        );
    }
  }

  /// Fades in quickly and out slowly along a path, 0–1: never a flash.
  static double _fade(double phase) =>
      phase < 0.15 ? phase / 0.15 : 1 - (phase - 0.15) / 0.85;

  /// Two tears falling from the eyes, half a cycle apart.
  static void _paintTears(Canvas canvas, double phase) {
    for (final (x, offset) in [(74.0, 0.0), (126.0, 0.5)]) {
      final p = (phase + offset) % 1;
      canvas
        ..save()
        ..translate(x, 116 + 30 * p)
        ..drawPath(_drop, _fill(FoxArtColors.tear.withValues(alpha: _fade(p))))
        ..restore();
    }
  }

  static final Path _drop = Path()
    ..moveTo(0, -8)
    ..cubicTo(0, -8, -5, -1, -5, 2)
    ..cubicTo(-5, 5, -3, 7, 0, 7)
    ..cubicTo(3, 7, 5, 5, 5, 2)
    ..cubicTo(5, -1, 0, -8, 0, -8)
    ..close();

  /// A heart rising over the head during the heart jump.
  static void _paintHeart(Canvas canvas, double phase) {
    final size = 0.6 + 0.4 * phase;
    canvas
      ..save()
      ..translate(170, 64 - 26 * phase)
      ..scale(size)
      ..drawPath(
        Path()
          ..moveTo(0, 12)
          ..cubicTo(0, 12, -10, 6, -10, 0)
          ..cubicTo(-10, -6, -2, -8, 0, -2)
          ..cubicTo(2, -8, 10, -6, 10, 0)
          ..cubicTo(10, 6, 0, 12, 0, 12)
          ..close(),
        _fill(FoxArtColors.heart.withValues(alpha: _fade(phase))),
      )
      ..restore();
  }

  /// Three "z" floating up over the sleeping fox, a third of a cycle apart.
  static void _paintSnore(Canvas canvas, double phase) {
    for (var i = 0; i < 3; i++) {
      final p = (phase + i / 3) % 1;
      final size = 8 + 3.0 * i;
      final paint = Paint()
        ..color = FoxArtColors.snore.withValues(alpha: _fade(p))
        ..style = PaintingStyle.stroke
        ..strokeWidth = _line
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final origin = Offset(148 + 10.0 * i + 16 * p, 70 - 16.0 * i - 34 * p);
      canvas.drawPath(
        Path()
          ..moveTo(origin.dx, origin.dy)
          ..lineTo(origin.dx + size, origin.dy)
          ..lineTo(origin.dx, origin.dy + size)
          ..lineTo(origin.dx + size, origin.dy + size),
        paint,
      );
    }
  }
}
