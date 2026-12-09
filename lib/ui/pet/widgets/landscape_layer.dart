/// The layers of the fox's landscape (plan 002, HU-04), bottom to top:
/// each repaints on its own, so a still layer is never redrawn.
enum LandscapeLayer {
  /// The sky's gradient, the stars and the drifting clouds.
  sky,

  /// The mountains, the hills and the meadow: they only change with the
  /// night.
  hills,

  /// The sun (or the moon) and its face, always whole, on top.
  orb,
}
