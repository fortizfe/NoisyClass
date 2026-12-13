import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart'
    show GetPreferencesParameters;

void main() {
  group('in memory', () {
    test('starts with the defaults', () {
      expect(SettingsRepository().settings, const AppSettings());
    });

    test('starts with the given settings', () {
      const initial = AppSettings(threshold: 30);
      expect(SettingsRepository(initial: initial).settings, initial);
    });

    test('update keeps the new settings and notifies once', () async {
      final repository = SettingsRepository();
      var notified = 0;
      repository.addListener(() => notified++);

      final next = repository.settings.copyWith(sensitivity: 1.5);
      await repository.update(next);

      expect(repository.settings, next);
      expect(notified, 1);
    });

    test('the same settings again do not notify', () async {
      final repository = SettingsRepository();
      var notified = 0;
      repository.addListener(() => notified++);
      await repository.update(const AppSettings());
      expect(notified, 0);
    });

    test('reset goes back to the defaults and notifies', () async {
      final repository = SettingsRepository(
        initial: const AppSettings(threshold: 30, reduceMotion: true),
      );
      var notified = 0;
      repository.addListener(() => notified++);

      await repository.reset();

      expect(repository.settings, const AppSettings());
      expect(notified, 1);
    });

    test('reset turns the countdown off (plan 012, HU-01)', () async {
      final repository = SettingsRepository(
        initial: const AppSettings(countdownEnabled: true),
      );
      await repository.reset();
      expect(repository.settings.countdownEnabled, isFalse);
      expect(repository.saved.value.countdownEnabled, isFalse);
    });

    test('reset sets the countdown back to 10:00 (plan 012, HU-02)', () async {
      final repository = SettingsRepository(
        initial: const AppSettings(countdownSeconds: 90),
      );
      await repository.reset();
      expect(repository.settings.countdownSeconds, 600);
      expect(repository.saved.value.countdownSeconds, 600);
    });
  });

  group('on the device', () {
    const migrated = SettingsRepository.foxDefaultAppliedKey;

    /// What the device storage holds now, read through a fresh instance,
    /// without the mark of the fox migration (its own tests check it).
    Future<Map<String, Object?>> stored() async =>
        (await SharedPreferencesAsync().getAll())..remove(migrated);

    /// A device as the store holds it, migrated or not.
    void useRawStore(Map<String, Object> data) {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(data);
    }

    /// A device that already went through the fox migration (HU-01 of
    /// plan 002), so its saved theme is kept.
    void useStore(Map<String, Object> data) =>
        useRawStore({migrated: true, ...data});

    test('nothing saved: the defaults', () async {
      useStore({});
      final repository = await SettingsRepository.load();
      expect(repository.settings, const AppSettings());
    });

    test('a storage that cannot be read: the defaults, in memory', () async {
      SharedPreferencesAsyncPlatform.instance = _UnreadableStore();
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previous);

      final repository = await SettingsRepository.load();
      await repository.update(repository.settings.copyWith(threshold: 45));

      expect(repository.settings, const AppSettings(threshold: 45));
      expect(errors, hasLength(1));
    });

    test('loads every saved value', () async {
      const saved = AppSettings(
        threshold: 72,
        sensitivity: 1.45,
        ballCount: 120,
        inputDeviceId: 'usb-mic',
        alertEnabled: false,
        sustainSeconds: 3.5,
        cooldownSeconds: 12,
        themeId: BallThemeId.eyes,
        reduceMotion: true,
        language: AppLanguage.es,
        countdownEnabled: true,
        countdownSeconds: 90,
      );
      useStore({
        for (final MapEntry(:key, :value) in saved.toMap().entries) key: ?value,
      });

      final repository = await SettingsRepository.load();

      expect(repository.settings, saved);
    });

    test(
      'the countdown switch is kept across restarts (plan 012, HU-01)',
      () async {
        useStore({});
        final first = await SettingsRepository.load();
        await first.update(first.settings.copyWith(countdownEnabled: true));
        expect(
          (await SettingsRepository.load()).settings.countdownEnabled,
          isTrue,
        );
        await first.update(first.settings.copyWith(countdownEnabled: false));
        expect(
          (await SettingsRepository.load()).settings.countdownEnabled,
          isFalse,
        );
      },
    );

    test('a corrupt or out-of-range value gives that field its default '
        'and keeps the others', () async {
      useStore({
        AppSettings.thresholdKey: 'loud',
        AppSettings.sensitivityKey: 5.0,
        AppSettings.ballCountKey: 12,
        AppSettings.languageKey: 'fr',
        AppSettings.alertEnabledKey: 'yes',
        AppSettings.cooldownSecondsKey: 9.0,
      });

      final repository = await SettingsRepository.load();

      expect(repository.settings, const AppSettings(cooldownSeconds: 9));
    });

    test('keys of other apps or versions are ignored', () async {
      useStore({'flutter.other': 3, 'nc.unknown': true});
      final repository = await SettingsRepository.load();
      expect(repository.settings, const AppSettings());
    });

    test('writes each change at once, and a fresh load sees it', () async {
      useStore({});
      final repository = await SettingsRepository.load();

      await repository.update(
        repository.settings.copyWith(
          threshold: 45,
          sensitivity: 0.5,
          ballCount: () => 80,
          inputDeviceId: () => 'mic-2',
          language: AppLanguage.en,
        ),
      );

      expect(await stored(), {
        AppSettings.thresholdKey: 45,
        AppSettings.sensitivityKey: 0.5,
        AppSettings.ballCountKey: 80,
        AppSettings.inputDeviceIdKey: 'mic-2',
        AppSettings.languageKey: 'en',
      });
      final reloaded = await SettingsRepository.load();
      expect(reloaded.settings, repository.settings);
    });

    test('preview shows a value at once without writing it; update writes '
        'what the preview left unsaved', () async {
      useStore({});
      final repository = await SettingsRepository.load();
      var notified = 0;
      repository.addListener(() => notified++);

      repository
        ..preview(repository.settings.copyWith(threshold: 61))
        ..preview(repository.settings.copyWith(threshold: 62));

      expect(repository.settings.threshold, 62);
      expect(notified, 2);
      expect(await stored(), isEmpty);

      await repository.update(repository.settings);

      expect(notified, 2);
      expect(await stored(), {AppSettings.thresholdKey: 62});
    });

    test('saved: what the device holds; it moves with update and reset, '
        'never with preview (plan 005, HU-02)', () async {
      useStore({AppSettings.starIntervalMinutesKey: 8});
      final repository = await SettingsRepository.load();
      expect(repository.saved.value.starIntervalMinutes, 8);
      final heard = <int>[];
      repository.saved.addListener(
        () => heard.add(repository.saved.value.starIntervalMinutes),
      );

      repository
        ..preview(repository.settings.copyWith(starIntervalMinutes: 9))
        ..preview(repository.settings.copyWith(starIntervalMinutes: 10));
      expect(heard, isEmpty);
      expect(repository.saved.value.starIntervalMinutes, 8);

      await repository.update(repository.settings);
      expect(heard, [10]);

      await repository.update(repository.settings);
      expect(heard, [10], reason: 'nothing new to save');

      await repository.reset();
      expect(heard, [10, 5]);
      repository.dispose();
    });

    test('only the changed keys are written', () async {
      useStore({AppSettings.thresholdKey: 70});
      final repository = await SettingsRepository.load();

      await repository.update(
        repository.settings.copyWith(alertEnabled: false),
      );

      expect(await stored(), {
        AppSettings.thresholdKey: 70,
        AppSettings.alertEnabledKey: false,
      });
    });

    test(
      'automatic balls and the default microphone remove their keys',
      () async {
        useStore({
          AppSettings.ballCountKey: 80,
          AppSettings.inputDeviceIdKey: 'mic-2',
        });
        final repository = await SettingsRepository.load();

        await repository.update(
          repository.settings.copyWith(
            ballCount: () => null,
            inputDeviceId: () => null,
          ),
        );

        expect(await stored(), isEmpty);
      },
    );

    test('a storage that refuses to write keeps the change for the session '
        'and reports it, without failing', () async {
      SharedPreferencesAsyncPlatform.instance = _FullStore();
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previous);
      final repository = await SettingsRepository.load();

      await repository.update(repository.settings.copyWith(threshold: 45));

      expect(repository.settings.threshold, 45);
      expect(errors, hasLength(1));
    });

    test('reset removes every saved value and notifies', () async {
      useStore({
        AppSettings.thresholdKey: 70,
        AppSettings.reduceMotionKey: true,
        'flutter.other': 3,
      });
      final repository = await SettingsRepository.load();
      var notified = 0;
      repository.addListener(() => notified++);

      await repository.reset();

      expect(repository.settings, const AppSettings());
      expect(notified, 1);
      // Only NoisyClass' own keys.
      expect(await stored(), {'flutter.other': 3});
    });

    group('the fox becomes the theme, once (plan 002, HU-01)', () {
      test('a new install: the fox, and the migration is marked', () async {
        useRawStore({});

        final repository = await SettingsRepository.load();

        expect(repository.settings.themeId, BallThemeId.fox);
        expect(await SharedPreferencesAsync().getAll(), {migrated: true});
      });

      test('another theme saved: the fox, saved, and the other settings '
          'untouched', () async {
        useRawStore({
          AppSettings.themeIdKey: 'eyes',
          AppSettings.thresholdKey: 72,
          AppSettings.sensitivityKey: 1.45,
          AppSettings.reduceMotionKey: true,
        });

        final repository = await SettingsRepository.load();

        expect(
          repository.settings,
          const AppSettings(
            threshold: 72,
            sensitivity: 1.45,
            reduceMotion: true,
          ),
        );
        expect(await SharedPreferencesAsync().getAll(), {
          migrated: true,
          AppSettings.thresholdKey: 72,
          AppSettings.sensitivityKey: 1.45,
          AppSettings.reduceMotionKey: true,
          AppSettings.themeIdKey: 'fox',
        });
      });

      test(
        'the fox already saved: stays, and the migration is marked',
        () async {
          useRawStore({AppSettings.themeIdKey: 'fox'});

          final repository = await SettingsRepository.load();

          expect(repository.settings.themeId, BallThemeId.fox);
          expect(await SharedPreferencesAsync().getAll(), {
            migrated: true,
            AppSettings.themeIdKey: 'fox',
          });
        },
      );

      test('once migrated, the chosen theme is kept on every start', () async {
        useRawStore({AppSettings.themeIdKey: 'faces'});
        final first = await SettingsRepository.load();
        await first.update(
          first.settings.copyWith(themeId: BallThemeId.bubbles),
        );

        for (var start = 0; start < 3; start++) {
          final again = await SettingsRepository.load();
          expect(again.settings.themeId, BallThemeId.bubbles);
        }
      });

      test('an unknown theme saved: the fox', () async {
        useRawStore({AppSettings.themeIdKey: 'dinosaurs'});
        final repository = await SettingsRepository.load();
        expect(repository.settings.themeId, BallThemeId.fox);
      });

      test('after a reset, the theme chosen next is kept (reset does not '
          'bring the migration back)', () async {
        useRawStore({AppSettings.themeIdKey: 'numbers'});
        final repository = await SettingsRepository.load();
        await repository.reset();
        expect(repository.settings.themeId, BallThemeId.fox);

        await repository.update(
          repository.settings.copyWith(themeId: BallThemeId.eyes),
        );

        final reloaded = await SettingsRepository.load();
        expect(reloaded.settings.themeId, BallThemeId.eyes);
      });

      test(
        'a mark that cannot be written: the fox for this session, no '
        'failure, and the migration is tried again on the next start',
        () async {
          final store = _NoBoolStore({AppSettings.themeIdKey: 'eyes'});
          SharedPreferencesAsyncPlatform.instance = store;
          final errors = <FlutterErrorDetails>[];
          final previous = FlutterError.onError;
          FlutterError.onError = errors.add;
          addTearDown(() => FlutterError.onError = previous);

          final repository = await SettingsRepository.load();

          expect(repository.settings.themeId, BallThemeId.fox);
          expect(errors, hasLength(1));
          expect(await SharedPreferencesAsync().getAll(), {
            AppSettings.themeIdKey: 'fox',
          });

          // The user picks another theme; the mark is still missing, so the
          // next start migrates again (and tries to mark it again).
          await repository.update(
            repository.settings.copyWith(themeId: BallThemeId.eyes),
          );
          final reloaded = await SettingsRepository.load();
          expect(reloaded.settings.themeId, BallThemeId.fox);
        },
      );
      test('a theme that cannot be written: the fox for this session, the '
          'migration left unmarked, so the next start tries again', () async {
        SharedPreferencesAsyncPlatform.instance = _NoStringStore({
          AppSettings.themeIdKey: 'eyes',
        });
        final errors = <FlutterErrorDetails>[];
        final previous = FlutterError.onError;
        FlutterError.onError = errors.add;
        addTearDown(() => FlutterError.onError = previous);

        final repository = await SettingsRepository.load();

        expect(repository.settings.themeId, BallThemeId.fox);
        expect(errors, hasLength(1));
        expect(await SharedPreferencesAsync().getAll(), {
          AppSettings.themeIdKey: 'eyes',
        });
      });
    });
  });
}

/// Storage that cannot write strings: the theme of the migration fails.
final class _NoStringStore extends InMemorySharedPreferencesAsync {
  new(super.data) : super.withData();

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) => throw StateError('quota exceeded');
}

/// Storage that cannot write booleans: the mark of the migration fails.
final class _NoBoolStore extends InMemorySharedPreferencesAsync {
  new(super.data) : super.withData();

  @override
  Future<bool> setBool(
    String key,
    bool value,
    SharedPreferencesOptions options,
  ) => throw StateError('quota exceeded');
}

/// Storage that cannot write (a browser in private mode, a full disk).
final class _FullStore extends InMemorySharedPreferencesAsync {
  new() : super.empty();

  @override
  Future<bool> setInt(
    String key,
    int value,
    SharedPreferencesOptions options,
  ) => throw StateError('quota exceeded');
}

/// Storage that cannot be read at all.
final class _UnreadableStore extends InMemorySharedPreferencesAsync {
  new() : super.empty();

  @override
  Future<Map<String, Object>> getPreferences(
    GetPreferencesParameters parameters,
    SharedPreferencesOptions options,
  ) => throw StateError('storage unavailable');
}
