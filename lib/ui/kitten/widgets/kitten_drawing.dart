import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/core/theme/kitten_art_colors.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_pose.dart';

/// An oval piece: centre, width, height and angle (sketch units, radians).
typedef _Oval = ({double x, double y, double w, double h, double a});

/// The head: centre, scale (1 standing) and angle.
typedef _Head = ({double x, double y, double s, double a});

/// Where every piece of the kitten goes in one posture of the sketch. The
/// tail is a curve of two bends through five points: start, bend, middle,
/// bend, tip.
typedef _Shape = ({
  _Oval body,
  _Oval belly,
  _Head head,
  List<_Oval> limbs,
  List<Offset> tail,
});

/// Draws the kitten of the "Kitten" theme (plan 009, HU-01) in a
/// [KittenPose]: the sketch the user approved on 2026-12-11, shape for
/// shape. Own art, drawn in code from circles, ovals and curves in the
/// sketch's units: 200 wide, from y 60 (over the tips of its ears, with
/// room for its bob) to the floor (y 236); no images.
///
/// Its postures are placements of the same pieces (body, belly, head, four
/// legs, tail), all inside that box: standing, sitting, stretching, curled
/// up asleep, and turned to its tail. A pose blends between them with its
/// weights, so it never leaves its box and never jumps, as the panda's
/// drawing does (plan 008).
abstract final class KittenDrawing {
  static const double _boxWidth = 200;
  static const double _top = 60;
  static const double _floor = 236;
  static const double _boxHeight = _floor - _top;

  /// Width over height of the kitten: its rect must keep it.
  static const double aspectRatio = _boxWidth / _boxHeight;

  /// The contour of every shape, and the lines of the face, in sketch units.
  static const double _outlineWidth = 3;
  static const double _line = 2.4;

  /// The tail: its fur and its contour around it.
  static const double _tailWidth = 11;
  static const double _tailOutline = 16;

  /// The radius of its head.
  static const double _headRadius = 44;

  static const _Shape _standing = (
    body: (x: 100, y: 184, w: 96, h: 56, a: 0),
    belly: (x: 100, y: 194, w: 56, h: 30, a: 0),
    head: (x: 100, y: 118, s: 1, a: 0),
    limbs: [
      (x: 72.5, y: 215.5, w: 17, h: 38, a: 0),
      (x: 92.5, y: 215.5, w: 17, h: 38, a: 0),
      (x: 112.5, y: 215.5, w: 17, h: 38, a: 0),
      (x: 132.5, y: 215.5, w: 17, h: 38, a: 0),
    ],
    tail: [
      Offset(58, 186),
      Offset(30, 170),
      Offset(36, 132),
      Offset(40, 112),
      Offset(54, 116),
    ],
  );

  /// Sitting: its paws in front, its tail along the floor.
  static const _Shape _sitting = (
    body: (x: 100, y: 196, w: 80, h: 72, a: 0),
    belly: (x: 100, y: 202, w: 48, h: 50, a: 0),
    head: (x: 100, y: 122, s: 1, a: 0),
    limbs: [
      (x: 84, y: 226, w: 26, h: 16, a: 0),
      (x: 84, y: 226, w: 26, h: 16, a: 0),
      (x: 116, y: 226, w: 26, h: 16, a: 0),
      (x: 116, y: 226, w: 26, h: 16, a: 0),
    ],
    tail: [
      Offset(134, 225),
      Offset(150, 228),
      Offset(162, 224),
      Offset(172, 220),
      Offset(172, 208),
    ],
  );

  /// Stretching: its back legs up, its front legs out along the floor, its
  /// head low over them.
  static const _Shape _stretching = (
    body: (x: 88, y: 190, w: 96, h: 48, a: 0.314),
    belly: (x: 84, y: 200, w: 40, h: 16, a: 0.314),
    head: (x: 138, y: 181, s: 0.72, a: 0),
    limbs: [
      (x: 54.5, y: 210, w: 17, h: 49, a: 0),
      (x: 74.5, y: 210, w: 17, h: 49, a: 0),
      (x: 145, y: 214, w: 70, h: 15, a: 0),
      (x: 147, y: 226, w: 70, h: 15, a: 0),
    ],
    tail: [
      Offset(52, 166),
      Offset(34, 140),
      Offset(44, 112),
      Offset(50, 100),
      Offset(60, 106),
    ],
  );

