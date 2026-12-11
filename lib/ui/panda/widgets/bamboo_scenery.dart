import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/landscape_layout.dart';
import 'package:noisyclass/ui/core/theme/bamboo_palette.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/panda_landscape_colors.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';

/// The hills of the "Little panda" theme (plan 008, HU-02), as in the
/// sketch the user approved on 2026-12-11: soft green hills with thin, pale
/// canes on the far ones, clumps of canes with nodes and leaves and bushes
/// on the middle ones, and the ground the panda walks on, with rocks and
/// bushes, framed by big canes at the front edges that reach the top. All
/// of it is under the panda (the landscape is painted beneath the pet), so
/// no cane ever hides it. The bamboo is still: nothing here moves.
class BambooScenery extends LandscapeScenery {
  const new();

  /// The panda's landscape: this forest in [PandaLandscapeColors].
  static const PetLandscape landscape = PetLandscape(
    scenery: BambooScenery(),
    day: PandaLandscapeColors.day,
    night: PandaLandscapeColors.night,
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
    final details = palette.details! as BambooPalette;
    Path tiled(List<(double, double)> hill) =>
        LandscapeScenery.tiled(hill, bottom, starts);
    final bush = Paint()..color = details.bush;

    canvas.drawPath(tiled(scene.far), Paint()..color = palette.far);
    final far = Paint()..color = details.caneFar;
    for (final start in starts) {
      for (final cane in scene.farCanes) {
        _farCane(canvas, far, start, cane);
      }
    }
    canvas.drawPath(tiled(scene.mid), Paint()..color = palette.mid);
    final mid = Paint()..color = details.caneMid;
    for (final start in starts) {
      for (final cane in scene.midCanes) {
        _cane(canvas, mid, details, start, cane);
      }
      for (final spot in scene.bushes) {
        _bush(canvas, bush, start, spot);
      }
    }
    canvas.drawPath(tiled(scene.ground), Paint()..color = palette.meadow);
    // The front canes' leaves reach past the scene's sides: each copy also
    // gets its neighbours' (one more copy on each side), so every copy is
    // alike and nothing is cut where two of them join.
    final width = wide ? LandscapeLayout.wideWidth : LandscapeLayout.tallWidth;
    final near = Paint()..color = details.caneNear;
    for (final start in [
      starts.first - width,
      ...starts,
      starts.last + width,
    ]) {
      for (final cane in scene.nearCanes) {
        _cane(canvas, near, details, start, cane);
      }
    }
    for (final start in starts) {
      for (final spot in scene.rocks) {
        _rock(canvas, details, start, spot);
      }
      for (final spot in scene.groundBushes) {
        _bush(canvas, bush, start, spot);
      }
    }
  }

  /// [canvas] moved to the foot of [cane] (copy at [start]) and tilted by
  /// its angle; then [draw] with the cane's top and width.
  static void _atFoot(
    Canvas canvas,
    double start,
    _Cane cane,
    void Function(double top, double width) draw,
  ) {
    final (x, top, foot, width, tilt) = cane;
    canvas
      ..save()
      ..translate(start + x, foot)
      ..rotate(tilt * math.pi / 180);
    draw(top - foot, width);
    canvas.restore();
  }

  /// A thin, pale far cane: its stem and two leaves of the same colour.
  static void _farCane(Canvas canvas, Paint paint, double start, _Cane cane) =>
      _atFoot(canvas, start, cane, (top, w) {
        canvas
          ..drawRRect(_stem(top, w), paint)
          ..drawPath(
            Path()
              ..moveTo(w / 2, top + 20)
              ..relativeQuadraticBezierTo(14, -10, 22, -6)
              ..relativeQuadraticBezierTo(-10, 7, -22, 6)
              ..close()
              ..moveTo(-w / 2, top + 44)
              ..relativeQuadraticBezierTo(-14, -10, -22, -6)
              ..relativeQuadraticBezierTo(10, 7, 22, 6)
              ..close(),
            paint,
          );
      });

  /// A middle or front cane: its stem, four nodes, and a leaf at each node,
  /// right and left in turn, all as big as the cane is wide.
  static void _cane(
    Canvas canvas,
    Paint paint,
    BambooPalette details,
    double start,
    _Cane cane,
  ) => _atFoot(canvas, start, cane, (top, w) {
    canvas.drawRRect(_stem(top, w), paint);
    final node = Paint()
      ..color = details.node
      ..strokeWidth = w * 0.2;
    final leaves = Path();
    for (var k = 1; k <= 4; k++) {
      final y = top * (1 - k / 5);
      canvas.drawLine(Offset(-w / 2, y), Offset(w / 2, y), node);
      final side = k.isOdd ? 1 : -1;
      leaves
        ..moveTo(side * w / 2, y)
        ..relativeQuadraticBezierTo(
          side * 1.55 * w,
          -1.33 * w,
          side * 2.55 * w,
          -0.78 * w,
        )
        ..relativeQuadraticBezierTo(
          side * -1.33 * w,
          0.78 * w,
          side * -2.55 * w,
          0.78 * w,
        )
        ..close();
    }
    canvas.drawPath(leaves, Paint()..color = details.leaf);
  });

