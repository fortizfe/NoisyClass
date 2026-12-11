import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/theme/panda_art_colors.dart';
import 'package:noisyclass/ui/panda/view_models/panda_pose.dart';

/// An oval piece: centre, width, height and angle (sketch units, radians).
typedef _Oval = ({double x, double y, double w, double h, double a});

/// The head: centre, scale (1 standing) and angle.
typedef _Head = ({double x, double y, double s, double a});

/// The left ear, around the head's centre in head units (the right one is
/// its mirror).
typedef _Ear = ({double x, double y, double r});

/// The shoulder band: its direction (0 up, towards the head) and how far
/// its near and far edges are from the body's centre.
typedef _Band = ({double a, double near, double far});

/// Where every piece of the panda goes in one posture of the sketch.
typedef _Shape = ({
  _Oval body,
  _Band band,
  _Head head,
  _Ear ear,
  List<_Oval> limbs,
});

/// Draws the panda of the "Little panda" theme (plan 008, HU-01) in a
/// [PandaPose]: the sketch the user approved on 2026-12-11, shape for
/// shape. Own art, drawn in code from circles, ovals and curves in the
/// sketch's units: 200 wide, from y 60 to the floor (y 236); no images.
///
/// Its postures are placements of the same pieces (body, shoulder band,
/// head, ears, four limbs), all inside that box: standing, sitting, a
/// ball (the roll), on its back and curled up asleep. A pose blends
/// between them with its weights, so it never leaves its box and never
/// jumps (plan 008, rejected: turning the standing drawing).
abstract final class PandaDrawing {
  static const double _boxWidth = 200;
  static const double _top = 60;
  static const double _floor = 236;
  static const double _boxHeight = _floor - _top;

  /// Width over height of the panda: its rect must keep it.
  static const double aspectRatio = _boxWidth / _boxHeight;

  /// The contour of every shape, and the lines of the face, in sketch units.
  static const double _outlineWidth = 3;
  static const double _line = 2.4;

  /// The centre of the ball: it rolls over on it.
  static const Offset _ball = Offset(100, 180);

  static const _Shape _standing = (
    body: (x: 100, y: 186, w: 104, h: 64, a: 0),
    band: (a: 0, near: 11, far: 28),
    head: (x: 100, y: 122, s: 1, a: 0),
    ear: (x: -36, y: -38, r: 15),
    limbs: [
      (x: 70, y: 216.5, w: 20, h: 36, a: 0),
      (x: 92, y: 216.5, w: 20, h: 36, a: 0),
      (x: 114, y: 216.5, w: 20, h: 36, a: 0),
      (x: 136, y: 216.5, w: 20, h: 36, a: 0),
    ],
  );

  /// Sitting: its back feet out in front, its arms down at its sides.
  static const _Shape _sitting = (
    body: (x: 100, y: 192, w: 88, h: 76, a: 0),
    band: (a: 0, near: 14, far: 32),
    head: (x: 100, y: 124, s: 1, a: 0),
    ear: (x: -36, y: -38, r: 15),
    limbs: [
      (x: 74, y: 224, w: 34, h: 20, a: 0),
      (x: 70, y: 190, w: 22, h: 42, a: 0.244),
      (x: 130, y: 190, w: 22, h: 42, a: -0.244),
      (x: 126, y: 224, w: 34, h: 20, a: 0),
    ],
  );

  /// A ball: its face, ears and paws inside one round body.
  static const _Shape _ballShape = (
    body: (x: 100, y: 180, w: 108, h: 108, a: 0),
    band: (a: 0, near: 17, far: 34),
    head: (x: 100, y: 184, s: 0.75, a: 0),
    ear: (x: -22, y: -50, r: 13.5),
    limbs: [
      (x: 88, y: 218, w: 24, h: 16, a: 0),
      (x: 68, y: 204, w: 24, h: 18, a: 0),
      (x: 132, y: 204, w: 24, h: 18, a: 0),
      (x: 112, y: 218, w: 24, h: 16, a: 0),
    ],
  );

