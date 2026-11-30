import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/alert_sound.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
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
  new({
    required this._settings,
    required this._microphones,
    required this._currentBallCount,
    required this._maxBallCount,
  }) {
    _settings.addListener(notifyListeners);
  }

  static const int minThreshold = 0;
  static const int maxThreshold = 100;
  static const double minSensitivity = 0.1;
  static const double maxSensitivity = 2;
  static const double sensitivityStep = 0.05;
  static const double minSustainSeconds = 0.5;
  static const double maxSustainSeconds = 10;
  static const double sustainStep = 0.5;
  static const double minCooldownSeconds = 0;
  static const double maxCooldownSeconds = 30;
  static const double cooldownStep = 1;

  final SettingsRepository _settings;
  final NoiseLevelRepository _microphones;
  final int Function() _currentBallCount;
  final int Function() _maxBallCount;
  List<InputDeviceOption>? _devices;
  bool _disposed = false;

  AppSettings get settings => _settings.settings;

  Future<void> setThreshold(int value) => _update(
    settings.copyWith(threshold: value.clamp(minThreshold, maxThreshold)),
  );

  Future<void> setSensitivity(double value) => _update(
    settings.copyWith(
      sensitivity: _step(
        value,
        minSensitivity,
        maxSensitivity,
        sensitivityStep,
      ),
    ),
  );

  Future<void> setAlertEnabled(bool value) =>
      _update(settings.copyWith(alertEnabled: value));

  Future<void> setAlertSound(AlertSound value) =>
      _update(settings.copyWith(alertSound: value));

  Future<void> setSustainSeconds(double value) => _update(
    settings.copyWith(
      sustainSeconds: _step(
        value,
        minSustainSeconds,
        maxSustainSeconds,
        sustainStep,
      ),
    ),
  );

  Future<void> setCooldownSeconds(double value) => _update(
    settings.copyWith(
      cooldownSeconds: _step(
        value,
        minCooldownSeconds,
        maxCooldownSeconds,
        cooldownStep,
      ),
    ),
  );

  Future<void> setTheme(BallThemeId value) =>
      _update(settings.copyWith(themeId: value));

  Future<void> setReduceMotion(bool value) =>
      _update(settings.copyWith(reduceMotion: value));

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

  Future<void> setBallCount(int value) => _update(
    settings.copyWith(ballCount: () => value.clamp(minBallCount, maxBallCount)),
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

  Future<void> _update(AppSettings next) => _settings.update(next);

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(notifyListeners);
    super.dispose();
  }
}

/// [value] cut to [min]–[max] and rounded to the nearest multiple of [step].
double _step(double value, double min, double max, double step) =>
    ((value.clamp(min, max) / step).round() * step).clamp(min, max);
