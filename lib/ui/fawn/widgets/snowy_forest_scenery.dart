import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/fawn_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/snowy_forest_palette.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';
import 'package:noisyclass/ui/pet/widgets/snowfall.dart';

/// The snowy Christmas forest of the "Little fawn" theme (plan 019, HU-02),
/// as in the sketch the user approved on 2026-12-16: a far hill with small
/// snowy firs, bigger and darker firs on a nearer hill, the snowy ground
/// the fawn walks on across the bottom, and on its far edge a log cabin
/// with a snowy roof and a window, a Christmas tree with baubles, lights
/// and a star, and gifts at its foot. By night the lights, the star and the
/// window glow warm and still: nothing here blinks or moves. The snow that
/// falls over it is the landscape's [Snowfall], in a layer of its own.
class SnowyForestScenery extends LandscapeScenery {
  const new();

  /// The fawn's landscape: this forest in [FawnLandscapeColors], where it
  /// snows.
  static const PetLandscape landscape = PetLandscape(
    scenery: SnowyForestScenery(),
    day: FawnLandscapeColors.day,
    night: FawnLandscapeColors.night,
    snowfall: Snowfall(),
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
    final details = palette.details! as SnowyForestPalette;
    final width = wide ? _wideWidth : _tallWidth;

    // Layer by layer, every copy at once: a copy never covers its
    // neighbour where they join. The firs, the cabin, the tree and the
    // gifts stay inside their copy.
    canvas.drawPath(
      LandscapeScenery.tiled(scene.farHill, bottom, starts),
      Paint()..color = palette.far,
    );
    for (final start in starts) {
      for (final (x, base, height) in scene.farFirs) {
        _fir(canvas, start + x, base, height, palette.far, palette.snow);
      }
    }
    canvas.drawPath(
      LandscapeScenery.tiled(scene.nearHill, bottom, starts),
      Paint()..color = palette.mid,
    );
    for (final start in starts) {
      for (final (x, base, height) in scene.nearFirs) {
        _fir(
          canvas,
          start + x,
          base,
          height,
          palette.mid,
          palette.snow,
          trunk: details.trunk,
        );
      }
    }

    final edge = Path();
    final ground = Path();
    for (final start in starts) {
      edge.addPath(_ground(scene.edge, 0, width, bottom), Offset(start, 0));
      ground.addPath(
        _ground(scene.edge, _edgeDepth, width, bottom),
        Offset(start, 0),
      );
    }
    canvas
      ..drawPath(edge, Paint()..color = details.snowShade)
      ..drawPath(ground, Paint()..color = palette.meadow);

    for (final start in starts) {
      _cabin(canvas, start, scene.cabin, palette, details);
      _christmasTree(canvas, start, scene.tree, details);
      for (final gift in scene.gifts) {
        _gift(canvas, start, gift, details);
      }
    }
  }

  /// A fir of three tiers on ([x], [base]), [height] high, in [colour],
  /// with snow ([snow]) along each tier's lower edge and on its tip; a
  /// short [trunk] under it if given.
  static void _fir(
    Canvas canvas,
    double x,
    double base,
    double height,
    Color colour,
    Color snow, {
    Color? trunk,
  }) {
    final h = height;
    final w = h * 0.62;
    if (trunk != null) {
      canvas.drawRect(
        Rect.fromLTWH(x - h * 0.05, base - h * 0.1, h * 0.1, h * 0.1),
        Paint()..color = trunk,
      );
    }
    final body = Paint()..color = colour;
    final white = Paint()..color = snow;
    for (final (tierBase, halfWidth, tierHeight) in [
      (base - h * 0.08, w / 2, h * 0.45),
      (base - h * 0.34, w * 0.39, h * 0.4),
      (base - h * 0.6, w * 0.28, h * 0.4),
    ]) {
      canvas
        ..drawPath(_triangle(x, tierBase, halfWidth, tierHeight), body)
        ..drawPath(_drape(x, tierBase, halfWidth, h * 0.05), white);
    }
    // The snow on the tip.
    final tierHeight = h * 0.4;
    final tip = base - h * 0.6 - tierHeight;
    final side = w * 0.28 * 0.42;
    canvas.drawPath(
      Path()
        ..moveTo(x, tip)
        ..lineTo(x + side, tip + tierHeight * 0.42)
        ..quadraticBezierTo(
          x,
          tip + tierHeight * 0.52,
          x - side,
          tip + tierHeight * 0.42,
        )
        ..close(),
      white,
    );
  }

