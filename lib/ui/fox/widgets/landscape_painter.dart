import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/fox/landscape_layout.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';

/// The mountain landscape of the "Little fox" theme (plan 002, HU-03), as
/// in the approved sketch: a soft sky, a sun (or moon) with a little face,
/// round pastel mountains with snow, hills and the meadow the fox walks on.
///
/// Drawn in the scene's own coordinates ([LandscapeLayout]: a wide scene,
/// or a tall one for portrait areas) and scaled without deforming; the sun
/// in the area's coordinates and on top, so it is always whole. Still:
/// nothing here moves (the clouds and the sun's moods are HU-04).
class LandscapePainter extends CustomPainter {
  const new({required this.palette});

  final LandscapePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final layout = LandscapeLayout.of(size.width, size.height);
    final area = Offset.zero & size;

    canvas.drawRect(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.skyTop, palette.skyBottom],
        ).createShader(area),
    );
    // The sky's stars and clouds, in the area's coordinates: never cut,
    // however the scene is cropped.
    _paintStars(canvas, size);
    _paintClouds(canvas, size);
    final scene = layout.wide ? _wide : _tall;
    canvas
      ..save()
      ..clipRect(area)
      ..translate(layout.dx, 0)
      ..scale(layout.scale);
    _paintScene(canvas, scene, layout.sceneHeight, [
      for (var i = 0; i < layout.tiles; i++) i * layout.sceneWidth,
    ]);
    canvas.restore();

    // Last, in the area's coordinates: always whole, never behind a
    // mountain however the scene is cut.
    _paintSun(canvas, layout);
  }

  void _paintStars(Canvas canvas, Size size) {
    if (palette.stars <= 0) return;
    final unit = _unit(size);
    final paint = Paint()
      ..color = FoxLandscapeColors.star.withValues(
        alpha: FoxLandscapeColors.star.a * palette.stars,
      );
    for (final (x, y, r) in _stars) {
      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        r * unit,
        paint,
      );
    }
    for (final (x, y) in _sparkles) {
      canvas.drawPath(
        _sparkle(x * size.width, y * size.height, 10 * unit),
        paint,
      );
    }
  }

  void _paintClouds(Canvas canvas, Size size) {
    final unit = _unit(size);
    final cloud = Paint()..color = palette.cloud;
    for (final (fx, fy, scale) in _clouds) {
      final s = scale * unit;
      final x = fx * size.width;
      final y = fy * size.height;
      canvas
        ..drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 92 * s, height: 40 * s),
          cloud,
        )
        ..drawCircle(Offset(x - 20 * s, y - 13 * s), 20 * s, cloud)
        ..drawCircle(Offset(x + 10 * s, y - 19 * s), 25 * s, cloud);
    }
  }

  /// The size of one unit of the sky's drawings: 400 units across the
  /// area's shorter side.
  static double _unit(Size size) => math.min(size.width, size.height) / 400;

  /// A four-pointed star of radius [r], centred on ([x], [y]).
  static Path _sparkle(double x, double y, double r) => Path()
    ..moveTo(x, y - r)
    ..lineTo(x + r * 0.3, y - r * 0.3)
    ..lineTo(x + r, y)
    ..lineTo(x + r * 0.3, y + r * 0.3)
    ..lineTo(x, y + r)
    ..lineTo(x - r * 0.3, y + r * 0.3)
    ..lineTo(x - r, y)
    ..lineTo(x - r * 0.3, y - r * 0.3)
    ..close();

  void _paintSun(Canvas canvas, LandscapeLayout layout) {
    final r = layout.sunRadius;
    final c = Offset(layout.sunX, layout.sunY);
    canvas
      ..drawCircle(
        c,
        r * LandscapeLayout.glowFactor,
        Paint()..color = palette.glow,
      )
      ..drawCircle(c, r, Paint()..color = palette.orb);
    final ink = Paint()..color = FoxLandscapeColors.faceInk;
    final cheeks = Paint()..color = FoxLandscapeColors.cheeks;
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..drawOval(
          Rect.fromCenter(
            center: c + Offset(side * r * 0.32, -r * 0.1),
            width: r * 0.2,
            height: r * 0.25,
          ),
          ink,
        )
        ..drawOval(
          Rect.fromCenter(
            center: c + Offset(side * r * 0.55, r * 0.2),
            width: r * 0.3,
            height: r * 0.18,
          ),
          cheeks,
        );
    }
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - r * 0.18, c.dy + r * 0.22)
        ..quadraticBezierTo(
          c.dx,
          c.dy + r * 0.42,
          c.dx + r * 0.18,
          c.dy + r * 0.22,
        ),
      Paint()
        ..color = FoxLandscapeColors.faceInk
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, r * 0.065)
        ..strokeCap = StrokeCap.round,
    );
  }

  /// The scene, once at each of [starts] (side by side), layer by layer:
  /// a copy never covers its neighbour's meadow where they join.
  void _paintScene(
    Canvas canvas,
    _Scene scene,
    double bottom,
    List<double> starts,
  ) {
    Path tiled(List<(double, double)> hill) {
      final one = _curve(hill, bottom);
      final path = Path();
      for (final x in starts) {
        path.addPath(one, Offset(x, 0));
      }
      return path;
    }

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

  /// A hill: a start point, then quadratic curves (control, end), closed
  /// down to the scene's [bottom] so nothing shows below it. Each hill
  /// starts and ends at the same height, 1 unit past the scene's sides, so
  /// copies side by side join without a seam.
  static Path _curve(List<(double, double)> points, double bottom) {
    final path = Path()..moveTo(points.first.$1, points.first.$2);
    for (var i = 1; i + 1 < points.length; i += 2) {
      final (cx, cy) = points[i];
      final (x, y) = points[i + 1];
      path.quadraticBezierTo(cx, cy, x, y);
    }
    return path
      ..lineTo(points.last.$1, bottom)
      ..lineTo(points.first.$1, bottom)
      ..close();
  }

  @override
  bool shouldRepaint(LandscapePainter oldDelegate) =>
      oldDelegate.palette != palette;
}

/// The shapes of one scene, in its own coordinates.
typedef _Scene = ({
  List<(double, double)> far,
  List<(double, double, double)> snowCaps,
  List<(double, double)> mid,
  List<(double, double)> meadow,
  List<(double, double, double)> flowers,
});

/// 800 × 450, for landscape areas (the sketch's wide scenes).
const _Scene _wide = (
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
const _Scene _tall = (
  far: [(-1, 400), (110, 240), (200, 380), (290, 230), (361, 400)],
  snowCaps: [(105, 330, 22)],
  mid: [(-1, 450), (70, 400), (160, 420), (230, 436), (361, 450)],
  meadow: [
    (-1, 640), (-1, 575), (-1, 505), (90, 480), (190, 500), //
    (290, 520), (361, 505), (361, 570), (361, 640),
  ],
  flowers: [(50, 560, 3.5), (170, 590, 3), (300, 560, 3.5)],
);

/// The sky's clouds: centre as shares of the area (left, away from the
/// sun), and a size in sky units.
const _clouds = [(0.16, 0.2, 1.0), (0.48, 0.12, 0.8)];

/// Stars (centre as shares of the area, radius in sky units) and the
/// four-pointed sparkles, all left of the moon.
const _stars = [
  (0.08, 0.1, 2.5), (0.24, 0.24, 2.0), (0.38, 0.07, 3.0), (0.56, 0.2, 2.0), //
  (0.66, 0.06, 2.5), (0.14, 0.36, 1.8), (0.46, 0.33, 1.8),
];
const _sparkles = [(0.3, 0.16), (0.62, 0.38)];