  /// A stem from its foot (0) up to [top], [w] wide, round at the ends.
  static RRect _stem(double top, double w) =>
      RRect.fromLTRBR(-w / 2, top, w / 2, 0, Radius.circular(w / 2));

  /// A bush standing on the spot: a wide oval and two round clumps.
  static void _bush(Canvas canvas, Paint paint, double start, _Spot spot) {
    final (x, y, s) = spot;
    canvas
      ..save()
      ..translate(start + x, y)
      ..scale(s)
      ..drawOval(
        Rect.fromCenter(center: const Offset(0, -10), width: 56, height: 28),
        paint,
      )
      ..drawCircle(const Offset(-12, -18), 12, paint)
      ..drawCircle(const Offset(10, -20), 14, paint)
      ..restore();
  }

  /// A rounded rock standing on the spot, with a shaded foot.
  static void _rock(
    Canvas canvas,
    BambooPalette details,
    double start,
    _Spot spot,
  ) {
    final (x, y, s) = spot;
    canvas
      ..save()
      ..translate(start + x, y)
      ..scale(s)
      ..drawPath(
        Path()
          ..moveTo(-30, 0)
          ..quadraticBezierTo(-28, -22, -6, -26)
          ..quadraticBezierTo(18, -28, 28, -10)
          ..quadraticBezierTo(32, 0, 30, 0)
          ..close(),
        Paint()..color = details.rock,
      )
      ..drawPath(
        Path()
          ..moveTo(-30, 0)
          ..quadraticBezierTo(-10, -8, 30, 0)
          ..close(),
        Paint()..color = details.rockShade,
      )
      ..restore();
  }
}

/// A cane: where its foot is (x, y), how high its top is, how wide it is
/// and how many degrees it leans (clockwise), round its foot.
typedef _Cane = (double x, double top, double foot, double width, double tilt);

/// Where a bush or a rock stands, and its size.
typedef _Spot = (double x, double y, double size);

/// The shapes of one forest scene, in its own coordinates: the hills (as
/// in `LandscapeScenery.hill`), the canes of each layer, and the bushes
/// and rocks.
typedef _Forest = ({
  List<(double, double)> far,
  List<_Cane> farCanes,
  List<(double, double)> mid,
  List<_Cane> midCanes,
  List<_Spot> bushes,
  List<(double, double)> ground,
  List<_Cane> nearCanes,
  List<_Spot> rocks,
  List<_Spot> groundBushes,
});

/// 800 × 450, for landscape areas.
const _Forest _wide = (
  far: [
    (-1, 290), (100, 250), (220, 262), (340, 274), (420, 288), //
    (520, 248), (640, 254), (740, 260), (801, 290),
  ],
  farCanes: [
    (160, 150, 272, 6, -2),
    (182, 130, 268, 6, 1),
    (204, 160, 266, 5, -1),
    (470, 140, 262, 6, 2),
    (494, 120, 258, 6, -1),
    (560, 150, 256, 5, 1),
  ],
  mid: [
    (-1, 340), (120, 304), (250, 314), (340, 322), (410, 340), //
    (510, 300), (630, 306), (730, 312), (801, 340),
  ],
  midCanes: [
    (92, 96, 330, 9, -2),
    (118, 72, 326, 9, 1),
    (316, 110, 330, 9, -1),
    (342, 88, 330, 9, 2),
    (520, 100, 318, 9, -1),
    (548, 80, 316, 9, 1),
  ],
  bushes: [(230, 330, 1), (440, 336, 0.8), (700, 334, 0.9)],
  ground: [(-1, 392), (200, 376), (400, 388), (600, 400), (801, 392)],
  nearCanes: [
    (16, -10, 460, 15, 0),
    (40, 30, 460, 13, 2),
    (780, 10, 460, 15, -2),
  ],
  rocks: [(258, 416, 1), (612, 420, 0.8)],
  groundBushes: [(420, 420, 0.6), (150, 418, 0.55)],
);

/// 360 × 640, for portrait areas.
const _Forest _tall = (
  far: [
    (-1, 440), (60, 410), (140, 418), (220, 426), (260, 440), //
    (310, 420), (361, 440),
  ],
  farCanes: [
    (90, 300, 424, 5, -2),
    (108, 280, 420, 5, 1),
    (250, 310, 432, 5, -1),
  ],
  mid: [(-1, 500), (80, 470), (170, 480), (260, 490), (361, 500)],
  midCanes: [
    (60, 250, 492, 8, -2),
    (82, 280, 488, 8, 1),
    (214, 240, 486, 8, -1),
  ],
  bushes: [(150, 484, 0.8), (300, 494, 0.7)],
  ground: [(-1, 570), (180, 556), (361, 570)],
  nearCanes: [(14, 60, 650, 13, 0), (344, 40, 650, 13, -2)],
  rocks: [(250, 600, 0.8)],
  groundBushes: [(120, 600, 0.5)],
);