  /// A triangle on ([x], [base]), [halfWidth] to each side and [h] high.
  static Path _triangle(double x, double base, double halfWidth, double h) =>
      Path()
        ..moveTo(x - halfWidth, base)
        ..lineTo(x, base - h)
        ..lineTo(x + halfWidth, base)
        ..close();

  /// The snow along a tier's lower edge: four scallops down to it, [d]
  /// deep, and a curved top.
  static Path _drape(double x, double base, double halfWidth, double d) {
    final path = Path()..moveTo(x - halfWidth, base);
    for (var i = 0; i < 4; i++) {
      final x0 = x - halfWidth + 2 * halfWidth * i / 4;
      final x1 = x - halfWidth + 2 * halfWidth * (i + 1) / 4;
      path.quadraticBezierTo((x0 + x1) / 2, base - d * 1.6, x1, base);
    }
    return path
      ..lineTo(x + halfWidth * 0.86, base - d * 1.2)
      ..quadraticBezierTo(
        x,
        base - d * 2.4,
        x - halfWidth * 0.86,
        base - d * 1.2,
      )
      ..close();
  }

  /// The snowy ground from a gentle wave at [edge] + [depth] (the same
  /// height at both sides, 1 unit past them) down to [bottom].
  static Path _ground(double edge, double depth, double width, double bottom) {
    final top = edge + depth;
    return Path()
      ..moveTo(-1, top)
      ..cubicTo(width * 0.3, top - 8, width * 0.7, top + 8, width + 1, top)
      ..lineTo(width + 1, bottom)
      ..lineTo(-1, bottom)
      ..close();
  }

