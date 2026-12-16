import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/models/alert_sound.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/app_theme_mode.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';

void main() {
  const custom = AppSettings(
    threshold: 75,
    sensitivity: 1.5,
    ballCount: 120,
    inputDeviceId: 'usb-mic',
    alertEnabled: false,
    alertSound: AlertSound.beep,
    sustainSeconds: 3.5,
    cooldownSeconds: 12,
    themeId: BallThemeId.eyes,
    reduceMotion: true,
    language: AppLanguage.es,
    petSize: 0.45,
    animatedBackground: false,
    themeMode: AppThemeMode.dark,
    starsEnabled: false,
    starIntervalMinutes: 12,
    countdownEnabled: true,
    countdownSeconds: 90,
  );

  test('defaults of the plan', () {
    const settings = AppSettings();
    expect(settings.threshold, 60);
    expect(settings.sensitivity, 1.0);
    expect(settings.ballCount, isNull);
    expect(settings.inputDeviceId, isNull);
    expect(settings.alertEnabled, isTrue);
    expect(settings.alertSound, AlertSound.shh);
    expect(settings.sustainSeconds, 2.0);
    expect(settings.cooldownSeconds, 5.0);
    expect(settings.themeId, BallThemeId.fox);
    expect(settings.reduceMotion, isFalse);
    expect(settings.language, AppLanguage.system);
    expect(settings.petSize, 0.3);
    expect(settings.animatedBackground, isTrue);
    expect(settings.themeMode, AppThemeMode.system);
    // Plan 005, HU-02.
    expect(settings.starsEnabled, isTrue);
    expect(settings.starIntervalMinutes, 5);
    // Plan 012, HU-01: off on a new install or an update.
    expect(settings.countdownEnabled, isFalse);
    // Plan 012, HU-02: 10:00.
    expect(settings.countdownSeconds, 600);
  });

  test('every enum of the plan', () {
    expect(AlertSound.values.map((v) => v.name), ['shh', 'beep', 'none']);
    expect(BallThemeId.values.map((v) => v.name), [
      'colorBalls',
      'faces',
      'numbers',
      'eyes',
      'bubbles',
      'fox',
      'bunny',
      'elephant',
      'panda',
      'kitten',
      'penguin',
      'fawn',
    ]);
    expect(AppLanguage.values.map((v) => v.name), ['system', 'es', 'en']);
  });

  test('the pets are the fox, the bunny (plan 003), the elephant (plan '
      '004), the panda (plan 008), the kitten (plan 009), the little '
      'penguin (plan 010) and the little fawn (plan 019)', () {
    expect(
      [
        for (final id in BallThemeId.values)
          if (id.isPet) id,
      ],
      [
        BallThemeId.fox,
        BallThemeId.bunny,
        BallThemeId.elephant,
        BallThemeId.panda,
        BallThemeId.kitten,
        BallThemeId.penguin,
        BallThemeId.fawn,
      ],
    );
  });

  test('a saved bunny is read back (plan 003)', () {
    expect(
      AppSettings.fromMap(const {'nc.themeId': 'bunny'}).themeId,
      BallThemeId.bunny,
    );
  });

  test('a saved elephant is read back (plan 004)', () {
    expect(
      AppSettings.fromMap(const {'nc.themeId': 'elephant'}).themeId,
      BallThemeId.elephant,
    );
  });

  test('a saved panda is read back (plan 008); a new install still starts '
      'with the fox', () {
    expect(
      AppSettings.fromMap(const {'nc.themeId': 'panda'}).themeId,
      BallThemeId.panda,
    );
    expect(AppSettings.fromMap(const {}).themeId, BallThemeId.fox);
  });

  test('a saved kitten is read back (plan 009); a new install still starts '
      'with the fox', () {
    expect(
      AppSettings.fromMap(const {'nc.themeId': 'kitten'}).themeId,
      BallThemeId.kitten,
    );
    expect(AppSettings.fromMap(const {}).themeId, BallThemeId.fox);
  });

  test('toMap → fromMap gives the same settings', () {
    expect(AppSettings.fromMap(custom.toMap()), custom);
    expect(
      AppSettings.fromMap(const AppSettings().toMap()),
      const AppSettings(),
    );
  });

  test('stored under the nc.* keys', () {
    expect(custom.toMap(), {
      'nc.threshold': 75,
      'nc.sensitivity': 1.5,
      'nc.ballCount': 120,
      'nc.inputDeviceId': 'usb-mic',
      'nc.alertEnabled': false,
      'nc.alertSound': 'beep',
      'nc.sustainSeconds': 3.5,
      'nc.cooldownSeconds': 12.0,
      'nc.themeId': 'eyes',
      'nc.reduceMotion': true,
      'nc.language': 'es',
      'nc.foxSize': 0.45,
      'nc.animatedBackground': false,
      'nc.themeMode': 'dark',
      'nc.starsEnabled': false,
      'nc.starIntervalMinutes': 12,
      'nc.countdownEnabled': true,
      'nc.countdownSeconds': 90,
    });
  });

  test('an empty map gives the defaults', () {
    expect(AppSettings.fromMap(const {}), const AppSettings());
  });

  group('fromMap is tolerant field by field', () {
    // Each bad value only resets its own field.
    final cases = <String, List<Object?>>{
      'nc.threshold': ['60', 60.5, -1, 101, true],
      'nc.sensitivity': ['1', 0.05, 2.5, false],
      'nc.ballCount': ['100', 24, 251, 100.0],
      'nc.inputDeviceId': [12, true],
      'nc.alertEnabled': ['true', 1],
      'nc.alertSound': ['loud', 1, null],
      'nc.sustainSeconds': ['2', 0.4, 10.5],
      'nc.cooldownSeconds': ['5', -1, 31],
      'nc.themeId': ['stars', 3],
      'nc.reduceMotion': ['yes', 0],
      'nc.language': ['fr', 2],
      'nc.foxSize': ['0.3', 0.15, 0.65, true],
      'nc.animatedBackground': ['false', 0, 1.0],
      'nc.themeMode': ['night', 1, true, null],
      'nc.starsEnabled': ['true', 1, null],
      'nc.starIntervalMinutes': ['5', 0, 31, 5.5, true, null],
      'nc.countdownEnabled': ['true', 1, null, 'on'],
      'nc.countdownSeconds': [59, 6000, 90.0, '90', null, true],
    };
    final defaults = const AppSettings().toMap();

    for (final MapEntry(:key, value: badValues) in cases.entries) {
      for (final bad in badValues) {
        test('$key = $bad → default of $key only', () {
          final map = {...custom.toMap(), key: bad};
          final read = AppSettings.fromMap(map).toMap();
          expect(read[key], defaults[key]);
          for (final other in read.keys.where((k) => k != key)) {
            expect(read[other], custom.toMap()[other], reason: other);
          }
        });
      }
    }

    test('whole numbers are read as decimals where a decimal is stored', () {
      final read = AppSettings.fromMap(const {
        'nc.sensitivity': 2,
        'nc.sustainSeconds': 4,
        'nc.cooldownSeconds': 0,
      });
      expect(read.sensitivity, 2.0);
      expect(read.sustainSeconds, 4.0);
      expect(read.cooldownSeconds, 0.0);
    });

    test(
      'a value in range but off its step is rounded to the nearest step',
      () {
        final read = AppSettings.fromMap(const {
          'nc.sustainSeconds': 2.3,
          'nc.cooldownSeconds': 4.4,
          'nc.foxSize': 0.42,
        });
        expect(read.sustainSeconds, 2.5);
        expect(read.cooldownSeconds, 4.0);
        expect(read.petSize, closeTo(0.4, 1e-9));
        final other = AppSettings.fromMap(const {
          'nc.sustainSeconds': 2.2,
          'nc.cooldownSeconds': 29.6,
        });
        expect(other.sustainSeconds, 2.0);
        expect(other.cooldownSeconds, 30.0);
      },
    );

    test('the limits of each range are valid', () {
      final low = AppSettings.fromMap(const {
        'nc.threshold': 0,
        'nc.sensitivity': 0.1,
        'nc.ballCount': 25,
        'nc.sustainSeconds': 0.5,
        'nc.cooldownSeconds': 0,
        'nc.foxSize': 0.2,
      });
      expect(low.petSize, 0.2);
      expect(
        [
          low.threshold,
          low.sensitivity,
          low.ballCount,
          low.sustainSeconds,
          low.cooldownSeconds,
        ],
        [0, 0.1, 25, 0.5, 0],
      );
      final high = AppSettings.fromMap(const {
        'nc.threshold': 100,
        'nc.sensitivity': 2.0,
        'nc.ballCount': 250,
        'nc.sustainSeconds': 10,
        'nc.cooldownSeconds': 30,
        'nc.foxSize': 0.6,
      });
      expect(high.petSize, 0.6);
      expect(
        [
          high.threshold,
          high.sensitivity,
          high.ballCount,
          high.sustainSeconds,
          high.cooldownSeconds,
        ],
        [100, 2.0, 250, 10, 30],
      );
    });

    test('a star every 1 to 30 minutes (plan 005, HU-02)', () {
      for (final minutes in [1, 30]) {
        expect(
          AppSettings.fromMap({'nc.starIntervalMinutes': minutes})
              .starIntervalMinutes,
          minutes,
        );
      }
    });
  });

  group('copyWith', () {
    test('changes only the given fields', () {
      final changed = custom.copyWith(
        threshold: 40,
        themeId: BallThemeId.faces,
      );
      expect(changed.petSize, 0.45);
      expect(custom.copyWith(petSize: 0.6).petSize, 0.6);
      expect(custom.copyWith(starsEnabled: true).starsEnabled, isTrue);
      expect(custom.copyWith(starIntervalMinutes: 3).starIntervalMinutes, 3);
      expect(
        custom.copyWith(countdownEnabled: false).countdownEnabled,
        isFalse,
      );
      expect(changed.countdownEnabled, isTrue);
      expect(custom.copyWith(countdownSeconds: 61).countdownSeconds, 61);
      expect(changed.countdownSeconds, 90);
      expect(changed.starIntervalMinutes, 12);
      expect(changed.threshold, 40);
      expect(changed.themeId, BallThemeId.faces);
      expect(
        changed.copyWith(threshold: 75, themeId: BallThemeId.eyes),
        custom,
      );
    });

    test('can set the optional fields back to automatic / default', () {
      final cleared = custom.copyWith(
        ballCount: () => null,
        inputDeviceId: () => null,
      );
      expect(cleared.ballCount, isNull);
      expect(cleared.inputDeviceId, isNull);
      expect(custom.copyWith().ballCount, 120);
      expect(custom.copyWith(ballCount: () => 60).ballCount, 60);
      expect(
        custom.copyWith(inputDeviceId: () => 'usb-2').inputDeviceId,
        'usb-2',
      );
    });
  });

  test('equal settings are ==, with the same hashCode', () {
    final copy = AppSettings.fromMap(custom.toMap());
    expect(copy, custom);
    expect(copy.hashCode, custom.hashCode);
    expect(custom == const AppSettings(), isFalse);
    expect(
      const AppSettings(countdownEnabled: true) == const AppSettings(),
      isFalse,
    );
    expect(
      const AppSettings(countdownSeconds: 90) == const AppSettings(),
      isFalse,
    );
    expect(
      const AppSettings(countdownSeconds: 90).hashCode ==
          const AppSettings().hashCode,
      isFalse,
    );
  });

  test('a saved countdown switch is read back; a missing one is off', () {
    expect(
      AppSettings.fromMap(const {'nc.countdownEnabled': true}).countdownEnabled,
      isTrue,
    );
    expect(AppSettings.fromMap(const {}).countdownEnabled, isFalse);
  });

  test('a saved countdown duration within 1:00–99:59 is read back; '
      'a missing one is 10:00 (plan 012, HU-02)', () {
    for (final seconds in [60, 90, 5999]) {
      expect(
        AppSettings.fromMap({'nc.countdownSeconds': seconds}).countdownSeconds,
        seconds,
      );
    }
    expect(AppSettings.fromMap(const {}).countdownSeconds, 600);
    expect(AppSettings.minCountdownSeconds, 60);
    expect(AppSettings.maxCountdownSeconds, 5999);
    expect(AppSettings.countdownSecondsKey, 'nc.countdownSeconds');
  });
}
