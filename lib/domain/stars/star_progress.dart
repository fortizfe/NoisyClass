import 'dart:math' as math;

/// Stars earned by calm time (plan 005, HU-01): one for each full interval
/// of listening without an alert.
///
/// Pure state machine with no timers, like the alert's detector: every
/// level sample brings its own instant, in seconds of any monotonic clock,
/// so tests need no real waiting.
///
/// - The time between two samples is calm time, at most [maxStepSeconds]:
///   a longer gap (app hidden, timers held back) never earns stars all at
///   once.
/// - [pause] (microphone off or lost) keeps the progress; the next sample
///   only restarts the clock.
/// - [breakCalm] (an alert, or one that would have fired) puts the progress
///   back to 0 and keeps the stars.
class StarProgress {
  /// Five minutes of calm per star unless the settings say otherwise.
  static const double defaultIntervalSeconds = 300;

  /// The most time one sample can add: samples come ~10 times a second.
  static const double maxStepSeconds = 1;

  /// Absorbs rounding in sums of sample instants (10 × 0.1 ≠ 1.0).
  static const double _tolerance = 1e-9;

  int _stars = 0;
  double _elapsed = 0;
  double? _lastAt;

  /// Stars earned since the start or the last [reset].
  int get stars => _stars;

  /// Calm seconds towards the next star.
  double get elapsedSeconds => _elapsed;

  /// The share of [intervalSeconds] already done, 0–1.
  double fraction(double intervalSeconds) =>
      (_elapsed / intervalSeconds).clamp(0, 1).toDouble();

  /// A sample at [now] (s). Returns the stars it earns: 0 or 1.
  int tick(double now, {required double intervalSeconds}) {
    final last = _lastAt;
    _lastAt = now;
    if (last == null) return 0;
    _elapsed += (now - last).clamp(0, maxStepSeconds);
    if (_elapsed < intervalSeconds - _tolerance) return 0;
    _stars++;
    _elapsed = math.max(0, _elapsed - intervalSeconds);
    // A shorter interval than the time already done: one star, not several.
    if (_elapsed >= intervalSeconds - _tolerance) _elapsed = 0;
    return 1;
  }

  /// Not listening: the time until the next sample does not count.
  void pause() => _lastAt = null;

  /// The calm is broken: the progress back to 0, the stars stay.
  void breakCalm() => _elapsed = 0;

  /// Stars and progress back to 0.
  void reset() {
    _stars = 0;
    _elapsed = 0;
  }
}
