import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';

/// The hills of one pet's landscape, under the sky every pet shares: the
/// fox's mountains (plan 002, HU-03), the bunny's meadow (plan 003, HU-02),
/// the elephant's savanna (plan 004, HU-03) or the panda's bamboo forest
/// (plan 008, HU-02). Drawn in the scene's own
/// coordinates (`LandscapeLayout`: 800 × 450 wide, 360 × 640 tall), already
/// scaled by the painter.
abstract class LandscapeScenery {
  const new();

  /// The scene in [palette], once at each of [starts] (side by side), layer
  /// by layer so a copy never covers its neighbour where they join; the
  /// [wide] one or the tall one, down to [bottom].
  void paint(
    Canvas canvas,
    LandscapePalette palette, {
    required bool wide,
    required double bottom,
    required List<double> starts,
  });

  /// A hill: a start point, then quadratic curves (control, end), closed
  /// down to the scene's [bottom] so nothing shows below it. Each hill
  /// starts and ends at the same height, 1 unit past the scene's sides, so
  /// copies side by side join without a seam.
  static Path hill(List<(double, double)> points, double bottom) {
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

  /// [hill] once at each of [starts].
  static Path tiled(
    List<(double, double)> points,
    double bottom,
    List<double> starts,
  ) {
    final one = hill(points, bottom);
    final path = Path();
    for (final x in starts) {
      path.addPath(one, Offset(x, 0));
    }
    return path;
  }
}
