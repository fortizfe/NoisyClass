import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import 'kitten_sheet_colors.dart';
import 'kitten_sheet_eyes.dart';
import 'kitten_sheet_mouth.dart';
import 'kitten_sheet_pose.dart';

/// The Kitten (plan 011, HU-07), redrawn in code as a pet sheet with the
/// crear-mascota skill (replace mode), from the sketch the user approved on
/// 2026-12-13: a kawaii orange tabby in profile, its face in three-quarter
/// view (the far eye and ear smaller), two cream whisker pads with its
/// whiskers turned in over the near cheek, stripes from between its ears
/// towards its eyes, a cream chest and paws and a striped tail. It trots
/// lightly with its tail up; its tricks are washing its face (the gentle
/// one), batting its ball of yarn, stretching with a yawn and turning round
/// after its tail.
///
/// The sheet lives in `assets/pets/kitten/`; the kitten test checks that it
/// is the one this code draws.
class KittenSheetArt implements PetSheetArt {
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
    'trick-wash-face': List.filled(12, 167),
    'trick-chase-yarn': List.filled(12, 140),
    'trick-stretch': List.filled(12, 150),
    'trick-chase-tail': List.filled(11, 110),
  };

  @override
  final PetSheetManifest manifest = PetSheetManifest(
    id: 'kitten',
    name: (es: 'Gatito', en: 'Kitten'),
    semantics: (
      es:
          'Animación decorativa: un gatito que pasea feliz y llora '
          'cuando hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a kitten that walks happily and cries '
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
          gentle: state == 'trick-wash-face',
        ),
    ],
  );

  @override
  void paint(Canvas canvas, String state, int frame) {
    final p = KittenSheetPose.of(state, frame, _rows[state]!.length);
    if (p.yarn > 0.01) _yarn(canvas, p);
    // Turning round after its tail, the whole kitten turns about the
    // cell's middle.
    const middle = PetSheetFormat.defaultCellWidth / 2;
    canvas
      ..save()
      ..translate(middle, 0)
      ..scale(p.turn, 1)
      ..translate(-middle, 0);
    if (!p.tailFront) _tail(canvas, p);
    _leg(canvas, p.legs[0], far: true);
    _leg(canvas, p.legs[2], far: true);
    _leg(canvas, p.legs[1], far: false);
    _body(canvas, p);
    if (!p.paw) _leg(canvas, p.legs[3], far: false);
    if (p.tailFront) _tail(canvas, p);
    _head(canvas, p);
    // Washing, its raised paw goes in front of its face.
    if (p.paw) _leg(canvas, p.legs[3], far: false);
    canvas.restore();
  }

  /// A slim leg with a cream paw.
  void _leg(Canvas canvas, KittenSheetLeg leg, {required bool far}) {
    final (ax, ay, fx, fy) = leg;
    final a = Offset(ax, ay);
    final f = Offset(fx, fy);
    canvas
      ..drawLine(a, f, _stroke(22 + _line))
      ..drawLine(
        a,
        f,
        _stroke(22)
          ..color = far ? KittenSheetColors.bodyFar : KittenSheetColors.body,
      );
    _oval(canvas, Offset(fx + 2, fy + 4), 13, 8, KittenSheetColors.cream);
  }

  /// The body, with its cream chest and three stripes over its back.
  void _body(Canvas canvas, KittenSheetPose p) {
    // Breathing, it grows upwards: its belly stays on the ground.
    final grow = 1 + p.breathe * 0.03;
    final ry = p.bodyRy;
    canvas
      ..save()
      ..translate(p.bodyX, p.bodyY)
      ..rotate(p.bodyTilt);
    final body = Rect.fromCenter(
      center: Offset(0, -ry * (grow - 1)),
      width: 2 * p.bodyRx * grow,
      height: 2 * ry * grow,
    );
    canvas
      ..drawOval(body, Paint()..color = KittenSheetColors.body)
      ..save()
      ..clipPath(Path()..addOval(body))
      ..drawOval(
        Rect.fromCenter(
          center: Offset(p.bodyRx * 0.35, ry * 0.75),
          width: p.bodyRx * 1.24,
          height: ry * 1.1,
        ),
        Paint()..color = KittenSheetColors.cream,
      );
    final stripe = _stroke(7)..color = KittenSheetColors.stripe;
    for (final x in <double>[-34, -12, 10]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, -ry * 1.05)
          ..quadraticBezierTo(x - 6, -ry * 0.6, x - 2, -ry * 0.3),
        stripe,
      );
    }
    canvas
      ..restore()
      ..drawOval(body, _stroke(_line))
      ..restore();
  }

  /// Its tail: a thick striped curve.
  void _tail(Canvas canvas, KittenSheetPose p) {
    final (sx, sy, cx, cy, ex, ey) = p.tail;
    final start = Offset(sx, sy);
    final control = Offset(cx, cy);
    final end = Offset(ex, ey);
    final tail = Path()
      ..moveTo(sx, sy)
      ..quadraticBezierTo(cx, cy, ex, ey);
    canvas
      ..drawPath(tail, _stroke(16 + _line))
      ..drawPath(tail, _stroke(16)..color = KittenSheetColors.body);
    final stripe = _stroke(5)
      ..color = KittenSheetColors.stripe
      ..strokeCap = StrokeCap.butt;
    for (final k in [0.45, 0.68, 0.88]) {
      final at =
          start * ((1 - k) * (1 - k)) +
          control * (2 * (1 - k) * k) +
          end * (k * k);
      final along =
          (control - start) * (2 * (1 - k)) + (end - control) * (2 * k);
      final across = Offset(-along.dy, along.dx) / along.distance * 7;
      canvas.drawLine(at - across, at + across, stripe);
    }
  }

  /// Its ball of yarn on the ground, with its strands and a loose thread.
  /// It fades in as it takes it out.
  void _yarn(Canvas canvas, KittenSheetPose p) {
    const r = 17.0;
    final x = p.yarnX;
    const y = _ground - 2.5 - r - 1;
    final alpha = math.min(1, p.yarn * 2).toDouble();
    final strand = _stroke(3)..color = KittenSheetColors.yarnStrand;
    canvas
      ..saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, alpha))
      ..drawPath(
        Path()
          ..moveTo(x - r * 0.6, y + r * 0.75)
          ..quadraticBezierTo(
            x - r * 1.6,
            y + r * 1.05,
            x - r * 2.4,
            y + r * 0.95,
          ),
        strand,
      );
    _oval(canvas, Offset(x, y), r, r, KittenSheetColors.yarn);
    canvas
      ..save()
      ..translate(x, y)
      ..rotate(p.yarnSpin)
      ..clipPath(
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
      );
    for (final k in [-0.5, 0.0, 0.5]) {
      canvas
        ..save()
        ..translate(k * r, 0)
        ..rotate(0.5)
        ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: r * 0.7, height: r * 2.2),
          _stroke(2.5)..color = KittenSheetColors.yarnStrand,
        )
        ..restore();
    }
    canvas
      ..restore()
      ..restore();
  }

  void _head(Canvas canvas, KittenSheetPose p) {
    final r = p.headR;
    canvas
      ..save()
      ..translate(p.headX, p.headY)
      ..rotate(p.headTilt);
    // Pointed ears, laid back as it gets sad: the far one behind, the near
    // one with its pink inside.
    _ear(canvas, r, -1.15 - 0.35 * p.ears, 1.42, KittenSheetColors.bodyFar);
    _ear(
      canvas,
      r,
      -2.0 - 0.45 * p.ears,
      1.5,
      KittenSheetColors.body,
      inner: true,
    );
    _oval(canvas, Offset.zero, r, r * 0.92, KittenSheetColors.body);
    // Three stripes on its forehead, from between the ears down towards
    // the eyes, closing in on the middle of the face; they start just
    // inside the outline and never cross it.
    final focus = Offset(r * 0.52, -r * 0.02);
    final stripe = _stroke(5)..color = KittenSheetColors.stripe;
    canvas
      ..save()
      ..clipPath(
        Path()..addOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: 2 * (r - 2.5),
            height: 2 * (r * 0.92 - 2.5),
          ),
        ),
      );
    for (final x in [r * 0.1, r * 0.33, r * 0.56]) {
      final y = -r * 0.92 * math.sqrt(1 - (x / r) * (x / r)) * 0.88;
      final from = Offset(x, y);
      canvas.drawLine(from, Offset.lerp(from, focus, 0.4)!, stripe);
    }
    canvas.restore();
    // Only the near cheek.
    _rotatedOval(
      canvas,
      Offset(r * 0.1, r * 0.42),
      9,
      6,
      -0.15,
      KittenSheetColors.blush,
    );
    // The eyes either side of the nose: the far one nearer the edge,
    // smaller and narrower.
    final near = (Offset(r * 0.24, -r * 0.08), 1.0, 1.0);
    final far = (Offset(r * 0.82, -r * 0.1), 0.82, 0.62);
    _eye(canvas, p.eyes, far);
    _eye(canvas, p.eyes, near);
    _muzzle(canvas, p.mouth, r);
    if (p.tears > 0.05) {
      final k = 6 * math.sin(p.tearPhase * 2 * math.pi);
      final tear = KittenSheetColors.tear.withValues(
        alpha: p.tears.clamp(0, 1).toDouble(),
      );
      _tear(canvas, near.$1 + const Offset(0, 16), math.max(0, k), 1, tear);
      _tear(canvas, far.$1 + const Offset(0, 13), math.max(0, -k), 0.7, tear);
    }
    canvas.restore();
  }

  /// A pointed ear at [angle] from the head's centre, its tip [length]
  /// head radii out.
  void _ear(
    Canvas canvas,
    double r,
    double angle,
    double length,
    Color fill, {
    bool inner = false,
  }) {
    Offset at(double a, double d) =>
        Offset(math.cos(a) * r * d, math.sin(a) * r * d);
    final tip = at(angle, length);
    final a = at(angle - 0.42, 0.86);
    final b = at(angle + 0.42, 0.86);
    final ca = tip * 0.92 + a * 0.08;
    final cb = tip * 0.92 + b * 0.08;
    final ear = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(ca.dx, ca.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(cb.dx, cb.dy, b.dx, b.dy)
      ..close();
    canvas
      ..drawPath(ear, Paint()..color = fill)
      ..drawPath(ear, _stroke(_line));
    if (!inner) return;
    final m = (a + b) / 2;
    final pink = Path()
      ..moveTo(m.dx + (a.dx - m.dx) * 0.55, m.dy + (a.dy - m.dy) * 0.55)
      ..lineTo(m.dx + (tip.dx - m.dx) * 0.75, m.dy + (tip.dy - m.dy) * 0.75)
      ..lineTo(m.dx + (b.dx - m.dx) * 0.55, m.dy + (b.dy - m.dy) * 0.55)
      ..close();
    canvas.drawPath(pink, Paint()..color = KittenSheetColors.innerEar);
  }

  /// An eye at its centre, size and horizontal squash (perspective).
  void _eye(Canvas canvas, KittenSheetEyes eyes, (Offset, double, double) e) {
    final (at, s, squash) = e;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(squash, 1);
    final ink = _stroke(4.5)..color = KittenSheetColors.eye;
    switch (eyes) {
      case KittenSheetEyes.closed:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 2), radius: 9 * s),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case KittenSheetEyes.happy:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 6), radius: 9 * s),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          ink,
        );
      case KittenSheetEyes.blink:
        canvas.drawLine(Offset(-9 * s, 2), Offset(9 * s, 2), ink);
      case KittenSheetEyes.open || KittenSheetEyes.sad:
        final shine = Paint()..color = KittenSheetColors.shine;
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 20 * s, height: 25 * s),
            Paint()..color = KittenSheetColors.eye,
          )
          ..drawCircle(Offset(3.5 * s, -4.5 * s), 4.2 * s, shine)
          ..drawCircle(Offset(-3 * s, 5 * s), 2 * s, shine);
        if (eyes == KittenSheetEyes.sad) {
          canvas.drawLine(
            Offset(-12 * s, -18 * s),
            Offset(9 * s, -23 * s),
            _stroke(4),
          );
        }
    }
    canvas.restore();
  }

  /// The muzzle, inside the head: two cream whisker pads under a small pink
  /// nose (the far pad smaller), the mouth along them and the whiskers
  /// turned in over the near cheek.
  void _muzzle(Canvas canvas, KittenSheetMouth mouth, double r) {
    final nose = Offset(r * 0.6, r * 0.24);
    final Offset(dx: nx, dy: ny) = nose;
    final nearPad = (Offset(nx - r * 0.13, ny + r * 0.17), r * 0.17);
    final farPad = (Offset(nx + r * 0.14, ny + r * 0.16), r * 0.13);
    final lines = _stroke(2.5)..color = KittenSheetColors.mouth;
    if (mouth == KittenSheetMouth.open || mouth == KittenSheetMouth.yawn) {
      // A small mouth opens below the pads, its tongue at the bottom.
      final big = mouth == KittenSheetMouth.yawn ? 1.5 : 1.0;
      final my = ny + r * 0.24;
      final open = Path()
        ..moveTo(nx - 7 * big, my - 2)
        ..quadraticBezierTo(nx - 7 * big, my + 13 * big, nx, my + 13 * big)
        ..quadraticBezierTo(nx + 7 * big, my + 13 * big, nx + 7 * big, my - 2);
      canvas
        ..save()
        ..clipPath(Path.from(open)..close())
        ..drawPaint(Paint()..color = KittenSheetColors.mouth)
        ..drawOval(
          Rect.fromCenter(
            center: Offset(nx, my + 13 * big),
            width: 12 * big,
            height: 10 * big,
          ),
          Paint()..color = KittenSheetColors.tongue,
        )
        ..restore()
        ..drawPath(open, _stroke(2.5));
    }
    if (mouth == KittenSheetMouth.lick) {
      // The tip of its tongue under the pads.
      final tip = Rect.fromCenter(
        center: Offset(nx + 1, ny + r * 0.36),
        width: 9,
        height: 11,
      );
      canvas
        ..drawOval(tip, Paint()..color = KittenSheetColors.tongue)
        ..drawOval(tip, _stroke(2)..color = KittenSheetColors.mouth);
    }
    for (final (centre, radius) in [farPad, nearPad]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: centre,
          width: 2 * radius,
          height: 1.6 * radius,
        ),
        Paint()..color = KittenSheetColors.cream,
      );
    }
    switch (mouth) {
      case KittenSheetMouth.smile || KittenSheetMouth.lick:
        // A little «ω» along the bottom of the pads, from under the nose.
        final y = ny + r * 0.2;
        canvas
          ..drawLine(Offset(nx, ny + 4), Offset(nx, y), lines)
          ..drawArc(
            Rect.fromCircle(
              center: Offset(nearPad.$1.dx + 2, y),
              radius: nearPad.$2 * 0.55,
            ),
            0.05 * math.pi,
            0.85 * math.pi,
            false,
            lines,
          )
          ..drawArc(
            Rect.fromCircle(
              center: Offset(farPad.$1.dx - 2, y),
              radius: farPad.$2 * 0.6,
            ),
            0.1 * math.pi,
            0.85 * math.pi,
            false,
            lines,
          );
      case KittenSheetMouth.sad:
        canvas.drawPath(
          Path()
            ..moveTo(nx - 7, ny + r * 0.36)
            ..quadraticBezierTo(nx, ny + r * 0.26, nx + 6, ny + r * 0.36),
          lines,
        );
      case KittenSheetMouth.open ||
          KittenSheetMouth.yawn ||
          KittenSheetMouth.none:
        break;
    }
    final nosePath = Path()
      ..moveTo(nx - 6.5, ny - 3)
      ..quadraticBezierTo(nx, ny - 6, nx + 6.5, ny - 3)
      ..quadraticBezierTo(nx + 2, ny + 5, nx, ny + 5)
      ..quadraticBezierTo(nx - 2, ny + 5, nx - 6.5, ny - 3)
      ..close();
    canvas
      ..drawPath(nosePath, Paint()..color = KittenSheetColors.nose)
      ..drawPath(nosePath, _stroke(2));
    // The whiskers: from the near pad inwards, over the near cheek.
    final whisker = _stroke(2);
    for (final (dy, ey) in [(-3.0, -0.02), (3.0, 0.12), (8.0, 0.26)]) {
      final sx = nearPad.$1.dx - nearPad.$2 * 0.5;
      final sy = nearPad.$1.dy + dy * 0.5;
      canvas.drawPath(
        Path()
          ..moveTo(sx, sy)
          ..quadraticBezierTo(
            sx - r * 0.25,
            sy + dy * 0.6,
            -r * 0.12,
            ny + r * ey + r * 0.08,
          ),
        whisker,
      );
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
    Color fill,
  ) {
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..rotate(angle)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: 2 * rx, height: 2 * ry),
        Paint()..color = fill,
      )
      ..restore();
  }

  static Paint _stroke(double width) => Paint()
    ..color = KittenSheetColors.outline
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
}
