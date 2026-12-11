import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/panda/panda_trick.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/sky_mood.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/panda/view_models/panda_view_model.dart';
import 'package:noisyclass/ui/panda/widgets/panda_drawing.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_alert_sound_player.dart';
import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';

/// The panda of the "Little panda" theme (plan 008, HU-01): its clumsy
/// waddle, its tricks and its posture over the pets' shared rules.
void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late PlaygroundViewModel playground;
  late AlertViewModel alert;
  late PandaViewModel panda;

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
    panda = PandaViewModel(
      listening: listening,
      alert: alert,
      settings: settings,
      random: math.Random(1),
    )..resize(800, 600);
    await listening.start();
  });

  tearDown(() {
    panda.dispose();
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
      panda.advance(step);
    }
  }

  double seconds(Duration d) => d.inMicroseconds / 1e6;

  test('starts happy and walking: standing, ears up, no stalk', () {
    final pose = panda.pose;
    expect(panda.activity, PetActivity.walking);
    for (final (name, value) in [
      ('sit', pose.sit),
      ('tuck', pose.tuck),
      ('back', pose.back),
      ('curl', pose.curl),
      ('ear droop', pose.earDroop),
      ('stalk', pose.stalk),
      ('paw', pose.pawRaise),
      ('roll', pose.rollAngle),
      ('roll shift', pose.rollShift),
    ]) {
      expect(value, 0, reason: name);
    }
    expect(pose.chew, isNull);
  });

  test('its size is the "Pet size" share of the area, in its own '
      'proportion', () async {
    await settings.update(settings.settings.copyWith(petSize: 0.4));
    expect(panda.petRect.height, closeTo(240, 0.01));
    expect(panda.petRect.width, closeTo(240 * PandaDrawing.aspectRatio, 0.01));
    expect(panda.petRect.bottom, 600);
  });

  test('no pose leaves its box: at the biggest size its rect is inside the '
      'area', () async {
    for (final size in [AppSettings.minPetSize, AppSettings.maxPetSize]) {
      await settings.update(settings.settings.copyWith(petSize: size));
      expect(panda.petRect.top, greaterThanOrEqualTo(-0.01), reason: '$size');
    }
  });

  test('a clumsy waddle: the body rocks from side to side and bobs, the '
      'feet shuffle but never leave the floor', () async {
    final sways = <double>[];
    final bobs = <double>[];
    for (var i = 0; i < 100; i++) {
      await run(0.02, step: 0.02);
      final pose = panda.pose;
      sways.add(pose.sway);
      bobs.add(pose.bob);
      expect(panda.petRect.bottom, 600);
      for (final leg in pose.legLift) {
        expect(leg, inInclusiveRange(0, MotionTokens.pandaStepHeight));
      }
      expect(pose.sway.abs(), lessThanOrEqualTo(MotionTokens.pandaSway));
    }
    expect(sways.reduce(math.max), greaterThan(0.5 * MotionTokens.pandaSway));
    expect(sways.reduce(math.min), lessThan(-0.5 * MotionTokens.pandaSway));
    expect(bobs.reduce(math.max), greaterThan(0.5));
    expect(bobs.reduce(math.min), greaterThanOrEqualTo(0));
  });

  test('it lurches, faster and slower within a stride, but on average as '
      'fast as the fox', () async {
    await settings.update(settings.settings.copyWith(petSize: 0.3));
    // Into the waddle first, then one whole stride.
    await run(0.6, step: 0.01);
    final start = panda.petRect.left;
    final steps = <double>[];
    var before = start;
    final stride = seconds(MotionTokens.pandaStride);
    for (var i = 0; i < (stride / 0.01).round(); i++) {
      await run(0.01, step: 0.01);
      steps.add((panda.petRect.left - before).abs());
      before = panda.petRect.left;
    }
    final perSecond =
        (panda.petRect.left - start).abs() / stride / panda.petRect.height;
    expect(perSecond, closeTo(MotionTokens.petWalkSpeed, 0.01));
    expect(
      steps.reduce(math.max) / steps.reduce(math.min),
      greaterThan(1.5),
      reason: 'lurches',
    );
  });

  test('with reduced motion it walks on slowly, without waddling', () async {
    panda.reducedMotion = true;
    final start = panda.petRect.left;
    for (var i = 0; i < 20; i++) {
      await run(0.05, step: 0.05);
      final pose = panda.pose;
      expect(pose.sway, 0);
      expect(pose.bob, 0);
      expect(pose.legLift, everyElement(0));
    }
    expect(panda.petRect.left, isNot(start));
  });

  test('an alert makes it sad: sitting, ears down, tears; 1 s under the '
      'threshold makes it happy again', () async {
    await run(0.7, loud: true);
    expect(panda.activity, PetActivity.sad);
    expect(panda.pose.sit, inExclusiveRange(0, 1), reason: 'no jump');
    await run(1, loud: true);
    final pose = panda.pose;
    expect(pose.sit, closeTo(1, 0.01));
    expect(pose.earDroop, closeTo(1, 0.01));
    expect(pose.tears, isTrue);
    expect(pose.smile, isFalse);
    expect(panda.sky.weight(SkyMood.sad), greaterThan(0));
    await run(0.5);
    await run(1.2);
    expect(panda.activity, PetActivity.walking);
  });

  test('with the alert off it is never sad', () async {
    await settings.update(settings.settings.copyWith(alertEnabled: false));
    await run(5, loud: true);
    expect(panda.activity, PetActivity.walking);
  });

  test('microphone off: asleep, curled up, and the "z"; on again: '
      'awake', () async {
    await listening.toggleMicrophone();
    for (var i = 0; i < 20; i++) {
      panda.advance(0.1);
    }
    final pose = panda.pose;
    expect(pose.activity, PetActivity.sleeping);
    expect(pose.curl, closeTo(1, 0.01));
    expect(pose.sit, closeTo(0, 0.01));
    expect(pose.snorePhase, isNotNull);
    expect(panda.tap(panda.petRect.center), isFalse);
    await listening.toggleMicrophone();
    await run(0.2);
    expect(panda.activity, PetActivity.walking);
  });

  group('tricks', () {
    test('a tap on the panda does one of its own; elsewhere, nothing', () {
      expect(panda.tap(const Offset(1, 1)), isFalse);
      expect(panda.tap(panda.petRect.center), isTrue);
      expect(panda.trick, isA<PandaTrick>());
    });

    test('with reduced motion, only the paw wave', () {
      panda
        ..reducedMotion = true
        ..tap(panda.petRect.center);
      expect(panda.trick, PandaTrick.pawWave);
    });

    /// Taps until it starts [trick].
    Future<void> start(PandaTrick trick) async {
      for (var i = 0; i < 40 && panda.trick != trick; i++) {
        if (panda.trick == null) panda.tap(panda.petRect.center);
        if (panda.trick != trick) await run(3);
      }
      expect(panda.trick, trick);
    }

    test('eating bamboo: sits, takes out its stalk and nibbles it, '
        'smiling', () async {
      await start(PandaTrick.eatBamboo);
      await run(0.8, step: 0.01);
      final pose = panda.pose;
      expect(pose.sit, greaterThan(0.95));
      expect(pose.stalk, greaterThan(0.95));
      expect(pose.chew, isNotNull);
      expect(pose.smile, isTrue);
      final chews = <double>{};
      for (var i = 0; i < 40; i++) {
        await run(0.02, step: 0.02);
        chews.add(panda.pose.chew!);
      }
      expect(chews, hasLength(greaterThan(5)), reason: 'it nibbles');
      await run(2, step: 0.02);
      expect(panda.trick, isNull);
      expect(panda.pose.stalk, lessThan(0.05), reason: 'put away');
    });

    test('the roll: curls into a ball that rolls over once, forwards, a '
        'little out and back, and stands up again', () async {
      await start(PandaTrick.roll);
      var before = panda.pose.rollAngle;
      var tucked = 0.0;
      var farthest = 0.0;
      while (panda.trick == PandaTrick.roll) {
        await run(0.01, step: 0.01);
        final pose = panda.pose;
        expect(pose.rollAngle, greaterThanOrEqualTo(before - 1e-9));
        expect(
          pose.rollShift,
          inInclusiveRange(0, MotionTokens.pandaRollShift),
        );
        before = pose.rollAngle;
        tucked = math.max(tucked, pose.tuck);
        farthest = math.max(farthest, pose.rollShift);
      }
      expect(tucked, greaterThan(0.95));
      expect(farthest, greaterThan(0.9 * MotionTokens.pandaRollShift));
      expect(before, closeTo(2 * math.pi, 0.2), reason: 'one whole turn');
      await run(1, step: 0.02);
      final pose = panda.pose;
      expect(pose.tuck, lessThan(0.01));
      expect(pose.rollShift, lessThan(0.1));
      expect(math.cos(pose.rollAngle), closeTo(1, 1e-3), reason: 'upright');
    });

    test('belly up: lies on its back and kicks its legs', () async {
      await start(PandaTrick.bellyUp);
      await run(0.6, step: 0.01);
      expect(panda.pose.back, greaterThan(0.95));
      final kicks = <double>[];
      for (var i = 0; i < 50; i++) {
        await run(0.02, step: 0.02);
        kicks.add(panda.pose.kick);
      }
      expect(kicks.reduce(math.max), greaterThan(0.5));
      expect(kicks.reduce(math.min), lessThan(-0.5));
      expect(panda.pose.smile, isTrue);
    });

    test('the paw wave: sits and waves its raised paw', () async {
      panda
        ..reducedMotion = true
        ..tap(panda.petRect.center);
      final paws = <double>[];
      for (var i = 0; i < 40; i++) {
        await run(0.02, step: 0.02);
        paws.add(panda.pose.pawRaise);
      }
      expect(panda.pose.sit, greaterThan(0.95));
      expect(paws.last, greaterThan(0.4));
      expect(paws.toSet(), hasLength(greaterThan(5)));
    });

    test('an alert in the middle of eating cuts it short: the stalk goes '
        'away and it cries', () async {
      await start(PandaTrick.eatBamboo);
      await run(0.4, step: 0.02);
      await run(1.4, loud: true, step: 0.02);
      expect(panda.trick, isNull);
      expect(panda.activity, PetActivity.sad);
      expect(panda.pose.stalk, lessThan(0.01));
      expect(panda.pose.chew, isNull);
      expect(panda.pose.tears, isTrue);
    });

    test('an alert in the middle of the roll: the ball finishes rolling '
        'forwards as it unfolds, never back', () async {
      await start(PandaTrick.roll);
      await run(0.3, step: 0.02);
      var before = panda.pose.rollAngle;
      for (var i = 0; i < 80; i++) {
        await run(0.02, loud: true, step: 0.02);
        final angle = panda.pose.rollAngle;
        expect(angle, greaterThanOrEqualTo(before - 1e-9), reason: '$i');
        before = angle;
      }
      expect(panda.activity, PetActivity.sad);
      final pose = panda.pose;
      expect(pose.tuck, lessThan(0.01));
      expect(math.cos(pose.rollAngle), closeTo(1, 1e-3), reason: 'upright');
    });

    group('no frame of a trick leaves its box, whole or cut short', () {
      /// The panda's box in the middle of a 400 × 300 image, as in
      /// panda_drawing_test.
      const box = Rect.fromLTWH(100, 60, 200, 176);

      /// How many pixels of the panda as it looks now fall outside its own
      /// rect (drawn in [box], without the alert's shake).
      Future<int> outside() async {
        final pose = panda.pose;
        final scale = box.height / pose.rect.height;
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)
          ..translate(box.left, box.top)
          ..scale(scale)
          ..translate(-pose.rect.left - pose.shake, -pose.rect.top);
        PandaDrawing.paint(canvas, pose);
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
          expect(
            await outside(),
            0,
            reason:
                'frame $i: tuck ${panda.pose.tuck}, '
                'angle ${panda.pose.rollAngle}',
          );
        }
      }

      Future<void> quiet() => run(0.016, step: 0.016);
      Future<void> loud() => run(0.016, loud: true, step: 0.016);

      for (final trick in PandaTrick.values) {
        test('$trick, whole', () async {
          await start(trick);
          await check(
            PetViewModel.seconds(switch (trick) {
                  PandaTrick.eatBamboo => MotionTokens.pandaEatBamboo,
                  PandaTrick.roll => MotionTokens.pandaRoll,
                  PandaTrick.bellyUp => MotionTokens.pandaBellyUp,
                  PandaTrick.pawWave => MotionTokens.petWave,
                }) +
                1,
            quiet,
          );
        });

        // Loud from [at] s into the trick: the alert cuts it 0.5 s later.
        for (final at in [0.0, 0.1, 0.25, 0.4, 0.6]) {
          test('$trick, cut by an alert ${at + 0.5} s in', () async {
            await start(trick);
            await check(at, quiet);
            await check(2, loud);
            expect(panda.activity, PetActivity.sad);
          });
        }
      }

      for (final at in [0.0, 0.25, 0.6, 0.9]) {
        test('the roll, cut by the microphone going off $at s in', () async {
          await start(PandaTrick.roll);
          await check(at, quiet);
          await listening.toggleMicrophone();
          await check(2, () async => panda.advance(0.016));
          expect(panda.activity, PetActivity.sleeping);
        });
      }
    });
  });

  test('no jumps: from frame to frame, waddle, roll, kicks and posture '
      'change only a little, also when a trick starts, ends or is cut short '
      'by an alert', () async {
    var before = panda.pose;
    var taps = 0;
    Future<void> frames(double seconds, {bool loud = false}) async {
      for (var i = 0; i < (seconds / 0.016).round(); i++) {
        if (!loud && panda.trick == null && i % 40 == 0) {
          panda.tap(panda.petRect.center);
          taps++;
        }
        await run(0.016, loud: loud, step: 0.016);
        final now = panda.pose;
        // Posture blends over petPoseBlend (120 ms): an eighth of the way
        // in a frame at most.
        for (final (name, a, b, most) in [
          ('sway', now.sway, before.sway, 0.04),
          ('bob', now.bob, before.bob, 0.2),
          ('sit', now.sit, before.sit, 0.16),
          ('tuck', now.tuck, before.tuck, 0.16),
          ('back', now.back, before.back, 0.16),
          ('curl', now.curl, before.curl, 0.16),
          ('ear droop', now.earDroop, before.earDroop, 0.16),
          ('stalk', now.stalk, before.stalk, 0.16),
          ('paw', now.pawRaise, before.pawRaise, 0.2),
          ('kick', now.kick, before.kick, 0.4),
          ('roll', now.rollAngle, before.rollAngle, 0.5),
          ('roll shift', now.rollShift, before.rollShift, 2),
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
    expect(panda.pose.shake, isNot(0));
  });

  test('coming on screen: happy at once, whatever fired meanwhile', () async {
    for (var i = 0; i < 7; i++) {
      clock.advance(0.1);
      microphone.emit(loudPcm(rms: 0.3));
      await pumpEventQueue();
    }
    panda
      ..show()
      ..advance(0.016);
    expect(panda.activity, PetActivity.walking);
    expect(panda.pose.shake, 0);
    expect(panda.pose.sit, 0);
    expect(panda.pose.earDroop, 0);
  });
}
