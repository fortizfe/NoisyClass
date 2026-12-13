/// A point (or a direction) of a pet's rig, in the pet's own frame: x
/// forward in cell pixels, y down, z its near side (towards the viewer
/// while it faces right). The rig, a few spheres and tapered capsules
/// turned and projected, draws the pets made with it in a coherent side
/// view (the Little fox of plan 014 and the Little bunny of plan 015).
typedef RigPoint = (double, double, double);

/// Sums and blends of [RigPoint]s.
extension RigPointMath on RigPoint {
  RigPoint operator +(RigPoint o) => ($1 + o.$1, $2 + o.$2, $3 + o.$3);

  RigPoint scaled(double k) => ($1 * k, $2 * k, $3 * k);

  /// This point at 0, [o] at 1.
  RigPoint lerpTo(RigPoint o, double t) =>
      ($1 + (o.$1 - $1) * t, $2 + (o.$2 - $2) * t, $3 + (o.$3 - $3) * t);
}
