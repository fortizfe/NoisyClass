import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/physics/ball_count.dart';
import 'package:noisyclass/domain/physics/ball_world.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/skins/color_ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/face_ball_skin.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../helpers/ball_settings.dart';

void main() {
  late ValueNotifier<double> level;
  late SettingsRepository settings;
  late PlaygroundViewModel playground;

  PlaygroundViewModel create({int seed = 1}) => PlaygroundViewModel(
    level: level,
    settings: settings,
    random: math.Random(seed),
  );

  setUp(() {
    level = ValueNotifier<double>(0);
    settings = ballSettingsRepository();
    playground = create();
  });

  tearDown(() => playground.dispose());

  /// Runs [seconds] at 60 fps, as the view's ticker does while awake.
  void run(PlaygroundViewModel vm, double seconds) {
    for (var i = 0; i < (seconds * 60).round(); i++) {
      vm.advance(1 / 60);
    }
  }

  /// Fastest upward speed of any ball right now.
  double fastestJump(BallWorld world) {
    var best = 0.0;
    for (var i = 0; i < world.count; i++) {
      best = math.max(best, -world.vy[i]);
    }
    return best;
  }

  test('says how many balls fit the play area, for the settings (HU-06)', () {
    playground.resize(390, 600);
    expect(playground.maxBallCount, maxBallCount(390, 600));
    expect(playground.ballCount, playground.world.count);
  });

  group('before the first layout', () {
    test('there are no balls and nothing to animate', () {
      expect(playground.world.count, 0);
      expect(playground.isAwake, isFalse);
      level.value = 80;
      expect(playground.isAwake, isFalse);
    });
  });

  group('ball count', () {
    test('automatic: from the play area', () {
      playground.resize(390, 600);
      expect(playground.world.count, 88);
      expect(playground.world.width, 390);
      expect(playground.isAwake, isTrue);
    });

    test('manual: the saved value, cut to the screen maximum', () async {
      await settings.update(const AppSettings(ballCount: 120));
      playground.resize(390, 600);
      expect(playground.world.count, 120);

      await settings.update(const AppSettings(ballCount: 250));
      expect(playground.world.count, 147);
      expect(settings.settings.ballCount, 250, reason: 'saved value kept');
    });

    test('a bigger window gets more balls, a smaller one fewer', () {
      playground.resize(390, 600);
      final phone = playground.world.count;
      playground.resize(1280, 640);
      expect(playground.world.count, greaterThan(phone));
      playground.resize(390, 600);
      expect(playground.world.count, phone);
    });
  });

  group('theme change (HU-08)', () {
    test('automatic: the count follows the new size of the balls', () async {
      playground.resize(390, 600);
      expect(playground.world.count, autoBallCount(390, 600));

      await settings.update(const AppSettings(themeId: BallThemeId.faces));
      expect(playground.skin, isA<FaceBallSkin>());
      final bigger = autoBallCount(390, 600, sizeFactor: 1.15);
      expect(bigger, lessThan(autoBallCount(390, 600)));
      expect(playground.world.count, bigger);
      expect(
        playground.world.meanRadius,
        meanBallRadius(390, 600, sizeFactor: 1.15),
      );
      expect(playground.isAwake, isTrue);

      await settings.update(const AppSettings(themeId: BallThemeId.eyes));
      expect(playground.world.count, autoBallCount(390, 600, sizeFactor: 1.1));
    });

    test('manual: cut to the maximum of the new theme', () async {
      await settings.update(const AppSettings(ballCount: 250));
      playground.resize(390, 600);
      await settings.update(
        const AppSettings(ballCount: 250, themeId: BallThemeId.numbers),
      );
      expect(playground.world.count, maxBallCount(390, 600, sizeFactor: 1.15));
      expect(settings.settings.ballCount, 250, reason: 'saved value kept');
    });

    test('every theme of v1 falls down', () async {
      for (final id in [
        BallThemeId.faces,
        BallThemeId.numbers,
        BallThemeId.eyes,
      ]) {
        await settings.update(AppSettings(themeId: id));
        expect(playground.skin.id, id);
        expect(playground.world.gravityY, 1, reason: id.name);
      }
    });
  });

  test('a theme without its look yet is drawn as coloured balls', () async {
    await settings.update(const AppSettings(themeId: BallThemeId.bubbles));
    expect(playground.skin, isA<ColorBallSkin>());
    expect(settings.settings.themeId, BallThemeId.bubbles);
  });

  group('noise', () {
    test('level × sensitivity reaches the balls', () async {
      double jumpWith(double sensitivity) {
        level.value = 0;
        final vm = create(seed: 3)..resize(390, 600);
        addTearDown(vm.dispose);
        run(vm, 6);
        level.value = 80;
        vm.advance(BallWorld.timeStep);
        return fastestJump(vm.world);
      }

      final full = jumpWith(1);
      await settings.update(const AppSettings(sensitivity: 0.5));
      final half = jumpWith(0.5);
      expect(full, greaterThan(0));
      expect(half, closeTo(full / 2, full * 0.15));
    });

    test('silent: the balls settle and the animation stops', () {
      playground.resize(390, 600);
      var changes = 0;
      playground.awake.addListener(() => changes++);
      run(playground, 12);
      expect(playground.isAwake, isFalse);
      expect(changes, 1);
    });

    test('noise over 5 wakes it up again', () {
      playground.resize(390, 600);
      run(playground, 12);
      level.value = 4;
      expect(playground.isAwake, isFalse);
      level.value = 40;
      expect(playground.isAwake, isTrue);
    });

    test('keeps animating while there is noise', () {
      playground.resize(390, 600);
      level.value = 60;
      run(playground, 5);
      expect(playground.isAwake, isTrue);
    });

    test('the microphone off or paused (level 0) lets the balls rest', () {
      playground.resize(390, 600);
      level.value = 70;
      run(playground, 2);
      level.value = 0;
      run(playground, 12);
      expect(playground.isAwake, isFalse);
    });

    test('every frame tells the painter to repaint', () {
      playground.resize(390, 600);
      final before = playground.frame.value;
      playground.advance(1 / 60);
      expect(playground.frame.value, before + 1);
    });
  });

  group('reduced motion', () {
    test('a sudden loud noise is followed smoothly, not at once', () {
      final vm = create()
        ..reducedMotion = true
        ..resize(390, 600);
      addTearDown(vm.dispose);
      run(vm, 6);
      level.value = 100;
      vm.advance(BallWorld.timeStep);
      // A full jump would leave at jumpSpeed; the first frame stays well below.
      expect(fastestJump(vm.world), lessThan(vm.world.jumpSpeed * 0.2));
      expect(vm.world.reducedMotion, isTrue);
    });

    test('jumps stay lower than without it', () {
      double highestTop({required bool reduced}) {
        final vm = create()
          ..reducedMotion = reduced
          ..resize(390, 600);
        addTearDown(vm.dispose);
        level.value = 0;
        run(vm, 6);
        level.value = 100;
        var top = double.infinity;
        for (var i = 0; i < 180; i++) {
          vm.advance(1 / 60);
          for (var b = 0; b < vm.world.count; b++) {
            top = math.min(top, vm.world.y[b] - vm.world.radius[b]);
          }
        }
        return top;
      }

      expect(
        highestTop(reduced: true),
        greaterThan(highestTop(reduced: false) + 100),
      );
    });
  });

  group('alert reaction (HU-03)', () {
    final shake = MotionTokens.alertShake.inMicroseconds / 1e6;

    /// Balls resting on the floor of a phone's play area. [reduced] is set
    /// once they rest.
    PlaygroundViewModel resting({bool reduced = false}) {
      final vm = create()..resize(390, 600);
      addTearDown(vm.dispose);
      run(vm, 12);
      expect(vm.isAwake, isFalse);
      vm.reducedMotion = reduced;
      return vm;
    }

    test('calm until an alert', () {
      expect(playground.mood.value, BallMood.calm);
      expect(playground.shake.value, 0);
    });

    /// Every ball leaves along [direction] (+1 down, −1 up), on average at
    /// nearly full jump speed.
    void expectJump(PlaygroundViewModel vm, double direction) {
      var sum = 0.0;
      for (var i = 0; i < vm.world.count; i++) {
        final speed = vm.world.vy[i] * direction;
        expect(speed, greaterThan(vm.world.jumpSpeed * 0.5));
        sum += speed;
      }
      expect(sum / vm.world.count, greaterThan(vm.world.jumpSpeed * 0.8));
    }

    test('they jump against gravity at full speed, all together', () {
      final vm = resting()..react();
      expect(vm.isAwake, isTrue);
      vm.advance(BallWorld.timeStep);
      expectJump(vm, -1);
    });

    test('bubbles (gravity up) jump down', () {
      final vm = create();
      addTearDown(vm.dispose);
      vm.world.setGravityDirection(0, -1);
      vm.resize(390, 600);
      run(vm, 12);
      expect(vm.isAwake, isFalse);
      vm
        ..react()
        ..advance(BallWorld.timeStep);
      expectJump(vm, 1);
    });

    test('the play area shakes sideways for 500 ms, at most 6 px, fading', () {
      final vm = resting()..react();
      var peakEarly = 0.0;
      var peakLate = 0.0;
      final frames = (shake * 60).round();
      for (var i = 0; i < frames; i++) {
        vm.advance(1 / 60);
        final offset = vm.shake.value.abs();
        expect(offset, lessThanOrEqualTo(MotionTokens.alertShakeAmplitude));
        if (i < frames / 3) peakEarly = math.max(peakEarly, offset);
        if (i > frames * 2 / 3) peakLate = math.max(peakLate, offset);
      }
      expect(peakEarly, greaterThan(3));
      expect(peakLate, lessThan(peakEarly / 2));
      run(vm, 0.1);
      expect(vm.shake.value, 0);
    });

    test('it changes direction at 12 Hz (no faster)', () {
      final vm = resting()..react();
      var signChanges = 0;
      var last = 0.0;
      // 1 ms steps: every crossing is seen.
      for (var i = 0; i < (shake * 1000).round(); i++) {
        vm.advance(0.001);
        final now = vm.shake.value;
        if (now != 0 && last != 0 && now.sign != last.sign) signChanges++;
        if (now != 0) last = now;
      }
      // 12 cycles per second = 24 crossings per second → 12 in 500 ms.
      expect(signChanges, inInclusiveRange(10, 12));
    });

    test('reduced motion: only the angry look, no jump and no shake', () {
      final vm = resting(reduced: true);
      final before = List.generate(vm.world.count, (i) => vm.world.y[i]);
      vm.react();
      expect(vm.mood.value, BallMood.angry);
      for (var i = 0; i < 30; i++) {
        vm.advance(1 / 60);
        expect(vm.shake.value, 0);
      }
      for (var i = 0; i < vm.world.count; i++) {
        expect(vm.world.y[i], closeTo(before[i], 1));
      }
    });

    test('each change of look is drawn', () {
      final vm = resting()..react();
      final before = vm.frame.value;
      vm.advance(1 / 60);
      expect(vm.frame.value, before + 1);
    });
  });

  group('angry while the noise goes on (plan 006)', () {
    final message = MotionTokens.alertMessage.inMicroseconds / 1e6;

    /// Balls resting on the floor of a phone's play area. [reduced] is set
    /// once they rest.
    PlaygroundViewModel resting({bool reduced = false}) {
      final vm = create()..resize(390, 600);
      addTearDown(vm.dispose);
      run(vm, 12);
      expect(vm.isAwake, isFalse);
      vm.reducedMotion = reduced;
      return vm;
    }

    /// [seconds] of samples, one every 0.1 s, as the alert feeds them.
    void noise(
      PlaygroundViewModel vm,
      double seconds, {
      required bool over,
      bool alertEnabled = true,
      bool listening = true,
    }) {
      for (var i = 0; i < (seconds * 10).round(); i++) {
        vm.updateMood(
          0.1,
          over: over,
          alertEnabled: alertEnabled,
          listening: listening,
        );
      }
    }

    test('angry for as long as the noise goes on, past the 2 s message', () {
      final vm = resting()..react();
      noise(vm, message + 3, over: true);
      expect(vm.mood.value, BallMood.angry);
    });

    test('calm after 1 s in a row under the threshold', () {
      final vm = resting()..react();
      noise(vm, 3, over: true);
      noise(vm, 0.9, over: false);
      expect(vm.mood.value, BallMood.angry);
      noise(vm, 0.1, over: false);
      expect(vm.mood.value, BallMood.calm);
    });

    test('back over the threshold before the second: still angry, the '
        'second starts again', () {
      final vm = resting()..react();
      noise(vm, 0.5, over: false);
      noise(vm, 0.1, over: true);
      noise(vm, 0.9, over: false);
      expect(vm.mood.value, BallMood.angry);
      noise(vm, 0.1, over: false);
      expect(vm.mood.value, BallMood.calm);
    });

    test('calm 1 s after the noise stops, even with the message still on '
        'screen', () {
      final vm = resting()..react();
      noise(vm, 1, over: false);
      expect(vm.mood.value, BallMood.calm);
    });

    test('the alert turned off: calm at once', () {
      final vm = resting()..react();
      noise(vm, 0.1, over: true, alertEnabled: false);
      expect(vm.mood.value, BallMood.calm);
    });

    test('not listening: calm at once', () {
      final vm = resting()..react();
      noise(vm, 0.1, over: true, listening: false);
      expect(vm.mood.value, BallMood.calm);
    });

    test('never angry without an alert, however long the noise', () {
      final vm = resting();
      noise(vm, 30, over: true);
      expect(vm.mood.value, BallMood.calm);
    });

    test('another alert while angry: a new jump, still angry', () {
      final vm = resting()..react();
      run(vm, 12);
      expect(vm.isAwake, isFalse);
      noise(vm, 0.9, over: false);
      vm.react();
      expect(vm.isAwake, isTrue);
      vm.advance(BallWorld.timeStep);
      expect(fastestJump(vm.world), greaterThan(vm.world.jumpSpeed * 0.8));
      noise(vm, 0.9, over: false);
      expect(vm.mood.value, BallMood.angry);
    });

    test('reduced motion: angry without a jump, a shake or waking up', () {
      final vm = resting(reduced: true)..react();
      expect(vm.mood.value, BallMood.angry);
      expect(vm.isAwake, isFalse);
      expect(vm.shake.value, 0);
      noise(vm, 3, over: true);
      expect(vm.mood.value, BallMood.angry);
    });

    test('from a pet to balls: calm and no shake (alerts it never '
        'showed)', () async {
      final vm = resting();
      await settings.update(ballDefaults.copyWith(themeId: BallThemeId.fox));
      vm
        ..react()
        ..advance(0.1);
      expect(vm.shake.value, isNot(0));
      await settings.update(ballDefaults);
      expect(vm.mood.value, BallMood.calm);
      expect(vm.shake.value, 0);
      noise(vm, 0.1, over: true);
      expect(vm.mood.value, BallMood.calm);
    });

    test('from balls to balls: still angry', () async {
      final vm = resting()
        ..react()
        ..advance(0.1);
      final shake = vm.shake.value;
      await settings.update(ballDefaults.copyWith(themeId: BallThemeId.faces));
      expect(vm.mood.value, BallMood.angry);
      expect(vm.shake.value, shake);
    });

    test(
      'from a pet to a pet: nothing to calm (the balls are hidden)',
      () async {
        await settings.update(ballDefaults.copyWith(themeId: BallThemeId.fox));
        final vm = resting()..react();
        await settings.update(
          ballDefaults.copyWith(themeId: BallThemeId.bunny),
        );
        expect(vm.mood.value, BallMood.angry);
      },
    );

    test('still and angry: it sleeps all the same', () {
      final vm = resting()..react();
      run(vm, 12);
      noise(vm, 0.5, over: true);
      expect(vm.mood.value, BallMood.angry);
      expect(vm.isAwake, isFalse);
    });
  });

  test('a change of threshold does not wake the balls', () async {
    playground.resize(390, 600);
    run(playground, 12);
    await settings.update(const AppSettings(threshold: 30));
    expect(playground.isAwake, isFalse);
  });

  test('after dispose the level and settings are no longer heard', () {
    final vm = create()..resize(390, 600);
    run(vm, 12);
    vm.dispose();
    level.value = 90;
    expect(vm.isAwake, isFalse);
  });
}
