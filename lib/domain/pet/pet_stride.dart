import 'dart:math' as math;

/// The steps of a pet that walks with its own stride (the elephant's heavy
/// steps, plan 004; the panda's waddle, plan 008): a clock that only runs
/// while it steps, and how much of the steps show ([weight], 0–1), fading
/// out when it stops and back in when it walks on, so nothing jumps from
/// one frame to the next.
class PetStride {
  double _time = 0;
  double _weight = 0;

  /// Seconds of stepping since it last stood still.
  double get time => _time;

  /// How much of the steps show, 0–1.
  double get weight => _weight;

  /// Where the clock is in a stride of [period] seconds, in radians.
  double phase(double period) => 2 * math.pi * _time / period;

  /// [dt] seconds went by; the clock runs only while [stepping].
  void advance(double dt, {required bool stepping}) {
    if (stepping) _time += dt;
  }

  /// The weight moves [share] (0–1) of the way to 1 while [stepping], to 0
  /// otherwise; 0 at once with [reducedMotion]. Faded out and stopped, the
  /// clock starts again from a still stance.
  void blend(
    double share, {
    required bool stepping,
    required bool reducedMotion,
  }) {
    _weight = reducedMotion
        ? 0
        : _weight + ((stepping ? 1 : 0) - _weight) * share;
    if (!stepping && _weight < 0.01) _time = 0;
  }

  /// Back to a still stance at once.
  void reset() {
    _time = 0;
    _weight = 0;
  }
}
