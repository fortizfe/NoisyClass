/// What the fox of the "Little fox" theme is doing (HU-13).
enum FoxActivity {
  /// Walking from side to side: happy, listening, no alert.
  walking,

  /// Doing a trick (`FoxTrick`), standing where it was.
  trick,

  /// Sitting and crying: an alert fired and the level is still over the
  /// threshold.
  sad,

  /// Sitting asleep: the app is not listening.
  sleeping,
}