  /// The log cabin (copy at [start]): a chimney with snow on it, the
  /// walls and their planks, the door, the window (and its glow at night),
  /// and the roof under a thick layer of snow.
  static void _cabin(
    Canvas canvas,
    double start,
    _Cabin cabin,
    LandscapePalette palette,
    SnowyForestPalette details,
  ) {
    final (x0, base, w, wallHeight, roofHeight) = cabin;
    final x = start + x0;
    final left = x - w / 2;
    final right = x + w / 2;
    final top = base - wallHeight;
    final dark = Paint()..color = details.woodDark;
    final snow = Paint()..color = palette.snow;
    canvas
      ..drawRect(
        Rect.fromLTWH(
          right - w * 0.28,
          top - roofHeight * 0.9,
          w * 0.12,
          roofHeight * 0.7,
        ),
        dark,
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(right - w * 0.22, top - roofHeight * 0.9),
          width: w * 0.16,
          height: 8,
        ),
        snow,
      )
      ..drawRect(
        Rect.fromLTWH(left, top, w, wallHeight),
        Paint()..color = details.wood,
      );
    final planks = Paint()
      ..color = details.woodDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var y = top + wallHeight / 4; y < base - 2; y += wallHeight / 4) {
      canvas.drawLine(Offset(left, y), Offset(right, y), planks);
    }
    final doorWidth = w * 0.2;
    final doorHeight = wallHeight * 0.72;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(x + w * 0.12, base - doorHeight, doorWidth, doorHeight),
        topLeft: Radius.circular(doorWidth / 2),
        topRight: Radius.circular(doorWidth / 2),
      ),
      dark,
    );
    final window = Rect.fromLTWH(
      left + w * 0.14,
      top + wallHeight * 0.24,
      w * 0.24,
      wallHeight * 0.42,
    );
    final frame = Paint()
      ..color = details.woodDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas
      ..drawCircle(
        window.center,
        window.width * 0.72,
        Paint()..color = details.glow,
      )
      ..drawRect(window, Paint()..color = details.window)
      ..drawRect(window, frame)
      ..drawLine(window.topCenter, window.bottomCenter, frame)
      ..drawLine(window.centerLeft, window.centerRight, frame)
      ..drawPath(
        Path()
          ..moveTo(left - 12, top + 4)
          ..lineTo(x, top - roofHeight)
          ..lineTo(right + 12, top + 4)
          ..close(),
        dark,
      );
    final eaves = w + 28;
    final roof = Path()
      ..moveTo(left - 14, top - 2)
      ..lineTo(x, top - roofHeight - 6)
      ..lineTo(right + 14, top - 2);
    for (var i = 0; i < 5; i++) {
      final x1 = right + 14 - eaves * (i + 1) / 5;
      roof.quadraticBezierTo(x1 + eaves / 10, top + 9, x1, top - 2);
    }
    canvas.drawPath(roof..close(), snow);
  }

  /// The Christmas tree (copy at [start]): its trunk, four tiers, matte
  /// baubles, lights (each with its glow at night) and a star on top.
  static void _christmasTree(
    Canvas canvas,
    double start,
    _Tree tree,
    SnowyForestPalette details,
  ) {
    final (x0, base, h) = tree;
    final x = start + x0;
    canvas.drawRect(
      Rect.fromLTWH(x - h * 0.06, base - h * 0.12, h * 0.12, h * 0.12),
      Paint()..color = details.trunk,
    );
    final green = Paint()..color = details.christmasTree;
    for (final (tierBase, halfWidth, tierHeight) in [
      (base - h * 0.1, h * 0.36, h * 0.36),
      (base - h * 0.32, h * 0.29, h * 0.32),
      (base - h * 0.52, h * 0.22, h * 0.3),
      (base - h * 0.7, h * 0.14, h * 0.26),
    ]) {
      canvas.drawPath(_triangle(x, tierBase, halfWidth, tierHeight), green);
    }
    final r = h * 0.032;
    final ornament = Paint()..color = details.ornament;
    for (final (u, v) in _baubles) {
      canvas.drawCircle(Offset(x + u * h, base - v * h), r, ornament);
    }
    final glow = Paint()..color = details.glow;
    final light = Paint()..color = details.lights;
    for (final (u, v) in _bulbs) {
      final at = Offset(x + u * h, base - v * h);
      canvas
        ..drawCircle(at, r * 1.5, glow)
        ..drawCircle(at, r * 0.7, light);
    }
    final starY = base - h * 0.96;
    final starRadius = h * 0.075;
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final reach = i.isOdd ? starRadius * 0.45 : starRadius;
      final point = Offset(
        x + reach * math.cos(angle),
        starY + reach * math.sin(angle),
      );
      i == 0
          ? star.moveTo(point.dx, point.dy)
          : star.lineTo(point.dx, point.dy);
    }
    canvas
      ..drawCircle(Offset(x, starY), starRadius * 1.5, glow)
      ..drawPath(star..close(), Paint()..color = details.star);
  }

  /// A gift (copy at [start]): its box, a ribbon each way and a bow.
  static void _gift(
    Canvas canvas,
    double start,
    _Gift gift,
    SnowyForestPalette details,
  ) {
    final (x0, base, w, h, red) = gift;
    final x = start + x0;
    final left = x - w / 2;
    final top = base - h;
    final ribbon = Paint()..color = details.ribbon;
    canvas
      ..drawRect(
        Rect.fromLTWH(left, top, w, h),
        Paint()..color = red ? details.giftA : details.giftB,
      )
      ..drawRect(Rect.fromLTWH(x - w * 0.08, top, w * 0.16, h), ribbon)
      ..drawRect(Rect.fromLTWH(left, top + h * 0.38, w, h * 0.16), ribbon);
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..save()
        ..translate(x + side * w * 0.16, top - 3)
        ..rotate(side * 0.4)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: w * 0.32,
            height: w * 0.18,
          ),
          ribbon,
        )
        ..restore();
    }
  }

  static const double _wideWidth = 800;
  static const double _tallWidth = 360;

  /// How far below the ground's far edge its top begins.
  static const double _edgeDepth = 7;
}

