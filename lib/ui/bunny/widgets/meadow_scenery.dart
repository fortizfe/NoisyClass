import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/bunny_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/meadow_palette.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';

/// The hills of the "Little bunny" theme (plan 003, HU-02), as in the
/// sketch the user approved on 2026-12-09: soft green hills without snow,
/// a burrow on the middle one, and the meadow the bunny hops on, with
/// carrots poking out, daisies, little pink flowers and tufts of grass.
class MeadowScenery extends LandscapeScenery {
  const new();

  /// The bunny's landscape: this meadow in [BunnyLandscapeColors].
  static const PetLandscape landscape = PetLandscape(
    scenery: MeadowScenery(),
    day: BunnyLandscapeColors.day,
    night: BunnyLandscapeColors.night,
  );

  @override
  void paint(
    Canvas canvas,
    LandscapePalette palette, {
    required bool wide,
    required double bottom,
    required List<double> starts,
  }) {
    final scene = wide ? _wide : _tall;
    final details = palette.details!;
    Path tiled(List<(double, double)> hill) =>
        LandscapeScenery.tiled(hill, bottom, starts);
    void each(void Function(double start) paint) => starts.forEach(paint);

    final tuft = Paint()..color = details.tuft;
    canvas
      ..drawPath(tiled(scene.far), Paint()..color = palette.far)
      ..drawPath(tiled(scene.mid), Paint()..color = palette.mid);
    each((start) {
      final (x, y, w) = scene.burrow;
      _burrow(canvas, details, start + x, y, w);
      for (final (x, y, s) in scene.hillTufts) {
        canvas.drawPath(_tuft(start + x, y, s), tuft);
      }
    });
    canvas.drawPath(tiled(scene.meadow), Paint()..color = palette.meadow);
    final petal = Paint()..color = palette.flower;
    final heart = Paint()..color = palette.flowerCentre;
    final blossom = Paint()..color = details.blossom;
    each((start) {
      for (final (x, y, s) in scene.carrots) {
        _carrot(canvas, details, start + x, y, s);
      }
      for (final (x, y, r) in scene.daisies) {
        _daisy(canvas, petal, heart, start + x, y, r);
      }
      for (final (x, y, r) in scene.blossoms) {
        canvas.drawCircle(Offset(start + x, y), r, blossom);
      }
      for (final (x, y, s) in scene.tufts) {
        canvas.drawPath(_tuft(start + x, y, s), tuft);
      }
    });
  }

  /// A mound of earth [w] wide each side of [x], with the dark hole of the
  /// burrow, standing on [y].
  static void _burrow(
    Canvas canvas,
    MeadowPalette details,
    double x,
    double y,
    double w,
  ) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(x - w, y)
          ..quadraticBezierTo(x, y - w * 1.05, x + w, y)
          ..close(),
        Paint()..color = details.burrowRim,
      )
      ..drawPath(
        Path()
          ..moveTo(x - w * 0.55, y)
          ..quadraticBezierTo(x - w * 0.55, y - w * 0.62, x, y - w * 0.62)
          ..quadraticBezierTo(x + w * 0.55, y - w * 0.62, x + w * 0.55, y)
          ..close(),
        Paint()..color = details.burrow,
      );
  }

  /// A carrot poking out of the ground at ([x], [y]), [s] times its size:
  /// three leaves, the orange top and two little lines.
  static void _carrot(
    Canvas canvas,
    MeadowPalette details,
    double x,
    double y,
    double s,
  ) {
    final leaf = Paint()..color = details.leaf;
    canvas
      ..save()
      ..translate(x, y)
      ..scale(s)
      ..drawPath(
        Path()
          ..moveTo(-4, 0)
          ..quadraticBezierTo(-6, -10, 0, -16)
          ..quadraticBezierTo(6, -10, 4, 0)
          ..close(),
        leaf,
      )
      ..drawPath(
        Path()
          ..moveTo(-2, -2)
          ..quadraticBezierTo(-14, -12, -12, -22)
          ..quadraticBezierTo(-4, -14, -1, -3)
          ..close(),
        leaf,
      )
      ..drawPath(
        Path()
          ..moveTo(2, -2)
          ..quadraticBezierTo(14, -12, 12, -22)
          ..quadraticBezierTo(4, -14, 1, -3)
          ..close(),
        leaf,
      )
      ..drawPath(
        Path()
          ..moveTo(-9, 0)
          ..quadraticBezierTo(-9, 10, 0, 14)
          ..quadraticBezierTo(9, 10, 9, 0)
          ..close(),
        Paint()..color = details.carrot,
      )
      ..drawPath(
        Path()
          ..moveTo(-6, 4)
          ..lineTo(-2, 4)
          ..moveTo(3, 8)
          ..lineTo(6, 8),
        Paint()
          ..color = details.carrotLine
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
  }

  /// A daisy of radius [r] at ([x], [y]): six petals round a heart.
  static void _daisy(
    Canvas canvas,
    Paint petal,
    Paint heart,
    double x,
    double y,
    double r,
  ) {
    canvas
      ..save()
      ..translate(x, y);
    for (var i = 0; i < 6; i++) {
      canvas
        ..drawOval(
          Rect.fromCenter(
            center: Offset(0, -r),
            width: r * 0.9,
            height: r * 1.4,
          ),
          petal,
        )
        ..rotate(math.pi / 3);
    }
    canvas
      ..restore()
      ..drawCircle(Offset(x, y), r * 0.45, heart);
  }

  /// A tuft of grass standing on ([x], [y]), [s] times its size.
  static Path _tuft(double x, double y, double s) => Path()
    ..moveTo(x - 6 * s, y)
    ..quadraticBezierTo(x - 5 * s, y - 9 * s, x - 2 * s, y - 12 * s)
    ..quadraticBezierTo(x - 1 * s, y - 5 * s, x, y)
    ..quadraticBezierTo(x + 1 * s, y - 8 * s, x + 4 * s, y - 11 * s)
    ..quadraticBezierTo(x + 4 * s, y - 4 * s, x + 6 * s, y)
    ..close();
}

