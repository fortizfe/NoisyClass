import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/landscape_layout.dart';
import 'package:noisyclass/domain/pet/pet_sky.dart';
import 'package:noisyclass/domain/pet/sky_mood.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';

/// The landscape of a pet theme: a soft sky, a sun (or moon) with a little
/// face, and the pet's own hills ([PetLandscape.scenery]: the fox's
/// mountains, plan 002 HU-03; the bunny's meadow, plan 003 HU-02).
///
/// The hills are drawn in the scene's own coordinates ([LandscapeLayout]: a
/// wide scene, or a tall one for portrait areas) and scaled without
/// deforming; the sun in the area's coordinates and on top, so it is
/// always whole.
///
/// Plan 002, HU-04: with a [sky], the clouds drift, the sun (or moon)
/// changes face, and the night comes while the pet sleeps; `repaint` says
/// when. Each of the [layers] can be its own painter, so the hills are not
/// redrawn with every cloud. Plan 019, HU-02: where it snows
/// ([PetLandscape.snowfall]), the snow falls in its own layer, over the
/// hills and under the sun.
class LandscapePainter extends CustomPainter {
  const new({
    required this.landscape,
    this.night = 0,
    this.sky,
    this.layers = const {...LandscapeLayer.values},
    super.repaint,
  });

  /// The pet's hills and its palettes.
  final PetLandscape landscape;

  /// The theme's look: 0 is [landscape]'s day (light theme), 1 its night
  /// (dark theme), in between on the way.
  final double night;

  /// [landscape]'s palette at [night]: always one of its own, so its
  /// scenery has every colour it needs.
  LandscapePalette get palette => landscape.palette(night);

  /// The living sky; none: a smiling, still sky in [palette].
  final PetSky? sky;

  final Set<LandscapeLayer> layers;

  /// [palette], or on its way to night while the pet sleeps (in the
  /// light theme, up to [FoxLandscapeColors.sleepNight]).
  LandscapePalette get _palette {
    final asleep = sky?.night ?? 0;
    return asleep <= 0
        ? palette
        : LandscapePalette.lerp(
            palette,
            landscape.night,
            MotionTokens.skyNightCurve.transform(asleep) *
                FoxLandscapeColors.sleepNight,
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
      canvas
        ..save()
        ..clipRect(area)
        ..translate(layout.dx, 0)
        ..scale(layout.scale);
      landscape.scenery.paint(
        canvas,
        palette,
        wide: layout.wide,
        bottom: layout.sceneHeight,
        starts: [for (var i = 0; i < layout.tiles; i++) i * layout.sceneWidth],
      );
      canvas.restore();
    }
    // Plan 019, HU-02: in the area's coordinates, like the clouds, so the
    // flakes are never scaled or cut with the scene.
    final snowfall = landscape.snowfall;
    if (snowfall != null && layers.contains(LandscapeLayer.snow)) {
      snowfall.paint(canvas, size, palette.snow, sky?.snowShift ?? 0);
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
    Paint stroke([double alpha = 1]) => Paint()
      ..color = FoxLandscapeColors.faceInk.withValues(
        alpha: FoxLandscapeColors.faceInk.a * alpha,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, r * 0.065)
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
          stroke(asleep),
        );
      }
      if (sad > 0) {
        // Brows down at the sides: a sad look.
        canvas.drawLine(
          c + Offset(side * r * 0.44, -r * 0.3),
          c + Offset(side * r * 0.2, -r * 0.4),
          stroke(sad),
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
      stroke(),
    );
  }

  @override
  bool shouldRepaint(LandscapePainter oldDelegate) =>
      oldDelegate.landscape != landscape ||
      oldDelegate.night != night ||
      oldDelegate.sky != sky ||
      !setEquals(oldDelegate.layers, layers);
}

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
