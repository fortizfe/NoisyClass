/// A point (or a direction) of the Little fox's rig, in its own frame: x
/// forward in cell pixels, y down, z its near side (towards the viewer
/// while it faces right).
typedef FoxPoint = (double, double, double);

/// Sums and blends of [FoxPoint]s.
extension FoxPointMath on FoxPoint {
  FoxPoint operator +(FoxPoint o) => ($1 + o.$1, $2 + o.$2, $3 + o.$3);

  FoxPoint scaled(double k) => ($1 * k, $2 * k, $3 * k);

  /// This point at 0, [o] at 1.
  FoxPoint lerpTo(FoxPoint o, double t) =>
      ($1 + (o.$1 - $1) * t, $2 + (o.$2 - $2) * t, $3 + (o.$3 - $3) * t);
}
