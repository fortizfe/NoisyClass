import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/kitten/kitten_trick.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/sky_mood.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_view_model.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_drawing.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_alert_sound_player.dart';
import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';

/// The kitten of the "Kitten" theme (plan 009, HU-01): its light trot with
/// its tail up, its tricks and its posture over the pets' shared rules.
void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late PlaygroundViewModel playground;
  late AlertViewModel alert;
  late KittenViewModel kitten;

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
    kitten = KittenViewModel(
      listening: listening,
      alert: alert,
      settings: settings,
      random: math.Random(1),
    )..resize(800, 600);
    await listening.start();
  });

  tearDown(() {
    kitten.dispose();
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
      kitten.advance(step);
    }
  }

  test('starts happy and walking: standing, ears up, no yarn', () {
    final pose = kitten.pose;
    expect(kitten.activity, PetActivity.walking);
    for (final (name, value) in [
      ('sit', pose.sit),
      ('stretch', pose.stretch),
      ('curl', pose.curl),
      ('chase', pose.chase),
      ('turn', pose.turn),
      ('ear droop', pose.earDroop),
      ('yarn', pose.yarn),
      ('yarn shift', pose.yarnShift),
      ('bat', pose.bat),
      ('wash', pose.wash),
      ('yawn', pose.yawn),
    ]) {
      expect(value, 0, reason: name);
    }
  });

  test('its size is the "Pet size" share of the area, in its own '
      'proportion', () async {
    await settings.update(settings.settings.copyWith(petSize: 0.4));
    expect(kitten.petRect.height, closeTo(240, 0.01));
    expect(
      kitten.petRect.width,
      closeTo(240 * KittenDrawing.aspectRatio, 0.01),
    );
    expect(kitten.petRect.bottom, 600);
  });

  test('no pose leaves its box: at the biggest size its rect is inside the '
      'area', () async {
    for (final size in [AppSettings.minPetSize, AppSettings.maxPetSize]) {
      await settings.update(settings.settings.copyWith(petSize: size));
      expect(kitten.petRect.top, greaterThanOrEqualTo(-0.01), reason: '$size');
    }
  });

  test('a light trot: the body bobs, the feet step in pairs but never '
      'leave the floor, and the tail up swings', () async {
    final bobs = <double>[];
    final swings = <double>[];
    final lifts = <double>[];
    for (var i = 0; i < 100; i++) {
      await run(0.02, step: 0.02);
      final pose = kitten.pose;
      bobs.add(pose.bob);
      swings.add(pose.tailSwing);
      lifts.add(pose.legLift[0] - pose.legLift[1]);
      expect(kitten.petRect.bottom, 600);
      for (final leg in pose.legLift) {
        expect(leg, inInclusiveRange(0, MotionTokens.kittenStepHeight));
      }
      expect(
        pose.tailSwing.abs(),
        lessThanOrEqualTo(MotionTokens.kittenTailSwing + 1e-9),
      );
    }
    expect(bobs.reduce(math.max), greaterThan(0.5));
    expect(bobs.reduce(math.min), greaterThanOrEqualTo(0));
    expect(swings.reduce(math.max), greaterThan(0.05));
    expect(swings.reduce(math.min), lessThan(-0.05));
    expect(lifts.reduce(math.max), greaterThan(1), reason: 'in pairs');
    expect(lifts.reduce(math.min), lessThan(-1), reason: 'in pairs');
  });

  test('a steady trot, as fast as the fox', () async {
    await settings.update(settings.settings.copyWith(petSize: 0.3));
    await run(0.6, step: 0.01);
    final start = kitten.petRect.left;
    await run(1, step: 0.01);
    final perSecond =
        (kitten.petRect.left - start).abs() / kitten.petRect.height;
    expect(perSecond, closeTo(MotionTokens.petWalkSpeed, 0.01));
  });

  test('with reduced motion it walks on slowly, without bobbing or swinging '
      'its tail', () async {
    kitten.reducedMotion = true;
    final start = kitten.petRect.left;
    for (var i = 0; i < 20; i++) {
      await run(0.05, step: 0.05);
      final pose = kitten.pose;
      expect(pose.bob, 0);
      expect(pose.legLift, everyElement(0));
      expect(pose.tailSwing, 0);
    }
    expect(kitten.petRect.left, isNot(start));
  });

  test('an alert makes it sad: sitting, ears flat, tail down, tears; 1 s '
      'under the threshold makes it happy again', () async {
    await run(0.7, loud: true);
    expect(kitten.activity, PetActivity.sad);
    expect(kitten.pose.sit, inExclusiveRange(0, 1), reason: 'no jump');
    await run(1, loud: true);
    final pose = kitten.pose;
    expect(pose.sit, closeTo(1, 0.01));
    expect(pose.earDroop, closeTo(1, 0.01));
    expect(pose.tailSwing, 0, reason: 'its tail lies still');
    expect(pose.tears, isTrue);
    expect(pose.smile, isFalse);
    expect(kitten.sky.weight(SkyMood.sad), greaterThan(0));
    await run(0.5);
    await run(1.2);
    expect(kitten.activity, PetActivity.walking);
  });

  test('with the alert off it is never sad', () async {
    await settings.update(settings.settings.copyWith(alertEnabled: false));
    await run(5, loud: true);
    expect(kitten.activity, PetActivity.walking);
  });

  test('microphone off: asleep, curled up, and the "z"; on again: '
      'awake', () async {
    await listening.toggleMicrophone();
    for (var i = 0; i < 20; i++) {
      kitten.advance(0.1);
    }
    final pose = kitten.pose;
    expect(pose.activity, PetActivity.sleeping);
    expect(pose.curl, closeTo(1, 0.01));
    expect(pose.sit, closeTo(0, 0.01));
    expect(pose.tailSwing, 0);
    expect(pose.snorePhase, isNotNull);
    expect(kitten.tap(kitten.petRect.center), isFalse);
    await listening.toggleMicrophone();
    await run(0.2);
    expect(kitten.activity, PetActivity.walking);
  });

  group('tricks', () {
    test('a tap on the kitten does one of its own; elsewhere, nothing', () {
      expect(kitten.tap(const Offset(1, 1)), isFalse);
      expect(kitten.tap(kitten.petRect.center), isTrue);
      expect(kitten.trick, isA<KittenTrick>());
    });

    test('with reduced motion, only washing its face', () {
      kitten
        ..reducedMotion = true
        ..tap(kitten.petRect.center);
      expect(kitten.trick, KittenTrick.washFace);
    });

    /// Taps until it starts [trick].
    Future<void> start(KittenTrick trick) async {
      for (var i = 0; i < 40 && kitten.trick != trick; i++) {
        if (kitten.trick == null) kitten.tap(kitten.petRect.center);
        if (kitten.trick != trick) await run(3);
      }
      expect(kitten.trick, trick);
    }

    test('chasing its yarn: takes out its ball, bats it with its paw and '
        'the ball rolls out and back, spinning', () async {
      await start(KittenTrick.chaseYarn);
      var shown = 0.0;
      var farthest = 0.0;
      var batted = 0.0;
      final spins = <double>{};
      while (kitten.trick == KittenTrick.chaseYarn) {
        await run(0.01, step: 0.01);
        final pose = kitten.pose;
        expect(
          pose.yarnShift,
          inInclusiveRange(0, MotionTokens.kittenYarnRoll + 1e-9),
        );
        shown = math.max(shown, pose.yarn);
        farthest = math.max(farthest, pose.yarnShift);
        batted = math.max(batted, pose.bat);
        spins.add(pose.yarnSpin);
        if (kitten.trick != null) expect(pose.smile, isTrue);
      }
      expect(shown, greaterThan(0.95));
      expect(farthest, greaterThan(0.9 * MotionTokens.kittenYarnRoll));
      expect(batted, greaterThan(0.9));
      expect(spins, hasLength(greaterThan(10)));
      await run(1, step: 0.02);
      expect(kitten.pose.yarn, lessThan(0.01), reason: 'put away');
    });

    test('washing its face: sits, its paw to its face, rubbing, the tongue '
        'out now and then', () async {
      await start(KittenTrick.washFace);
      await run(0.5, step: 0.01);
      expect(kitten.pose.sit, greaterThan(0.95));
      expect(kitten.pose.wash, greaterThan(0.95));
      final rubs = <double>[];
      final licks = <bool>{};
      for (var i = 0; i < 50; i++) {
        await run(0.02, step: 0.02);
        rubs.add(kitten.pose.rub);
        licks.add(kitten.pose.lick);
      }
      expect(rubs.reduce(math.max), greaterThan(0.5));
      expect(rubs.reduce(math.min), lessThan(-0.5));
      expect(licks, {true, false});
    });

    test('with reduced motion it rubs gently', () async {
      kitten
        ..reducedMotion = true
        ..tap(kitten.petRect.center);
      final rubs = <double>[];
      for (var i = 0; i < 60; i++) {
        await run(0.02, step: 0.02);
        rubs.add(kitten.pose.rub.abs());
      }
      expect(kitten.pose.wash, greaterThan(0.5));
      expect(rubs.reduce(math.max), inExclusiveRange(0.05, 0.5));
    });

    test('the stretch: front legs out, back up, and a yawn', () async {
      await start(KittenTrick.stretch);
      var stretched = 0.0;
      var yawned = 0.0;
      while (kitten.trick == KittenTrick.stretch) {
        await run(0.02, step: 0.02);
        stretched = math.max(stretched, kitten.pose.stretch);
        yawned = math.max(yawned, kitten.pose.yawn);
      }
      expect(stretched, greaterThan(0.95));
      expect(yawned, greaterThan(0.95));
      await run(1, step: 0.02);
      expect(kitten.pose.stretch, lessThan(0.01));
      expect(kitten.pose.yawn, lessThan(0.01));
    });

    test('chasing its tail: turns round where it is, always forwards, '
        'and ends facing the way it was', () async {
      await start(KittenTrick.chaseTail);
      var before = kitten.pose.turn;
      var chased = 0.0;
      while (kitten.trick == KittenTrick.chaseTail) {
        await run(0.01, step: 0.01);
        final pose = kitten.pose;
        expect(pose.turn, greaterThanOrEqualTo(before - 1e-9));
        before = pose.turn;
        chased = math.max(chased, pose.chase);
      }
      expect(chased, greaterThan(0.95));
      expect(before, closeTo(2 * math.pi * MotionTokens.kittenChaseTurns, 0.2));
      await run(1, step: 0.02);
      expect(math.cos(kitten.pose.turn), closeTo(1, 1e-3));
      expect(kitten.pose.chase, lessThan(0.01));
    });

    test('an alert in the middle of the yarn cuts it short: the ball goes '
        'away and it cries', () async {
      await start(KittenTrick.chaseYarn);
      await run(0.4, step: 0.02);
      await run(1.4, loud: true, step: 0.02);
      expect(kitten.trick, isNull);
      expect(kitten.activity, PetActivity.sad);
      expect(kitten.pose.yarn, lessThan(0.01));
      expect(kitten.pose.tears, isTrue);
    });

    test('an alert in the middle of chasing its tail: the turn goes on '
        'forwards to a whole turn, never back', () async {
      await start(KittenTrick.chaseTail);
      await run(0.3, step: 0.02);
      var before = kitten.pose.turn;
      for (var i = 0; i < 80; i++) {
        await run(0.02, loud: true, step: 0.02);
        final turn = kitten.pose.turn;
        expect(turn, greaterThanOrEqualTo(before - 1e-9), reason: '$i');
        before = turn;
      }
      expect(kitten.activity, PetActivity.sad);
      expect(math.cos(kitten.pose.turn), closeTo(1, 1e-3));
    });

    group('no frame of a trick leaves its box, whole or cut short', () {
      /// The kitten's box in the middle of a 400 × 300 image, as in
      /// kitten_drawing_test.
      const box = Rect.fromLTWH(100, 60, 200, 176);

      /// How many pixels of the kitten as it looks now fall outside its
      /// own rect (drawn in [box], without the alert's shake).
      Future<int> outside() async {
        final pose = kitten.pose;
        final scale = box.height / pose.rect.height;
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)
          ..translate(box.left, box.top)
          ..scale(scale)
          ..translate(-pose.rect.left - pose.shake, -pose.rect.top);
        KittenDrawing.paint(canvas, pose);
        final image = await recorder.endRecording().toImage(400, 300);
        final bytes = (await image.toByteData())!;
        var count = 0;
        for (var y = 0; y < image.height; y++) {
          for (var x = 0; x < image.width; x++) {
            if (bytes.getUint8(4 * (y * image.width + x) + 3) > 0 &&
                !box.contains(Offset(x + 0.5, y + 0.5))) {
              count++;
            }
          }
        }
        return count;
      }

      /// [seconds] of 16 ms frames, each painted and checked; [frame] runs
      /// one frame.
      Future<void> check(double seconds, Future<void> Function() frame) async {
        for (var i = 0; i < (seconds / 0.016).round(); i++) {
          await frame();
          expect(await outside(), 0, reason: 'frame $i');
        }
      }

      Future<void> quiet() => run(0.016, step: 0.016);
      Future<void> loud() => run(0.016, loud: true, step: 0.016);

      for (final trick in KittenTrick.values) {
        test('$trick, whole', () async {
          await start(trick);
          await check(
            PetViewModel.seconds(switch (trick) {
                  KittenTrick.chaseYarn => MotionTokens.kittenChaseYarn,
                  KittenTrick.washFace => MotionTokens.kittenWashFace,
                  KittenTrick.stretch => MotionTokens.kittenStretch,
                  KittenTrick.chaseTail => MotionTokens.kittenChaseTail,
                }) +
                1,
            quiet,
          );
        });

        // Loud from [at] s into the trick: the alert cuts it 0.5 s later.
        for (final at in [0.0, 0.25, 0.6]) {
          test('$trick, cut by an alert ${at + 0.5} s in', () async {
            await start(trick);
            await check(at, quiet);
            await check(2, loud);
            expect(kitten.activity, PetActivity.sad);
          });
        }
      }

      test('walking for a while', () async {
        await check(3, quiet);
      });

      test('falling asleep', () async {
        await listening.toggleMicrophone();
        await check(1, () async => kitten.advance(0.016));
        expect(kitten.activity, PetActivity.sleeping);
      });
    });
  });

  test('no jumps: from frame to frame, trot, tail and posture change only '
      'a little, also when a trick starts, ends or is cut short by an '
      'alert', () async {
    var before = kitten.pose;
    var taps = 0;
    Future<void> frames(double seconds, {bool loud = false}) async {
      for (var i = 0; i < (seconds / 0.016).round(); i++) {
        if (!loud && kitten.trick == null && i % 40 == 0) {
          kitten.tap(kitten.petRect.center);
          taps++;
        }
        await run(0.016, loud: loud, step: 0.016);
        final now = kitten.pose;
        for (final (name, a, b, most) in [
          ('bob', now.bob, before.bob, 0.2),
          ('tail', now.tailSwing, before.tailSwing, 0.05),
          ('sit', now.sit, before.sit, 0.16),
          ('stretch', now.stretch, before.stretch, 0.16),
          ('curl', now.curl, before.curl, 0.16),
          ('chase', now.chase, before.chase, 0.16),
          ('ear droop', now.earDroop, before.earDroop, 0.16),
          ('yarn', now.yarn, before.yarn, 0.16),
          ('yarn shift', now.yarnShift, before.yarnShift, 2),
          ('bat', now.bat, before.bat, 0.3),
          ('wash', now.wash, before.wash, 0.16),
          ('rub', now.rub, before.rub, 0.5),
          ('yawn', now.yawn, before.yawn, 0.16),
          ('turn', now.turn, before.turn, 0.6),
        ]) {
          expect((a - b).abs(), lessThan(most), reason: name);
        }
        before = now;
      }
    }

    await frames(14);
    await frames(2, loud: true);
    await frames(3);
    expect(taps, greaterThan(2));
  });

  test('an alert shakes the area, as in the other themes', () async {
    await run(0.6, loud: true);
    await run(0.05, loud: true, step: 0.05);
    expect(kitten.pose.shake, isNot(0));
  });

  test('coming on screen: happy at once, whatever fired meanwhile', () async {
    for (var i = 0; i < 7; i++) {
      clock.advance(0.1);
      microphone.emit(loudPcm(rms: 0.3));
      await pumpEventQueue();
    }
    kitten
      ..show()
      ..advance(0.016);
    expect(kitten.activity, PetActivity.walking);
    expect(kitten.pose.shake, 0);
    expect(kitten.pose.sit, 0);
    expect(kitten.pose.earDroop, 0);
  });
}
