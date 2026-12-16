/// The layers of a pet's landscape (plan 002, HU-04), bottom to top:
/// each repaints on its own, so a still layer is never redrawn.
enum LandscapeLayer {
  /// The sky's gradient, the stars and the drifting clouds.
  sky,

  /// The pet's hills (mountains or meadow): they only change with the
  /// night.
  hills,

  /// Plan 019, HU-02: the falling snow, over the hills, only in the
  /// landscapes with a snowfall.
  snow,

  /// The sun (or the moon) and its face, always whole, on top.
  orb,
}
