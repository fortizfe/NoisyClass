import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/stars/view_models/stars_view_model.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

/// Stars for calm time while listening (plan 005, HU-01).
void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late PlaygroundViewModel playground;
  late AlertViewModel alert;
  late StarsViewModel stars;

  setUp(() async {
    microphone = FakeMicrophoneService();
    clock = FakeClock();
    settings = ballSettingsRepository();
    listening = listeningViewModel(microphone);
    playground = playgroundViewModel(listening, settings: settings);
    alert = alertViewModel(listening, playground, settings, clock: clock.call);
    // A star every 10 s of calm: quick to earn.
    stars = StarsViewModel(
      listening: listening,
      alert: alert,
      clock: clock.call,
      intervalSeconds: 10,
    );
    await listening.start();
  });

  tearDown(() {
    stars.dispose();
    alert.dispose();
    playground.dispose();
    listening.dispose();
  });

  /// [seconds] of samples every 0.1 s, silent or loud.
  Future<void> sound(double seconds, {bool loud = false}) async {
    for (var i = 0; i < (seconds * 10).round(); i++) {
      clock.advance(0.1);
      microphone.emit(loud ? loudPcm() : silentPcm());
      await pumpEventQueue();
    }
  }

  test('the default interval is 5 minutes', () {
    final defaults = StarsViewModel(listening: listening, alert: alert);
    addTearDown(defaults.dispose);
    expect(defaults.intervalSeconds, 300);
  });

  test('starts at 0 stars, no progress, nothing to reset', () {
    expect(stars.stars, 0);
    expect(stars.progress.value, 0);
    expect(stars.canReset, isFalse);
  });

  test('a star for each 10 s of calm; the progress shows the way', () async {
    await sound(5);
    expect(stars.progress.value, closeTo(0.49, 0.02));
    expect(stars.canReset, isTrue);
    await sound(5.1);
    expect(stars.stars, 1);
    expect(stars.progress.value, closeTo(0, 0.02));
    await sound(10);
    expect(stars.stars, 2);
  });

  test(
    'starSerial grows with each star and a reset does not lower it',
    () async {
      expect(stars.starSerial, 0);
      await sound(20.1);
      expect(stars.starSerial, 2);
      stars.reset();
      expect(stars.starSerial, 2);
      await sound(10.1);
      expect(stars.stars, 1);
      expect(stars.starSerial, 3);
    },
  );

  test('tells its listeners only when the stars or canReset change', () async {
    var heard = 0;
    stars.addListener(() => heard++);
    await sound(5);
    expect(heard, 1, reason: 'canReset became true');
    await sound(5.1);
    expect(heard, 2, reason: 'a star');
  });

  test('an alert puts the progress back to 0, the stars stay', () async {
    await settings.update(const AppSettings(sustainSeconds: 0.5));
    await sound(10.1);
    expect(stars.stars, 1);
    await sound(5);
    await sound(1, loud: true);
    expect(alert.alertSerial, 1);
    expect(stars.stars, 1);
    // Back to 0 at the alert, a few samples of noise since.
    expect(stars.progress.value, lessThan(0.06));
  });

  test(
    'alert off: noise that would have fired it breaks the calm too',
    () async {
      await settings.update(
        const AppSettings(alertEnabled: false, sustainSeconds: 0.5),
      );
      await sound(5);
      await sound(1, loud: true);
      expect(alert.noiseSerial, 1);
      expect(alert.alertSerial, 0);
      expect(stars.progress.value, lessThan(0.06));
    },
  );

  test('an alert with no stars yet keeps Reset on (no blink under the '
      'focus)', () async {
    await settings.update(const AppSettings(sustainSeconds: 0.5));
    await sound(3);
    var heard = 0;
    stars.addListener(() => heard++);
    await sound(1, loud: true);
    expect(alert.alertSerial, 1);
    expect(stars.canReset, isTrue);
    expect(heard, 0);
  });

  test('microphone off: the progress stays and no time passes', () async {
    await sound(6);
    await listening.toggleMicrophone();
    clock.advance(60);
    await pumpEventQueue();
    expect(stars.progress.value, closeTo(0.59, 0.02));
    expect(stars.stars, 0);
    await listening.toggleMicrophone();
    await sound(3);
    expect(stars.stars, 0);
    await sound(1.5);
    expect(stars.stars, 1);
  });

  test('reset: stars and progress to 0, and it is heard', () async {
    await sound(15);
    var heard = 0;
    stars
      ..addListener(() => heard++)
      ..reset();
    expect(stars.stars, 0);
    expect(stars.progress.value, 0);
    expect(stars.canReset, isFalse);
    expect(heard, 1);
    // Nothing to reset: nothing heard.
    stars.reset();
    expect(heard, 1);
  });

  test('after dispose it hears nothing', () async {
    stars.dispose();
    await sound(1);
    stars = StarsViewModel(listening: listening, alert: alert);
  });
}
