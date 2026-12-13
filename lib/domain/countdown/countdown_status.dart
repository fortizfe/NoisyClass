/// Where the countdown is (plan 012, HU-01).
enum CountdownStatus {
  /// Not started (or reset): the full duration, waiting.
  stopped,

  /// Counting down.
  running,

  /// Frozen at what was left.
  paused,

  /// Reached 00:00.
  finished,
}
