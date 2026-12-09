import 'dart:math' as math;

/// Height of the fox in an area of [areaWidth] × [areaHeight] (plan 002,
/// HU-02): [share] of the area's height, never under [minHeight], and never
/// so big that it leaves the area — neither its highest jump ([maxLift],
/// a share of its height) nor its width ([aspectRatio] = width / height).
/// The area wins over the minimum.
double petHeight({
  required double areaWidth,
  required double areaHeight,
  required double share,
  required double minHeight,
  required double aspectRatio,
  required double maxLift,
}) {
  final wanted = math.max(areaHeight * share, minHeight);
  final fits = math.min(areaHeight / (1 + maxLift), areaWidth / aspectRatio);
  return math.max(0, math.min(wanted, fits));
}
