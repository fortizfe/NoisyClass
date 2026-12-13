import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/countdown/countdown.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/time/wall_clock.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';

/// The countdown of the meter strip (plan 012, HU-01): the teacher starts,
/// pauses and resets it, and chooses its duration (HU-02). Only the on/off
/// switch and the duration are saved ([SettingsRepository.saved]), never
/// the status or the time left.
///
/// The time left comes from [Countdown] with the clock's instant: a
/// [MotionTokens.countdownTick] timer runs only while counting and during
/// the red pulse after 00:00 (HU-03), and moves
/// [remainingFraction] (the ribbon repaints with it) and
/// [remainingSeconds] (the time, once a second). It does not listen to the
/// microphone: it counts with it off, paused or lost.
///
/// Listeners hear each change of [enabled] or [status]. [timesUp] counts
/// each end, for the "Time's up!" announcement.
class CountdownViewModel extends ChangeNotifier {
  /// [clock] gives the instant in seconds; by default the wall clock.
  new({required SettingsRepository settings, double Function()? clock})
    : _repository = settings,
      _settings = settings.saved,
      _clock = clock ?? wallClock,
      _countdown = Countdown(
        durationSeconds: settings.saved.value.countdownSeconds,
      ) {
    _enabled = _settings.value.countdownEnabled;
    _settings.addListener(_onSettings);
  }

  final SettingsRepository _repository;
  final ValueListenable<AppSettings> _settings;
  final double Function() _clock;
  final Countdown _countdown;
  late final ValueNotifier<double> _fraction = ValueNotifier(1);
  late final ValueNotifier<int> _seconds = ValueNotifier(durationSeconds);
  late bool _enabled;
  Timer? _timer;
  int _timesUp = 0;

  /// The ribbon is shown.
  bool get enabled => _enabled;

  CountdownStatus get status => _countdown.status;

  /// The full duration as applied and saved (10:00 by default).
  int get durationSeconds => _countdown.durationSeconds;

  /// The share left, 0–1, on every tick.
  ValueListenable<double> get remainingFraction => _fraction;

  /// Whole seconds left, rounded up: changes once a second.
  ValueListenable<int> get remainingSeconds => _seconds;

  /// How many times the countdown has reached its end (HU-03): up by one
  /// when it leaves running, to ending or, back from the background, right
  /// to finished. Never with reset, apply or the switch.
  int get timesUp => _timesUp;

  /// "Start" (stopped, ending or finished) or "Resume" (paused). Ignored
  /// while running or off.
  void start() {
    if (!_enabled || status == CountdownStatus.running) return;
    _countdown.start(_clock());
    // Ending still ticks: one timer only.
    _stopTimer();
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

  /// Stopped, paused, ending or finished: stopped and full with [seconds]
  /// (new or the same) at once, then saved. Ignored while running.
  Future<void> applyDuration(int seconds) async {
    // The rule first, then the save: the same duration on a finished
    // countdown changes no setting (nothing is heard from saved) and must
    // still stop it.
    if (!_countdown.applyDuration(seconds)) return;
    _stopTimer();
    _publish();
    notifyListeners();
    await _repository.update(
      _repository.settings.copyWith(
        countdownSeconds: _countdown.durationSeconds,
      ),
    );
  }

  /// Full and stopped, without notifying.
  void _resetCountdown() {
    _countdown.reset();
    _stopTimer();
    _publish();
  }

  void _tick() {
    final now = _clock();
    final wasRunning = status == CountdownStatus.running;
    final changed = _countdown.update(now);
    _publish(now);
    if (!changed) return;
    if (wasRunning) _timesUp++;
    if (status == CountdownStatus.finished) _stopTimer();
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
    final saved = _settings.value;
    final enabled = saved.countdownEnabled;
    // Only "Reset settings" changes the duration from outside (what was
    // just applied is already equal).
    final duration = saved.countdownSeconds;
    if (enabled == _enabled && duration == _countdown.durationSeconds) return;
    _enabled = enabled;
    _countdown
      ..reset()
      ..applyDuration(duration);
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
