import 'dart:math' as math;

/// Where the mountain landscape of the "Little fox" theme (plan 002,
/// HU-03) goes in a play area of `width` × `height`.
///
/// The scene is drawn in its own coordinates ([sceneWidth] ×
/// [sceneHeight]: a wide one, or a tall one for portrait areas) and scaled
/// by one factor ([scale], never deformed) until it covers the area, centred
/// across and standing on the bottom edge ([dx], [dy]), so the meadow where
/// the fox walks is always in view and only the sides or the sky are cut.
///
/// The sun (or the moon at night) is placed in the area's own coordinates,
/// not the scene's, so it is always whole: top right, its glow included.
class LandscapeLayout {
  const new _({
    required this.wide,
    required this.scale,
    required this.dx,
    required this.dy,
    required this.sunX,
    required this.sunY,
    required this.sunRadius,
  });

  factory of(double width, double height) {
    final wide = width >= height;
    final sceneWidth = wide ? wideWidth : tallWidth;
    final sceneHeight = wide ? wideHeight : tallHeight;
    if (width <= 0 || height <= 0) {
      return LandscapeLayout._(
        wide: wide,
        scale: 0,
        dx: 0,
        dy: 0,
        sunX: 0,
        sunY: 0,
        sunRadius: 0,
      );
    }
    final scale = math.max(width / sceneWidth, height / sceneHeight);
    final shorter = math.min(width, height);
    final radius = math.min(shorter * sunShare, maxSunRadius);
    final margin = shorter * sunMarginShare;
    final reach = radius * glowFactor;
    return LandscapeLayout._(
      wide: wide,
      scale: scale,
      dx: (width - sceneWidth * scale) / 2,
      dy: height - sceneHeight * scale,
      sunX: width - margin - reach,
      sunY: margin + reach,
      sunRadius: radius,
    );
  }

  /// The wide scene's own size (landscape areas).
  static const double wideWidth = 800;
  static const double wideHeight = 450;

  /// The tall scene's own size (portrait areas).
  static const double tallWidth = 360;
  static const double tallHeight = 640;

  /// Sun radius as a share of the area's shorter side…
  static const double sunShare = 0.09;

  /// …never bigger than this (a 4K board).
  static const double maxSunRadius = 110;

  /// Gap from the top and right edges, as a share of the shorter side.
  static const double sunMarginShare = 0.06;

  /// The soft glow around the sun, as a multiple of its radius.
  static const double glowFactor = 1.3;

  /// The wide scene ([wideWidth] × [wideHeight]) or the tall one.
  final bool wide;

  double get sceneWidth => wide ? wideWidth : tallWidth;
  double get sceneHeight => wide ? wideHeight : tallHeight;

  /// From the scene's coordinates to the area's: scale, then shift.
  final double scale;
  final double dx;
  final double dy;

  /// Centre and radius of the sun (or moon), in the area's coordinates.
  final double sunX;
  final double sunY;
  final double sunRadius;
}
