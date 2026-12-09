import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// The colours of one look of the fox's mountain landscape (plan 002,
/// HU-03): day or night, or a blend of both ([lerp]).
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
    required this.starColor,
    required this.stars,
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
      starColor: mix(a.starColor, b.starColor),
      stars: lerpDouble(a.stars, b.stars, t)!,
    );
  }

  /// The sky's gradient, top to bottom.
  final Color skyTop;
  final Color skyBottom;

  /// The sun (day) or the moon (night), and its soft glow.
  final Color orb;
  final Color glow;

  final Color cloud;

  /// The far mountains and their snow caps.
  final Color far;
  final Color snow;

  /// The hills in the middle.
  final Color mid;

  /// The ground the fox walks on, and its little flowers.
  final Color meadow;
  final Color flower;
  final Color flowerCentre;

  /// The stars and how much they show (0 by day, 1 at night).
  final Color starColor;
  final double stars;

  @override
  bool operator ==(Object other) =>
      other is LandscapePalette &&
      other.skyTop == skyTop &&
      other.skyBottom == skyBottom &&
      other.orb == orb &&
      other.glow == glow &&
      other.cloud == cloud &&
      other.far == far &&
      other.snow == snow &&
      other.mid == mid &&
      other.meadow == meadow &&
      other.flower == flower &&
      other.flowerCentre == flowerCentre &&
      other.starColor == starColor &&
      other.stars == stars;

  @override
  int get hashCode => Object.hash(
    skyTop,
    skyBottom,
    orb,
    glow,
    cloud,
    far,
    snow,
    mid,
    meadow,
    flower,
    flowerCentre,
    starColor,
    stars,
  );
}
