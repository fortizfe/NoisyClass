import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_details.dart';

/// The colours of one look of a pet's landscape: the fox's mountains (plan
/// 002, HU-03), the bunny's meadow (plan 003, HU-02) or the elephant's
/// savanna (plan 004, HU-03), day or night, or a
/// blend of both ([lerp]). Compared by identity: the palettes are `const`,
/// and [lerp] returns them as they are at 0 and 1.
@immutable
class LandscapePalette {
  const new({
    required this.skyTop,
    required this.skyBottom,
    required this.orb,
    required this.glow,
    required this.cloud,
    required this.far,
    required this.snow,
    required this.mid,
    required this.meadow,
    required this.flower,
    required this.flowerCentre,
    required this.stars,
    this.details,
  });

  /// [a] at 0, [b] at 1, every colour (and the stars) in between.
  // A static `lerp`, like Color.lerp and the rest of Flutter's.
  // ignore: prefer_constructors_over_static_methods
  static LandscapePalette lerp(
    LandscapePalette a,
    LandscapePalette b,
    double t,
  ) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return LandscapePalette(
      skyTop: mix(a.skyTop, b.skyTop),
      skyBottom: mix(a.skyBottom, b.skyBottom),
      orb: mix(a.orb, b.orb),
      glow: mix(a.glow, b.glow),
      cloud: mix(a.cloud, b.cloud),
      far: mix(a.far, b.far),
      snow: mix(a.snow, b.snow),
      mid: mix(a.mid, b.mid),
      meadow: mix(a.meadow, b.meadow),
      flower: mix(a.flower, b.flower),
      flowerCentre: mix(a.flowerCentre, b.flowerCentre),
      stars: lerpDouble(a.stars, b.stars, t)!,
      details: switch ((a.details, b.details)) {
        (final x?, final y?) => x.lerpTo(y, t),
        _ => null,
      },
    );
  }

  /// The sky's gradient, top to bottom.
  final Color skyTop;
  final Color skyBottom;

  /// The sun (day) or the moon (night), and its soft glow.
  final Color orb;
  final Color glow;

  final Color cloud;

  /// The far mountains (or hills) and the mountains' snow caps.
  final Color far;
  final Color snow;

  /// The hills in the middle.
  final Color mid;

  /// The ground the fox walks on, and its little flowers.
  final Color meadow;
  final Color flower;
  final Color flowerCentre;

  /// How much the stars show: 0 by day, 1 at night.
  final double stars;

  /// What only this landscape has: the bunny's carrots and burrow, the
  /// elephant's acacias and waterhole; none for the fox's mountains.
  final LandscapeDetails? details;
}