  /// On its back: the head to one side, the four legs up.
  static const _Shape _onBack = (
    body: (x: 114, y: 206, w: 108, h: 56, a: 0),
    band: (a: -math.pi / 2, near: 22, far: 40),
    head: (x: 48, y: 196, s: 0.74, a: -0.31),
    ear: (x: -24, y: -46, r: 15),
    limbs: [
      (x: 86, y: 168, w: 16, h: 36, a: 0),
      (x: 104, y: 168, w: 16, h: 36, a: 0),
      (x: 140, y: 168, w: 16, h: 36, a: 0),
      (x: 158, y: 168, w: 16, h: 36, a: 0),
    ],
  );

  /// Curled up asleep, its head on its front paws.
  static const _Shape _curled = (
    body: (x: 96, y: 206, w: 120, h: 56, a: 0),
    band: (a: math.pi / 2, near: -6, far: 16),
    head: (x: 140, y: 198, s: 0.74, a: 0),
    ear: (x: -24, y: -46, r: 15),
    limbs: [
      (x: 58, y: 224, w: 34, h: 20, a: 0),
      (x: 124, y: 227, w: 28, h: 14, a: 0),
      (x: 158, y: 227, w: 28, h: 14, a: 0),
      (x: 80, y: 224, w: 34, h: 20, a: 0),
    ],
  );

  /// The ears down (sad), and the arms holding the stalk (eating) and the
  /// raised waving paw.
  static const _Ear _droopedEar = (x: -40, y: -26, r: 14);
  static const List<_Oval> _holding = [
    (x: 122, y: 166, w: 20, h: 38, a: -1.01),
    (x: 142, y: 164, w: 20, h: 38, a: -0.384),
  ];
  static const _Oval _waving = (x: 146, y: 112, w: 22, h: 44, a: 0.436);
  static const Offset _shoulder = Offset(132, 150);

  /// Where the panda is drawn on the canvas: its rect, moved by the shake.
  static Rect bounds(PandaPose pose) => pose.rect.translate(pose.shake, 0);

  static void paint(Canvas canvas, PandaPose pose) {
    final scale = pose.rect.height / _boxHeight;
    final feet = Offset(pose.rect.center.dx + pose.shake, pose.rect.bottom);
    canvas
      ..save()
      ..translate(feet.dx, feet.dy)
      ..scale(pose.facing * scale, scale)
      ..translate(-_boxWidth / 2, -_floor)
      // The roll: the ball goes out the way it faces and rolls over.
      ..translate(pose.rollShift + _ball.dx, _ball.dy)
      ..rotate(pose.rollAngle)
      ..translate(-_ball.dx, -_ball.dy);
    _paintPanda(canvas, pose, _shapeOf(pose));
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

  /// The pieces where [pose]'s postures put them.
  static _Shape _shapeOf(PandaPose pose) {
    var weights = [
      (_sitting, pose.sit),
      (_ballShape, pose.tuck),
      (_onBack, pose.back),
      (_curled, pose.curl),
    ];
    final total = weights.fold<double>(0, (sum, w) => sum + w.$2);
    if (total > 1) {
      weights = [for (final (shape, w) in weights) (shape, w / total)];
    }
    double mix(double Function(_Shape shape) of) {
      final from = of(_standing);
      var value = from;
      for (final (shape, w) in weights) {
        value += w * (of(shape) - from);
      }
      return value;
    }

    _Oval oval(_Oval Function(_Shape shape) of) => (
      x: mix((s) => of(s).x),
      y: mix((s) => of(s).y),
      w: mix((s) => of(s).w),
      h: mix((s) => of(s).h),
      a: mix((s) => of(s).a),
    );

    final droop = pose.earDroop;
    final ear = (
      x: mix((s) => s.ear.x),
      y: mix((s) => s.ear.y),
      r: mix((s) => s.ear.r),
    );
    final limbs = [for (var i = 0; i < 4; i++) oval((s) => s.limbs[i])];
    final held = pose.stalk;
    final raised = math.min(1, pose.pawRaise / 0.5).toDouble();
    return (
      body: oval((s) => s.body),
      band: (
        a: mix((s) => s.band.a),
        near: mix((s) => s.band.near),
        far: mix((s) => s.band.far),
      ),
      head: (
        x: mix((s) => s.head.x),
        y: mix((s) => s.head.y) + 2 * droop,
        s: mix((s) => s.head.s),
        a: mix((s) => s.head.a),
      ),
      ear: (
        x: ear.x + (_droopedEar.x - ear.x) * droop,
        y: ear.y + (_droopedEar.y - ear.y) * droop,
        r: ear.r + (_droopedEar.r - ear.r) * droop,
      ),
      limbs: [
        limbs[0],
        _toward(limbs[1], _holding[0], held),
        _toward(_toward(limbs[2], _holding[1], held), _waving, raised),
        limbs[3],
      ],
    );
  }

  static _Oval _toward(_Oval from, _Oval to, double t) => (
    x: from.x + (to.x - from.x) * t,
    y: from.y + (to.y - from.y) * t,
    w: from.w + (to.w - from.w) * t,
    h: from.h + (to.h - from.h) * t,
    a: from.a + (to.a - from.a) * t,
  );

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
    PandaArtColors.outline,
    _outlineWidth,
  );
  static final Paint _ink = _strokeOf(PandaArtColors.outline, _line);
  static final Paint _shine = _strokeOf(PandaArtColors.eyeShine, 2.8);

