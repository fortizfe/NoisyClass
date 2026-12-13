import 'dart:math' as math;

import 'fox_sheet_point.dart';

/// The Little fox's head: the centre of its skull, its radius, and how far
/// it turns towards its near side (`yaw`) and nods its snout down
/// (`pitch`), in radians.
typedef FoxSheetHead = ({FoxPoint c, double r, double yaw, double pitch});

/// Points of the head, given in its own frame in units of its radius: u
/// forward (the snout), v down, w its near side.
extension FoxSheetHeadPoints on FoxSheetHead {
  /// [local] in the fox's frame.
  FoxPoint point(FoxPoint local) => c + direction(local).scaled(r);

  /// [local] turned with the head, not moved nor scaled.
  FoxPoint direction(FoxPoint local) {
    final (lu, lv, lw) = local;
    final cp = math.cos(pitch);
    final sp = math.sin(pitch);
    final u = lu * cp - lv * sp;
    final v = lu * sp + lv * cp;
    final cy = math.cos(yaw);
    final sy = math.sin(yaw);
    return (u * cy - lw * sy, v, u * sy + lw * cy);
  }

  FoxSheetHead lerpTo(FoxSheetHead o, double t) => (
    c: c.lerpTo(o.c, t),
    r: r + (o.r - r) * t,
    yaw: yaw + (o.yaw - yaw) * t,
    pitch: pitch + (o.pitch - pitch) * t,
  );
}
