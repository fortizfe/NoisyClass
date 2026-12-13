import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/data/services/microphone_service.dart';
import 'package:noisyclass/domain/models/alert_sound.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/app_theme_mode.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';

import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../fakes/fake_audio_recorder.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../helpers/ball_settings.dart';

void main() {
  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  late SettingsViewModel viewModel;
  var currentBalls = 90;
  var maxBalls = 150;
  late List<AlertSound> previewed;

  setUp(() {
    microphone = FakeMicrophoneService();
    settings = ballSettingsRepository();
    currentBalls = 90;
    maxBalls = 150;
    previewed = [];
    viewModel = SettingsViewModel(
      settings: settings,
      microphones: NoiseLevelRepository(microphone: microphone),
      currentBallCount: () => currentBalls,
      maxBallCount: () => maxBalls,
      previewSound: previewed.add,
    );
  });

  tearDown(() => viewModel.dispose());

  test('shows the repository settings and speaks when they change', () async {
    var notified = 0;
    viewModel.addListener(() => notified++);
    await settings.update(const AppSettings(threshold: 33));
    expect(viewModel.settings.threshold, 33);
    expect(notified, 1);
  });

  group('setters keep each value in its range and step', () {
    test('threshold 0–100', () async {
      await viewModel.setThreshold(72);
      expect(settings.settings.threshold, 72);
      await viewModel.setThreshold(140);
      expect(settings.settings.threshold, 100);
      await viewModel.setThreshold(-3);
      expect(settings.settings.threshold, 0);
    });

    test('sensitivity 10–200 % in steps of 5 %', () async {
      await viewModel.setSensitivity(1.234);
      expect(settings.settings.sensitivity, closeTo(1.25, 1e-9));
      await viewModel.setSensitivity(0.01);
      expect(settings.settings.sensitivity, closeTo(0.1, 1e-9));
      await viewModel.setSensitivity(3);
      expect(settings.settings.sensitivity, closeTo(2, 1e-9));
    });

    test('fox size 20–60 % in steps of 5 %, exact doubles (plan 002, '
        'HU-02)', () async {
      await viewModel.setPetSize(0.43);
      expect(settings.settings.petSize, 0.45);
      await viewModel.setPetSize(0.05);
      expect(settings.settings.petSize, 0.2);
      await viewModel.setPetSize(0.9);
      expect(settings.settings.petSize, 0.6);
    });

    test('light, dark or the system (plan 002, HU-05)', () async {
      for (final mode in [
        AppThemeMode.dark,
        AppThemeMode.light,
        AppThemeMode.system,
      ]) {
        await viewModel.setThemeMode(mode);
        expect(settings.settings.themeMode, mode);
      }
    });

    test('animated background on and off (plan 002, HU-04)', () async {
      await viewModel.setAnimatedBackground(false);
      expect(settings.settings.animatedBackground, isFalse);
      await viewModel.setAnimatedBackground(true);
      expect(settings.settings.animatedBackground, isTrue);
    });

    test('time over the threshold 0.5–10 s in steps of 0.5 s', () async {
      await viewModel.setSustainSeconds(3.3);
      expect(settings.settings.sustainSeconds, 3.5);
      await viewModel.setSustainSeconds(0);
      expect(settings.settings.sustainSeconds, 0.5);
      await viewModel.setSustainSeconds(12);
      expect(settings.settings.sustainSeconds, 10);
    });

    test('pause between alerts 0–30 s in steps of 1 s', () async {
      await viewModel.setCooldownSeconds(7.6);
      expect(settings.settings.cooldownSeconds, 8);
      await viewModel.setCooldownSeconds(-1);
      expect(settings.settings.cooldownSeconds, 0);
      await viewModel.setCooldownSeconds(31);
      expect(settings.settings.cooldownSeconds, 30);
    });

    test('the countdown on and off (plan 012, HU-01)', () async {
      await viewModel.setCountdownEnabled(true);
      expect(settings.saved.value.countdownEnabled, isTrue);
      await viewModel.setCountdownEnabled(false);
      expect(settings.saved.value.countdownEnabled, isFalse);
    });

    test(
      'stars on and off; a star every 1–30 minutes (plan 005, HU-02)',
      () async {
        await viewModel.setStarsEnabled(false);
        expect(settings.settings.starsEnabled, isFalse);
        await viewModel.setStarIntervalMinutes(12.4);
        expect(settings.settings.starIntervalMinutes, 12);
        await viewModel.setStarIntervalMinutes(0);
        expect(settings.settings.starIntervalMinutes, 1);
        await viewModel.setStarIntervalMinutes(31);
        expect(settings.settings.starIntervalMinutes, 30);
        await viewModel.setStarIntervalMinutes(7, save: false);
        expect(settings.settings.starIntervalMinutes, 7);
        expect(settings.saved.value.starIntervalMinutes, 30);
      },
    );

    test('while a slider moves the value changes without being saved; '
        'it is saved when the slider is let go', () async {
      // A device already through the fox migration (plan 002, HU-01).
      const migrated = {SettingsRepository.foxDefaultAppliedKey: true};
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(migrated);
      final saved = await SettingsRepository.load();
      final local = SettingsViewModel(
        settings: saved,
        microphones: NoiseLevelRepository(microphone: microphone),
        currentBallCount: () => currentBalls,
        maxBallCount: () => maxBalls,
        previewSound: (_) {},
      );
      addTearDown(local.dispose);

      await local.setThreshold(70, save: false);
      await local.setSensitivity(1.5, save: false);
      await local.setSustainSeconds(3, save: false);
      await local.setCooldownSeconds(9, save: false);
      await local.setBallCount(60, save: false);
      await local.setPetSize(0.45, save: false);
      expect(saved.settings.threshold, 70);
      expect(saved.settings.petSize, 0.45);
      expect(await SharedPreferencesAsync().getAll(), migrated);

      await local.setThreshold(70);
      expect(await SharedPreferencesAsync().getAll(), hasLength(6 + 1));
    });

    test('alert, sound, theme, reduced motion and language', () async {
      await viewModel.setAlertEnabled(false);
      await viewModel.setAlertSound(AlertSound.beep);
      await viewModel.setTheme(BallThemeId.numbers);
      await viewModel.setReduceMotion(true);
      await viewModel.setLanguage(AppLanguage.es);
      expect(
        settings.settings,
        const AppSettings(
          alertEnabled: false,
          alertSound: AlertSound.beep,
          themeId: BallThemeId.numbers,
          reduceMotion: true,
          language: AppLanguage.es,
        ),
      );
    });
  });

  group('alert sound (HU-04)', () {
    test('choosing one saves it and plays a short preview', () async {
      await viewModel.setAlertSound(AlertSound.beep);
      expect(settings.settings.alertSound, AlertSound.beep);
      expect(previewed, [AlertSound.beep]);

      await viewModel.setAlertSound(AlertSound.shh);
      expect(previewed, [AlertSound.beep, AlertSound.shh]);
    });

    test('"No sound" is saved with no preview', () async {
      await viewModel.setAlertSound(AlertSound.none);
      expect(settings.settings.alertSound, AlertSound.none);
      expect(previewed, isEmpty);
    });
  });

  group('number of balls', () {
    test('automatic by default, showing how many there are now', () {
      expect(viewModel.automaticBallCount, isTrue);
      expect(viewModel.ballCount, 90);
      expect(viewModel.maxBallCount, 150);
    });

    test('turning automatic off starts from the current count', () async {
      await viewModel.setAutomaticBallCount(false);
      expect(settings.settings.ballCount, 90);
      expect(viewModel.automaticBallCount, isFalse);

      await viewModel.setAutomaticBallCount(true);
      expect(settings.settings.ballCount, isNull);
    });

    test('a manual count goes from 25 to the maximum of this screen', () async {
      await viewModel.setBallCount(200);
      expect(settings.settings.ballCount, 150);
      await viewModel.setBallCount(3);
      expect(settings.settings.ballCount, 25);
      await viewModel.setBallCount(60);
      expect(settings.settings.ballCount, 60);
    });

    test('a saved count over the maximum of a smaller screen shows the '
        'maximum, and the saved value is kept', () async {
      await settings.update(const AppSettings(ballCount: 240));
      expect(viewModel.ballCount, 150);
      expect(settings.settings.ballCount, 240);
    });
  });

  group('microphones', () {
    const usb = InputDeviceOption(id: 'usb', label: 'USB Microphone');

    test('unknown until loaded', () {
      expect(viewModel.devices, isNull);
    });

    test('loads the list of input devices', () async {
      microphone.devices = [FakeMicrophoneService.builtIn, usb];
      var notified = 0;
      viewModel.addListener(() => notified++);

      await viewModel.loadDevices();

      expect(viewModel.devices, [FakeMicrophoneService.builtIn, usb]);
      expect(viewModel.canChooseDevice, isTrue);
      expect(notified, 1);
    });

    test('a single device: nothing to choose', () async {
      await viewModel.loadDevices();
      expect(viewModel.devices, [FakeMicrophoneService.builtIn]);
      expect(viewModel.canChooseDevice, isFalse);
    });

    test('a browser with one physical microphone: nothing to choose', () async {
      final recorder = FakeAudioRecorder()
        ..devices = const [
          InputDevice(id: 'default', label: 'Default - Mic'),
          InputDevice(id: 'abc', label: 'Mic'),
        ];
      final web = SettingsViewModel(
        settings: settings,
        microphones: NoiseLevelRepository(
          microphone: MicrophoneService(recorder: recorder, browser: true),
        ),
        currentBallCount: () => currentBalls,
        maxBallCount: () => maxBalls,
        previewSound: (_) {},
      );
      addTearDown(web.dispose);
      await web.loadDevices();
      expect(web.devices, const [InputDeviceOption(id: 'abc', label: 'Mic')]);
      expect(web.canChooseDevice, isFalse);
    });

    test('where the platform cannot choose (iOS): nothing to choose', () async {
      microphone
        ..devices = [FakeMicrophoneService.builtIn, usb]
        ..canChooseInputDevice = false;
      await viewModel.loadDevices();
      expect(viewModel.platformCanChooseDevice, isFalse);
      expect(viewModel.canChooseDevice, isFalse);
    });

    test('choosing one saves it; null is the system default', () async {
      await viewModel.setInputDevice('usb');
      expect(settings.settings.inputDeviceId, 'usb');
      await viewModel.setInputDevice(null);
      expect(settings.settings.inputDeviceId, isNull);
    });

    test(
      'a saved device that is not in the list shows as the default',
      () async {
        microphone.devices = [FakeMicrophoneService.builtIn, usb];
        await settings.update(const AppSettings(inputDeviceId: 'gone'));
        await viewModel.loadDevices();
        expect(viewModel.selectedDeviceId, isNull);

        await viewModel.setInputDevice('usb');
        expect(viewModel.selectedDeviceId, 'usb');
      },
    );
  });

  test('reset puts every setting back to its default', () async {
    await settings.update(
      const AppSettings(threshold: 20, ballCount: 40, language: AppLanguage.es),
    );
    await viewModel.reset();
    expect(settings.settings, const AppSettings());
  });
}
