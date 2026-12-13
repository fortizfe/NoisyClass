import 'dart:math' as math;

import 'package:noisyclass/domain/countdown/countdown_phase.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/domain/models/app_settings.dart';

/// The countdown (plan 012, HU-01): stopped, running, paused, ending (the
/// red pulse of HU-03) or finished, and the time left.
///
/// Pure state machine with no timers, like `StarProgress`: every call
/// brings its own instant, in seconds of any clock, so tests need no real
/// waiting. Running, it keeps the instant it ends at, not the one it
/// started at: the time left comes from the clock, never from counting
/// ticks (app in the background, delayed timers), and the exact end is
/// known: the pulse lasts [endingSeconds] from it, so coming back from the
/// background already tells pulse from spent (HU-03).
///
/// The duration is always within [AppSettings.minCountdownSeconds]–
/// [AppSettings.maxCountdownSeconds] (1:00–99:59; plan 012, HU-02).
class Countdown {
  new({required int durationSeconds})
    : _durationSeconds = _clamped(durationSeconds);

  /// The ribbon is always this many equal segments.
  static const int segments = 10;

  /// How long the red pulse lasts after 00:00 (HU-03).
  static const int endingSeconds = 15;

  int _durationSeconds;

  /// The full duration, in seconds.
  int get durationSeconds => _durationSeconds;

  CountdownStatus _status = CountdownStatus.stopped;
  double _endsAt = 0;
  double _remainingAtPause = 0;

  CountdownStatus get status => _status;

  /// Stopped, ending or finished: runs from the full duration. Paused: runs
  /// from what was left. Ignored while running.
  void start(double now) {
    final remaining = switch (_status) {
      CountdownStatus.running => null,
      CountdownStatus.paused => _remainingAtPause,
      CountdownStatus.stopped ||
      CountdownStatus.ending ||
      CountdownStatus.finished => durationSeconds.toDouble(),
    };
    if (remaining == null) return;
    _endsAt = now + remaining;
    _status = CountdownStatus.running;
  }

  /// Running: paused, keeping what is left. Ignored otherwise.
  void pause(double now) {
    if (_status != CountdownStatus.running) return;
    _remainingAtPause = remainingSeconds(now);
    _status = CountdownStatus.paused;
  }

  /// Any state: stopped, with the full duration.
  void reset() => _status = CountdownStatus.stopped;

  /// Stopped, paused, ending or finished: stopped and full with [seconds]
  /// (new or the same), clamped to 1:00–99:59. Ignored while running. True
  /// when applied.
  bool applyDuration(int seconds) {
    if (_status == CountdownStatus.running) return false;
    _durationSeconds = _clamped(seconds);
    reset();
    return true;
  }

  static int _clamped(int seconds) => seconds.clamp(
    AppSettings.minCountdownSeconds,
    AppSettings.maxCountdownSeconds,
  );

  /// Running and out of time: ending, or finished if [endingSeconds] have
  /// already passed since the end (back from the background). Ending and
  /// [endingSeconds] past the end: finished. A clock that goes back never
  /// takes it out of ending. True when the status changed.
  bool update(double now) {
    final out = switch (_status) {
      CountdownStatus.running => remainingSeconds(now) <= 0,
      CountdownStatus.ending => true,
      CountdownStatus.stopped ||
      CountdownStatus.paused ||
      CountdownStatus.finished => false,
    };
    if (!out) return false;
    final next = now >= _endsAt + endingSeconds
        ? CountdownStatus.finished
        : CountdownStatus.ending;
    if (next == _status) return false;
    _status = next;
    return true;
  }

  /// Seconds left at [now], 0 to the duration (never more, even if the
  /// clock goes back).
  double remainingSeconds(double now) => switch (_status) {
    CountdownStatus.stopped => durationSeconds.toDouble(),
    CountdownStatus.paused => _remainingAtPause,
    CountdownStatus.ending || CountdownStatus.finished => 0,
    CountdownStatus.running =>
      (_endsAt - now).clamp(0, durationSeconds).toDouble(),
  };

  /// The share of the duration left at [now], 0–1.
  double remainingFraction(double now) =>
      remainingSeconds(now) / durationSeconds;

  /// What the clock shows: whole seconds rounded up (10:00 at the start,
  /// 00:00 only at the end).
  static int wholeSeconds(double remaining) => math.max(0, remaining.ceil());

  /// "mm:ss", two digits each: 605 → "10:05", 59 → "00:59".
  static String clockText(int wholeSeconds) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(wholeSeconds ~/ 60)}:${two(wholeSeconds % 60)}';
  }

  /// The phase for [wholeSeconds] shown out of [duration], in integers so
  /// the edges are exact: finished → spent; ending → last (the red pulse);
  /// more than half → plenty; more than a fifth → half; else last.
  static CountdownPhase phaseOf(
    int wholeSeconds,
    int duration,
    CountdownStatus status,
  ) {
    if (status == CountdownStatus.finished) return CountdownPhase.spent;
    if (status == CountdownStatus.ending) return CountdownPhase.last;
    if (2 * wholeSeconds > duration) return CountdownPhase.plenty;
    if (5 * wholeSeconds > duration) return CountdownPhase.half;
    return CountdownPhase.last;
  }

  /// The coloured share (0–1) of segment [index] (0 = left) for
  /// [remainingFraction]: time passes from the left, so what is left is
  /// the right end of the ribbon.
  static double segmentFill(int index, double remainingFraction) =>
      ((index + 1) - (1 - remainingFraction) * segments).clamp(0, 1).toDouble();
}
