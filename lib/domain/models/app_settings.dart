import 'package:meta/meta.dart';
import 'package:noisyclass/domain/models/alert_sound.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';

/// Every setting of the app (plan.md, HU-06 table), with its default.
/// Complete from HU-02 so the stories that use it do not edit it at once.
@immutable
class AppSettings {
  const new({
    this.threshold = 60,
    this.sensitivity = 1.0,
    this.ballCount,
    this.inputDeviceId,
    this.alertEnabled = true,
    this.alertSound = AlertSound.shh,
    this.sustainSeconds = 2.0,
    this.cooldownSeconds = 5.0,
    this.themeId = BallThemeId.colorBalls,
    this.reduceMotion = false,
    this.language = AppLanguage.system,
  });

  /// Reads stored settings. Tolerant field by field: a value of the wrong
  /// type, out of range or an unknown name gives that field's default.
  factory fromMap(Map<String, Object?> map) {
    const defaults = AppSettings();
    return AppSettings(
      threshold: _int(map[thresholdKey], 0, 100) ?? defaults.threshold,
      sensitivity: _double(map[sensitivityKey], 0.1, 2) ?? defaults.sensitivity,
      ballCount: _int(map[ballCountKey], 25, 250),
      inputDeviceId: switch (map[inputDeviceIdKey]) {
        final String id => id,
        _ => null,
      },
      alertEnabled: _bool(map[alertEnabledKey]) ?? defaults.alertEnabled,
      alertSound:
          _enum(AlertSound.values, map[alertSoundKey]) ?? defaults.alertSound,
      sustainSeconds:
          _double(map[sustainSecondsKey], 0.5, 10, step: 0.5) ??
          defaults.sustainSeconds,
      cooldownSeconds:
          _double(map[cooldownSecondsKey], 0, 30, step: 1) ??
          defaults.cooldownSeconds,
      themeId: _enum(BallThemeId.values, map[themeIdKey]) ?? defaults.themeId,
      reduceMotion: _bool(map[reduceMotionKey]) ?? defaults.reduceMotion,
      language:
          _enum(AppLanguage.values, map[languageKey]) ?? defaults.language,
    );
  }

  static const String thresholdKey = 'nc.threshold';
  static const String sensitivityKey = 'nc.sensitivity';
  static const String ballCountKey = 'nc.ballCount';
  static const String inputDeviceIdKey = 'nc.inputDeviceId';
  static const String alertEnabledKey = 'nc.alertEnabled';
  static const String alertSoundKey = 'nc.alertSound';
  static const String sustainSecondsKey = 'nc.sustainSeconds';
  static const String cooldownSecondsKey = 'nc.cooldownSeconds';
  static const String themeIdKey = 'nc.themeId';
  static const String reduceMotionKey = 'nc.reduceMotion';
  static const String languageKey = 'nc.language';

  /// Alert threshold, 0–100.
  final int threshold;

  /// Animation sensitivity, 0.10–2.00 (1 = 100 %).
  final double sensitivity;

  /// Number of balls, 25–250; null = automatic for the screen.
  final int? ballCount;

  /// Chosen microphone; null = the system's default.
  final String? inputDeviceId;
  final bool alertEnabled;
  final AlertSound alertSound;

  /// Seconds over the threshold before the alert, 0.5–10.
  final double sustainSeconds;

  /// Minimum seconds between alerts, 0–30.
  final double cooldownSeconds;
  final BallThemeId themeId;

  /// The app's own reduced-motion switch (the system's adds to it).
  final bool reduceMotion;
  final AppLanguage language;

  /// The settings with the given fields changed. [ballCount] and
  /// [inputDeviceId] accept null (automatic, default microphone).
  AppSettings copyWith({
    int? threshold,
    double? sensitivity,
    Object? ballCount = _keep,
    Object? inputDeviceId = _keep,
    bool? alertEnabled,
    AlertSound? alertSound,
    double? sustainSeconds,
    double? cooldownSeconds,
    BallThemeId? themeId,
    bool? reduceMotion,
    AppLanguage? language,
  }) => AppSettings(
    threshold: threshold ?? this.threshold,
    sensitivity: sensitivity ?? this.sensitivity,
    ballCount: identical(ballCount, _keep) ? this.ballCount : ballCount as int?,
    inputDeviceId: identical(inputDeviceId, _keep)
        ? this.inputDeviceId
        : inputDeviceId as String?,
    alertEnabled: alertEnabled ?? this.alertEnabled,
    alertSound: alertSound ?? this.alertSound,
    sustainSeconds: sustainSeconds ?? this.sustainSeconds,
    cooldownSeconds: cooldownSeconds ?? this.cooldownSeconds,
    themeId: themeId ?? this.themeId,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    language: language ?? this.language,
  );

  Map<String, Object?> toMap() => {
    thresholdKey: threshold,
    sensitivityKey: sensitivity,
    ballCountKey: ballCount,
    inputDeviceIdKey: inputDeviceId,
    alertEnabledKey: alertEnabled,
    alertSoundKey: alertSound.name,
    sustainSecondsKey: sustainSeconds,
    cooldownSecondsKey: cooldownSeconds,
    themeIdKey: themeId.name,
    reduceMotionKey: reduceMotion,
    languageKey: language.name,
  };

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.threshold == threshold &&
      other.sensitivity == sensitivity &&
      other.ballCount == ballCount &&
      other.inputDeviceId == inputDeviceId &&
      other.alertEnabled == alertEnabled &&
      other.alertSound == alertSound &&
      other.sustainSeconds == sustainSeconds &&
      other.cooldownSeconds == cooldownSeconds &&
      other.themeId == themeId &&
      other.reduceMotion == reduceMotion &&
      other.language == language;

  @override
  int get hashCode => Object.hash(
    threshold,
    sensitivity,
    ballCount,
    inputDeviceId,
    alertEnabled,
    alertSound,
    sustainSeconds,
    cooldownSeconds,
    themeId,
    reduceMotion,
    language,
  );

  @override
  String toString() => 'AppSettings(${toMap()})';
}

/// Marks a copyWith argument that was not given.
const Object _keep = Object();

int? _int(Object? value, int min, int max) => switch (value) {
  final int v when v >= min && v <= max => v,
  _ => null,
};

/// [value] if it is a number within [min]–[max], rounded to the nearest
/// multiple of [step] when given.
double? _double(Object? value, double min, double max, {double? step}) =>
    switch (value) {
      final num v when v >= min && v <= max =>
        step == null ? v.toDouble() : (v / step).round() * step,
      _ => null,
    };

bool? _bool(Object? value) => value is bool ? value : null;

T? _enum<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}
