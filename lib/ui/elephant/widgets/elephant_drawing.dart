import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/core/theme/elephant_art_colors.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/elephant/view_models/elephant_pose.dart';

/// Draws the elephant of the "Little elephant" theme (plan 004, HU-02) in
/// an [ElephantPose]: the sketch the user approved on 2026-12-09, shape for
/// shape. Own art, drawn in code from ellipses and curves in the sketch's
/// units: 200 wide, from the tuft of hair (y 66) to the floor (y 236); no
/// images.
abstract final class ElephantDrawing {
  static const double _boxWidth = 200;
  static const double _top = 66;
  static const double _floor = 236;
  static const double _boxHeight = _floor - _top;

  /// Width over height of the elephant: its rect must keep it.
  static const double aspectRatio = _boxWidth / _boxHeight;

  /// The contour of every shape, and the lines of the face, in sketch units.
  static const double _outlineWidth = 3;
  static const double _line = 2.8;

  /// The trunk: its outline and its skin, as two round strokes.
  static const double _trunkOutline = 22;
  static const double _trunkSkin = 16;

  /// Where the elephant is drawn on the canvas: its rect, moved by the
  /// shake.
  static Rect bounds(ElephantPose pose) => pose.rect.translate(pose.shake, 0);

  static void paint(Canvas canvas, ElephantPose pose) {
    final scale = pose.rect.height / _boxHeight;
    final feet = Offset(pose.rect.center.dx + pose.shake, pose.rect.bottom);
    canvas
      ..save()
      ..translate(feet.dx, feet.dy)
      ..scale(pose.facing * scale, scale)
      ..translate(-_boxWidth / 2, -_floor)
      // Rearing up: it tilts back on its back feet.
      ..translate(62, _floor)
      ..rotate(-MotionTokens.elephantRearAngle * pose.rear)
      ..translate(-62, -_floor);
    _paintElephant(canvas, pose);
    canvas.restore();

    // The "z" are never mirrored (a mirrored "z" reads wrong).
    if (pose.snorePhase case final phase?) {
      canvas
        ..save()
        ..translate(feet.dx, feet.dy)
        ..scale(scale)
        ..translate(-_boxWidth / 2, -_floor);
      _paintSnore(canvas, phase, pose.facing);
      canvas.restore();
    }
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
    ElephantArtColors.outline,
    _outlineWidth,
  );
  static final Paint _ink = _strokeOf(ElephantArtColors.ink, _line);

  /// A shape of skin: filled with [colour] and outlined.
  static void _skin(Canvas canvas, Path shape, [Color? colour]) => canvas
    ..drawPath(shape, _fill(colour ?? ElephantArtColors.skin))
    ..drawPath(shape, _outline);

  static void _paintElephant(Canvas canvas, ElephantPose pose) {
    _paintLegs(canvas, pose);

    // The body and the head sway over the legs, bob, sit and lie down.
    final down =
        6 * pose.sit + 22 * pose.lie - MotionTokens.elephantBob * pose.bob;
    canvas
      ..save()
      ..translate(100, _floor)
      ..rotate(pose.sway)
      ..scale(1, pose.breath * (1 - 0.1 * pose.lie))
      ..translate(-100, -_floor)
      ..translate(0, down)
      // The tail, behind the body.
      ..drawPath(
        Path()
          ..moveTo(52, 182)
          ..quadraticBezierTo(40, 188, 42, 200),
        _outline,
      );
    _skin(
      canvas,
      Path()..addOval(
        Rect.fromCenter(center: const Offset(100, 186), width: 100, height: 64),
      ),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(100, 194), width: 56, height: 32),
      _fill(ElephantArtColors.belly),
    );

