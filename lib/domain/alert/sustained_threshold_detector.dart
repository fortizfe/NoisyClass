import 'package:noisyclass/domain/alert/over_threshold.dart';

/// Decides when the noise alert fires (plan.md, HU-03): the level has to be
/// over the threshold for `sustainSeconds` in a row, and at least
/// `cooldownSeconds` must have passed since the last alert.
///
/// Pure state machine with no timers: every sample brings its own instant,
/// in seconds of any monotonic clock, so tests need no real waiting.
///
/// - "Over" is [isOverThreshold]: the level as shown (a whole number) above
///   the threshold, the same rule as the meter. 60.4 shows "60": not over.
/// - Seconds over the threshold during the pause count, but the alert never
///   fires before the pause ends.
/// - After an alert, the next one needs `sustainSeconds` more over the
///   threshold, counted from that alert.
class SustainedThresholdDetector {
  /// Absorbs rounding in sums of sample instants (10 × 0.1 ≠ 1.0).
  static const double _tolerance = 1e-9;

  double? _overSince;
  double _cooldownUntil = double.negativeInfinity;
  double _suppressedUntil = double.negativeInfinity;

  /// Adds the [level] (0–100) measured at [now] (s). Returns whether the
  /// alert fires with this sample.
  bool update(
    double level,
    double now, {
    required int threshold,
    required double sustainSeconds,
    required double cooldownSeconds,
  }) {
    if (now < _suppressedUntil || !isOverThreshold(level, threshold)) {
      _overSince = null;
      return false;
    }
    final since = _overSince ??= now;
    if (now < _cooldownUntil - _tolerance) return false;
    if (now - since < sustainSeconds - _tolerance) return false;
    _cooldownUntil = now + cooldownSeconds;
    _overSince = now;
    return true;
  }

  /// Forgets the time over the threshold (microphone off, app hidden, alert
  /// turned off). The pause after the last alert stays.
  void reset() => _overSince = null;

  /// Nothing counts until [until] (s): the alert sound is playing and would
  /// otherwise measure itself (HU-04). Never shortens a longer suppression.
  void suppress(double until) {
    if (until > _suppressedUntil) _suppressedUntil = until;
    _overSince = null;
  }
}
