import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_pose.dart';
import 'package:noisyclass/ui/core/theme/bunny_art_colors.dart';

/// Draws the bunny of the "Little bunny" theme (plan 003, HU-01) in a
/// [BunnyPose]: the sketch the user approved on 2026-12-09, shape for
/// shape. Own art, drawn in code from ellipses and curves in a 200 × 236
/// box whose bottom edge is the floor; no images.
abstract final class BunnyDrawing {
  /// The drawing's box: 200 wide, 236 high, feet at the bottom.
  static const double _boxWidth = 200;
  static const double _boxHeight = 236;

  /// Width over height of the bunny: its rect must keep it.
  static const double aspectRatio = _boxWidth / _boxHeight;

  /// The contour of the fur, and the lines of the face, in box units.
  static const double _outlineWidth = 3;
  static const double _line = 2.8;

  /// Where the bunny is drawn on the canvas: its rect, raised by the hop
  /// and moved by the shake.
  static Rect bounds(BunnyPose pose) =>
      pose.rect.translate(pose.shake, -pose.lift);

  static void paint(Canvas canvas, BunnyPose pose) {
    final scale = pose.rect.height / _boxHeight;
    final feet = Offset(pose.rect.center.dx + pose.shake, pose.rect.bottom);
    canvas
      ..save()
      ..translate(feet.dx, feet.dy - pose.lift)
      ..scale(pose.facing * scale, scale * pose.stretch * pose.breath)
      ..translate(-_boxWidth / 2, -_boxHeight)
      // The binky twists round the middle of the body.
      ..translate(100, 160)
      ..rotate(pose.twist)
      ..translate(-100, -160);
    _paintBunny(canvas, pose);

    // The heart and the "z" are never mirrored (a mirrored "z" reads wrong).
    canvas
      ..restore()
      ..save()
      ..translate(feet.dx, feet.dy - pose.lift)
      ..scale(scale)
      ..translate(-_boxWidth / 2, -_boxHeight);
    if (pose.heartPhase case final phase?) _paintHeart(canvas, phase);
    if (pose.snorePhase case final phase?) {
      _paintSnore(canvas, phase, pose.facing);
    }
    canvas.restore();
  }

  static Paint _fill(Color color) => Paint()
    ..color = color
    ..isAntiAlias = true;

  static Paint _strokeOf(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  static final Paint _outline = _strokeOf(
    BunnyArtColors.outline,
    _outlineWidth,
  );
  static final Paint _ink = _strokeOf(BunnyArtColors.ink, _line);

  /// A furry oval: filled with [colour] and outlined.
  static void _fur(Canvas canvas, Rect oval, [Color? colour]) => canvas
    ..drawOval(oval, _fill(colour ?? BunnyArtColors.fur))
    ..drawOval(oval, _outline);

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  static void _paintBunny(Canvas canvas, BunnyPose pose) {
    final sit = pose.sit;
    // The tail peeks out on its right.
    _fur(
      canvas,
      Rect.fromCircle(center: const Offset(138, 206), radius: 12),
      BunnyArtColors.belly,
    );

    // Body and belly: a little wider and lower when hunched.
    final bodyY = 198 + 3 * sit;
    _fur(
      canvas,
      Rect.fromCenter(
        center: Offset(100, bodyY),
        width: 2 * (38 + 3 * sit),
        height: 2 * (32 - 3 * sit),
      ),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(100, bodyY + 8),
        width: 44,
        height: 2 * (20 - 2 * sit),
      ),
      _fill(BunnyArtColors.belly),
    );
    for (final x in [80.0, 120.0]) {
      _fur(
        canvas,
        Rect.fromCenter(center: Offset(x, 228), width: 32, height: 16),
      );
    }

    // Head, a little lower when hunched; the ears behind it.
    canvas
      ..save()
      ..translate(0, 6 * sit);
    _paintEar(canvas, const Offset(84, 100), 80, pose.leftEar);
    _paintEar(canvas, const Offset(116, 100), 120, pose.rightEar);
    _fur(
      canvas,
      Rect.fromCenter(center: const Offset(100, 122), width: 112, height: 96),
    );
    _paintFace(canvas, pose);
    canvas.restore();

    _paintPaws(canvas, pose);
  }

