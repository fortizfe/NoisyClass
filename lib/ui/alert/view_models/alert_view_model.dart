import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
// HU-04
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
// /HU-04
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/alert/over_threshold.dart';
import 'package:noisyclass/domain/alert/sustained_threshold_detector.dart';
import 'package:noisyclass/domain/audio/noise_level_meter.dart';
// HU-04
import 'package:noisyclass/domain/models/alert_sound.dart';
// /HU-04
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/domain/time/stopwatch_clock.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

/// The noise alert (HU-03): feeds each level sample to the
/// [SustainedThresholdDetector] while listening with the alert on, and when
/// it fires picks a message and makes the balls react. Also the threshold
/// control on the meter (the same value as in Settings, HU-06).
///
/// Listeners hear each alert ([alertSerial] grows), every change of
/// [threshold] or [alertEnabled] and each reset of [count] (HU-05). Each
/// alert plays the chosen sound (HU-04). With the alert off, the detector
/// still runs: [noiseSerial] tells the stars (plan 005) when it would have
/// fired.
///
/// It also tells the balls how the noise goes on each sample, so they stay
/// angry from an alert until 1 s under the threshold, and calm at once with
/// the alert off or the microphone stopped (plan 006).
class AlertViewModel extends ChangeNotifier {
  /// [clock] gives the instant of each sample in seconds (by default, a
  /// stopwatch started now).
  new({
    required ListeningViewModel listening,
    required SettingsRepository settings,
    required this._playground,
    // HU-04
    required this._sounds,
    // /HU-04
    required this._random,
    double Function()? clock,
  }) : _listening = listening,
       _settings = settings,
       _clock = clock ?? stopwatchClock() {
    _shown = settings.settings;
    listening.level.addListener(_onSample);
    listening.addListener(_onListening);
    settings.addListener(_onSettings);
  }

  /// "Shhh!", "Too noisy!", "Quiet, please!" (texts in the ARB files).
  static const int messageCount = 3;

  // HU-04
  /// After its sound ends, the alert stays deaf this much longer (s): three
  /// fall time constants of the meter (95 % of the way back), so a loud
  /// sound over a background just under the threshold never fires another
  /// alert (plan.md, HU-04).
  static const double soundTailSeconds = 3 * NoiseLevelMeter.fallSeconds;
  // /HU-04

  final ListeningViewModel _listening;
  final SettingsRepository _settings;
  final PlaygroundViewModel _playground;
  // HU-04
  final AlertSoundRepository _sounds;
  // /HU-04
  final math.Random _random;
  final double Function() _clock;
  final SustainedThresholdDetector _detector = SustainedThresholdDetector();

  /// The settings as last shown (to tell only about what changed).
  late AppSettings _shown;
  int _alertSerial = 0;

  /// Instant of the last sample while listening (plan 006); null otherwise.
  double? _lastSampleAt;
  int _messageIndex = 0;

  // HU-05: alerts of this session, in memory only.
  int _count = 0;
  int _noiseSerial = 0;

  /// Grows by one with each alert; 0 before the first.
  int get alertSerial => _alertSerial;

  /// Plan 005: grows by one with each alert and, with the alert off, each
  /// time it would have fired (same threshold, seconds and pause). Then
  /// nothing else happens: no message, sound or reaction of the balls.
  int get noiseSerial => _noiseSerial;

  /// Which message the last alert shows, 0 to [messageCount] − 1. Never the
  /// same twice in a row.
  int get messageIndex => _messageIndex;

  // HU-05
  /// Alerts that really fired since the app opened or the last
  /// [resetCount] (none blocked by the pause). Never saved.
  int get count => _count;

  /// Back to 0 (after the user confirms). The alert's pause still applies.
  void resetCount() {
    if (_count == 0) return;
    _count = 0;
    notifyListeners();
  }

  int get threshold => _settings.settings.threshold;
  bool get alertEnabled => _settings.settings.alertEnabled;

  /// The threshold control of the meter: saved in the settings (0–100).
  void setThreshold(int value) {
    final settings = _settings.settings;
    unawaited(
      _settings.update(
        settings.copyWith(
          threshold: value.clamp(
            AppSettings.minThreshold,
            AppSettings.maxThreshold,
          ),
        ),
      ),
    );
  }

  void _onSample() {
    final settings = _settings.settings;
    final listening = _listening.status == ListeningStatus.listening;
    final now = _clock();
    // Before the detector: an alert in this sample starts the balls' second
    // under the threshold from 0.
    _updateBalls(now - (_lastSampleAt ?? now), listening: listening);
    _lastSampleAt = listening ? now : null;
    if (!listening) {
      _detector.reset();
      return;
    }
    final fired = _detector.update(
      _listening.level.value,
      now,
      threshold: settings.threshold,
      sustainSeconds: settings.sustainSeconds,
      cooldownSeconds: settings.cooldownSeconds,
    );
    if (!fired) return;
    _noiseSerial++;
    if (settings.alertEnabled) {
      _fire();
    } else {
      notifyListeners();
    }
  }

  void _fire() {
    _messageIndex = _alertSerial == 0
        ? _random.nextInt(messageCount)
        : (_messageIndex + 1 + _random.nextInt(messageCount - 1)) %
              messageCount;
    _alertSerial++;
    _count++; // HU-05
    _playground.react();
    // HU-04
    _playSound(_settings.settings.alertSound);
    // /HU-04
    notifyListeners();
  }

  // HU-04
  /// Web: lets the alerts sound. Called synchronously by the tap on "Start
  /// listening", before the microphone starts (browsers only allow sound
  /// after a gesture).
  void unlockAudio() => _sounds.unlock();

  /// Settings: a short preview of [sound] when it is chosen (nothing for
  /// "No sound").
  void previewSound(AlertSound sound) => _playSound(sound);

  /// Plays one of [sound]'s recordings (at random) and stops listening
  /// while it plays and [soundTailSeconds] after: the microphone hears the
  /// sound, and it must never fire an alert by itself. A recording that
  /// cannot play is no error (the alert is still seen).
  void _playSound(AlertSound sound) {
    final clips = sound.clips;
    if (clips.isEmpty) return;
    final clip = clips.length == 1
        ? clips.single
        : clips[_random.nextInt(clips.length)];
    _detector.suppress(_clock() + clip.seconds + soundTailSeconds);
    unawaited(_sounds.play(clip));
  }
  // /HU-04

  /// [dt] seconds of noise went by for the balls' mood (plan 006).
  void _updateBalls(double dt, {required bool listening}) =>
      _playground.updateMood(
        dt,
        over: isOverThreshold(_listening.level.value, threshold),
        alertEnabled: alertEnabled,
        listening: listening,
      );

  /// Microphone off, paused or gone: no time over the threshold builds up,
  /// and the balls calm down at once.
  void _onListening() {
    if (_listening.status == ListeningStatus.listening) return;
    _detector.reset();
    _lastSampleAt = null;
    _updateBalls(0, listening: false);
  }

  void _onSettings() {
    final next = _settings.settings;
    // Turned off or on: the seconds before do not count, and with the
    // alert off the balls calm down at once.
    if (next.alertEnabled != _shown.alertEnabled) {
      _detector.reset();
      _updateBalls(
        0,
        listening: _listening.status == ListeningStatus.listening,
      );
    }
    if (next.threshold == _shown.threshold &&
        next.alertEnabled == _shown.alertEnabled) {
      return;
    }
    _shown = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _listening.level.removeListener(_onSample);
    _listening.removeListener(_onListening);
    _settings.removeListener(_onSettings);
    super.dispose();
  }
}
