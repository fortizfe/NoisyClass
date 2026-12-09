import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/fox/fox_sky.dart';
import 'package:noisyclass/domain/fox/landscape_layout.dart';
import 'package:noisyclass/domain/fox/sky_mood.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/fox/widgets/landscape_layer.dart';

/// The mountain landscape of the "Little fox" theme (plan 002, HU-03), as
/// in the approved sketch: a soft sky, a sun (or moon) with a little face,
/// round pastel mountains with snow, hills and the meadow the fox walks on.
///
/// Drawn in the scene's own coordinates ([LandscapeLayout]: a wide scene,
/// or a tall one for portrait areas) and scaled without deforming; the sun
/// in the area's coordinates and on top, so it is always whole.
///
/// Plan 002, HU-04: with a [sky], the clouds drift, the sun (or moon)
/// changes face, and the night comes while the fox sleeps; `repaint` says
/// when. Each of the [layers] can be its own painter, so the hills are not
/// redrawn with every cloud.
class LandscapePainter extends CustomPainter {
  const new({
    required this.palette,
    this.sky,
    this.layers = const {...LandscapeLayer.values},
    super.repaint,
  });

  /// The theme's look: day (light theme) or night (dark theme).
  final LandscapePalette palette;

  /// The living sky; none: a smiling, still sky in [palette].
  final FoxSky? sky;

  final Set<LandscapeLayer> layers;

  /// [palette], or on its way to night while the fox sleeps (in the
  /// light theme, up to [FoxLandscapeColors.sleepNight]).
  LandscapePalette get _palette {
    final night = sky?.night ?? 0;
    return night <= 0
        ? palette
        : LandscapePalette.lerp(
            palette,
            FoxLandscapeColors.night,
            Curves.easeInOut.transform(night) * FoxLandscapeColors.sleepNight,
          );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final palette = _palette;
    final layout = LandscapeLayout.of(size.width, size.height);
    final area = Offset.zero & size;

    if (layers.contains(LandscapeLayer.sky)) {
      _paintSky(canvas, size, palette);
    }
    if (layers.contains(LandscapeLayer.hills)) {
      final scene = layout.wide ? _wide : _tall;
      canvas
        ..save()
        ..clipRect(area)
        ..translate(layout.dx, 0)
        ..scale(layout.scale);
      _paintScene(canvas, palette, scene, layout.sceneHeight, [
        for (var i = 0; i < layout.tiles; i++) i * layout.sceneWidth,
      ]);
      canvas.restore();
    }
    // Last, in the area's coordinates: always whole, never behind a
    // mountain however the scene is cut.
    if (layers.contains(LandscapeLayer.orb)) {
      _paintSun(canvas, palette, layout);
    }
  }

  void _paintSky(Canvas canvas, Size size, LandscapePalette palette) {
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
    _paintStars(canvas, size, palette);
    _paintClouds(canvas, size, palette);
  }

  void _paintStars(Canvas canvas, Size size, LandscapePalette palette) {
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

  void _paintClouds(Canvas canvas, Size size, LandscapePalette palette) {
    final unit = _unit(size);
    final cloud = Paint()..color = palette.cloud;
    final shift = sky?.cloudShift ?? 0;
    for (final (fx, fy, scale) in _clouds) {
      final s = scale * unit;
      // Drifting right; out on one side, back in on the other, unseen:
      // one trip is the width plus the cloud's own on each side.
      final half = 50 * s;
      final trip = size.width + 2 * half;
      final x = (fx * size.width + half + shift * trip) % trip - half;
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

  /// The sun (or moon) and its face: a blend of the faces of the [sky]'s
  /// moods, so a change is a soft morph, never a jump.
  void _paintSun(
    Canvas canvas,
    LandscapePalette palette,
    LandscapeLayout layout,
  ) {
    final r = layout.sunRadius;
    final c = Offset(layout.sunX, layout.sunY);
    final sky = this.sky;
    final happy = sky?.weight(SkyMood.happy) ?? 1;
    final sad = sky?.weight(SkyMood.sad) ?? 0;
    final asleep = sky?.weight(SkyMood.asleep) ?? 0;
    canvas
      ..drawCircle(
        c,
        r * LandscapeLayout.glowFactor,
        Paint()..color = palette.glow,
      )
      ..drawCircle(c, r, Paint()..color = palette.orb);
    final ink = Paint()..color = FoxLandscapeColors.faceInk;
    final line = Paint()
      ..color = FoxLandscapeColors.faceInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, r * 0.065)
      ..strokeCap = StrokeCap.round;
    Paint faded(double alpha) => Paint()
      ..color = line.color.withValues(alpha: line.color.a * alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = line.strokeWidth
      ..strokeCap = StrokeCap.round;
    final cheeks = Paint()..color = FoxLandscapeColors.cheeks;
    final open = 1 - asleep;
    for (final side in const [-1.0, 1.0]) {
      final eye = c + Offset(side * r * 0.32, -r * 0.1);
      if (open > 0) {
        canvas.drawOval(
          Rect.fromCenter(center: eye, width: r * 0.2, height: r * 0.25 * open),
          ink,
        );
      }
      if (asleep > 0) {
        // Closed eyes: little arcs.
        canvas.drawPath(
          Path()
            ..moveTo(eye.dx - r * 0.11, eye.dy)
            ..quadraticBezierTo(
              eye.dx,
              eye.dy + r * 0.12,
              eye.dx + r * 0.11,
              eye.dy,
            ),
          faded(asleep),
        );
      }
      if (sad > 0) {
        // Brows down at the sides: a sad look.
        canvas.drawLine(
          c + Offset(side * r * 0.44, -r * 0.3),
          c + Offset(side * r * 0.2, -r * 0.4),
          faded(sad),
        );
      }
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(side * r * 0.55, r * 0.2),
          width: r * 0.3,
          height: r * 0.18,
        ),
        cheeks,
      );
    }
    // The mouth: a smile, a frown, a small sleepy smile, and every blend.
    final halfWidth = r * (0.18 * happy + 0.18 * sad + 0.1 * asleep);
    final ends = c.dy + r * (0.22 * happy + 0.36 * sad + 0.26 * asleep);
    final middle = c.dy + r * (0.42 * happy + 0.18 * sad + 0.36 * asleep);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - halfWidth, ends)
        ..quadraticBezierTo(c.dx, middle, c.dx + halfWidth, ends),
      line,
    );
  }

  /// The scene, once at each of [starts] (side by side), layer by layer:
  /// a copy never covers its neighbour's meadow where they join.
  void _paintScene(
    Canvas canvas,
    LandscapePalette palette,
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
      oldDelegate.palette != palette ||
      oldDelegate.sky != sky ||
      !setEquals(oldDelegate.layers, layers);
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
