import 'package:flutter/foundation.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/domain/stars/star_progress.dart';
import 'package:noisyclass/domain/time/stopwatch_clock.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';

/// The stars of this session (plan 005, HU-01): one for each
/// [intervalSeconds] of listening without an alert. Never saved.
///
/// Time passes with the level samples, which only come while listening:
/// with the microphone off or lost the progress waits. An alert, or one
/// that would have fired with the alert off ([AlertViewModel.noiseSerial]),
/// puts the progress back to 0.
///
/// Listeners hear each new star and each change of [canReset]; [progress]
/// speaks on every sample by itself, so the counter does not rebuild.
class StarsViewModel extends ChangeNotifier {
  /// [clock] gives the instant of each sample in seconds (by default, a
  /// stopwatch started now).
  new({
    required ListeningViewModel listening,
    required AlertViewModel alert,
    double Function()? clock,
    this.intervalSeconds = StarProgress.defaultIntervalSeconds,
  }) : _listening = listening,
       _alert = alert,
       _clock = clock ?? stopwatchClock() {
    _seenNoise = alert.noiseSerial;
    listening.level.addListener(_onSample);
    listening.addListener(_onListening);
    alert.addListener(_onAlert);
  }

  final ListeningViewModel _listening;
  final AlertViewModel _alert;
  final double Function() _clock;
  final StarProgress _stars = StarProgress();
  final ValueNotifier<double> _progress = ValueNotifier(0);
  late int _seenNoise;
  int _starSerial = 0;
  bool _started = false;

  /// Calm seconds per star.
  final double intervalSeconds;

  /// Stars since the app opened or the last [reset].
  int get stars => _stars.stars;

  /// Grows by one with each star; a [reset] does not lower it (the counter
  /// celebrates and announces only new stars).
  int get starSerial => _starSerial;

  /// The way to the next star, 0–1.
  ValueListenable<double> get progress => _progress;

  /// Something to reset: from the first calm moment until a [reset]. An
  /// alert that empties the progress does not turn it off (Reset would
  /// blink off and lose the keyboard focus).
  bool get canReset => _started;

  /// Stars and progress back to 0 (after the user confirms).
  void reset() {
    if (!canReset) return;
    _stars.reset();
    _started = false;
    _progress.value = 0;
    notifyListeners();
  }

  void _onSample() {
    if (_listening.status != ListeningStatus.listening) {
      _stars.pause();
      return;
    }
    final couldReset = canReset;
    final earned = _stars.tick(_clock(), intervalSeconds: intervalSeconds);
    _starSerial += earned;
    _started = _started || _stars.elapsedSeconds > 0 || earned > 0;
    _progress.value = _stars.fraction(intervalSeconds);
    if (earned > 0 || canReset != couldReset) notifyListeners();
  }

  void _onListening() {
    if (_listening.status != ListeningStatus.listening) _stars.pause();
  }

  void _onAlert() {
    if (_alert.noiseSerial == _seenNoise) return;
    _seenNoise = _alert.noiseSerial;
    _stars.breakCalm();
    _progress.value = 0;
  }

  @override
  void dispose() {
    _listening.level.removeListener(_onSample);
    _listening.removeListener(_onListening);
    _alert.removeListener(_onAlert);
    _progress.dispose();
    super.dispose();
  }
}
