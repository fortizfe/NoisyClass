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
  });

  group('on the device', () {
    /// What the device storage holds now, read through a fresh instance.
    Future<Map<String, Object?>> stored() => SharedPreferencesAsync().getAll();

    void useStore(Map<String, Object> data) {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(data);
    }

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
      );
      useStore({
        for (final MapEntry(:key, :value) in saved.toMap().entries) key: ?value,
      });

      final repository = await SettingsRepository.load();

      expect(repository.settings, saved);
    });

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
  });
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
