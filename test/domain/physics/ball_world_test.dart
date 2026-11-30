import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/physics/ball_count.dart';
import 'package:noisyclass/domain/physics/ball_world.dart';

/// Fixed step of the world.
const double h = BallWorld.timeStep;

BallWorld world({
  double width = 400,
  double height = 600,
  int count = 1,
  double meanRadius = 20,
  int seed = 1,
}) =>
    BallWorld(random: math.Random(seed))
      ..resize(width, height, count: count, meanRadius: meanRadius);

/// Runs [seconds] of simulation at 60 fps.
void run(
  BallWorld world,
  double seconds, {
  double level = 0,
  double sensitivity = 1,
  void Function()? afterFrame,
}) {
  final frames = (seconds * 60).round();
  for (var i = 0; i < frames; i++) {
    world.advance(1 / 60, level: level, sensitivity: sensitivity);
    afterFrame?.call();
  }
}

/// Lets a single ball land and stay still on the floor.
BallWorld restingBall({int seed = 1, double height = 600}) {
  final w = world(seed: seed, height: height);
  run(w, 4);
  return w;
}

double maxOverlap(BallWorld w) {
  var worst = 0.0;
  for (var i = 0; i < w.count; i++) {
    for (var j = i + 1; j < w.count; j++) {
      final d = math.sqrt(
        math.pow(w.x[i] - w.x[j], 2) + math.pow(w.y[i] - w.y[j], 2),
      );
      final overlap = (w.radius[i] + w.radius[j] - d) / w.radius[i];
      worst = math.max(worst, overlap);
    }
  }
  return worst;
}

void expectInside(BallWorld w) {
  const eps = 1e-6;
  for (var i = 0; i < w.count; i++) {
    final r = w.radius[i];
    expect(w.x[i], inInclusiveRange(r - eps, w.width - r + eps));
    expect(w.y[i], inInclusiveRange(r - eps, w.height - r + eps));
  }
}

/// Highest point (smallest y) the ball reaches over [seconds].
double peakHeight(BallWorld w, double seconds, {double level = 100}) {
  var top = w.y[0];
  run(w, seconds, level: level, afterFrame: () => top = math.min(top, w.y[0]));
  return (w.height - w.radius[0]) - top;
}

