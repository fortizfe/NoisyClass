import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/alert_sound.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/app_theme_mode.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
import 'package:noisyclass/domain/physics/ball_count.dart';

/// The settings panel: every setting with its range and step, the
/// microphones to pick from and "Reset settings". Values are written to
/// [SettingsRepository], which keeps them on the device; the rest of the
/// app follows it.
class SettingsViewModel extends ChangeNotifier {
  /// `currentBallCount` and `maxBallCount` come from the play area: how
  /// many balls there are now and how many fit this screen.
  /// `previewSound` plays a sound as an alert would (HU-04).
  new({
    required this._settings,
    required this._microphones,
    required this._currentBallCount,
    required this._maxBallCount,
    required this._previewSound,
  }) {
    _settings.addListener(notifyListeners);
  }

  final SettingsRepository _settings;
  final NoiseLevelRepository _microphones;
  final int Function() _currentBallCount;
  final int Function() _maxBallCount;
  final void Function(AlertSound sound) _previewSound;
  List<InputDeviceOption>? _devices;
  bool _disposed = false;

  AppSettings get settings => _settings.settings;

  Future<void> setThreshold(int value, {bool save = true}) => _update(
    settings.copyWith(
      threshold: value.clamp(
        AppSettings.minThreshold,
        AppSettings.maxThreshold,
      ),
    ),
    save: save,
  );

  Future<void> setSensitivity(double value, {bool save = true}) => _update(
    settings.copyWith(
      sensitivity: _step(
        value,
        AppSettings.minSensitivity,
        AppSettings.maxSensitivity,
        AppSettings.sensitivityStep,
      ),
    ),
    save: save,
  );

  /// Height of the fox (plan 002, HU-02), 20–60 % of the play area.
  Future<void> setPetSize(double value, {bool save = true}) => _update(
    settings.copyWith(
      petSize: _step(
        value,
        AppSettings.minPetSize,
        AppSettings.maxPetSize,
        AppSettings.petSizeStep,
      ),
    ),
    save: save,
  );

  /// The fox's landscape comes alive, or stays still (plan 002, HU-04).
  Future<void> setAnimatedBackground(bool value) =>
      _update(settings.copyWith(animatedBackground: value));

  Future<void> setAlertEnabled(bool value) =>
      _update(settings.copyWith(alertEnabled: value));

  /// Saves [value] and plays a short preview of it (none for "No sound").
  Future<void> setAlertSound(AlertSound value) {
    if (value != AlertSound.none) _previewSound(value);
    return _update(settings.copyWith(alertSound: value));
  }

  Future<void> setSustainSeconds(double value, {bool save = true}) => _update(
    settings.copyWith(
      sustainSeconds: _step(
        value,
        AppSettings.minSustainSeconds,
        AppSettings.maxSustainSeconds,
        AppSettings.sustainStep,
      ),
    ),
    save: save,
  );

  Future<void> setCooldownSeconds(double value, {bool save = true}) => _update(
    settings.copyWith(
      cooldownSeconds: _step(
        value,
        AppSettings.minCooldownSeconds,
        AppSettings.maxCooldownSeconds,
        AppSettings.cooldownStep,
      ),
    ),
    save: save,
  );

  /// The star counter shown and counting, or hidden (plan 005, HU-02).
  Future<void> setStarsEnabled(bool value) =>
      _update(settings.copyWith(starsEnabled: value));

  /// Minutes of calm per star, 1–30, whole minutes (plan 005, HU-02).
  Future<void> setStarIntervalMinutes(double value, {bool save = true}) =>
      _update(
        settings.copyWith(
          starIntervalMinutes: value.round().clamp(
            AppSettings.minStarIntervalMinutes,
            AppSettings.maxStarIntervalMinutes,
          ),
        ),
        save: save,
      );

  /// The countdown ribbon shown, or hidden and reset (plan 012, HU-01).
  Future<void> setCountdownEnabled(bool value) =>
      _update(settings.copyWith(countdownEnabled: value));

  Future<void> setTheme(BallThemeId value) =>
      _update(settings.copyWith(themeId: value));

  Future<void> setReduceMotion(bool value) =>
      _update(settings.copyWith(reduceMotion: value));

  /// Light, dark or the system's look (plan 002, HU-05).
  Future<void> setThemeMode(AppThemeMode value) =>
      _update(settings.copyWith(themeMode: value));

  Future<void> setLanguage(AppLanguage value) =>
      _update(settings.copyWith(language: value));

  // Number of balls.

  /// Automatic: as many as suit the screen (the default).
  bool get automaticBallCount => settings.ballCount == null;

  /// Most balls this screen fits (25–250).
  int get maxBallCount => math.max(_maxBallCount(), minBallCount);

  /// The count shown: the manual one cut to this screen (the saved value
  /// is kept), or how many there are now in automatic.
  int get ballCount => switch (settings.ballCount) {
    final manual? => manual.clamp(minBallCount, maxBallCount),
    null => _currentBallCount(),
  };

  /// Off starts the manual count from the balls there are now.
  Future<void> setAutomaticBallCount(bool value) =>
      _update(settings.copyWith(ballCount: () => value ? null : ballCount));

  Future<void> setBallCount(int value, {bool save = true}) => _update(
    settings.copyWith(ballCount: () => value.clamp(minBallCount, maxBallCount)),
    save: save,
  );

  // Microphone.

  /// The input devices; null until [loadDevices] answers.
  List<InputDeviceOption>? get devices => _devices;

  /// The platform lets the app pick the microphone (not iOS).
  bool get platformCanChooseDevice => _microphones.canChooseInputDevice;

  /// There is something to choose: the platform allows it and there are
  /// two microphones or more.
  bool get canChooseDevice =>
      platformCanChooseDevice && (_devices?.length ?? 0) > 1;

  /// The saved microphone if it is in the list; null = the system default.
  String? get selectedDeviceId {
    final id = settings.inputDeviceId;
    return (_devices ?? const []).any((device) => device.id == id) ? id : null;
  }

  /// Asks the platform for the microphones (each time the panel opens:
  /// they come and go).
  Future<void> loadDevices() async {
    final devices = await _microphones.listInputDevices();
    if (_disposed) return;
    _devices = devices;
    notifyListeners();
  }

  /// Saves [id] (null = the system default); listening switches to it.
  Future<void> setInputDevice(String? id) =>
      _update(settings.copyWith(inputDeviceId: () => id));

  /// Every setting back to its default.
  Future<void> reset() => _settings.reset();

  /// [save] false: a slider on the move — shown at once, written when the
  /// slider is let go (the same setter again, saving).
  Future<void> _update(AppSettings next, {bool save = true}) {
    if (save) return _settings.update(next);
    _settings.preview(next);
    return Future<void>.value();
  }

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(notifyListeners);
    super.dispose();
  }
}

/// [value] within [min]–[max], on the nearest multiple of [step] (divided by
/// the steps per unit, so 0.45 is the double 0.45, as in `AppSettings`).
double _step(double value, double min, double max, double step) =>
    ((value.clamp(min, max) / step).round() / (1 / step)).clamp(min, max);
