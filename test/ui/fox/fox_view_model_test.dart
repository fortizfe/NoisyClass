import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/fox/fox_trick.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/sky_mood.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/fox/view_models/fox_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_alert_sound_player.dart';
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
  late FoxViewModel fox;

  setUp(() async {
    microphone = FakeMicrophoneService();
    clock = FakeClock();
    // Quick alerts: 0.5 s over the threshold (60), no pause between them.
    settings = SettingsRepository(
      initial: const AppSettings(sustainSeconds: 0.5, cooldownSeconds: 0),
    );
    listening = listeningViewModel(microphone, settings: settings);
    playground = playgroundViewModel(listening, settings: settings);
    alert = AlertViewModel(
      listening: listening,
      settings: settings,
      playground: playground,
      sounds: AlertSoundRepository(player: FakeAlertSoundPlayer()),
      random: math.Random(7),
      clock: clock.call,
    );
    fox = FoxViewModel(
      listening: listening,
      alert: alert,
      settings: settings,
      random: math.Random(1),
    )..resize(800, 600);
    await listening.start();
  });

  tearDown(() {
    fox.dispose();
    alert.dispose();
    playground.dispose();
    listening.dispose();
  });

  /// [seconds] of samples and frames every 0.1 s: loud (level ≈ 99) or
  /// silent.
  Future<void> run(double seconds, {bool loud = false}) async {
    for (var i = 0; i < (seconds * 10).round(); i++) {
      clock.advance(0.1);
      microphone.emit(loud ? loudPcm(rms: 0.3) : silentPcm());
      await pumpEventQueue();
      fox.advance(0.1);
    }
  }

  test('starts happy, walking', () {
    expect(fox.activity, PetActivity.walking);
    expect(fox.pose.sit, 0);
  });

  test(
    'an alert makes it sad; it stays sad while the noise goes on, even '
    'after the alert message; 1 s under the threshold makes it happy',
    () async {
      await run(0.4, loud: true);
      expect(fox.activity, PetActivity.walking, reason: 'no alert yet');
      await run(0.3, loud: true);
      expect(alert.alertSerial, 1);
      expect(fox.activity, PetActivity.sad);

      await run(10, loud: true);
      expect(fox.activity, PetActivity.sad);

      // The meter falls back under 60 within ~0.4 s; then 1 s more.
      await run(0.5);
      expect(fox.activity, PetActivity.sad);
      await run(1.2);
      expect(fox.activity, PetActivity.walking);
    },
  );

  test('with the alert off it is never sad', () async {
    await settings.update(settings.settings.copyWith(alertEnabled: false));
    await run(5, loud: true);
    expect(fox.activity, PetActivity.walking);
  });

  test('microphone off: asleep; on again: awake and walking', () async {
    await listening.toggleMicrophone();
    fox.advance(0.1);
    expect(fox.activity, PetActivity.sleeping);
    expect(fox.pose.activity, PetActivity.sleeping);
    await listening.toggleMicrophone();
    await run(0.2);
    expect(fox.activity, PetActivity.walking);
  });

  test('an alert while another theme is shown is forgotten when the fox '
      'comes back: no crying, no shake in silence', () async {
    // The fox is not on screen: nothing advances it.
    for (var i = 0; i < 7; i++) {
      clock.advance(0.1);
      microphone.emit(loudPcm(rms: 0.3));
      await pumpEventQueue();
    }
    expect(alert.alertSerial, 1);
    for (var i = 0; i < 20; i++) {
      clock.advance(0.1);
      microphone.emit(silentPcm());
      await pumpEventQueue();
    }

    fox
      ..show()
      ..advance(0.016);
    expect(fox.activity, PetActivity.walking);
    expect(fox.pose.shake, 0);
    expect(fox.pose.sit, 0);
  });

  test('a second view mounted during the shake (the layout crossed the '
      'breakpoint): it keeps shaking and sitting (plan 006 HU-02)', () async {
    fox.show();
    await run(0.7, loud: true);
    expect(fox.activity, PetActivity.sad);
    fox.advance(0.016);
    final before = fox.pose;
    expect(before.shake, isNot(0), reason: 'still shaking');
    expect(before.sit, greaterThan(0), reason: 'sitting down');
    fox.show();
    final after = fox.pose;
    expect(after.shake, before.shake);
    expect(after.sit, before.sit);
  });

  group('size and place', () {
    test('about 30 % of the area high, standing on its floor, inside it', () {
      final rect = fox.petRect;
      expect(rect.height, closeTo(600 * 0.3, 1e-9));
      expect(rect.bottom, closeTo(600, 1e-9));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(800));
    });

    test('never smaller than the minimum; no maximum in pixels', () {
      fox.resize(390, 200);
      expect(fox.petRect.height, AppSpacing.petMinHeight);
      fox.resize(3840, 2000);
      expect(fox.petRect.height, closeTo(2000 * 0.3, 1e-9));
    });

    test('follows the "Pet size" setting at once, also while a slider '
        'previews it (plan 002, HU-02)', () async {
      await settings.update(settings.settings.copyWith(petSize: 0.6));
      expect(fox.petRect.height, closeTo(600 * 0.6, 1e-9));
      settings.preview(settings.settings.copyWith(petSize: 0.2));
      expect(fox.petRect.height, closeTo(600 * 0.2, 1e-9));
      expect(fox.petRect.bottom, closeTo(600, 1e-9));
    });

    test('at any size, its highest jump stays inside the area', () async {
      await settings.update(settings.settings.copyWith(petSize: 0.6));
      fox.resize(800, 150);
      final rect = fox.petRect;
      expect(
        rect.height * (1 + MotionTokens.foxHeartJumpHeight),
        lessThanOrEqualTo(150 + 1e-9),
      );
      expect(rect.right, lessThanOrEqualTo(800));
    });

    test('a big fox in a narrow area walks calmly: it does not turn round '
        'several times a second (PR #14 review)', () async {
      await settings.update(settings.settings.copyWith(petSize: 0.6));
      // A phone: the fox nearly fills the width, so its track is short.
      fox.resize(390, 600);
      var turns = 0;
      var facing = fox.pose.facing;
      for (var i = 0; i < 30; i++) {
        await run(0.1);
        if (fox.pose.facing != facing) {
          turns++;
          facing = fox.pose.facing;
        }
      }
      // 3 s: at most one turn every second or so.
      expect(turns, lessThanOrEqualTo(3));
    });

    test('a new size while walking keeps it inside the area', () async {
      await run(5);
      await settings.update(settings.settings.copyWith(petSize: 0.6));
      await run(0.1);
      expect(fox.petRect.left, greaterThanOrEqualTo(0));
      expect(fox.petRect.right, lessThanOrEqualTo(800));
      expect(fox.activity, PetActivity.walking);
    });

    test('a new size keeps it inside the area', () async {
      await run(30);
      fox.resize(420, 400);
      expect(fox.petRect.left, greaterThanOrEqualTo(0));
      expect(fox.petRect.right, lessThanOrEqualTo(420));
      expect(fox.petRect.bottom, closeTo(400, 1e-9));
    });

    test('it walks: the fox moves along the floor', () async {
      final start = fox.petRect.center.dx;
      await run(1);
      expect(fox.petRect.center.dx, isNot(closeTo(start, 1)));
    });
  });

  group('taps', () {
    test('a tap on the fox makes it do a trick', () {
      expect(fox.tap(fox.petRect.center), isTrue);
      expect(fox.activity, PetActivity.trick);
    });

    test('a tap elsewhere does nothing', () {
      expect(fox.tap(const Offset(1, 1)), isFalse);
      expect(fox.activity, PetActivity.walking);
    });

    test('with reduced motion, a tap waves', () {
      fox.reducedMotion = true;
      fox.tap(fox.petRect.center);
      expect(fox.trick, FoxTrick.wave);
    });
  });

  group('pose', () {
    test('sad: sits, ears down, sad eyes and mouth, tears; reached '
        'smoothly', () async {
      await run(0.7, loud: true);
      expect(fox.activity, PetActivity.sad);
      final firstFrame = fox.pose.sit;
      expect(firstFrame, inExclusiveRange(0, 1), reason: 'no jump');
      await run(1, loud: true);
      final pose = fox.pose;
      expect(pose.sit, closeTo(1, 0.01));
      expect(pose.earDroop, closeTo(1, 0.01));
      expect(pose.activity, PetActivity.sad);
      expect(pose.tears, isTrue);
    });

    test('walking hops; with reduced motion it does not', () async {
      var highest = 0.0;
      for (var i = 0; i < 20; i++) {
        await run(0.05);
        highest = math.max(highest, fox.pose.lift);
      }
      expect(highest, greaterThan(0));
      fox.reducedMotion = true;
      for (var i = 0; i < 20; i++) {
        await run(0.05);
        expect(fox.pose.lift, 0);
      }
    });

    test('a wave raises a paw (and the fox smiles: a trick)', () async {
      fox.reducedMotion = true;
      fox.tap(fox.petRect.center);
      await run(0.3);
      expect(fox.pose.armRaise, greaterThan(0));
      expect(fox.pose.activity, PetActivity.trick);
    });

    test('the frame counter grows on every advance', () {
      final before = fox.frame.value;
      fox.advance(0.016);
      expect(fox.frame.value, before + 1);
    });
  });

  group('shake (as in the other themes)', () {
    test('an alert shakes the area for a moment', () async {
      await run(0.7, loud: true);
      var biggest = 0.0;
      for (var i = 0; i < 5; i++) {
        fox.advance(0.016);
        biggest = math.max(biggest, fox.pose.shake.abs());
      }
      expect(biggest, greaterThan(0));
      for (var i = 0; i < 60; i++) {
        fox.advance(0.016);
      }
      expect(fox.pose.shake, 0);
    });

    test('not with reduced motion', () async {
      fox.reducedMotion = true;
      await run(0.7, loud: true);
      for (var i = 0; i < 10; i++) {
        fox.advance(0.016);
        expect(fox.pose.shake, 0);
      }
    });
  });

  group('the living sky (plan 002, HU-04)', () {
    test('an alert: the sun looks sad with the fox, and smiles again with '
        'it', () async {
      await run(1.5, loud: true);
      expect(fox.activity, PetActivity.sad);
      expect(fox.sky.weight(SkyMood.sad), 1);
      await run(2);
      expect(fox.activity, PetActivity.walking);
      expect(fox.sky.weight(SkyMood.happy), 1);
    });

    test('with the alert off the sun is never sad', () async {
      await settings.update(settings.settings.copyWith(alertEnabled: false));
      await run(3, loud: true);
      expect(fox.sky.weight(SkyMood.sad), 0);
    });

    test('microphone off: eyes closed and, in 3 s, night; on again: back '
        'to day', () async {
      await listening.toggleMicrophone();
      for (var i = 0; i < 15; i++) {
        fox.advance(0.1);
      }
      expect(fox.sky.night, closeTo(0.5, 1e-9));
      for (var i = 0; i < 15; i++) {
        fox.advance(0.1);
      }
      expect(fox.sky.night, closeTo(1, 1e-9));
      expect(fox.sky.weight(SkyMood.asleep), 1);
      await listening.toggleMicrophone();
      await run(3.5);
      expect(fox.sky.night, 0);
    });

    test('the clouds drift slowly: about a tenth of the walk of the fox', () {
      final x = fox.petRect.left;
      final shift = fox.sky.cloudShift;
      fox.advance(0.5);
      final foxMoved = (fox.petRect.left - x).abs();
      // A trip across the area is about its width (800 px).
      final cloudMoved = (fox.sky.cloudShift - shift) * 800;
      expect(cloudMoved, greaterThan(0));
      expect(cloudMoved, closeTo(foxMoved / 10, foxMoved / 20));
    });

    for (final (name, still) in <(String, Future<void> Function())>[
      (
        '"Animated background" off',
        () => settings.update(
          settings.settings.copyWith(animatedBackground: false),
        ),
      ),
      ('reduced motion', () async => fox.reducedMotion = true),
    ]) {
      test('$name: a still, smiling day, even asleep or sad; the sky asks '
          'for no repaint once settled', () async {
        await still();
        await run(1.5, loud: true);
        expect(fox.activity, PetActivity.sad);
        expect(fox.sky.weight(SkyMood.happy), 1);
        await listening.toggleMicrophone();
        final shift = fox.sky.cloudShift;
        final frames = fox.skyFrame.value;
        for (var i = 0; i < 20; i++) {
          fox.advance(0.1);
        }
        expect(fox.sky.night, 0);
        expect(fox.sky.cloudShift, shift);
        expect(fox.skyFrame.value, frames);
      });
    }

    test('the hills repaint only while the night moves', () async {
      final night = fox.nightFrame.value;
      await run(1);
      expect(fox.nightFrame.value, night, reason: 'clouds only');
      expect(fox.skyFrame.value, greaterThan(0));
      await listening.toggleMicrophone();
      fox.advance(0.1);
      expect(fox.nightFrame.value, night + 1);
    });

    test('coming on screen: the sky is already where the fox is', () async {
      await listening.toggleMicrophone();
      fox
        ..advance(0.1)
        ..show();
      expect(fox.sky.night, 1);
      expect(fox.sky.weight(SkyMood.asleep), 1);
    });
  });
}
