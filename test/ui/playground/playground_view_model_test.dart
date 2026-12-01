import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/physics/ball_world.dart';
import 'package:noisyclass/ui/playground/skins/color_ball_skin.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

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
    settings = SettingsRepository();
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