/// The shapes of one meadow scene, in its own coordinates: the hills (as
/// in `LandscapeScenery.hill`), the burrow (centre, ground, half width),
/// carrots and tufts (where they stand, size), daisies and blossoms
/// (centre, radius).
typedef _Meadow = ({
  List<(double, double)> far,
  List<(double, double)> mid,
  (double, double, double) burrow,
  List<(double, double, double)> hillTufts,
  List<(double, double)> meadow,
  List<(double, double, double)> carrots,
  List<(double, double, double)> daisies,
  List<(double, double, double)> blossoms,
  List<(double, double, double)> tufts,
});

/// 800 × 450, for landscape areas.
const _Meadow _wide = (
  far: [
    (-1, 300), (80, 236), (190, 250), (290, 262), (360, 292), //
    (450, 236), (560, 240), (680, 246), (801, 300),
  ],
  mid: [
    (-1, 340), (110, 290), (240, 300), (330, 308), (400, 336), //
    (500, 280), (620, 290), (720, 298), (801, 340),
  ],
  burrow: (250, 304, 44),
  hillTufts: [(180, 312, 1.2), (560, 300, 1.2), (700, 310, 1)],
  meadow: [
    (-1, 372), (130, 340), (270, 356), (410, 372), (540, 352), //
    (670, 334), (801, 372),
  ],
  carrots: [(110, 394, 1.5), (380, 408, 1.6), (700, 388, 1.4)],
  daisies: [
    (60, 420, 6),
    (220, 396, 5),
    (470, 424, 6),
    (620, 404, 5),
    (760, 426, 5.5),
  ],
  blossoms: [(300, 430, 4), (540, 392, 3.5), (160, 436, 3.5)],
  tufts: [(30, 400, 1), (330, 386, 1), (590, 440, 1), (735, 400, 1)],
);

/// 360 × 640, for portrait areas.
const _Meadow _tall = (
  far: [(-1, 420), (90, 360), (190, 380), (280, 398), (361, 420)],
  mid: [(-1, 470), (80, 430), (170, 436), (270, 444), (361, 470)],
  burrow: (250, 454, 34),
  hillTufts: [(90, 452, 1.1)],
  meadow: [(-1, 520), (90, 490), (190, 506), (290, 520), (361, 520)],
  carrots: [(60, 560, 1.5), (305, 552, 1.4)],
  daisies: [(30, 600, 5.5), (150, 540, 5), (250, 610, 5.5), (340, 590, 5)],
  blossoms: [(100, 620, 3.5), (210, 560, 3)],
  tufts: [(130, 590, 1), (330, 630, 1)],
);