  /// Curled up asleep: its legs under it, its head on the floor, its tail
  /// round its front.
  static const _Shape _curled = (
    body: (x: 96, y: 206, w: 124, h: 56, a: 0),
    belly: (x: 96, y: 222, w: 40, h: 8, a: 0),
    head: (x: 136, y: 202, s: 0.7, a: 0),
    limbs: [
      (x: 70, y: 222, w: 20, h: 14, a: 0),
      (x: 86, y: 222, w: 20, h: 14, a: 0),
      (x: 106, y: 222, w: 20, h: 14, a: 0),
      (x: 122, y: 222, w: 20, h: 14, a: 0),
    ],
    tail: [
      Offset(40, 206),
      Offset(30, 224),
      Offset(68, 226),
      Offset(118, 226),
      Offset(150, 220),
    ],
  );

  /// Chasing its tail: standing, its head turned back and its tail curled
  /// round to its face, in front of it.
  static const _Shape _chasing = (
    body: (x: 100, y: 184, w: 96, h: 56, a: 0),
    belly: (x: 100, y: 194, w: 56, h: 30, a: 0),
    head: (x: 86, y: 128, s: 1, a: -0.17),
    limbs: [
      (x: 72.5, y: 215.5, w: 17, h: 38, a: 0),
      (x: 92.5, y: 215.5, w: 17, h: 38, a: 0),
      (x: 112.5, y: 215.5, w: 17, h: 38, a: 0),
      (x: 132.5, y: 215.5, w: 17, h: 38, a: 0),
    ],
    tail: [
      Offset(120, 190),
      Offset(150, 176),
      Offset(150, 150),
      Offset(148, 130),
      Offset(132, 136),
    ],
  );

  /// Its tail lying still along the floor (sad).
  static const List<Offset> _sadTail = [
    Offset(134, 226),
    Offset(150, 228),
    Offset(160, 228),
    Offset(172, 227),
    Offset(184, 224),
  ];

  /// Its paw at its face (washing), turned so the cream of the paw is at
  /// the top, and where it rubs from.
  static const _Oval _washing = (x: 128, y: 152, w: 22, h: 40, a: 2.62);
  static const Offset _washShoulder = Offset(124, 176);

  /// How far the paw turns at the top of a bat or a rub.
  static const double _batAngle = 0.7;
  static const double _rubAngle = 0.25;

  /// Its ball of yarn: where it sits by its front paw, and its radius.
  static const Offset _yarn = Offset(166, 220);
  static const double _yarnRadius = 14;

  /// Where the kitten is drawn on the canvas: its rect, moved by the shake.
  static Rect bounds(KittenPose pose) => pose.rect.translate(pose.shake, 0);

