import 'package:meta/meta.dart';
import 'package:noisyclass/domain/models/alert_sound.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/domain/models/app_theme_mode.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/physics/ball_count.dart';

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
    this.themeId = BallThemeId.fox,
    this.reduceMotion = false,
    this.language = AppLanguage.system,
    this.petSize = 0.3,
    this.animatedBackground = true,
    this.themeMode = AppThemeMode.system,
    this.starsEnabled = true,
    this.starIntervalMinutes = 5,
    this.countdownEnabled = false,
    this.countdownSeconds = 600,
  });

  /// Reads stored settings. Tolerant field by field: a value of the wrong
  /// type, out of range or an unknown name gives that field's default.
  factory fromMap(Map<String, Object?> map) {
    const defaults = AppSettings();
    return AppSettings(
      threshold:
          _int(map[thresholdKey], minThreshold, maxThreshold) ??
          defaults.threshold,
      sensitivity:
          _double(map[sensitivityKey], minSensitivity, maxSensitivity) ??
          defaults.sensitivity,
      ballCount: _int(map[ballCountKey], minBallCount, maxBallCountCap),
      inputDeviceId: switch (map[inputDeviceIdKey]) {
        final String id => id,
        _ => null,
      },
      alertEnabled: _bool(map[alertEnabledKey]) ?? defaults.alertEnabled,
      alertSound:
          _enum(AlertSound.values, map[alertSoundKey]) ?? defaults.alertSound,
      sustainSeconds:
          _double(
            map[sustainSecondsKey],
            minSustainSeconds,
            maxSustainSeconds,
            step: sustainStep,
          ) ??
          defaults.sustainSeconds,
      cooldownSeconds:
          _double(
            map[cooldownSecondsKey],
            minCooldownSeconds,
            maxCooldownSeconds,
            step: cooldownStep,
          ) ??
          defaults.cooldownSeconds,
      themeId: _enum(BallThemeId.values, map[themeIdKey]) ?? defaults.themeId,
      reduceMotion: _bool(map[reduceMotionKey]) ?? defaults.reduceMotion,
      language:
          _enum(AppLanguage.values, map[languageKey]) ?? defaults.language,
      petSize:
          _double(map[petSizeKey], minPetSize, maxPetSize, step: petSizeStep) ??
          defaults.petSize,
      animatedBackground:
          _bool(map[animatedBackgroundKey]) ?? defaults.animatedBackground,
      themeMode:
          _enum(AppThemeMode.values, map[themeModeKey]) ?? defaults.themeMode,
      starsEnabled: _bool(map[starsEnabledKey]) ?? defaults.starsEnabled,
      starIntervalMinutes:
          _int(
            map[starIntervalMinutesKey],
            minStarIntervalMinutes,
            maxStarIntervalMinutes,
          ) ??
          defaults.starIntervalMinutes,
      countdownEnabled:
          _bool(map[countdownEnabledKey]) ?? defaults.countdownEnabled,
      countdownSeconds:
          _int(
            map[countdownSecondsKey],
            minCountdownSeconds,
            maxCountdownSeconds,
          ) ??
          defaults.countdownSeconds,
    );
  }

  // Ranges and steps of every setting: the only place they are written
  // (stored values, the settings panel and the meter's threshold read them).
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
  static const double minPetSize = 0.2;
  static const double maxPetSize = 0.6;
  static const double petSizeStep = 0.05;
  static const int minStarIntervalMinutes = 1;
  static const int maxStarIntervalMinutes = 30;

  /// 1:00 to 99:59 (plan 012, HU-02).
  static const int minCountdownSeconds = 60;
  static const int maxCountdownSeconds = 5999;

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
  // The key keeps its plan 002 name: the saved fox size is the pet size.
  static const String petSizeKey = 'nc.foxSize';
  static const String animatedBackgroundKey = 'nc.animatedBackground';
  static const String themeModeKey = 'nc.themeMode';
  static const String starsEnabledKey = 'nc.starsEnabled';
  static const String starIntervalMinutesKey = 'nc.starIntervalMinutes';
  static const String countdownEnabledKey = 'nc.countdownEnabled';
  static const String countdownSecondsKey = 'nc.countdownSeconds';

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

  /// Height of the fox (plan 002, HU-02) as a share of the play area's
  /// height, 0.20–0.60 (0.30 = 30 %).
  final double petSize;

  /// The fox's landscape comes alive (plan 002, HU-04): drifting clouds,
  /// the sun's faces, night while the fox sleeps. Reduced motion keeps it
  /// still whatever this says.
  final bool animatedBackground;

  /// Light, dark or the system's look (plan 002, HU-05).
  final AppThemeMode themeMode;

  /// The star counter is shown and counts (plan 005, HU-02).
  final bool starsEnabled;

  /// Minutes of calm per star, 1–30 (plan 005, HU-02).
  final int starIntervalMinutes;

  /// The countdown ribbon is shown (plan 012, HU-01). Off by default.
  final bool countdownEnabled;

  /// The countdown's duration in total seconds, 60–5999 (1:00–99:59;
  /// plan 012, HU-02). One value, so it is never half read.
  final int countdownSeconds;

  /// The settings with the given fields changed. [ballCount] and
  /// [inputDeviceId] are functions so they can be set back to null
  /// (automatic, default microphone): `copyWith(ballCount: () => null)`.
  AppSettings copyWith({
    int? threshold,
    double? sensitivity,
    int? Function()? ballCount,
    String? Function()? inputDeviceId,
    bool? alertEnabled,
    AlertSound? alertSound,
    double? sustainSeconds,
    double? cooldownSeconds,
    BallThemeId? themeId,
    bool? reduceMotion,
    AppLanguage? language,
    double? petSize,
    bool? animatedBackground,
    AppThemeMode? themeMode,
    bool? starsEnabled,
    int? starIntervalMinutes,
    bool? countdownEnabled,
    int? countdownSeconds,
  }) => AppSettings(
    threshold: threshold ?? this.threshold,
    sensitivity: sensitivity ?? this.sensitivity,
    ballCount: ballCount == null ? this.ballCount : ballCount(),
    inputDeviceId: inputDeviceId == null ? this.inputDeviceId : inputDeviceId(),
    alertEnabled: alertEnabled ?? this.alertEnabled,
    alertSound: alertSound ?? this.alertSound,
    sustainSeconds: sustainSeconds ?? this.sustainSeconds,
    cooldownSeconds: cooldownSeconds ?? this.cooldownSeconds,
    themeId: themeId ?? this.themeId,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    language: language ?? this.language,
    petSize: petSize ?? this.petSize,
    animatedBackground: animatedBackground ?? this.animatedBackground,
    themeMode: themeMode ?? this.themeMode,
    starsEnabled: starsEnabled ?? this.starsEnabled,
    starIntervalMinutes: starIntervalMinutes ?? this.starIntervalMinutes,
    countdownEnabled: countdownEnabled ?? this.countdownEnabled,
    countdownSeconds: countdownSeconds ?? this.countdownSeconds,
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
    petSizeKey: petSize,
    animatedBackgroundKey: animatedBackground,
    themeModeKey: themeMode.name,
    starsEnabledKey: starsEnabled,
    starIntervalMinutesKey: starIntervalMinutes,
    countdownEnabledKey: countdownEnabled,
    countdownSecondsKey: countdownSeconds,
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
      other.language == language &&
      other.petSize == petSize &&
      other.animatedBackground == animatedBackground &&
      other.themeMode == themeMode &&
      other.starsEnabled == starsEnabled &&
      other.starIntervalMinutes == starIntervalMinutes &&
      other.countdownEnabled == countdownEnabled &&
      other.countdownSeconds == countdownSeconds;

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
    petSize,
    animatedBackground,
    themeMode,
    starsEnabled,
    starIntervalMinutes,
    countdownEnabled,
    countdownSeconds,
  );

  @override
  String toString() => 'AppSettings(${toMap()})';
}

int? _int(Object? value, int min, int max) => switch (value) {
  final int v when v >= min && v <= max => v,
  _ => null,
};

/// [value] if it is a number within [min]–[max], rounded to the nearest
/// multiple of [step] when given.
double? _double(Object? value, double min, double max, {double? step}) =>
    switch (value) {
      final num v when v >= min && v <= max =>
        // Divided by the steps per unit, not multiplied by the step: 9 / 20
        // is the double 0.45, while 9 × 0.05 is not.
        step == null ? v.toDouble() : (v / step).round() / (1 / step),
      _ => null,
    };

bool? _bool(Object? value) => value is bool ? value : null;

T? _enum<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}
