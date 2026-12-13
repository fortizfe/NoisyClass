/// Where the countdown is (plan 012, HU-01 and HU-03).
enum CountdownStatus {
  /// Not started (or reset): the full duration, waiting.
  stopped,

  /// Counting down.
  running,

  /// Frozen at what was left.
  paused,

  /// Reached 00:00 less than `Countdown.endingSeconds` ago: the red pulse
  /// (HU-03).
  ending,

  /// Reached 00:00 and the pulse is over: the spent ribbon.
  finished;

  /// Ending or finished: the time is up (Start runs from the full
  /// duration; the control offers Apply without changes).
  bool get isOver => this == ending || this == finished;
}
