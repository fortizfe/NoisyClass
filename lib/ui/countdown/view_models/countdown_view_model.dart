import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/countdown/countdown.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/time/wall_clock.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';

/// The countdown of the meter strip (plan 012, HU-01): a fixed 10:00 that
/// the teacher starts, pauses and resets. Never saved: only the on/off
/// switch is ([SettingsRepository.saved]).
///
/// The time left comes from [Countdown] with the clock's instant: a
/// [MotionTokens.countdownTick] timer runs only while counting and moves
/// [remainingFraction] (the ribbon repaints with it) and
/// [remainingSeconds] (the time, once a second). It does not listen to the
/// microphone: it counts with it off, paused or lost.
///
/// Listeners hear each change of [enabled] or [status].
class CountdownViewModel extends ChangeNotifier {
  /// [clock] gives the instant in seconds; by default the wall clock.
  new({required SettingsRepository settings, double Function()? clock})
    : _settings = settings.saved,
      _clock = clock ?? wallClock {
    _enabled = _settings.value.countdownEnabled;
    _settings.addListener(_onSettings);
  }

  final ValueListenable<AppSettings> _settings;
  final double Function() _clock;
  final Countdown _countdown = Countdown(
    durationSeconds: const AppSettings().countdownSeconds,
  );
  late final ValueNotifier<double> _fraction = ValueNotifier(1);
  late final ValueNotifier<int> _seconds = ValueNotifier(durationSeconds);
  late bool _enabled;
  Timer? _timer;

  /// The ribbon is shown.
  bool get enabled => _enabled;

  CountdownStatus get status => _countdown.status;

  /// The full duration: 10:00 in HU-01.
  int get durationSeconds => _countdown.durationSeconds;

  /// The share left, 0–1, on every tick.
  ValueListenable<double> get remainingFraction => _fraction;

  /// Whole seconds left, rounded up: changes once a second.
  ValueListenable<int> get remainingSeconds => _seconds;

  /// "Start" (stopped or finished) or "Resume" (paused). Ignored while
  /// running or off.
  void start() {
    if (!_enabled || status == CountdownStatus.running) return;
    _countdown.start(_clock());
    _timer = Timer.periodic(MotionTokens.countdownTick, (_) => _tick());
    _publish();
    notifyListeners();
  }

  /// "Pause": frozen at what is left.
  void pause() {
    if (status != CountdownStatus.running) return;
    _countdown.pause(_clock());
    _stopTimer();
    _publish();
    notifyListeners();
  }

  /// Back to the full duration, stopped (after the user confirms).
  void reset() {
    final changed = status != CountdownStatus.stopped;
    _resetCountdown();
    if (changed) notifyListeners();
  }

  /// Full and stopped, without notifying.
  void _resetCountdown() {
    _countdown.reset();
    _stopTimer();
    _publish();
  }

  void _tick() {
    final now = _clock();
    final finished = _countdown.update(now);
    _publish(now);
    if (!finished) return;
    _stopTimer();
    notifyListeners();
  }

  void _publish([double? at]) {
    final now = at ?? _clock();
    _fraction.value = _countdown.remainingFraction(now);
    _seconds.value = Countdown.wholeSeconds(_countdown.remainingSeconds(now));
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _onSettings() {
    final enabled = _settings.value.countdownEnabled;
    if (enabled == _enabled) return;
    _enabled = enabled;
    _resetCountdown();
    notifyListeners();
  }

  @override
  void dispose() {
    _stopTimer();
    _settings.removeListener(_onSettings);
    _fraction.dispose();
    _seconds.dispose();
    super.dispose();
  }
}
