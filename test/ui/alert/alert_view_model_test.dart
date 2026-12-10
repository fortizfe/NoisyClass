import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/alert/over_threshold.dart';
import 'package:noisyclass/domain/models/alert_clip.dart';
import 'package:noisyclass/domain/models/alert_sound.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_alert_sound_player.dart';
import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late PlaygroundViewModel playground;
  late FakeAlertSoundPlayer player;
  late AlertViewModel alert;

  setUp(() async {
    microphone = FakeMicrophoneService();
    player = FakeAlertSoundPlayer();
    clock = FakeClock();
    settings = ballSettingsRepository();
    listening = listeningViewModel(microphone);
    playground = playgroundViewModel(listening, settings: settings);
    alert = AlertViewModel(
      listening: listening,
      settings: settings,
      playground: playground,
      sounds: AlertSoundRepository(player: player),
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
    // No sound: it would make the alert deaf while it plays (HU-04).
    await settings.update(
      const AppSettings(
        threshold: 90,
        sustainSeconds: 0.5,
        cooldownSeconds: 0,
        alertSound: AlertSound.none,
      ),
    );
    await sound(3, rms: 0.1);
    expect(alert.alertSerial, 0, reason: 'the level settles at 80');
    await settings.update(
      const AppSettings(
        threshold: 30,
        sustainSeconds: 0.5,
        cooldownSeconds: 0,
        alertSound: AlertSound.none,
      ),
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
      const AppSettings(
        sustainSeconds: 0.5,
        cooldownSeconds: 0,
        alertSound: AlertSound.none,
      ),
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

  group("the balls' mood (plan 006)", () {
    test('still angry with noise more than 2 s after the alert', () async {
      await sound(2.1);
      expect(alert.alertSerial, 1);
      await sound(4);
      expect(alert.alertSerial, 1, reason: 'still within the 5 s pause');
      expect(playground.mood.value, BallMood.angry);
    });

    test('calm about 1 s after the level goes under the threshold, not '
        'before', () async {
      await sound(2.1);
      await sound(1);
      // The level falls slowly: find the first sample under the threshold.
      var under = 0;
      while (isOverThreshold(listening.level.value, alert.threshold)) {
        await sound(0.1, loud: false);
        expect(++under, lessThan(20));
      }
      await sound(0.8, loud: false);
      expect(playground.mood.value, BallMood.angry);
      await sound(0.3, loud: false);
      expect(playground.mood.value, BallMood.calm);
    });

    test('the alert turned off while they are angry: calm at once', () async {
      await sound(2.1);
      expect(playground.mood.value, BallMood.angry);
      await settings.update(const AppSettings(alertEnabled: false));
      expect(playground.mood.value, BallMood.calm);
    });

    test(
      'the microphone turned off while they are angry: calm at once',
      () async {
        await sound(2.1);
        expect(playground.mood.value, BallMood.angry);
        await listening.toggleMicrophone();
        expect(playground.mood.value, BallMood.calm);
      },
    );

    test('the app hidden while they are angry: calm at once', () async {
      await sound(2.1);
      await listening.pause();
      expect(playground.mood.value, BallMood.calm);
    });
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

  // Plan 005, HU-01: what breaks the calm for the stars.
  group('noiseSerial', () {
    test('grows with each alert', () async {
      expect(alert.noiseSerial, 0);
      await sound(2.1);
      expect(alert.noiseSerial, 1);
      expect(alert.alertSerial, 1);
    });

    test('alert off: grows when the alert would have fired, and nothing '
        'else happens', () async {
      await settings.update(const AppSettings(alertEnabled: false));
      playground.resize(390, 600);
      var heard = 0;
      alert.addListener(() => heard++);
      await sound(2.1);
      expect(alert.noiseSerial, 1);
      expect(heard, 1);
      expect(alert.alertSerial, 0);
      expect(alert.count, 0);
      expect(player.played, isEmpty);
      expect(playground.mood.value, BallMood.calm);
      // The same pause between them as the alert's (5 s).
      await sound(4.9);
      expect(alert.noiseSerial, 1);
      await sound(0.1);
      expect(alert.noiseSerial, 2);
    });

    test('alert turned off or on: the seconds before do not count', () async {
      await sound(1.5);
      await settings.update(const AppSettings(alertEnabled: false));
      await sound(1.5);
      await settings.update(const AppSettings());
      await sound(1.5);
      expect(alert.noiseSerial, 0);
    });

    test('microphone off: nothing grows', () async {
      await settings.update(const AppSettings(alertEnabled: false));
      await sound(1.5);
      await listening.toggleMicrophone();
      clock.advance(10);
      await listening.toggleMicrophone();
      await sound(1.5);
      expect(alert.noiseSerial, 0);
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
        sounds: AlertSoundRepository(player: player),
        random: math.Random(3),
        clock: clock.call,
      );
      addTearDown(next.dispose);
      expect(next.count, 0);
    });
  });

  group('sound (HU-04)', () {
    /// Alerts as often as the noise allows: 0.5 s over, no pause.
    Future<void> quickAlerts(AlertSound sound) => settings.update(
      AppSettings(sustainSeconds: 0.5, cooldownSeconds: 0, alertSound: sound),
    );

    /// When each alert fired (s), and the recording it played.
    Future<List<(double, AlertClip?)>> alertsOver(double seconds) async {
      final fired = <(double, AlertClip?)>[];
      var played = 0;
      alert.addListener(() {
        final clip = player.played.length > played ? player.played.last : null;
        played = player.played.length;
        fired.add((clock.seconds, clip));
      });
      await sound(seconds);
      return fired;
    }

    test('"Shh" (the default): each alert plays one of its two recordings, '
        'picked at random', () async {
      await quickAlerts(AlertSound.shh);
      final fired = await alertsOver(30);

      expect(fired.length, greaterThan(10));
      expect(player.played, hasLength(fired.length));
      expect(player.played.toSet(), {AlertClip.shh1, AlertClip.shh2});
    });

    test('"Beep": a short beep with each alert', () async {
      await quickAlerts(AlertSound.beep);
      final fired = await alertsOver(10);

      expect(fired, isNotEmpty);
      expect(player.played, everyElement(AlertClip.beep));
      expect(player.played, hasLength(fired.length));
    });

    test('"No sound": nothing plays and the alert looks the same', () async {
      await quickAlerts(AlertSound.none);
      await sound(0.6);

      expect(alert.alertSerial, 1);
      expect(playground.mood.value, BallMood.angry);
      expect(player.played, isEmpty);
    });

    for (final sound in [AlertSound.shh, AlertSound.beep]) {
      test('${sound.name}: while the recording plays, and until the meter '
          'has fallen back, the alert does not listen', () async {
        await quickAlerts(sound);
        final fired = await alertsOver(20);

        expect(fired.length, greaterThan(3));
        for (var i = 1; i < fired.length; i++) {
          final (at, clip) = fired[i - 1];
          // Not listening for the clip + the tail, then 0.5 s over again
          // (a sample every 0.1 s).
          expect(
            fired[i].$1 - at,
            greaterThanOrEqualTo(
              clip!.seconds + AlertViewModel.soundTailSeconds + 0.5 - 1e-9,
            ),
          );
        }
      });
    }

    test(
      '"No sound": nothing to wait for, the alert listens at once',
      () async {
        await quickAlerts(AlertSound.none);
        final fired = await alertsOver(5);

        for (var i = 1; i < fired.length; i++) {
          expect(fired[i].$1 - fired[i - 1].$1, closeTo(0.5, 1e-6));
        }
      },
    );

    test('its own sound never fires another alert, even with no pause '
        'between alerts', () async {
      await quickAlerts(AlertSound.beep);
      // Noise over the threshold for 0.6 s fires the alert; then only the
      // alert's own sound reaches the microphone, as loud as the noise.
      await sound(0.6);
      expect(alert.alertSerial, 1);
      var heard = 0;
      var playingUntil = double.negativeInfinity;
      for (var i = 0; i < 100; i++) {
        if (player.played.length > heard) {
          heard = player.played.length;
          playingUntil = clock.seconds + player.played.last.seconds;
        }
        await sound(0.1, loud: clock.seconds < playingUntil);
      }

      expect(alert.alertSerial, 1);
      expect(player.played, [AlertClip.beep]);
    });

    test('its own sound never fires another alert over a background just '
        'under the threshold (the meter falls back slowly)', () async {
      await quickAlerts(AlertSound.beep);
      // rms 0.0266 ≈ −31.5 dBFS ≈ level 57, under the threshold of 60.
      const background = 0.0266;
      await sound(0.6);
      expect(alert.alertSerial, 1);
      var heard = 0;
      var playingUntil = double.negativeInfinity;
      for (var i = 0; i < 100; i++) {
        if (player.played.length > heard) {
          heard = player.played.length;
          playingUntil = clock.seconds + player.played.last.seconds;
        }
        await sound(0.1, rms: clock.seconds < playingUntil ? 0.3 : background);
      }

      expect(alert.alertSerial, 1);
    });

    test('a recording that cannot play does not stop the alert', () async {
      player.playError = Exception('muted');
      var heard = 0;
      alert.addListener(() => heard++);
      await sound(2.1);

      expect(alert.alertSerial, 1);
      expect(heard, 1);
      expect(playground.mood.value, BallMood.angry);
      expect(player.played, hasLength(1));
    });

    test('alert turned off: no sound either', () async {
      await settings.update(
        const AppSettings(alertEnabled: false, alertSound: AlertSound.beep),
      );
      await sound(6);
      expect(player.played, isEmpty);
    });

    test('unlockAudio lets the sound play, at once (inside the gesture of '
        '"Start listening")', () {
      alert.unlockAudio();
      expect(player.unlocks, 1);
    });

    group('preview (Settings)', () {
      test('plays the chosen sound', () async {
        alert
          ..previewSound(AlertSound.beep)
          ..previewSound(AlertSound.shh);
        await pumpEventQueue();
        expect(player.played, hasLength(2));
        expect(player.played.first, AlertClip.beep);
        expect(AlertSound.shh.clips, contains(player.played.last));
      });

      test('"No sound" plays nothing', () async {
        alert.previewSound(AlertSound.none);
        await pumpEventQueue();
        expect(player.played, isEmpty);
      });

      test('its sound does not fire an alert either', () async {
        await quickAlerts(AlertSound.beep);
        alert.previewSound(AlertSound.beep);
        await sound(0.6);
        await sound(0.3, loud: false);
        expect(alert.alertSerial, 0);
      });
    });
  });

  test('after dispose it hears nothing', () async {
    final local = AlertViewModel(
      listening: listening,
      settings: settings,
      playground: playground,
      sounds: AlertSoundRepository(player: player),
      random: math.Random(1),
      clock: clock.call,
    )..dispose();
    await sound(3);
    expect(local.alertSerial, 0);
  });
}
