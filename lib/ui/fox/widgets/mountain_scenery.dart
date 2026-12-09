import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';

/// The hills of the "Little fox" theme (plan 002, HU-03), as in the
/// approved sketch: round pastel mountains with snow, hills and the meadow
/// the fox walks on, with little flowers.
class MountainScenery extends LandscapeScenery {
  const new();

  /// The fox's landscape: these mountains in [FoxLandscapeColors].
  static const PetLandscape landscape = PetLandscape(
    scenery: MountainScenery(),
    day: FoxLandscapeColors.day,
    night: FoxLandscapeColors.night,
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
    Path tiled(List<(double, double)> hill) =>
        LandscapeScenery.tiled(hill, bottom, starts);

    canvas.drawPath(tiled(scene.far), Paint()..color = palette.far);
    final snow = Paint()..color = palette.snow;
    final flower = Paint()..color = palette.flower;
    final centre = Paint()..color = palette.flowerCentre;
    for (final start in starts) {
      for (final (cx, y, w) in scene.snowCaps) {
        final x = start + cx;
        canvas.drawPath(
          Path()
            ..moveTo(x - w, y)
            ..quadraticBezierTo(x, y - w * 1.1, x + w, y)
            ..quadraticBezierTo(x + w / 2, y - w * 0.25, x, y)
            ..quadraticBezierTo(x - w / 2, y - w * 0.25, x - w, y)
            ..close(),
          snow,
        );
      }
    }
    canvas
      ..drawPath(tiled(scene.mid), Paint()..color = palette.mid)
      ..drawPath(tiled(scene.meadow), Paint()..color = palette.meadow);
    for (final start in starts) {
      for (final (x, y, r) in scene.flowers) {
        canvas
          ..drawCircle(Offset(start + x, y), r, flower)
          ..drawCircle(Offset(start + x, y), r * 0.4, centre);
      }
    }
  }
}

/// The shapes of one mountain scene, in its own coordinates.
typedef _Mountains = ({
  List<(double, double)> far,
  List<(double, double, double)> snowCaps,
  List<(double, double)> mid,
  List<(double, double)> meadow,
  List<(double, double, double)> flowers,
});

/// 800 × 450, for landscape areas (the sketch's wide scenes).
const _Mountains _wide = (
  far: [
    (-1, 300), (60, 230), (150, 220), (230, 212), (300, 310), //
    (370, 200), (470, 190), (570, 182), (640, 300), (720, 190), //
    (801, 300),
  ],
  snowCaps: [(150, 256, 32), (470, 226, 34)],
  mid: [
    (-1, 340), (90, 270), (210, 280), (300, 290), (380, 360), //
    (470, 260), (590, 266), (700, 272), (801, 340),
  ],
  meadow: [
    (-1, 450), (-1, 410), (-1, 366), (120, 330), (260, 352), //
    (400, 376), (520, 350), (660, 322), (801, 366), (801, 410), //
    (801, 450),
  ],
  flowers: [
    (70, 400, 4),
    (190, 418, 3.5),
    (330, 396, 4),
    (560, 410, 3.5),
    (700, 398, 4),
  ],
);

/// 360 × 640, for portrait areas (the sketch's compact scenes).
const _Mountains _tall = (
  far: [(-1, 400), (110, 240), (200, 380), (290, 230), (361, 400)],
  snowCaps: [(105, 330, 22)],
  mid: [(-1, 450), (70, 400), (160, 420), (230, 436), (361, 450)],
  meadow: [
    (-1, 640), (-1, 575), (-1, 505), (90, 480), (190, 500), //
    (290, 520), (361, 505), (361, 570), (361, 640),
  ],
  flowers: [(50, 560, 3.5), (170, 590, 3), (300, 560, 3.5)],
);
