/// When the fox is sad (HU-13): from the moment an alert fires until the
/// level has been under the threshold for [recoverySeconds] in a row.
/// Never with the alert off or while not listening. Pure: the caller gives
/// the time step and whether the level is over the threshold (the meter's
/// rule, `isOverThreshold`).
class FoxSadness {
  /// Under the threshold this long in a row and the fox is happy again: the
  /// level hovering at the threshold does not flip it back and forth.
  static const double recoverySeconds = 1;

  bool _sad = false;
  double _underFor = 0;

  bool get isSad => _sad;

  /// An alert fired: sad, and the second under the threshold starts again.
  void alertFired() {
    _sad = true;
    _underFor = 0;
  }

  /// Happy at once: the fox comes on screen after alerts it never showed.
  void reset() {
    _sad = false;
    _underFor = 0;
  }

  /// [dt] seconds went by with the level [over] the threshold or not.
  void update(
    double dt, {
    required bool over,
    required bool alertEnabled,
    required bool listening,
  }) {
    if (!_sad) return;
    if (!alertEnabled || !listening) {
      _sad = false;
      return;
    }
    if (over) {
      _underFor = 0;
      return;
    }
    _underFor += dt;
    // A small tolerance: ten steps of 0.1 s add up to 0.9999….
    if (_underFor >= recoverySeconds - 1e-9) _sad = false;
  }
}