  /// One ear standing on [base], its middle at [x], turned by [angle].
  static void _paintEar(Canvas canvas, Offset base, double x, double angle) {
    canvas
      ..save()
      ..translate(base.dx, base.dy)
      ..rotate(angle)
      ..translate(-base.dx, -base.dy);
    _fur(canvas, Rect.fromCenter(center: Offset(x, 62), width: 30, height: 88));
    canvas
      ..drawOval(
        Rect.fromCenter(center: Offset(x, 66), width: 14, height: 62),
        _fill(BunnyArtColors.earInner),
      )
      ..restore();
  }

  static void _paintFace(Canvas canvas, BunnyPose pose) {
    _paintEyes(canvas, pose.activity, pose.eyeOpen);
    for (final x in [64.0, 136.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 134), width: 18, height: 10),
        _fill(BunnyArtColors.blush),
      );
    }
    final whiskers = _strokeOf(BunnyArtColors.whisker, 1.6);
    canvas
      ..drawLine(const Offset(52, 128), const Offset(70, 130), whiskers)
      ..drawLine(const Offset(52, 136), const Offset(70, 134), whiskers)
      ..drawLine(const Offset(148, 128), const Offset(130, 130), whiskers)
      ..drawLine(const Offset(148, 136), const Offset(130, 134), whiskers)
      ..save()
      ..translate(100, 128)
      ..scale(pose.noseTwitch, 2 - pose.noseTwitch)
      ..translate(-100, -128)
      ..drawPath(
        Path()
          ..moveTo(94, 126)
          ..quadraticBezierTo(100, 122, 106, 126)
          ..quadraticBezierTo(103, 132, 100, 132)
          ..quadraticBezierTo(97, 132, 94, 126)
          ..close(),
        _fill(BunnyArtColors.nose),
      )
      ..restore();
    _paintMouth(canvas, pose.activity);
    if (pose.tears) _paintTears(canvas, pose.tearPhase);
  }

  /// Open and shiny hopping, happy (∩) in a trick, open under sad brows
  /// crying, closed (∪) asleep.
  static void _paintEyes(Canvas canvas, PetActivity activity, double open) {
    for (final x in [78.0, 122.0]) {
      switch (activity) {
        case PetActivity.walking:
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(x, 116),
              width: 17,
              height: 21 * open,
            ),
            _fill(BunnyArtColors.ink),
          );
          if (open > 0.5) {
            canvas
              ..drawCircle(
                Offset(x + 3.5, 111.5),
                3.4,
                _fill(BunnyArtColors.eyeShine),
              )
              ..drawCircle(
                Offset(x - 3, 120),
                1.6,
                _fill(BunnyArtColors.eyeShine),
              );
          }
        case PetActivity.trick:
          canvas.drawPath(_arc(x, 118, -10), _ink);
        case PetActivity.sad:
          canvas
            ..drawOval(
              Rect.fromCenter(center: Offset(x, 118), width: 16, height: 19),
              _fill(BunnyArtColors.ink),
            )
            ..drawCircle(Offset(x + 3, 114), 3, _fill(BunnyArtColors.eyeShine))
            // Sad brows: higher towards the middle.
            ..drawLine(
              Offset(x < 100 ? 68 : 132, 102),
              Offset(x < 100 ? 86 : 114, 97),
              _ink,
            );
        case PetActivity.sleeping:
          canvas.drawPath(_arc(x, 116, 7), _ink);
      }
    }
  }

  /// A closed eye: a curve 16 wide at [y], bending by [bend] (down > 0).
  static Path _arc(double x, double y, double bend) => Path()
    ..moveTo(x - 8, y)
    ..quadraticBezierTo(x, y + bend, x + 8, y);

  /// A "w" with two front teeth, happy; a frown crying; a small smile
  /// asleep.
  static void _paintMouth(Canvas canvas, PetActivity activity) {
    switch (activity) {
      case PetActivity.walking || PetActivity.trick:
        const teeth = Rect.fromLTWH(96, 138, 8, 7);
        final edge = _strokeOf(BunnyArtColors.ink, 1.6);
        canvas
          ..drawPath(
            Path()
              ..moveTo(92, 136)
              ..quadraticBezierTo(96, 141, 100, 136)
              ..quadraticBezierTo(104, 141, 108, 136),
            _ink,
          )
          ..drawRRect(
            RRect.fromRectAndRadius(teeth, const Radius.circular(1.5)),
            _fill(BunnyArtColors.teeth),
          )
          ..drawRRect(
            RRect.fromRectAndRadius(teeth, const Radius.circular(1.5)),
            edge,
          )
          ..drawLine(const Offset(100, 138), const Offset(100, 145), edge);
      case PetActivity.sad:
        canvas.drawPath(
          Path()
            ..moveTo(92, 142)
            ..quadraticBezierTo(100, 134, 108, 142),
          _ink,
        );
      case PetActivity.sleeping:
        canvas.drawPath(
          Path()
            ..moveTo(95, 137)
            ..quadraticBezierTo(100, 141, 105, 137),
          _ink,
        );
    }
  }

  /// The front paws: at its sides, up at the face washing it, or the right
  /// one waving.
  static void _paintPaws(Canvas canvas, BunnyPose pose) {
    final up = pose.pawsToFace;
    final rub = pose.rub;
    _fur(
      canvas,
      Rect.fromCenter(
        center: Offset(_lerp(78, 72 + 6 * rub, up), _lerp(200, 140, up)),
        width: 18 + 2 * up,
        height: 24,
      ),
    );
    if (pose.armRaise > 0) {
      canvas
        ..save()
        ..translate(132, 188)
        ..rotate(-0.2 + 0.8 * (pose.armRaise - 0.5));
      _fur(
        canvas,
        Rect.fromCenter(center: const Offset(14, -28), width: 18, height: 26),
      );
      canvas.restore();
    } else {
      _fur(
        canvas,
        Rect.fromCenter(
          center: Offset(_lerp(122, 128 - 6 * rub, up), _lerp(200, 140, up)),
          width: 18 + 2 * up,
          height: 24,
        ),
      );
    }
  }

  /// Fades in quickly and out slowly along a path, 0–1: never a flash.
  static double _fade(double phase) =>
      phase < 0.15 ? phase / 0.15 : 1 - (phase - 0.15) / 0.85;

  /// Two tears falling from the eyes, half a cycle apart.
  static void _paintTears(Canvas canvas, double phase) {
    for (final (x, offset) in [(76.0, 0.0), (124.0, 0.5)]) {
      final p = (phase + offset) % 1;
      canvas
        ..save()
        ..translate(x, 132 + 30 * p)
        ..drawPath(
          _drop,
          _fill(BunnyArtColors.tear.withValues(alpha: _fade(p))),
        )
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

  /// A heart rising over the ears during the binky.
  static void _paintHeart(Canvas canvas, double phase) {
    final size = 0.6 + 0.4 * phase;
    canvas
      ..save()
      ..translate(160, 40 - 26 * phase)
      ..scale(size)
      ..drawPath(
        Path()
          ..moveTo(0, 12)
          ..cubicTo(0, 12, -10, 6, -10, 0)
          ..cubicTo(-10, -6, -2, -8, 0, -2)
          ..cubicTo(2, -8, 10, -6, 10, 0)
          ..cubicTo(10, 6, 0, 12, 0, 12)
          ..close(),
        _fill(BunnyArtColors.heart.withValues(alpha: _fade(phase))),
      )
      ..restore();
  }

  /// Three "z" floating up over the sleeping bunny, a third of a cycle
  /// apart, on the side away from its laid-back ears ([facing]).
  static void _paintSnore(Canvas canvas, double phase, int facing) {
    for (var i = 0; i < 3; i++) {
      final p = (phase + i / 3) % 1;
      final size = 8 + 3.0 * i;
      final paint = _strokeOf(
        BunnyArtColors.snore.withValues(alpha: _fade(p)),
        _line,
      );
      final out = 10.0 * i + 16 * p;
      final origin = Offset(
        facing > 0 ? 44 - out - size : 156 + out,
        84 - 16.0 * i - 34 * p,
      );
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
