import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/elephant/elephant_trick.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/sky_mood.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/elephant/view_models/elephant_view_model.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_drawing.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_alert_sound_player.dart';
import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';

/// The elephant of the "Little elephant" theme (plan 004, HU-02): its
/// heavy steps, its tricks and its posture over the pets' shared rules.
void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late PlaygroundViewModel playground;
  late AlertViewModel alert;
  late ElephantViewModel elephant;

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
    elephant = ElephantViewModel(
      listening: listening,
      alert: alert,
      settings: settings,
      random: math.Random(1),
    )..resize(800, 600);
    await listening.start();
  });

  tearDown(() {
    elephant.dispose();
    alert.dispose();
    playground.dispose();
    listening.dispose();
  });

  /// [seconds] of samples and frames every [step] s: loud (level ≈ 99) or
  /// silent.
  Future<void> run(
    double seconds, {
    bool loud = false,
    double step = 0.1,
  }) async {
    for (var i = 0; i < (seconds / step).round(); i++) {
      clock.advance(step);
      microphone.emit(loud ? loudPcm(rms: 0.3) : silentPcm());
      await pumpEventQueue();
      elephant.advance(step);
    }
  }

  test('starts happy and walking: standing, ears up, trunk down', () {
    final pose = elephant.pose;
    expect(elephant.activity, PetActivity.walking);
    expect(pose.sit, 0);
    expect(pose.lie, 0);
    expect(pose.earDroop, 0);
    expect(pose.trunkRaise, 0);
  });

  test('its size is the "Pet size" share of the area, in its own '
      'proportion', () async {
    await settings.update(settings.settings.copyWith(petSize: 0.4));
    expect(elephant.petRect.height, closeTo(240, 0.01));
    expect(
      elephant.petRect.width,
      closeTo(240 * ElephantDrawing.aspectRatio, 0.01),
    );
    expect(elephant.petRect.bottom, 600);
  });

  test('rearing up, its highest pose, stays inside the area at any '
      'size', () async {
    for (final size in [AppSettings.minPetSize, AppSettings.maxPetSize]) {
      await settings.update(settings.settings.copyWith(petSize: size));
      final rect = elephant.petRect;
      expect(
        rect.top - MotionTokens.elephantRearRise * rect.height,
        greaterThanOrEqualTo(-0.01),
        reason: '$size',
      );
    }
  });

  test('heavy steps: the body sways and the trunk swings, the feet never '
      'leave the floor', () async {
    final sways = <double>[];
    final swings = <double>[];
    for (var i = 0; i < 100; i++) {
      await run(0.02, step: 0.02);
      final pose = elephant.pose;
      sways.add(pose.sway);
      swings.add(pose.trunkSwing);
      expect(elephant.petRect.bottom, 600);
      for (final leg in pose.legLift) {
        expect(leg, inInclusiveRange(0, MotionTokens.elephantStepHeight));
      }
    }
    expect(sways.reduce(math.max), greaterThan(0));
    expect(sways.reduce(math.min), lessThan(0));
    expect(swings.reduce(math.max), greaterThan(0));
    expect(swings.reduce(math.min), lessThan(0));
  });

  test('a steady walk: as fast as the fox', () async {
    await settings.update(settings.settings.copyWith(petSize: 0.3));
    final start = elephant.petRect.left;
    await run(1, step: 0.01);
    final perSecond =
        (elephant.petRect.left - start).abs() / elephant.petRect.height;
    expect(perSecond, closeTo(MotionTokens.petWalkSpeed, 0.02));
  });

  test('with reduced motion it walks on slowly, without swaying', () async {
    elephant.reducedMotion = true;
    final start = elephant.petRect.left;
    for (var i = 0; i < 20; i++) {
      await run(0.05, step: 0.05);
      final pose = elephant.pose;
      expect(pose.sway, 0);
      expect(pose.trunkSwing, 0);
      expect(pose.legLift, everyElement(0));
    }
    expect(elephant.petRect.left, isNot(start));
  });

  test('an alert makes it sad: sitting, ears and trunk down, tears; 1 s '
      'under the threshold makes it happy again', () async {
    await run(0.7, loud: true);
    expect(elephant.activity, PetActivity.sad);
    expect(elephant.pose.sit, inExclusiveRange(0, 1), reason: 'no jump');
    await run(1, loud: true);
    final pose = elephant.pose;
    expect(pose.sit, closeTo(1, 0.01));
    expect(pose.earDroop, closeTo(1, 0.01));
    expect(pose.trunkHang, closeTo(1, 0.01));
    expect(pose.tears, isTrue);
    expect(elephant.sky.weight(SkyMood.sad), greaterThan(0));
    await run(0.5);
    await run(1.2);
    expect(elephant.activity, PetActivity.walking);
  });

  test('with the alert off it is never sad', () async {
    await settings.update(settings.settings.copyWith(alertEnabled: false));
    await run(5, loud: true);
    expect(elephant.activity, PetActivity.walking);
  });

  test('microphone off: asleep, lying down, trunk curled, and the "z"; on '
      'again: awake', () async {
    await listening.toggleMicrophone();
    for (var i = 0; i < 20; i++) {
      elephant.advance(0.1);
    }
    final pose = elephant.pose;
    expect(pose.activity, PetActivity.sleeping);
    expect(pose.lie, closeTo(1, 0.01));
    expect(pose.trunkCurl, closeTo(1, 0.01));
    expect(pose.snorePhase, isNotNull);
    expect(elephant.tap(elephant.petRect.center), isFalse);
    await listening.toggleMicrophone();
    await run(0.2);
    expect(elephant.activity, PetActivity.walking);
  });

  group('tricks', () {
    test('a tap on the elephant does one of its own; elsewhere, nothing', () {
      expect(elephant.tap(const Offset(1, 1)), isFalse);
      expect(elephant.tap(elephant.petRect.center), isTrue);
      expect(elephant.trick, isA<ElephantTrick>());
    });

    test('with reduced motion, only the trunk wave', () {
      elephant
        ..reducedMotion = true
        ..tap(elephant.petRect.center);
      expect(elephant.trick, ElephantTrick.trunkWave);
    });

    /// Taps until it does [trick], then goes [into] that trick.
    Future<void> doTrick(ElephantTrick trick, double into) async {
      for (var i = 0; i < 40 && elephant.trick != trick; i++) {
        if (elephant.trick == null) elephant.tap(elephant.petRect.center);
        if (elephant.trick != trick) await run(2.5);
      }
      expect(elephant.trick, trick);
      await run(into, step: 0.01);
    }

    test('spraying water: the trunk up, drops in the air, smiling', () async {
      await doTrick(ElephantTrick.spray, 0.8);
      final pose = elephant.pose;
      expect(pose.trunkRaise, greaterThan(0.9));
      expect(pose.sprayPhase, isNotNull);
      expect(pose.smile, isTrue);
      expect(pose.activity, PetActivity.trick);
    });

    test('flapping its ears: they open and close', () async {
      await doTrick(ElephantTrick.earFlap, 0.1);
      final spreads = <double>[];
      for (var i = 0; i < 60; i++) {
        await run(0.02, step: 0.02);
        spreads.add(elephant.pose.earSpread);
      }
      expect(spreads.reduce(math.max), greaterThan(0.5));
      expect(spreads.reduce(math.min), lessThan(0.3));
    });

    test('rearing up: on its back legs, trunk up', () async {
      await doTrick(ElephantTrick.rearUp, 1.1);
      final pose = elephant.pose;
      expect(pose.rear, greaterThan(0.8));
      expect(pose.trunkRaise, greaterThan(0.9));
    });

    test('the trunk wave: trunk up, waving', () async {
      elephant
        ..reducedMotion = true
        ..tap(elephant.petRect.center);
      final swings = <double>[];
      for (var i = 0; i < 40; i++) {
        await run(0.02, step: 0.02);
        swings.add(elephant.pose.trunkSwing);
      }
      expect(elephant.pose.trunkRaise, greaterThan(0.9));
      expect(swings.toSet(), hasLength(greaterThan(5)));
    });
  });

  test('no jumps: from frame to frame, sway, trunk, ears, rearing and '
      'posture change only a little, also when a trick starts or ends and '
      'with an alert', () async {
    var before = elephant.pose;
    var taps = 0;
    Future<void> frames(double seconds, {bool loud = false}) async {
      for (var i = 0; i < (seconds / 0.016).round(); i++) {
        if (!loud && elephant.trick == null && i % 40 == 0) {
          elephant.tap(elephant.petRect.center);
          taps++;
        }
        await run(0.016, loud: loud, step: 0.016);
        final now = elephant.pose;
        // Posture blends over petPoseBlend (120 ms): an eighth of the way
        // in a frame at most.
        for (final (name, a, b, most) in [
          ('sway', now.sway, before.sway, 0.02),
          ('trunk swing', now.trunkSwing, before.trunkSwing, 0.12),
          ('trunk raise', now.trunkRaise, before.trunkRaise, 0.16),
          ('trunk hang', now.trunkHang, before.trunkHang, 0.16),
          ('trunk curl', now.trunkCurl, before.trunkCurl, 0.16),
          ('ear droop', now.earDroop, before.earDroop, 0.16),
          ('ear spread', now.earSpread, before.earSpread, 0.35),
          ('rear', now.rear, before.rear, 0.16),
          ('sit', now.sit, before.sit, 0.16),
        ]) {
          expect((a - b).abs(), lessThan(most), reason: name);
        }
        before = now;
      }
    }

    await frames(12);
    await frames(2, loud: true);
    await frames(3);
    expect(taps, greaterThan(2));
  });

  test('an alert shakes the area, as in the other themes', () async {
    await run(0.6, loud: true);
    await run(0.05, loud: true, step: 0.05);
    expect(elephant.pose.shake, isNot(0));
  });

  test('coming on screen: happy at once, whatever fired meanwhile', () async {
    for (var i = 0; i < 7; i++) {
      clock.advance(0.1);
      microphone.emit(loudPcm(rms: 0.3));
      await pumpEventQueue();
    }
    elephant
      ..show()
      ..advance(0.016);
    expect(elephant.activity, PetActivity.walking);
    expect(elephant.pose.shake, 0);
    expect(elephant.pose.sit, 0);
  });
}
