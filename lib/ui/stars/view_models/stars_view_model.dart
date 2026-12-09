import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/domain/stars/star_progress.dart';
import 'package:noisyclass/domain/time/stopwatch_clock.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';

/// The stars of this session (plan 005, HU-01): one for each
/// [intervalSeconds] of listening without an alert. Never saved.
///
/// The interval and the on/off switch are the saved settings (HU-02,
/// [SettingsRepository.saved]): a slider on the move changes nothing, a new
/// interval once let go puts the progress back to 0. Off, no time passes
/// and the progress is 0; the stars of the session stay for when it is on.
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
  /// stopwatch started now). [secondsPerMinute] is shorter in tests only.
  new({
    required ListeningViewModel listening,
    required AlertViewModel alert,
    required SettingsRepository settings,
    double Function()? clock,
    this.secondsPerMinute = 60,
  }) : _listening = listening,
       _alert = alert,
       _settings = settings.saved,
       _clock = clock ?? stopwatchClock() {
    _seenNoise = alert.noiseSerial;
    _applied = _settings.value;
    listening.level.addListener(_onSample);
    listening.addListener(_onListening);
    alert.addListener(_onAlert);
    _settings.addListener(_onSettings);
  }

  final ListeningViewModel _listening;
  final AlertViewModel _alert;
  final ValueListenable<AppSettings> _settings;
  late AppSettings _applied;
  final double Function() _clock;
  final StarProgress _stars = StarProgress();
  final ValueNotifier<double> _progress = ValueNotifier(0);
  late int _seenNoise;
  int _starSerial = 0;
  bool _started = false;

  final double secondsPerMinute;

  /// Calm seconds per star: the saved interval.
  double get intervalSeconds => _applied.starIntervalMinutes * secondsPerMinute;

  /// The counter is shown and counts.
  bool get enabled => _applied.starsEnabled;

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
    if (!enabled || _listening.status != ListeningStatus.listening) {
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

  void _onSettings() {
    final previous = _applied;
    _applied = _settings.value;
    if (previous.starIntervalMinutes != _applied.starIntervalMinutes ||
        previous.starsEnabled != _applied.starsEnabled) {
      _stars.breakCalm();
      _progress.value = 0;
    }
    if (previous.starsEnabled != _applied.starsEnabled) notifyListeners();
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettings);
    _listening.level.removeListener(_onSample);
    _listening.removeListener(_onListening);
    _alert.removeListener(_onAlert);
    _progress.dispose();
    super.dispose();
  }
}