/// The baubles and the lights on the Christmas tree: across from its
/// middle and up from its foot, as shares of its height.
const _baubles = [
  (-0.2, 0.2),
  (0.16, 0.16),
  (-0.06, 0.36),
  (0.14, 0.5),
  (-0.12, 0.56),
  (0.04, 0.7),
];
const _bulbs = [
  (0.02, 0.18),
  (-0.26, 0.14),
  (0.24, 0.13),
  (-0.16, 0.38),
  (0.08, 0.32),
  (0.18, 0.36),
  (-0.06, 0.54),
  (0.08, 0.6),
  (-0.02, 0.76),
];

/// A fir: its middle, its foot and its height.
typedef _Fir = (double x, double base, double height);

/// The cabin: its middle, its foot, its width, the height of its walls and
/// of its roof.
typedef _Cabin = (
  double x,
  double base,
  double width,
  double wallHeight,
  double roofHeight,
);

/// The Christmas tree: its middle, its foot and its height.
typedef _Tree = (double x, double base, double height);

/// A gift: its middle, its foot, its width and height, and whether it is
/// wrapped in red (or in blue).
typedef _Gift = (double x, double base, double width, double height, bool red);

/// The forest in one shape of scene. The hills start and end at the same
/// height, 1 unit past the scene's sides; nothing else crosses them.
typedef _Forest = ({
  List<(double, double)> farHill,
  List<_Fir> farFirs,
  List<(double, double)> nearHill,
  List<_Fir> nearFirs,
  double edge,
  _Cabin cabin,
  _Tree tree,
  List<_Gift> gifts,
});

const _Forest _wide = (
  farHill: [(-1, 300), (200, 282), (400, 298), (600, 286), (801, 300)],
  farFirs: [
    (28, 296, 52),
    (80, 292, 64),
    (132, 296, 48),
    (186, 290, 66),
    (240, 294, 54),
    (298, 298, 60),
    (352, 296, 50),
    (410, 292, 66),
    (466, 296, 52),
    (522, 292, 62),
    (578, 290, 56),
    (634, 294, 66),
    (690, 296, 50),
    (744, 294, 62),
    (780, 298, 46),
  ],
  nearHill: [(-1, 352), (200, 336), (400, 350), (600, 338), (801, 352)],
  nearFirs: [
    (50, 352, 104),
    (260, 348, 118),
    (380, 354, 96),
    (470, 350, 112),
    (700, 350, 120),
    (766, 354, 92),
  ],
  edge: 378,
  cabin: (150, 384, 124, 60, 44),
  tree: (590, 388, 156),
  gifts: [
    (536, 388, 34, 26, true),
    (630, 388, 28, 32, false),
    (664, 388, 24, 18, true),
  ],
);

const _Forest _tall = (
  farHill: [(-1, 500), (90, 484), (180, 498), (270, 488), (361, 500)],
  farFirs: [
    (26, 496, 50),
    (78, 490, 60),
    (130, 496, 46),
    (182, 492, 58),
    (236, 496, 50),
    (290, 490, 60),
    (338, 496, 46),
  ],
  nearHill: [(-1, 552), (90, 540), (180, 552), (270, 542), (361, 552)],
  nearFirs: [(40, 552, 92), (170, 548, 100), (330, 552, 86)],
  edge: 578,
  cabin: (80, 584, 96, 50, 36),
  tree: (262, 588, 126),
  gifts: [(220, 588, 28, 22, true), (300, 588, 24, 26, false)],
);
