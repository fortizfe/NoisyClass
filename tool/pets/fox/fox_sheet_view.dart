import 'dart:math' as math;
import 'dart:ui';

import 'fox_sheet_point.dart';

/// A sphere swept from `a` (radius `ra`) to `b` (radius `rb`): a tapered
/// capsule, or a ball when both ends are the same.
typedef FoxSheetShape = (FoxPoint a, double ra, FoxPoint b, double rb);

/// The Little fox seen turned [yaw] radians round the middle of the cell
/// (0 facing right, π/2 facing the viewer), projected straight onto the
/// cell: a ball is a circle and a capsule the outline round its two end
/// circles, so every view of the rig is drawn exactly, never squashed.
class FoxSheetView {
  new(this.yaw);

  /// The axis it turns round: the middle of the 312 px cell.
  static const double middle = 156;

  final double yaw;

  late final double _cos = math.cos(yaw);
  late final double _sin = math.sin(yaw);

  /// Where [q] falls in the cell.
  Offset project(FoxPoint q) =>
      Offset(middle + (q.$1 - middle) * _cos - q.$3 * _sin, q.$2);

  /// How near the viewer [q] is (larger is nearer).
  double depth(FoxPoint q) => (q.$1 - middle) * _sin + q.$3 * _cos;

  /// How much the direction [d] points at the viewer (1 straight at them).
  double facing(FoxPoint d) => d.$1 * _sin + d.$3 * _cos;

  /// The union of [shapes], all wound the same way, so that it fills (and
  /// clips) as one shape.
  Path path(Iterable<FoxSheetShape> shapes) {
    final path = Path();
    for (final (a, ra, b, rb) in shapes) {
      _hull(path, project(a), ra, project(b), rb);
    }
    return path;
  }

  static void _hull(Path path, Offset a, double ra, Offset b, double rb) {
    final d = (b - a).distance;
    if (d <= (ra - rb).abs() + 0.01) {
      final (c, r) = ra >= rb ? (a, ra) : (b, rb);
      path.addOval(Rect.fromCircle(center: c, radius: r));
      return;
    }
    final g = (b - a).direction;
    final k = math.acos((ra - rb) / d);
    path
      ..moveTo(a.dx + ra * math.cos(g + k), a.dy + ra * math.sin(g + k))
      ..arcTo(
        Rect.fromCircle(center: a, radius: ra),
        g + k,
        2 * math.pi - 2 * k,
        false,
      )
      ..arcTo(Rect.fromCircle(center: b, radius: rb), g - k, 2 * k, false)
      ..close();
  }
}
