import 'dart:math' as math;

import 'rig_point.dart';

/// A pet's head in its rig: the centre of its skull, its radius, and how
/// far it turns towards its near side (`yaw`) and nods its snout down
/// (`pitch`), in radians.
typedef RigHead = ({RigPoint c, double r, double yaw, double pitch});

/// Points of the head, given in its own frame in units of its radius: u
/// forward (the snout), v down, w its near side.
extension RigHeadPoints on RigHead {
  /// [local] in the pet's frame.
  RigPoint point(RigPoint local) => c + direction(local).scaled(r);

  /// [local] turned with the head, not moved nor scaled.
  RigPoint direction(RigPoint local) {
    final (lu, lv, lw) = local;
    final cp = math.cos(pitch);
    final sp = math.sin(pitch);
    final u = lu * cp - lv * sp;
    final v = lu * sp + lv * cp;
    final cy = math.cos(yaw);
    final sy = math.sin(yaw);
    return (u * cy - lw * sy, v, u * sy + lw * cy);
  }

  RigHead lerpTo(RigHead o, double t) => (
    c: c.lerpTo(o.c, t),
    r: r + (o.r - r) * t,
    yaw: yaw + (o.yaw - yaw) * t,
    pitch: pitch + (o.pitch - pitch) * t,
  );
}