  /// A filled shape with its contour.
  static void _piece(Canvas canvas, Path shape, Color colour) => canvas
    ..drawPath(shape, _fill(colour))
    ..drawPath(shape, _outline);

  /// An oval piece as a path.
  static Path _ovalPath(_Oval o) {
    final c = math.cos(o.a);
    final s = math.sin(o.a);
    return (Path()..addOval(
          Rect.fromCenter(center: Offset.zero, width: o.w, height: o.h),
        ))
        .transform(_rotation(c, s, o.x, o.y));
  }

  static Float64List _rotation(double c, double s, double x, double y) =>
      Float64List.fromList([c, s, 0, 0, -s, c, 0, 0, 0, 0, 1, 0, x, y, 0, 1]);

  static void _paintPanda(Canvas canvas, PandaPose pose, _Shape shape) {
    // The back feet go in front in a ball; the arms sitting, in a ball and
    // curled up.
    final hindInFront = pose.tuck >= 0.5;
    final armsInFront = pose.sit + pose.tuck + pose.curl >= 0.5;
    final limbs = _limbs(pose, shape);
    if (!hindInFront) _paintLimbs(canvas, [limbs[0], limbs[3]]);
    if (!armsInFront) _paintLimbs(canvas, [limbs[1], limbs[2]]);

    // The body and the head rock on the middle of its feet with the waddle
    // (the feet stay on the floor), bob, and breathe asleep.
    canvas
      ..save()
      ..translate(100, _floor)
      ..rotate(pose.sway)
      ..translate(-100, 0)
      ..scale(1, pose.breath)
      ..translate(0, -_floor - MotionTokens.pandaBob * pose.bob);
    _paintBody(canvas, shape);
    _paintHead(canvas, pose, shape);
    canvas.restore();

    if (pose.stalk > 0.01) _paintStalk(canvas, pose);
    if (hindInFront) _paintLimbs(canvas, [limbs[0], limbs[3]]);
    if (armsInFront) _paintLimbs(canvas, [limbs[1], limbs[2]]);
  }

  /// The four limbs as paths: shuffling walking, kicking on its back, the
  /// paw waving.
  static List<Path> _limbs(PandaPose pose, _Shape shape) {
    final swing =
        (pose.pawRaise - 0.75) * 0.96 * math.min(1, pose.pawRaise / 0.5);
    return [
      for (final (i, limb) in shape.limbs.indexed)
        () {
          var path = _limbPath((
            x: limb.x,
            y: limb.y - pose.legLift[i],
            w: limb.w,
            h: limb.h,
            a: limb.a,
          ));
          if (pose.kick != 0) {
            // Each leg kicks on where it meets the body, the pairs in turn.
            final base = Offset(limb.x, limb.y + limb.h / 2);
            path = _turned(path, base, 0.21 * pose.kick * (i.isEven ? 1 : -1));
          }
          if (i == 2 && pose.pawRaise > 0) {
            path = _turned(path, _shoulder, swing);
          }
          return path;
        }(),
    ];
  }