  static void paint(Canvas canvas, KittenPose pose) {
    final scale = pose.rect.height / _boxHeight;
    final feet = Offset(pose.rect.center.dx + pose.shake, pose.rect.bottom);
    canvas
      ..save()
      ..translate(feet.dx, feet.dy)
      // Turning round after its tail: its width goes by the cosine of the
      // turn, on the middle of its box, so it never leaves it.
      ..scale(pose.facing * scale * math.cos(pose.turn), scale)
      ..translate(-_boxWidth / 2, -_floor);
    _paintKitten(canvas, pose, _shapeOf(pose));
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
  static _Shape _shapeOf(KittenPose pose) {
    var weights = [
      (_sitting, pose.sit),
      (_stretching, pose.stretch),
      (_curled, pose.curl),
      (_chasing, pose.chase),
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

    final limbs = [for (var i = 0; i < 4; i++) oval((s) => s.limbs[i])];
    final tail = [
      for (var i = 0; i < 5; i++)
        Offset.lerp(
          Offset(mix((s) => s.tail[i].dx), mix((s) => s.tail[i].dy)),
          _sadTail[i],
          pose.earDroop,
        )!,
    ];
    return (
      body: oval((s) => s.body),
      belly: oval((s) => s.belly),
      head: (
        x: mix((s) => s.head.x),
        y: mix((s) => s.head.y) + 2 * pose.earDroop,
        s: mix((s) => s.head.s),
        a: mix((s) => s.head.a),
      ),
      limbs: [
        limbs[0],
        limbs[1],
        _toward(limbs[2], _washing, pose.wash),
        limbs[3],
      ],
      tail: tail,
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
    KittenArtColors.outline,
    _outlineWidth,
  );
  static final Paint _ink = _strokeOf(KittenArtColors.outline, _line);

  static Float64List _rotation(double c, double s, double x, double y) =>
      Float64List.fromList([c, s, 0, 0, -s, c, 0, 0, 0, 0, 1, 0, x, y, 0, 1]);

  static Float64List _placed(_Oval o) =>
      _rotation(math.cos(o.a), math.sin(o.a), o.x, o.y);

  /// An oval piece as a path.
  static Path _ovalPath(_Oval o) =>
      (Path()..addOval(
            Rect.fromCenter(center: Offset.zero, width: o.w, height: o.h),
          ))
          .transform(_placed(o));

  static void _paintKitten(Canvas canvas, KittenPose pose, _Shape shape) {
    // The tail goes in front curled up and turned to it; the paws in front
    // sitting.
    final tailInFront = pose.curl + pose.chase >= 0.5;
    final pawsInFront = pose.sit >= 0.5;
    final limbs = _limbs(pose, shape);

    // The body, the head and the tail bob over the legs (the feet stay on
    // the floor), and breathe asleep.
    void bobbing(void Function() paint) {
      canvas
        ..save()
        ..translate(0, _floor)
        ..scale(1, pose.breath)
        ..translate(0, -_floor - MotionTokens.kittenBob * pose.bob);
      paint();
      canvas.restore();
    }

    if (!tailInFront) bobbing(() => _paintTail(canvas, pose, shape.tail));
    if (!pawsInFront) _paintLimbs(canvas, limbs);
    bobbing(() {
      _paintBody(canvas, pose, shape);
      _paintHead(canvas, pose, shape.head);
      if (tailInFront) _paintTail(canvas, pose, shape.tail);
    });
    if (pawsInFront) _paintLimbs(canvas, limbs);
    if (pose.yarn > 0.01) _paintYarn(canvas, pose);
  }

  /// The four legs as paths, each with its cream paw: stepping walking,
  /// the front one batting the yarn, a paw rubbing its face.
  static List<(Path, Path)> _limbs(KittenPose pose, _Shape shape) => [
    for (final (i, limb) in shape.limbs.indexed)
      () {
        final placed = (
          x: limb.x,
          y: limb.y - pose.legLift[i],
          w: limb.w,
          h: limb.h,
          a: limb.a,
        );
        final round = math.min(limb.w, limb.h) / 2;
        var leg =
            (Path()..addRRect(
                  RRect.fromRectAndRadius(
                    Rect.fromCenter(
                      center: Offset.zero,
                      width: limb.w,
                      height: limb.h,
                    ),
                    Radius.circular(round),
                  ),
                ))
                .transform(_placed(placed));
        // The cream paw at the foot of the leg: at its bottom end when it
        // stands, at its front end as it stretches out along the floor.
        final out = (limb.w / limb.h - 1).clamp(0.0, 1.0);
        final across = math.min(9, limb.h * 0.55).toDouble();
        var paw =
            (Path()..addOval(
                  Rect.fromCenter(
                    center: Offset(
                      out * (limb.w / 2 - 4.5),
                      (1 - out) * (limb.h / 2 - 4),
                    ),
                    width: limb.w - 1 + (10 - limb.w) * out,
                    height: across + (limb.h - 1 - across) * out,
                  ),
                ))
                .transform(_placed(placed));
        if (i == 3 && pose.bat > 0) {
          final hip = Offset(placed.x, placed.y - limb.h / 2);
          leg = _turned(leg, hip, -_batAngle * pose.bat);
          paw = _turned(paw, hip, -_batAngle * pose.bat);
        }
        if (i == 2 && pose.rub != 0) {
          final angle = _rubAngle * pose.rub;
          leg = _turned(leg, _washShoulder, angle);
          paw = _turned(paw, _washShoulder, angle);
        }
        return (leg, paw);
      }(),
  ];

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

  static void _paintLimbs(Canvas canvas, List<(Path, Path)> limbs) {
    for (final (leg, paw) in limbs) {
      canvas
        ..drawPath(leg, _fill(KittenArtColors.fur))
        ..save()
        ..clipPath(leg)
        ..drawPath(paw, _fill(KittenArtColors.cream))
        ..restore()
        ..drawPath(leg, _outline);
    }
  }

  /// The tail: a thick round stroke with its contour and its stripes,
  /// swinging on its base.
  static void _paintTail(Canvas canvas, KittenPose pose, List<Offset> t) {
    final path = Path()
      ..moveTo(t[0].dx, t[0].dy)
      ..quadraticBezierTo(t[1].dx, t[1].dy, t[2].dx, t[2].dy)
      ..quadraticBezierTo(t[3].dx, t[3].dy, t[4].dx, t[4].dy);
    // It swings standing; sitting it lies along the floor.
    final swung = _turned(
      path,
      t[0],
      pose.tailSwing * (1 - pose.sit).clamp(0.0, 1.0),
    );
    final stripes = Paint()
      ..color = KittenArtColors.stripe
      ..style = PaintingStyle.stroke
      ..strokeWidth = _tailWidth
      ..isAntiAlias = true;
    canvas
      ..drawPath(swung, _strokeOf(KittenArtColors.outline, _tailOutline))
      ..drawPath(swung, _strokeOf(KittenArtColors.fur, _tailWidth));
    // Stripes every 18 units along it, after the first 8 and short of the
    // tip.
    for (final metric in swung.computeMetrics()) {
      for (var d = 8.0; d + 5 < metric.length - 6; d += 18) {
        canvas.drawPath(metric.extractPath(d, d + 5), stripes);
      }
    }
  }

  /// The orange body with its stripes on the back and its cream belly, cut
  /// to the body.
  static void _paintBody(Canvas canvas, KittenPose pose, _Shape shape) {
    final b = shape.body;
    final body = _ovalPath(b);
    final sx = b.w / 96;
    final sy = b.h / 56;
    final stripes = Path();
    for (final x in [-22.0, -4.0, 14.0]) {
      stripes
        ..moveTo(x * sx, -24 * sy)
        ..quadraticBezierTo((x + 4) * sx, -15 * sy, x * sx, -6 * sy);
    }
    canvas
      ..drawPath(body, _fill(KittenArtColors.fur))
      ..save()
      ..clipPath(body)
      ..drawPath(
        _ovalPath(shape.belly),
        _fill(
          KittenArtColors.cream.withValues(
            alpha: (1 - pose.curl - pose.stretch).clamp(0.0, 1.0),
          ),
        ),
      )
      ..drawPath(
        stripes.transform(_placed(b)),
        _strokeOf(KittenArtColors.stripe, 4),
      )
      ..restore()
      ..drawPath(body, _outline);
  }

  /// The ears (up, or flat when sad), the round head with its stripes, and
  /// the face, in head units.
  static void _paintHead(Canvas canvas, KittenPose pose, _Head head) {
    canvas
      ..save()
      ..translate(head.x, head.y)
      ..rotate(head.a)
      ..scale(head.s);
    final droop = pose.earDroop;
    Offset ear(Offset up, Offset flat) => Offset.lerp(up, flat, droop)!;
    for (final side in [-1.0, 1.0]) {
      Path triangle(List<(Offset, Offset)> points) {
        final at = [
          for (final (up, flat) in points) ear(up, flat).scale(side, 1),
        ];
        return Path()
          ..moveTo(at[0].dx, at[0].dy)
          ..lineTo(at[1].dx, at[1].dy)
          ..lineTo(at[2].dx, at[2].dy)
          ..close();
      }

      final outer = triangle(const [
        (Offset(-40, -14), Offset(-34, -22)),
        (Offset(-36, -53), Offset(-64, -26)),
        (Offset(-6, -36), Offset(-38, 0)),
      ]);
      final inner = triangle(const [
        (Offset(-32, -26), Offset(-38, -18)),
        (Offset(-30, -42), Offset(-54, -20)),
        (Offset(-16, -34), Offset(-38, -8)),
      ]);
      canvas
        ..drawPath(outer, _fill(KittenArtColors.fur))
        ..drawPath(outer, _strokeOf(KittenArtColors.outline, _outlineWidth))
        ..drawPath(inner, _fill(KittenArtColors.innerEar));
    }
    final round = Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: _headRadius));
    final stripe = _strokeOf(KittenArtColors.stripe, 3.4);
    canvas
      ..drawPath(round, _fill(KittenArtColors.fur))
      ..drawPath(round, _strokeOf(KittenArtColors.outline, _outlineWidth))
      ..drawLine(const Offset(0, -42), const Offset(0, -30), stripe)
      ..drawLine(const Offset(-12, -40), const Offset(-9, -30), stripe)
      ..drawLine(const Offset(12, -40), const Offset(9, -30), stripe);
    final cheekStripe = _strokeOf(KittenArtColors.stripe, 3);
    for (final side in [-1.0, 1.0]) {
      canvas
        ..drawLine(Offset(-43 * side, -6), Offset(-34 * side, -6), cheekStripe)
        ..drawLine(Offset(-42 * side, 3), Offset(-34 * side, 3), cheekStripe);
    }
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 19), width: 42, height: 26),
      _fill(KittenArtColors.cream),
    );
    _paintFace(canvas, pose);
    canvas.restore();
  }

  static Path _arc(double x, double y, double bend) => Path()
    ..moveTo(x - 7, y)
    ..quadraticBezierTo(x, y + bend, x + 7, y);

  /// Big shiny eyes walking, happy (∩) in its tricks, under sad brows
  /// crying, closed (∪) asleep; a pink nose, whiskers, pink cheeks and a
  /// little mouth (a yawn stretching, the tongue out washing).
  static void _paintFace(Canvas canvas, KittenPose pose) {
    final sad = pose.activity == PetActivity.sad;
    final asleep = pose.activity == PetActivity.sleeping;
    final shut = _strokeOf(KittenArtColors.eye, 3);
    for (final side in [-1.0, 1.0]) {
      final x = 18 * side;
      if (asleep) {
        canvas.drawPath(_arc(x, -2, 7), shut);
      } else if (pose.smile) {
        canvas.drawPath(_arc(x, 0, -9), shut);
      } else {
        final y = sad ? 0.0 : -2.0;
        final r = sad ? 7.0 : 7.4;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y),
            width: 2 * r,
            height: 2 * r * pose.eyeOpen,
          ),
          _fill(KittenArtColors.eye),
        );
        if (pose.eyeOpen > 0.5) {
          canvas.drawCircle(
            Offset(x + 2.6, y - 3),
            sad ? 2.8 : 3,
            _fill(KittenArtColors.eyeShine),
          );
          if (!sad) {
            canvas.drawCircle(
              Offset(x - 2.2, y + 3.4),
              1.3,
              _fill(KittenArtColors.eyeShine),
            );
          }
        }
      }
    }
    if (sad) {
      canvas
        ..drawLine(const Offset(-28, -12), const Offset(-12, -18), _ink)
        ..drawLine(const Offset(28, -12), const Offset(12, -18), _ink);
    }
    final nose = Path()
      ..moveTo(-5, 11)
      ..lineTo(5, 11)
      ..lineTo(0, 17)
      ..close();
    canvas
      ..drawPath(nose, _fill(KittenArtColors.nose))
      ..drawPath(nose, _strokeOf(KittenArtColors.nose, 2));
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(34 * side, 16), width: 16, height: 9),
        _fill(KittenArtColors.blush),
      );
    }
    final whisker = _strokeOf(KittenArtColors.outline, 1.8);
    for (final side in [-1.0, 1.0]) {
      canvas
        ..drawLine(Offset(20 * side, 17), Offset(48 * side, 13), whisker)
        ..drawLine(Offset(20 * side, 22), Offset(47 * side, 27), whisker);
    }
    if (pose.yawn > 0.05) {
      final open = Rect.fromCenter(
        center: const Offset(0, 25),
        width: 14 * pose.yawn,
        height: 16 * pose.yawn,
      );
      canvas
        ..drawOval(open, _fill(KittenArtColors.mouth))
        ..drawOval(open, _strokeOf(KittenArtColors.outline, 2.2))
        ..drawOval(
          Rect.fromCenter(
            center: Offset(0, 25 + 4 * pose.yawn),
            width: 8 * pose.yawn,
            height: 6 * pose.yawn,
          ),
          _fill(KittenArtColors.nose),
        );
    } else if (asleep) {
      canvas.drawPath(
        Path()
          ..moveTo(-4, 22)
          ..quadraticBezierTo(0, 25, 4, 22),
        _ink,
      );
    } else if (sad) {
      canvas.drawPath(
        Path()
          ..moveTo(-7, 28)
          ..quadraticBezierTo(0, 21, 7, 28),
        _ink,
      );
    } else {
      if (pose.lick) {
        canvas.drawPath(
          Path()
            ..moveTo(-3, 23)
            ..quadraticBezierTo(0, 31, 3, 23)
            ..close(),
          _fill(KittenArtColors.nose),
        );
      }
      canvas.drawPath(
        Path()
          ..moveTo(-7, 21)
          ..quadraticBezierTo(-3.5, 26, 0, 21)
          ..quadraticBezierTo(3.5, 26, 7, 21),
        _ink,
      );
    }
    if (pose.tears) _paintTears(canvas, pose.tearPhase);
  }

  /// Its own ball of yarn by its front paw, fading in and out, rolling out
  /// and back, with a loose strand trailing behind it.
  static void _paintYarn(Canvas canvas, KittenPose pose) {
    final alpha = pose.yarn.clamp(0.0, 1.0);
    final strand = _strokeOf(
      KittenArtColors.yarnStrand.withValues(alpha: alpha),
      2,
    );
    final centre = _yarn.translate(pose.yarnShift, 0);
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..drawPath(
        Path()
          ..moveTo(-14, 6)
          ..quadraticBezierTo(-26, 14, -36, 10),
        strand,
      )
      ..rotate(pose.yarnSpin)
      ..drawCircle(
        Offset.zero,
        _yarnRadius,
        _fill(KittenArtColors.yarn.withValues(alpha: alpha)),
      )
      ..drawCircle(
        Offset.zero,
        _yarnRadius,
        _strokeOf(KittenArtColors.yarnStrand.withValues(alpha: alpha), 1.5),
      )
      ..drawPath(
        Path()
          ..moveTo(-12, -6)
          ..quadraticBezierTo(0, -12, 12, -4)
          ..moveTo(-13, 2)
          ..quadraticBezierTo(0, -6, 13, 4)
          ..moveTo(-8, 11)
          ..quadraticBezierTo(2, 4, 10, 11),
        strand,
      )
      ..restore();
  }

  static double _fade(double phase) =>
      phase < 0.15 ? phase / 0.15 : 1 - (phase - 0.15) / 0.85;

  /// Two tears falling from the eyes, half a cycle apart.
  static void _paintTears(Canvas canvas, double phase) {
    for (final (x, offset) in [(-18.0, 0.0), (18.0, 0.5)]) {
      final p = (phase + offset) % 1;
      canvas
        ..save()
        ..translate(x, 12 + 26 * p)
        ..drawPath(
          _drop,
          _fill(KittenArtColors.tear.withValues(alpha: _fade(p))),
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

  /// Two "z" floating up over the sleeping kitten, half a cycle apart, on
  /// the side its head is ([facing]).
  static void _paintSnore(Canvas canvas, double phase, int facing) {
    for (var i = 0; i < 2; i++) {
      final p = (phase + i / 2) % 1;
      final size = 12 - 3.0 * i;
      final paint = _strokeOf(
        KittenArtColors.snore.withValues(alpha: _fade(p)),
        _line,
      );
      final out = 12.0 * i + 8 * p;
      final origin = Offset(
        facing > 0 ? 160 + out : 40 - out - size,
        150 - 20.0 * i - 16 * p,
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
