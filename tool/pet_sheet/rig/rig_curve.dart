import 'rig_point.dart';

/// A cubic Bézier through four [RigPoint]s (a tail's or a trunk's spine).
extension RigCurve on List<RigPoint> {
  /// The point at [t], from the first point (0) to the last (1).
  RigPoint bezier(double t) {
    final m = 1 - t;
    return this[0].scaled(m * m * m) +
        this[1].scaled(3 * m * m * t) +
        this[2].scaled(3 * m * t * t) +
        this[3].scaled(t * t * t);
  }
}
