/// Upset after a noise alert: the pets look sad (HU-13), the balls angry
/// (plan 006). From the moment an alert fires until the level has been
/// under the threshold for [recoverySeconds] in a row. Never with the alert
/// off or while not listening. Pure: the caller gives the time step and
/// whether the level is over the threshold (the meter's rule,
/// `isOverThreshold`).
class AlertUpset {
  /// Under the threshold this long in a row and it calms down again: the
  /// level hovering at the threshold does not flip it back and forth.
  static const double recoverySeconds = 1;

  bool _upset = false;
  double _underFor = 0;

  bool get isUpset => _upset;

  /// An alert fired: upset, and the second under the threshold starts again.
  void alertFired() {
    _upset = true;
    _underFor = 0;
  }

  /// Calm at once: it comes on screen after alerts it never showed.
  void reset() {
    _upset = false;
    _underFor = 0;
  }

  /// [dt] seconds went by with the level [over] the threshold or not.
  void update(
    double dt, {
    required bool over,
    required bool alertEnabled,
    required bool listening,
  }) {
    if (!_upset) return;
    if (!alertEnabled || !listening) {
      _upset = false;
      return;
    }
    if (over) {
      _underFor = 0;
      return;
    }
    _underFor += dt;
    // A small tolerance: ten steps of 0.1 s add up to 0.9999….
    if (_underFor >= recoverySeconds - 1e-9) _upset = false;
  }
}