    _paintEar(canvas, pose, left: true);
    _paintEar(canvas, pose, left: false);
    _skin(
      canvas,
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(100, 118), radius: 46)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(94, 74)
        ..relativeQuadraticBezierTo(4, -10, 8, -2)
        ..relativeQuadraticBezierTo(4, -8, 6, 2),
      _strokeOf(ElephantArtColors.outline, 2.6),
    );
    _paintFace(canvas, pose);
    _paintTrunk(canvas, pose);
    canvas.restore();
  }

  /// Four stout legs; shorter sitting, tucked under the body lying down;
  /// each foot lifts a little with its step.
  static void _paintLegs(Canvas canvas, ElephantPose pose) {
    final height = 38 * (1 - 0.25 * pose.sit) * (1 - pose.lie);
    if (height < 2) return;
    for (final (i, x) in [62.0, 84.0, 106.0, 128.0].indexed) {
      final bottom = _floor - pose.legLift[i];
      _skin(
        canvas,
        Path()..addRRect(
          RRect.fromLTRBR(
            x,
            bottom - height,
            x + 20,
            bottom,
            Radius.circular(math.min(8, height / 2)),
          ),
        ),
      );
      canvas.drawLine(
        Offset(x + 5, bottom - 3),
        Offset(x + 15, bottom - 3),
        _strokeOf(ElephantArtColors.toenail, 3),
      );
    }
  }

  /// A big round ear behind the head, pink inside: it opens wide flapping,
  /// droops sad, rests lying down.
  static void _paintEar(
    Canvas canvas,
    ElephantPose pose, {
    required bool left,
  }) {
    final side = left ? -1.0 : 1.0;
    final pivot = Offset(100 + 22 * side, 112);
    final centre = Offset(100 + 46 * side, 116);
    final angle =
        side * (0.35 * pose.earDroop + 0.2 * pose.lie - 0.15 * pose.earSpread);
    canvas
      ..save()
      ..translate(pivot.dx, pivot.dy)
      ..rotate(angle)
      ..scale(1 + 0.3 * pose.earSpread, 1)
      ..translate(-pivot.dx, -pivot.dy);
    _skin(
      canvas,
      Path()..addOval(Rect.fromCenter(center: centre, width: 68, height: 76)),
    );
    canvas
      ..drawOval(
        Rect.fromCenter(center: centre.translate(0, 2), width: 44, height: 52),
        _fill(ElephantArtColors.earInner),
      )
      ..restore();
  }

  static Path _arc(double x, double y, double bend) => Path()
    ..moveTo(x - 8, y)
    ..quadraticBezierTo(x, y + bend, x + 8, y);

  /// Open and shiny walking, happy (∩) in its tricks, open under sad brows
  /// crying, closed (∪) asleep; pink cheeks; a small mouth under the trunk.
  static void _paintFace(Canvas canvas, ElephantPose pose) {
    final sad = pose.activity == PetActivity.sad;
    for (final x in [82.0, 118.0]) {
      if (pose.activity == PetActivity.sleeping) {
        canvas.drawPath(_arc(x, 114, 7), _ink);
      } else if (pose.smile) {
        canvas.drawPath(_arc(x, 116, -10), _ink);
      } else {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, sad ? 116 : 114),
            width: sad ? 15 : 16,
            height: (sad ? 18 : 20) * pose.eyeOpen,
          ),
          _fill(ElephantArtColors.ink),
        );
        if (pose.eyeOpen > 0.5) {
          canvas.drawCircle(
            Offset(x + 3, sad ? 112 : 110),
            sad ? 3 : 3.2,
            _fill(ElephantArtColors.eyeShine),
          );
          if (!sad) {
            canvas.drawCircle(
              Offset(x - 3, 118),
              1.5,
              _fill(ElephantArtColors.eyeShine),
            );
          }
        }
      }
    }
    if (sad) {
      canvas
        ..drawLine(const Offset(72, 100), const Offset(90, 95), _ink)
        ..drawLine(const Offset(128, 100), const Offset(110, 95), _ink);
    }
    for (final x in [68.0, 132.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 132), width: 18, height: 10),
        _fill(ElephantArtColors.blush),
      );
    }
    canvas.drawPath(_arc(100, sad ? 150 : 146, sad ? -7 : 5), _ink);
    if (pose.tears) _paintTears(canvas, pose.tearPhase);
  }

  /// The trunk's shapes in the sketch, each a start, a bend, a middle, a
  /// bend and a tip: hanging down and curling in (walking), raised on its
  /// side (tricks), straight down (sad) and curled on the floor (asleep).
  static const List<Offset> _trunkDown = [
    Offset(100, 136),
    Offset(100, 166),
    Offset(94, 178),
    Offset(90, 186),
    Offset(98, 188),
  ];
  static const List<Offset> _trunkUp = [
    Offset(100, 140),
    Offset(134, 150),
    Offset(146, 128),
    Offset(156, 108),
    Offset(152, 86),
  ];
  static const List<Offset> _trunkHang = [
    Offset(100, 136),
    Offset(100, 163),
    Offset(100, 178),
    Offset(100, 184),
    Offset(100, 190),
  ];
  static const List<Offset> _trunkCurl = [
    Offset(100, 140),
    Offset(106, 168),
    Offset(124, 172),
    Offset(134, 170),
    Offset(130, 162),
  ];

  static void _paintTrunk(Canvas canvas, ElephantPose pose) {
    var raise = pose.trunkRaise;
    var hang = pose.trunkHang;
    var curl = pose.trunkCurl;
    final total = raise + hang + curl;
    if (total > 1) {
      raise /= total;
      hang /= total;
      curl /= total;
    }
    final points = [
      for (var i = 0; i < 5; i++)
        _trunkDown[i] +
            (_trunkUp[i] - _trunkDown[i]) * raise +
            (_trunkHang[i] - _trunkDown[i]) * hang +
            (_trunkCurl[i] - _trunkDown[i]) * curl,
    ];
    final trunk = Path()
      ..moveTo(points[0].dx, points[0].dy)
      ..quadraticBezierTo(
        points[1].dx,
        points[1].dy,
        points[2].dx,
        points[2].dy,
      )
      ..quadraticBezierTo(
        points[3].dx,
        points[3].dy,
        points[4].dx,
        points[4].dy,
      );
    const root = Offset(100, 138);
    canvas
      ..save()
      ..translate(root.dx, root.dy)
      ..rotate(pose.trunkSwing)
      ..translate(-root.dx, -root.dy)
      ..drawPath(trunk, _strokeOf(ElephantArtColors.outline, _trunkOutline))
      ..drawPath(trunk, _strokeOf(ElephantArtColors.skin, _trunkSkin))
      ..drawOval(
        Rect.fromCenter(center: points[4], width: 8, height: 5.2),
        _fill(ElephantArtColors.outline.withValues(alpha: 0.55)),
      );
    if (pose.sprayPhase case final phase?) {
      _paintSpray(canvas, points[4], phase);
    }
    canvas.restore();
  }

  static double _fade(double phase) =>
      phase < 0.15 ? phase / 0.15 : 1 - (phase - 0.15) / 0.85;

  /// Drops of water arcing out of the raised trunk's [tip], in three
  /// spurts over the trick, fading in and out with it.
  static void _paintSpray(Canvas canvas, Offset tip, double phase) {
    final strength = math.sin(math.pi * phase);
    for (final (i, radius) in [4.0, 3.0, 3.5, 2.5, 3.0].indexed) {
      final q = (3 * phase + i / 5) % 1;
      // Up and out, then falling: (26, −34) at 60 %, (46, 10) at the end.
      final drop = tip + Offset(46 * q, -156.7 * q + 166.7 * q * q);
      canvas.drawCircle(
        drop,
        radius,
        _fill(ElephantArtColors.water.withValues(alpha: strength * _fade(q))),
      );
    }
  }

  /// Two tears falling from the eyes, half a cycle apart.
  static void _paintTears(Canvas canvas, double phase) {
    for (final (x, offset) in [(82.0, 0.0), (118.0, 0.5)]) {
      final p = (phase + offset) % 1;
      canvas
        ..save()
        ..translate(x, 132 + 30 * p)
        ..drawPath(
          _drop,
          _fill(ElephantArtColors.water.withValues(alpha: _fade(p))),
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

  /// Three "z" floating up over the sleeping elephant, a third of a cycle
  /// apart, on the side its curled trunk points to ([facing]).
  static void _paintSnore(Canvas canvas, double phase, int facing) {
    for (var i = 0; i < 3; i++) {
      final p = (phase + i / 3) % 1;
      final size = 8 + 3.0 * i;
      final paint = _strokeOf(
        ElephantArtColors.snore.withValues(alpha: _fade(p)),
        _line,
      );
      final out = 10.0 * i + 16 * p;
      final origin = Offset(
        facing > 0 ? 152 + out : 48 - out - size,
        96 - 16.0 * i - 34 * p,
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
