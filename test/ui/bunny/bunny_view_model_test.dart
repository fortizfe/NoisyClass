import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/bunny/bunny_trick.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/sky_mood.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_view_model.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_drawing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_alert_sound_player.dart';
import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';

/// The bunny of the "Little bunny" theme (plan 003, HU-01): its own hops,
/// tricks and posture over the pets' shared rules.
void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late PlaygroundViewModel playground;
  late AlertViewModel alert;
  late BunnyViewModel bunny;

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
    bunny = BunnyViewModel(
      listening: listening,
      alert: alert,
      settings: settings,
      random: math.Random(1),
    )..resize(800, 600);
    await listening.start();
  });

  tearDown(() {
    bunny.dispose();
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
      bunny.advance(step);
    }
  }

  test('starts happy, hopping, sitting up with its ears up', () {
    final pose = bunny.pose;
    expect(bunny.activity, PetActivity.walking);
    expect(pose.sit, 0);
    expect(pose.leftEar, closeTo(0, 0.25));
    expect(pose.rightEar, closeTo(0, 0.25));
  });

  test('its size is the "Pet size" share of the area, in its own '
      'proportion', () async {
    await settings.update(settings.settings.copyWith(petSize: 0.4));
    expect(bunny.petRect.height, closeTo(240, 0.01));
    expect(bunny.petRect.width, closeTo(240 * BunnyDrawing.aspectRatio, 0.01));
    expect(bunny.petRect.bottom, 600);
  });

  test(
    'its highest jump, the binky, stays inside the area at any size',
    () async {
      for (final size in [AppSettings.minPetSize, AppSettings.maxPetSize]) {
        await settings.update(settings.settings.copyWith(petSize: size));
        final rect = bunny.petRect;
        expect(
          rect.top -
              (MotionTokens.bunnyBinkyHeight + MotionTokens.bunnyHopHeight) *
                  rect.height,
          greaterThanOrEqualTo(-0.01),
          reason: '$size',
        );
      }
    },
  );

  test('it hops: up in the air, then a rest on the floor where it does not '
      'move on', () async {
    var highest = 0.0;
    var rested = false;
    for (var i = 0; i < 75; i++) {
      final x = bunny.petRect.left;
      await run(0.01, step: 0.01);
      final pose = bunny.pose;
      highest = math.max(highest, pose.lift);
      if (pose.lift == 0 && bunny.petRect.left == x) rested = true;
    }
    expect(highest, greaterThan(0));
    expect(rested, isTrue);
  });

  test('on average it goes as far as the fox would walk', () async {
    await settings.update(settings.settings.copyWith(petSize: 0.3));
    final start = bunny.petRect.left;
    await run(1.5, step: 0.01);
    final perSecond =
        (bunny.petRect.left - start).abs() / 1.5 / bunny.petRect.height;
    expect(perSecond, closeTo(MotionTokens.petWalkSpeed, 0.08));
  });

  test('with reduced motion it moves on slowly without hopping', () async {
    bunny.reducedMotion = true;
    final start = bunny.petRect.left;
    for (var i = 0; i < 20; i++) {
      await run(0.05, step: 0.05);
      expect(bunny.pose.lift, 0);
    }
    expect(bunny.petRect.left, isNot(start));
  });

  test('an alert makes it sad: hunched, ears drooping to the sides, tears; '
      '1 s under the threshold makes it happy again', () async {
    await run(0.7, loud: true);
    expect(bunny.activity, PetActivity.sad);
    expect(bunny.pose.sit, inExclusiveRange(0, 1), reason: 'no jump');
    await run(1, loud: true);
    final pose = bunny.pose;
    expect(pose.sit, closeTo(1, 0.01));
    expect(pose.leftEar, lessThan(-1.5));
    expect(pose.rightEar, greaterThan(1.5));
    expect(pose.tears, isTrue);
    expect(bunny.sky.weight(SkyMood.sad), greaterThan(0));
    await run(0.5);
    await run(1.2);
    expect(bunny.activity, PetActivity.walking);
  });

  test('with the alert off it is never sad', () async {
    await settings.update(settings.settings.copyWith(alertEnabled: false));
    await run(5, loud: true);
    expect(bunny.activity, PetActivity.walking);
  });

  test('microphone off: asleep, hunched with its ears laid back to one '
      'side, and the "z"; on again: awake', () async {
    await listening.toggleMicrophone();
    for (var i = 0; i < 20; i++) {
      bunny.advance(0.1);
    }
    final pose = bunny.pose;
    expect(pose.activity, PetActivity.sleeping);
    expect(pose.sit, closeTo(1, 0.01));
    expect(pose.leftEar, greaterThan(0.8));
    expect(pose.rightEar, greaterThan(0.8));
    expect(pose.snorePhase, isNotNull);
    expect(bunny.tap(bunny.petRect.center), isFalse);
    await listening.toggleMicrophone();
    await run(0.2);
    expect(bunny.activity, PetActivity.walking);
  });

  group('tricks', () {
    test('a tap on the bunny does one of its own; elsewhere, nothing', () {
      expect(bunny.tap(const Offset(1, 1)), isFalse);
      expect(bunny.tap(bunny.petRect.center), isTrue);
      expect(bunny.trick, isA<BunnyTrick>());
    });

    test('with reduced motion, only the wave', () {
      bunny
        ..reducedMotion = true
        ..tap(bunny.petRect.center);
      expect(bunny.trick, BunnyTrick.wave);
    });

    /// Taps until it does [trick], then goes [into] that trick.
    Future<void> doTrick(BunnyTrick trick, double into) async {
      for (var i = 0; i < 40 && bunny.trick != trick; i++) {
        if (bunny.trick == null) bunny.tap(bunny.petRect.center);
        if (bunny.trick != trick) await run(2.1);
      }
      expect(bunny.trick, trick);
      await run(into, step: 0.01);
    }

    test('the binky: high in the air, twisted, with a heart', () async {
      await doTrick(BunnyTrick.binky, 0.4);
      final pose = bunny.pose;
      expect(pose.lift, greaterThan(0.2 * bunny.petRect.height));
      expect(pose.twist, isNot(0));
      expect(pose.heartPhase, isNotNull);
      expect(pose.activity, PetActivity.trick);
    });

    test('washing its face: both paws up at the face, rubbing', () async {
      await doTrick(BunnyTrick.faceWash, 0.6);
      final pose = bunny.pose;
      expect(pose.pawsToFace, closeTo(1, 0.01));
      expect(pose.lift, 0);
    });

    test('ears and nose: the ears wiggle, the nose twitches', () async {
      await doTrick(BunnyTrick.earsNose, 0.15);
      final pose = bunny.pose;
      expect(pose.leftEar, isNot(0));
      expect(pose.noseTwitch, greaterThan(1));
    });

    test('the wave raises a paw', () async {
      bunny
        ..reducedMotion = true
        ..tap(bunny.petRect.center);
      await run(0.3);
      expect(bunny.pose.armRaise, greaterThan(0));
    });
  });

  test('no jumps (PR #20 review): from frame to frame, the height of the '
      'hop, the ears and the squash change only a little, also when a '
      'trick starts mid-hop, when it ends and with an alert', () async {
    await settings.update(settings.settings.copyWith(petSize: 0.3));
    final height = bunny.petRect.height;
    var before = bunny.pose;
    var midHopTaps = 0;
    var landedAfterTrick = false;
    Future<void> frames(double seconds, {bool loud = false}) async {
      for (var i = 0; i < (seconds / 0.016).round(); i++) {
        final hadTrick = bunny.trick != null;
        if (!loud &&
            bunny.trick == null &&
            before.lift > 0.5 * MotionTokens.bunnyHopHeight * height) {
          // A tap in the air, high up in a hop.
          bunny.tap(bunny.petRect.center);
          midHopTaps++;
        }
        await run(0.016, loud: loud, step: 0.016);
        final now = bunny.pose;
        if (hadTrick && bunny.trick == null) {
          landedAfterTrick = true;
          expect(now.lift, lessThan(0.02 * height), reason: 'trick ended');
        }
        expect((now.lift - before.lift).abs(), lessThan(0.03 * height));
        // The ears droop over petPoseBlend (120 ms): an eighth of their
        // 1.83 rad turn in a frame at most.
        expect((now.leftEar - before.leftEar).abs(), lessThan(0.3));
        expect((now.rightEar - before.rightEar).abs(), lessThan(0.3));
        expect((now.stretch - before.stretch).abs(), lessThan(0.03));
        before = now;
      }
    }

    await frames(12);
    await frames(2, loud: true);
    await frames(3);
    expect(midHopTaps, greaterThan(2));
    expect(landedAfterTrick, isTrue);
  });

  test('an alert shakes the area, as in the other themes', () async {
    await run(0.6, loud: true);
    await run(0.05, loud: true, step: 0.05);
    expect(bunny.pose.shake, isNot(0));
  });

  test('coming on screen: happy at once, whatever fired meanwhile', () async {
    for (var i = 0; i < 7; i++) {
      clock.advance(0.1);
      microphone.emit(loudPcm(rms: 0.3));
      await pumpEventQueue();
    }
    bunny
      ..show()
      ..advance(0.016);
    expect(bunny.activity, PetActivity.walking);
    expect(bunny.pose.shake, 0);
    expect(bunny.pose.sit, 0);
  });
}