void main() {
  group('creation', () {
    test('balls of several sizes 0.7–1.3 of the mean radius', () {
      final w = world(count: 100);
      expect(w.count, 100);
      final radii = List.generate(w.count, (i) => w.radius[i]);
      expect(radii.reduce(math.min), greaterThanOrEqualTo(14));
      expect(radii.reduce(math.max), lessThanOrEqualTo(26));
      expect(radii.toSet().length, greaterThan(50));
      expect(w.maxRadius, closeTo(26, 1e-9));
    });

    test('balls of several colours: variants spread evenly', () {
      final w = world(count: 200);
      final colours = List.generate(w.count, (i) => w.variant[i] % 10).toSet();
      expect(colours.length, 10);
    });

    test('the same seed gives the same world', () {
      final a = world(count: 30, seed: 7);
      final b = world(count: 30, seed: 7);
      run(a, 1, level: 60);
      run(b, 1, level: 60);
      for (var i = 0; i < 30; i++) {
        expect(a.x[i], b.x[i]);
        expect(a.y[i], b.y[i]);
      }
    });

    test('at most ${BallWorld.capacity} balls', () {
      expect(
        () => world(count: BallWorld.capacity + 1),
        throwsA(isA<RangeError>()),
      );
    });
  });

  group('silence', () {
    test('a ball falls and rests on the floor', () {
      final w = restingBall();
      expect(w.y[0], closeTo(w.height - w.radius[0], 0.5));
      expect(w.vy[0].abs(), lessThan(1));
      expect(w.isResting, isTrue);
    });

    test('many balls pile up on the floor and come to rest', () {
      final w = world(width: 390, height: 600, count: 88, meanRadius: 14);
      run(w, 8);
      expect(w.isResting, isTrue);
      expectInside(w);
      // The pile lies in the bottom part of the area.
      for (var i = 0; i < w.count; i++) {
        expect(w.y[i], greaterThan(w.height * 0.5));
      }
    });

    test('a level of 5 or less does not lift anything', () {
      final w = restingBall();
      final y = w.y[0];
      run(w, 1, level: 5);
      expect(w.y[0], closeTo(y, 0.5));
    });
  });

  group('noise impulse', () {
    double jump(double level, double sensitivity) {
      final w = restingBall()
        ..advance(h, level: level, sensitivity: sensitivity);
      return -w.vy[0];
    }

    test('balls on the floor jump up in proportion to level × sensitivity', () {
      final base = jump(50, 1);
      expect(base, greaterThan(0));
      expect(jump(100, 1), closeTo(2 * base, 1e-6));
      expect(jump(100, 0.5), closeTo(base, 1e-6));
      expect(jump(50, 2), closeTo(2 * base, 1e-6));
    });

    test('louder means higher: up to ~85 % of the height at 100 and 100 %', () {
      final loud = peakHeight(restingBall(), 3);
      final soft = peakHeight(restingBall(), 3, level: 40);
      expect(loud, lessThanOrEqualTo(0.85 * 600 * 1.02));
      expect(loud, greaterThan(0.85 * 600 * 0.49 * 0.95));
      expect(soft, lessThan(loud));
    });

    test('a pile of balls jumps too, higher the louder', () {
      double highest(double level) {
        final w = world(width: 390, height: 600, count: 88, meanRadius: 14);
        run(w, 6);
        var pile = double.infinity;
        for (var i = 0; i < w.count; i++) {
          pile = math.min(pile, w.y[i] - w.radius[i]);
        }
        var top = pile;
        run(
          w,
          1,
          level: level,
          afterFrame: () {
            for (var i = 0; i < w.count; i++) {
              top = math.min(top, w.y[i] - w.radius[i]);
            }
          },
        );
        return pile - top;
      }

      final soft = highest(40);
      final loud = highest(100);
      expect(soft, greaterThan(20));
      expect(loud, greaterThan(soft * 1.5));
    });

    test('the jump speed reaches 85 % of the height', () {
      final w = restingBall();
      final g = 2.2 * w.height;
      expect(w.jumpSpeed, closeTo(math.sqrt(2 * g * 0.85 * w.height), 1e-9));
    });

    test('balls in the air are not pushed', () {
      final w = world()
        ..y[0] = 100
        ..vy[0] = 0
        ..advance(h);
      final vy = w.vy[0];
      w.advance(h, level: 100);
      // Only gravity acted (it was falling from its spawn point).
      expect(w.vy[0], greaterThan(vy));
    });
  });

  group('collisions and edges', () {
    test('never leaves the area, even with loud noise at 200 %', () {
      final w = world(width: 1280, height: 640, count: 250, meanRadius: 24);
      for (var second = 0; second < 6; second++) {
        run(w, 1, level: 100, sensitivity: 2);
        expectInside(w);
      }
    });

    test('balls do not go through each other: 250 balls barely overlap', () {
      final w = world(width: 1280, height: 640, count: 250, meanRadius: 24);
      run(w, 4, level: 80);
      expect(maxOverlap(w), lessThan(0.2));
      run(w, 6);
      expect(maxOverlap(w), lessThan(0.1));
    });

    test('two balls meeting head-on bounce apart', () {
      final w = world(count: 2);
      run(w, 4);
      w
        ..x[0] = 100
        ..y[0] = w.height - w.radius[0]
        ..x[1] = 300
        ..y[1] = w.height - w.radius[1]
        ..vx[0] = 300
        ..vx[1] = -300;
      run(w, 0.5);
      expect(w.x[0], lessThan(w.x[1]));
      expect(w.vx[0], lessThan(0));
      expect(w.vx[1], greaterThan(0));
    });
  });

  group('gravity vector', () {
    test('up: balls rest against the top and noise pushes them down', () {
      final w = world()..setGravityDirection(0, -1);
      run(w, 4);
      expect(w.y[0], closeTo(w.radius[0], 0.5));
      w.advance(h, level: 100);
      expect(w.vy[0], greaterThan(0));
    });

    test('sideways: balls rest against the right edge', () {
      final w = world()..setGravityDirection(1, 0);
      run(w, 4);
      expect(w.x[0], closeTo(w.width - w.radius[0], 0.5));
      w.advance(h, level: 100);
      expect(w.vx[0], lessThan(0));
    });

    test('any length is normalised: same pull', () {
      final a = world()..setGravityDirection(0, 5);
      final b = world();
      run(a, 0.3);
      run(b, 0.3);
      expect(a.y[0], closeTo(b.y[0], 1e-9));
    });
  });

  test('impulseAll adds the same velocity to every ball', () {
    final w = world(count: 20);
    run(w, 4);
    final before = List.generate(w.count, (i) => (w.vx[i], w.vy[i]));
    w.impulseAll(10, -500);
    for (var i = 0; i < w.count; i++) {
      expect(w.vx[i], closeTo(before[i].$1 + 10, 1e-9));
      expect(w.vy[i], closeTo(before[i].$2 - 500, 1e-9));
    }
    expect(w.isResting, isFalse);
  });

  group('rotation', () {
    test('rolling to the right turns clockwise; to the left, back', () {
      final w = restingBall()
        ..x[0] = 200
        ..vx[0] = 200;
      final angle = w.angle[0];
      run(w, 0.2);
      expect(w.angle[0], greaterThan(angle));

      final back = w.angle[0];
      w.vx[0] = -200;
      run(w, 0.2);
      expect(w.angle[0], lessThan(back));
    });

    test('the floor slows a rolling ball down', () {
      final w = restingBall()
        ..x[0] = 100
        ..vx[0] = 200;
      run(w, 0.5);
      expect(w.vx[0].abs(), lessThan(100));
    });
  });

  group('resize', () {
    test('balls are moved back inside a smaller area', () {
      final w = world(width: 800, height: 600, count: 40);
      run(w, 3);
      w.resize(300, 400, count: 40, meanRadius: 20);
      expect(w.width, 300);
      expect(w.height, 400);
      expectInside(w);
      expect(w.isResting, isFalse);
    });

    test('adds or removes balls, keeping the ones there', () {
      final w = world(count: 30);
      run(w, 2);
      final firstX = w.x[0];
      w.resize(400, 600, count: 50, meanRadius: 20);
      expect(w.count, 50);
      expect(w.x[0], firstX);
      expectInside(w);
      w.resize(400, 600, count: 25, meanRadius: 20);
      expect(w.count, 25);
    });

    test('a new mean radius rescales every ball', () {
      final w = world(count: 10);
      final before = w.radius[3];
      w.resize(400, 600, count: 10, meanRadius: 10);
      expect(w.radius[3], closeTo(before / 2, 1e-9));
    });
  });

  group('rest', () {
    test('after the noise stops the balls settle and the world rests', () {
      final w = world(width: 390, height: 600, count: 60, meanRadius: 14);
      run(w, 2, level: 90);
      expect(w.isResting, isFalse);
      run(w, 10);
      expect(w.isResting, isTrue);
    });

    test('a frame that comes late runs at most 4 steps', () {
      final a = world();
      final b = world();
      a.advance(1);
      for (var i = 0; i < 4; i++) {
        b.advance(h);
      }
      expect(a.y[0], closeTo(b.y[0], 1e-9));
    });
  });

  group('reduced motion', () {
    test('jumps reach at most ~30 % of the height', () {
      final w = restingBall()..reducedMotion = true;
      final peak = peakHeight(w, 3);
      expect(peak, lessThanOrEqualTo(0.30 * 600 * 1.02));
      expect(peak, greaterThan(0));
    });

    test('the balls also come to rest (no endless jitter)', () {
      // A phone's play area with the automatic number of balls: falling
      // from where they appear, one pile ends jammed and a ball shakes
      // 0.16 px back and forth for ever. Nothing visibly moves: it rests.
      final w = world(
        width: 390,
        height: 600,
        count: effectiveBallCount(390, 600),
        meanRadius: meanBallRadius(390, 600),
      )..reducedMotion = true;
      run(w, 12);
      expect(w.isResting, isTrue);

      run(w, 2, level: 90);
      run(w, 12);
      expect(w.isResting, isTrue, reason: 'after noise too');
    });

    test('a ball drifting ~3 px every half second is not at rest', () {
      final w = restingBall();
      expect(w.isResting, isTrue);
      // Held at 7 px/s along the floor: ≈ 3.5 px per half second, but only
      // 0.06 px per step (the old per-step check missed slow drifts).
      void drift(double seconds) {
        for (var i = 0; i < (seconds * 60).round(); i++) {
          w
            ..vx[0] = 7
            ..advance(1 / 60);
        }
      }

      drift(0.6);
      expect(w.isResting, isFalse);
      for (var i = 0; i < 60; i++) {
        drift(1 / 60);
        expect(w.isResting, isFalse, reason: 'frame $i');
      }
    });

    test('a ball drifting under 2 px per half second rests', () {
      final w = restingBall();
      for (var i = 0; i < 90; i++) {
        w
          ..vx[0] = 2
          ..advance(1 / 60);
      }
      expect(w.isResting, isTrue);
    });

    group('every pile comes to rest', () {
      for (final reduced in [false, true]) {
        for (final (width, height) in [
          (390.0, 600.0),
          (1280.0, 640.0),
          (800.0, 1000.0),
        ]) {
          for (final seed in [1, 2, 3]) {
            final motion = reduced ? 'reduced' : 'normal';
            test('$motion motion, ${width}x$height, seed $seed', () {
              final w = world(
                width: width,
                height: height,
                count: effectiveBallCount(width, height),
                meanRadius: meanBallRadius(width, height),
                seed: seed,
              )..reducedMotion = reduced;
              run(w, 12);
              expect(w.isResting, isTrue);
            });
          }
        }
      }
    });

    test('balls bounce less', () {
      double bounce({required bool reduced}) {
        final w = world()..reducedMotion = reduced;
        // Fall from the spawn point and measure the first rebound speed.
        var best = 0.0;
        run(w, 3, afterFrame: () => best = math.max(best, -w.vy[0]));
        return best;
      }

      expect(bounce(reduced: true), lessThan(bounce(reduced: false)));
    });
  });

  group('flags (for HU-07 grabbing and HU-09 popping)', () {
    test('every ball starts with no flags', () {
      final w = world(count: 10);
      for (var i = 0; i < w.count; i++) {
        expect(w.flags[i], 0);
      }
    });

    test('a pinned ball stays put and pushes the others away', () {
      final w = world(count: 2)
        ..x[0] = 200
        ..y[0] = 200
        ..flags[0] = BallWorld.pinnedFlag
        ..x[1] = 210
        ..y[1] = 200;
      run(w, 1, level: 100);
      expect(w.x[0], 200);
      expect(w.y[0], 200);
      final dx = w.x[1] - w.x[0];
      final dy = w.y[1] - w.y[0];
      expect(
        math.sqrt(dx * dx + dy * dy),
        greaterThanOrEqualTo(w.radius[0] + w.radius[1] - 0.5),
      );
    });

    test('two pinned balls on top of each other do not break the world', () {
      final w = world(count: 3)
        ..x[0] = 200
        ..y[0] = 200
        ..flags[0] = BallWorld.pinnedFlag
        ..x[1] = 205
        ..y[1] = 200
        ..flags[1] = BallWorld.pinnedFlag;
      run(w, 1);
      for (var i = 0; i < w.count; i++) {
        expect(w.x[i].isFinite && w.y[i].isFinite, isTrue);
        expect(w.vx[i].isFinite && w.vy[i].isFinite, isTrue);
      }
    });

    test('a ball removed by a resize loses its flags', () {
      final w = world(count: 30);
      w.flags[29] = BallWorld.pinnedFlag;
      w
        ..resize(400, 600, count: 25, meanRadius: 20)
        ..resize(400, 600, count: 30, meanRadius: 20);
      expect(w.flags[29], 0);
    });
  });

  test('the gravity direction can be read back, normalised', () {
    final w = world()..setGravityDirection(3, 4);
    expect(w.gravityX, closeTo(0.6, 1e-12));
    expect(w.gravityY, closeTo(0.8, 1e-12));
  });

  group('hands (HU-07)', () {
    test('hitTest finds the ball under a point, -1 on empty space', () {
      final w = restingBall();
      expect(w.hitTest(w.x[0], w.y[0]), 0);
      expect(w.hitTest(w.x[0] + w.radius[0] - 1, w.y[0]), 0);
      expect(w.hitTest(w.x[0] + w.radius[0] + 1, w.y[0]), -1);
      expect(w.hitTest(w.x[0], 10), -1);
    });

    test('hitTest with a minimum radius: small balls are easy to touch', () {
      final w = restingBall();
      final outside = w.x[0] + w.radius[0] + 5;
      expect(w.hitTest(outside, w.y[0]), -1);
      expect(w.hitTest(outside, w.y[0], minRadius: w.radius[0] + 6), 0);
    });

    test('hitTest picks the nearest centre and skips held balls', () {
      final w = world(count: 2)
        ..x[0] = 100
        ..y[0] = 100
        ..x[1] = 130
        ..y[1] = 100;
      expect(w.hitTest(120, 100, minRadius: 40), 1);
      expect(w.hitTest(110, 100, minRadius: 40), 0);
      w.pin(1);
      expect(w.hitTest(120, 100, minRadius: 40), 0);
    });

    test('a held ball follows the hand, with no gravity and no noise', () {
      final w = restingBall()..pin(0);
      expect(w.isPinned(0), isTrue);
      w.dragTo(0, 200, 150);
      run(w, 0.5, level: 100);
      expect(w.x[0], closeTo(200, 1e-9));
      expect(w.y[0], closeTo(150, 1e-9));
    });

    test('a held ball stays inside the area', () {
      final w = restingBall()
        ..pin(0)
        ..dragTo(0, -50, 9000);
      run(w, 0.1);
      expectInside(w);
    });

    test('a held ball pushes the others away and is not pushed', () {
      final w = world(count: 2);
      run(w, 4);
      w
        ..x[0] = 100
        ..y[0] = w.height - w.radius[0]
        ..x[1] = 200
        ..y[1] = w.height - w.radius[1]
        ..pin(0);
      for (var x = 100.0; x <= 300; x += 5) {
        w
          ..dragTo(0, x, w.height - w.radius[0])
          ..advance(1 / 60);
      }
      expect(w.x[0], closeTo(300, 1e-9));
      expect(w.x[1], greaterThan(300));
      expect(maxOverlap(w), lessThan(0.2));
    });

    test('two held balls pressed together do not break the solver', () {
      final w = world(count: 2)
        ..pin(0)
        ..pin(1)
        ..dragTo(0, 200, 300)
        ..dragTo(1, 200, 300);
      run(w, 0.2);
      expect(w.x[0].isFinite && w.x[1].isFinite, isTrue);
      expect(w.x[0], closeTo(200, 1e-9));
      expect(w.x[1], closeTo(200, 1e-9));
    });

    test('release throws the ball with the hand velocity', () {
      final w = restingBall()
        ..pin(0)
        ..dragTo(0, 200, 300);
      run(w, 0.1);
      w.release(0, 900, -1200);
      expect(w.isPinned(0), isFalse);
      expect((w.vx[0], w.vy[0]), (900.0, -1200.0));
      final x = w.x[0];
      w.advance(h);
      expect(w.x[0], closeTo(x + 900 * h, 1e-6));
      expect(w.vy[0], lessThan(-1100), reason: 'flies up, gravity slows it');
      expect(w.isResting, isFalse);
    });

    test('released balls fall and collide again', () {
      final w = restingBall()
        ..pin(0)
        ..dragTo(0, 200, 100);
      run(w, 0.1);
      w.release(0, 0, 0);
      run(w, 3);
      expect(w.y[0], closeTo(w.height - w.radius[0], 0.5));
    });

    test('kickGrounded makes only the balls on the floor jump', () {
      final w = world(count: 3);
      run(w, 4);
      w
        ..x[1] = 300
        ..y[1] = 100
        ..vy[1] = 0
        ..advance(h)
        ..pin(2);
      final falling = w.vy[1];
      final speed = 0.6 * w.jumpSpeed;
      w.kickGrounded(speed);
      expect(-w.vy[0], inInclusiveRange(0.7 * speed, speed));
      expect(w.vy[1], falling, reason: 'in the air');
      expect(w.vy[2], 0, reason: 'held');
      expect(w.isResting, isFalse);
    });

    test(
      'kickGrounded follows gravity: sideways it pushes away from the wall',
      () {
        final w = world()..setGravityDirection(1, 0);
        run(w, 4);
        w.kickGrounded(500);
        expect(w.vx[0], lessThan(-300));
      },
    );

    test('a ball removed by resize is no longer held', () {
      final w = world(count: 30)
        ..pin(29)
        ..resize(400, 600, count: 20, meanRadius: 20)
        ..resize(400, 600, count: 30, meanRadius: 20);
      expect(w.isPinned(29), isFalse);
    });

    test('resize keeps a held ball held', () {
      final w = world(count: 2)
        ..pin(0)
        ..resize(500, 600, count: 2, meanRadius: 20)
        ..dragTo(0, 250, 250);
      run(w, 1);
      expect(w.y[0], closeTo(250, 1e-9));
    });
  });
}