  static Path _limbPath(_Oval o) {
    final c = math.cos(o.a);
    final s = math.sin(o.a);
    return (Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: o.w, height: o.h),
            Radius.circular(math.min(o.w, o.h) / 2),
          ),
        ))
        .transform(_rotation(c, s, o.x, o.y));
  }

  static Path _turned(Path path, Offset pivot, double angle) {
    final c = math.cos(angle);
    final s = math.sin(angle);
    return path.transform(
      _rotation(
        c,
        s,
        pivot.dx - c * pivot.dx + s * pivot.dy,
        pivot.dy - s * pivot.dx - c * pivot.dy,
      ),
    );
  }

  static void _paintLimbs(Canvas canvas, List<Path> limbs) {
    for (final limb in limbs) {
      _piece(canvas, limb, PandaArtColors.patch);
    }
  }

  /// The off-white body with its charcoal shoulder band, cut to the body.
  static void _paintBody(Canvas canvas, _Shape shape) {
    final body = _ovalPath(shape.body);
    final band = shape.band;
    // Its edges bow towards the head, as in the sketch.
    final strip = Path()
      ..moveTo(-70, -(band.near - 8))
      ..quadraticBezierTo(0, -(band.near + 8), 70, -(band.near - 8))
      ..lineTo(70, -(band.far - 8))
      ..quadraticBezierTo(0, -(band.far + 8), -70, -(band.far - 8))
      ..close();
    final c = math.cos(band.a);
    final s = math.sin(band.a);
    canvas
      ..drawPath(body, _fill(PandaArtColors.fur))
      ..save()
      ..clipPath(body)
      ..drawPath(
        strip.transform(_rotation(c, s, shape.body.x, shape.body.y)),
        _fill(PandaArtColors.patch),
      )
      ..restore()
      ..drawPath(body, _outline);
  }

  /// The ears, the head (melting into the ball as it curls up) and the
  /// face, in head units.
  static void _paintHead(Canvas canvas, PandaPose pose, _Shape shape) {
    final head = shape.head;
    canvas
      ..save()
      ..translate(head.x, head.y)
      ..rotate(head.a)
      ..scale(head.s);
    for (final side in [-1.0, 1.0]) {
      _piece(
        canvas,
        Path()..addOval(
          Rect.fromCircle(
            center: Offset(side * -shape.ear.x, shape.ear.y),
            radius: shape.ear.r,
          ),
        ),
        PandaArtColors.patch,
      );
    }
    final shown = 1 - pose.tuck;
    final round = Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: 46));
    canvas
      ..drawPath(round, _fill(PandaArtColors.fur.withValues(alpha: shown)))
      ..drawPath(
        round,
        _strokeOf(
          PandaArtColors.outline.withValues(alpha: shown),
          _outlineWidth / head.s,
        ),
      );
    _paintFace(canvas, pose);
    canvas.restore();
  }

  static Path _arc(double x, double y, double bend) => Path()
    ..moveTo(x - 6, y)
    ..quadraticBezierTo(x, y + bend, x + 6, y);

  /// Charcoal patches round the eyes: open and shiny walking, happy (∩) in
  /// its tricks, under sad brows crying, closed (∪) asleep, all three
  /// drawn in white on the patches; a nose, a little mouth, pink cheeks.
  static void _paintFace(Canvas canvas, PandaPose pose) {
    final sad = pose.activity == PetActivity.sad;
    final tilt = 0.436 + 0.227 * pose.earDroop;
    for (final side in [-1.0, 1.0]) {
      canvas
        ..save()
        ..translate(18 * side, -1)
        ..rotate(-side * tilt)
        ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: 24, height: 32),
          _fill(PandaArtColors.patch),
        )
        ..restore();
      final x = 16 * side;
      if (pose.activity == PetActivity.sleeping) {
        canvas.drawPath(_arc(x, -3, 7), _shine);
      } else if (pose.smile) {
        canvas.drawPath(_arc(x, -2, -9), _shine);
      } else {
        final y = sad ? -2.0 : -4.0;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y),
            width: 12.4,
            height: 12.4 * pose.eyeOpen,
          ),
          _fill(PandaArtColors.eye),
        );
        if (pose.eyeOpen > 0.5) {
          canvas.drawCircle(
            Offset(x + 2.4, y - 2.6),
            2.6,
            _fill(PandaArtColors.eyeShine),
          );
          if (!sad) {
            canvas.drawCircle(
              Offset(x - 2, y + 3),
              1.2,
              _fill(PandaArtColors.eyeShine),
            );
          }
        }
      }
    }
    if (sad) {
      canvas
        ..drawLine(const Offset(-26, -16), const Offset(-11, -22), _ink)
        ..drawLine(const Offset(26, -16), const Offset(11, -22), _ink);
    }
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 13), width: 12, height: 8.4),
      _fill(PandaArtColors.outline),
    );
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(32 * side, 19), width: 16, height: 9),
        _fill(PandaArtColors.blush),
      );
    }
    if (pose.chew case final chew?) {
      final open = 0.5 * (1 - math.cos(2 * math.pi * chew));
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(0, 22),
          width: 9,
          height: 7 * (0.4 + 0.6 * open),
        ),
        _fill(PandaArtColors.outline),
      );
    } else if (sad) {
      canvas.drawPath(
        Path()
          ..moveTo(-7, 26)
          ..quadraticBezierTo(0, 19, 7, 26),
        _ink,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(-7, 19)
          ..quadraticBezierTo(-3.5, 24, 0, 19)
          ..quadraticBezierTo(3.5, 24, 7, 19),
        _ink,
      );
    }
    if (pose.tears) _paintTears(canvas, pose.tearPhase);
  }

  /// Its own bamboo stalk in its paws, fading in and out, nibbled.
  static void _paintStalk(Canvas canvas, PandaPose pose) {
    final open = switch (pose.chew) {
      final chew? => 0.5 * (1 - math.cos(2 * math.pi * chew)),
      null => 0.0,
    };
    final alpha = pose.stalk.clamp(0.0, 1.0);
    final cane = _fill(PandaArtColors.bamboo.withValues(alpha: alpha));
    final node = _strokeOf(
      PandaArtColors.bambooNode.withValues(alpha: alpha),
      2,
    );
    final leafNode = _strokeOf(
      PandaArtColors.bambooNode.withValues(alpha: alpha),
      1.5,
    );
    final leaf = _fill(PandaArtColors.bambooLeaf.withValues(alpha: alpha));
    final stem = RRect.fromLTRBR(113, 84, 123, 176, const Radius.circular(4));
    final leaves = Path()
      ..moveTo(123, 96)
      ..relativeQuadraticBezierTo(16, -10, 26, -6)
      ..relativeQuadraticBezierTo(-12, 8, -26, 6)
      ..close()
      ..moveTo(113, 90)
      ..relativeQuadraticBezierTo(-14, -12, -24, -10)
      ..relativeQuadraticBezierTo(10, 10, 24, 10)
      ..close();
    canvas
      ..save()
      ..translate(22 - 2 * open, 6 - 4 * open)
      ..translate(118, 130)
      ..rotate(-0.244)
      ..translate(-118, -130)
      ..drawRRect(stem, cane)
      ..drawRRect(stem, node);
    for (final y in [108.0, 134.0, 160.0]) {
      canvas.drawLine(Offset(113, y), Offset(123, y), node);
    }
    canvas
      ..drawPath(leaves, leaf)
      ..drawPath(leaves, leafNode)
      ..restore();
  }

  static double _fade(double phase) =>
      phase < 0.15 ? phase / 0.15 : 1 - (phase - 0.15) / 0.85;

  /// Two tears falling from the eyes, half a cycle apart.
  static void _paintTears(Canvas canvas, double phase) {
    for (final (x, offset) in [(-16.0, 0.0), (16.0, 0.5)]) {
      final p = (phase + offset) % 1;
      canvas
        ..save()
        ..translate(x, 10 + 26 * p)
        ..drawPath(
          _drop,
          _fill(PandaArtColors.tear.withValues(alpha: _fade(p))),
        )
        ..restore();
    }
  }

  static final Path _drop = Path()
    ..moveTo(0, -6)
    ..cubicTo(0, -6, -4, -1, -4, 1.5)
    ..cubicTo(-4, 4, -2, 5, 0, 5)
    ..cubicTo(2, 5, 4, 4, 4, 1.5)
    ..cubicTo(4, -1, 0, -6, 0, -6)
    ..close();

  /// Two "z" floating up over the sleeping panda, half a cycle apart, on
  /// the side its head is ([facing]).
  static void _paintSnore(Canvas canvas, double phase, int facing) {
    for (var i = 0; i < 2; i++) {
      final p = (phase + i / 2) % 1;
      final size = 12 - 3.0 * i;
      final paint = _strokeOf(
        PandaArtColors.snore.withValues(alpha: _fade(p)),
        _line,
      );
      final out = 12.0 * i + 8 * p;
      final origin = Offset(
        facing > 0 ? 160 + out : 40 - out - size,
        148 - 20.0 * i - 16 * p,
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
