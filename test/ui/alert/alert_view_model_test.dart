import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late PlaygroundViewModel playground;
  late AlertViewModel alert;

  setUp(() async {
    microphone = FakeMicrophoneService();
    clock = FakeClock();
    settings = SettingsRepository();
    listening = listeningViewModel(microphone);
    playground = playgroundViewModel(listening, settings: settings);
    alert = AlertViewModel(
      listening: listening,
      settings: settings,
      playground: playground,
      random: math.Random(7),
      clock: clock.call,
    );
    await listening.start();
  });

  tearDown(() {
    alert.dispose();
    playground.dispose();
    listening.dispose();
  });

  /// [seconds] of samples every 0.1 s: loud (level ≈ 70–99; with
  /// [rms] 0.1 it settles at 80) or silent.
  Future<void> sound(
    double seconds, {
    bool loud = true,
    double rms = 0.3,
  }) async {
    for (var i = 0; i < (seconds * 10).round(); i++) {
      clock.advance(0.1);
      microphone.emit(loud ? loudPcm(rms: rms) : silentPcm());
      await pumpEventQueue();
    }
  }

  group('defaults: threshold 60, 2 s sustained, 5 s pause', () {
    test('loud for less than 2 s: no alert', () async {
      // The level falls slowly: it stays over 60 for ~0.2 s after the noise.
      await sound(1.7);
      await sound(1, loud: false);
      await sound(1.7);
      expect(alert.alertSerial, 0);
    });

    test('loud for 2 s in a row: an alert, and the balls react', () async {
      await sound(2);
      expect(alert.alertSerial, 0);
      await sound(0.1);
      expect(alert.alertSerial, 1);
      expect(playground.mood.value, BallMood.angry);
    });

    test('still loud: the next alert only after the 5 s pause', () async {
      await sound(2.1);
      await sound(4.9);
      expect(alert.alertSerial, 1);
      await sound(0.1);
      expect(alert.alertSerial, 2);
    });

    test('tells its listeners about each alert', () async {
      var heard = 0;
      alert.addListener(() => heard++);
      await sound(2.1);
      expect(heard, 1);
    });
  });

  test('the times and threshold come from the settings', () async {
    await settings.update(
      const AppSettings(threshold: 90, sustainSeconds: 0.5, cooldownSeconds: 0),
    );
    await sound(3, rms: 0.1);
    expect(alert.alertSerial, 0, reason: 'the level settles at 80');
    await settings.update(
      const AppSettings(threshold: 30, sustainSeconds: 0.5, cooldownSeconds: 0),
    );
    // Over 30 from the first sample: alerts at 0.5 s and 1 s after it.
    await sound(1.1, rms: 0.1);
    expect(alert.alertSerial, 2);
  });

  test(
    'alert turned off: never fires, the balls still hear the noise',
    () async {
      await settings.update(const AppSettings(alertEnabled: false));
      playground.resize(390, 600);
      await sound(12);
      expect(alert.alertSerial, 0);
      expect(playground.mood.value, BallMood.calm);
      expect(playground.isAwake, isTrue);
    },
  );

  test('turned off and on again: the seconds before do not count', () async {
    await sound(1.5);
    await settings.update(const AppSettings(alertEnabled: false));
    await sound(0.1);
    await settings.update(const AppSettings());
    await sound(1.5);
    expect(alert.alertSerial, 0);
  });

  test('microphone off: no time builds up', () async {
    await sound(1.5);
    await listening.toggleMicrophone();
    clock.advance(10);
    await listening.toggleMicrophone();
    await sound(1.5);
    expect(alert.alertSerial, 0);
  });

  test('app hidden: no time builds up', () async {
    await sound(1.5);
    await listening.pause();
    clock.advance(10);
    await listening.resume();
    await sound(1.5);
    expect(alert.alertSerial, 0);
  });

  test('a random message, never the same twice in a row', () async {
    await settings.update(
      const AppSettings(sustainSeconds: 0.5, cooldownSeconds: 0),
    );
    final messages = <int>[];
    alert.addListener(() => messages.add(alert.messageIndex));
    await sound(30);
    expect(messages.length, greaterThan(20));
    expect(messages.toSet(), {0, 1, 2});
    for (var i = 1; i < messages.length; i++) {
      expect(messages[i], isNot(messages[i - 1]));
    }
  });

  group('threshold control', () {
    test('reads the threshold and the alert switch from the settings', () {
      expect(alert.threshold, 60);
      expect(alert.alertEnabled, isTrue);
    });

    test('setThreshold saves it, within 0–100, and tells listeners', () async {
      var heard = 0;
      alert
        ..addListener(() => heard++)
        ..setThreshold(42);
      await pumpEventQueue();
      expect(settings.settings.threshold, 42);
      expect(alert.threshold, 42);
      expect(heard, 1);

      alert.setThreshold(140);
      await pumpEventQueue();
      expect(settings.settings.threshold, 100);
      alert.setThreshold(-3);
      await pumpEventQueue();
      expect(settings.settings.threshold, 0);
    });

    test('a change from elsewhere (Settings, HU-06) is heard too', () async {
      var heard = 0;
      alert.addListener(() => heard++);
      await settings.update(const AppSettings(alertEnabled: false));
      expect(alert.alertEnabled, isFalse);
      expect(heard, 1);
      await settings.update(
        const AppSettings(alertEnabled: false, sensitivity: 2),
      );
      expect(heard, 1, reason: 'nothing it shows changed');
    });
  });

  // HU-05: the alerts of this session.
  group('counter', () {
    test('starts at 0', () {
      expect(alert.count, 0);
    });

    test('grows by one with each alert that really fires', () async {
      await sound(2.1);
      expect(alert.count, 1);
      // Still loud during the 5 s pause: no alert, so no count.
      await sound(4.9);
      expect(alert.count, 1);
      await sound(0.1);
      expect(alert.count, 2);
      expect(alert.count, alert.alertSerial);
    });

    test('loud for less than 2 s, alert off or microphone off: '
        'nothing to count', () async {
      await sound(1.5);
      await settings.update(const AppSettings(alertEnabled: false));
      await sound(5);
      await settings.update(const AppSettings());
      await listening.toggleMicrophone();
      clock.advance(10);
      expect(alert.count, 0);
    });

    test('resetCount puts it back to 0 and tells listeners, without a new '
        'alert', () async {
      await sound(2.1);
      await sound(5);
      expect(alert.count, 2);
      var heard = 0;
      alert
        ..addListener(() => heard++)
        ..resetCount();
      expect(alert.count, 0);
      expect(heard, 1);
      expect(alert.alertSerial, 2, reason: 'the message must not show again');
    });

    test('resetting at 0 tells nobody', () {
      var heard = 0;
      alert
        ..addListener(() => heard++)
        ..resetCount();
      expect(heard, 0);
    });

    test('after a reset it counts the next alerts from 0', () async {
      await sound(2.1);
      alert.resetCount();
      // The pause after the last alert still applies (the reset only
      // touches the count).
      await sound(4.9);
      expect(alert.count, 0);
      await sound(0.1);
      expect(alert.count, 1);
    });

    test('not kept between sessions: nothing goes to the settings, and a '
        'new alert view model starts at 0', () async {
      await sound(2.1);
      final before = settings.settings;
      alert.resetCount();
      await sound(5);
      expect(settings.settings, before);

      final next = AlertViewModel(
        listening: listening,
        settings: settings,
        playground: playground,
        random: math.Random(3),
        clock: clock.call,
      );
      addTearDown(next.dispose);
      expect(next.count, 0);
    });
  });

  test('after dispose it hears nothing', () async {
    final local = AlertViewModel(
      listening: listening,
      settings: settings,
      playground: playground,
      random: math.Random(1),
      clock: clock.call,
    )..dispose();
    await sound(3);
    expect(local.alertSerial, 0);
  });
}
