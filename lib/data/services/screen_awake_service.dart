import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen on (no dimming, no lock) through `wakelock_plus`: a
/// screen wake lock on Android, iOS, macOS, Windows and Linux, and the
/// Screen Wake Lock API (or a muted looping video) in a browser.
///
/// Plugin errors become plain answers: callers never see platform errors.
class ScreenAwakeService {
  new({
    this._toggle = WakelockPlus.toggle,
    this._isEnabled = _wakelockEnabled,
  });

  final Future<void> Function({required bool enable}) _toggle;
  final Future<bool> Function() _isEnabled;

  /// Asks to keep the screen on. False when the platform could not (a
  /// browser without the API, or the plugin failed).
  Future<bool> keepOn() async {
    try {
      await _toggle(enable: true);
      return await _isEnabled();
    } on Object {
      return false;
    }
  }

  /// The screen goes back to its normal timeout.
  Future<void> release() async {
    try {
      await _toggle(enable: false);
    } on Object {
      // Nothing to undo: the platform drops the lock with the app anyway.
    }
  }
}

Future<bool> _wakelockEnabled() => WakelockPlus.enabled;
