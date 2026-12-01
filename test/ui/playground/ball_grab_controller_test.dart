import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/physics/ball_world.dart';
import 'package:noisyclass/ui/playground/view_models/ball_grab_controller.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

void main() {
  late PlaygroundViewModel playground;
  late BallGrabController hands;
  late BallWorld world;

  /// Runs [seconds] at 60 fps, as the view's ticker does while awake.
  void run(double seconds) {
    for (var i = 0; i < (seconds * 60).round(); i++) {
      playground.advance(1 / 60);
    }
  }

  setUp(() {
    playground = PlaygroundViewModel(
      level: ValueNotifier<double>(0),
      settings: SettingsRepository(),
      random: math.Random(1),
    )..resize(400, 600);
    world = playground.world;
    run(8);
    hands = BallGrabController(playground: playground);
  });

  tearDown(() => playground.dispose());

  Duration ms(int value) => Duration(milliseconds: value);

  void down(
    int pointer,
    Offset at, {
    int time = 0,
    PointerDeviceKind kind = PointerDeviceKind.touch,
    int buttons = kPrimaryButton,
  }) => hands.down(
    PointerDownEvent(
      pointer: pointer,
      position: at,
      timeStamp: ms(time),
      kind: kind,
      buttons: buttons,
    ),
  );

  void move(int pointer, Offset at, {int time = 0}) => hands.move(
    PointerMoveEvent(pointer: pointer, position: at, timeStamp: ms(time)),
  );

  void up(int pointer, Offset at, {int time = 0}) => hands.up(
    PointerUpEvent(pointer: pointer, position: at, timeStamp: ms(time)),
  );

  /// Drags pointer [pointer] from [from] by [step] every 10 ms, [steps]
  /// times, starting at [time] ms. Returns the last position.
  Offset drag(
    int pointer,
    Offset from,
    Offset step,
    int steps, {
    int time = 0,
  }) {
    var at = from;
    for (var i = 1; i <= steps; i++) {
      at += step;
      move(pointer, at, time: time + 10 * i);
    }
    return at;
  }

  bool pinned(int i) => world.flags[i] & BallWorld.pinnedFlag != 0;

  Offset centre(int i) => Offset(world.x[i], world.y[i]);

  /// A ball with nothing on top of it: the highest of the pile.
  int topBall() {
    var best = 0;
    for (var i = 1; i < world.count; i++) {
      if (world.y[i] < world.y[best]) best = i;
    }
    return best;
  }

  const empty = Offset(200, 20);

  check('the world is settled and asleep before each test', () {
    expect(playground.isAwake, isFalse);
    expect(world.hitTest(empty.dx, empty.dy, minRadius: 22), -1);
  });

  group('grab and drag', () {
    check('a ball under the finger is held, keeping where it was grabbed', () {
      final ball = topBall();
      final grab = centre(ball) + const Offset(3, -4);
      down(1, grab);

      expect(pinned(ball), isTrue);
      expect(playground.isAwake, isTrue, reason: 'frames are needed');

      move(1, grab + const Offset(-60, -150), time: 16);
      run(0.1);
      expect(centre(ball).dx, closeTo(grab.dx - 3 - 60, 1e-6));
      expect(centre(ball).dy, closeTo(grab.dy + 4 - 150, 1e-6));
    });

    check('a finger next to a small ball still grabs it (44-point target)', () {
      final ball = topBall();
      final r = world.radius[ball];
      down(1, centre(ball) - Offset(0, r + 6));
      expect(pinned(ball), isTrue);
    });

    check('a mouse grabs only on the ball itself', () {
      final ball = topBall();
      final r = world.radius[ball];
      down(1, centre(ball) - Offset(0, r + 6), kind: PointerDeviceKind.mouse);
      expect(pinned(ball), isFalse);
    });

    check('a secondary mouse button does nothing', () {
      final ball = topBall();
      down(
        1,
        centre(ball),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      expect(pinned(ball), isFalse);
    });

    check('several fingers: one ball each, at the same time', () {
      final first = topBall();
      down(1, centre(first));
      final second = first == 0 ? 1 : 0;
      down(2, centre(second));

      expect(pinned(first), isTrue);
      expect(pinned(second), isTrue);
      move(1, const Offset(100, 100), time: 16);
      move(2, const Offset(300, 100), time: 16);
      run(0.1);
      expect(centre(first).dx, closeTo(100, 1));
      expect(centre(second).dx, closeTo(300, 1));
    });

    check('a second finger on a held ball does not take it', () {
      final ball = topBall();
      down(1, centre(ball));
      down(2, centre(ball));
      move(2, const Offset(50, 50), time: 16);
      run(0.1);
      expect(centre(ball).dx, isNot(closeTo(50, 1)));
    });
  });

  group('throw', () {
    check('let go while moving: it flies off with the gesture velocity', () {
      final ball = topBall();
      final start = centre(ball);
      down(1, start);
      // 10 px every 10 ms to the right: 1000 px/s.
      final end = drag(1, start, const Offset(10, 0), 10);
      up(1, end, time: 100);

      expect(pinned(ball), isFalse);
      expect(world.vx[ball], closeTo(1000, 50));
      expect(world.vy[ball].abs(), lessThan(50));
    });

    check('let go after stopping: it just drops', () {
      final ball = topBall();
      final start = centre(ball);
      down(1, start);
      final end = drag(1, start, const Offset(10, 0), 10);
      up(1, end, time: 400);
      expect(world.vx[ball], 0);
    });

    check('the throw is limited to 4000 px/s, direction kept', () {
      final ball = topBall();
      final start = centre(ball);
      down(1, start);
      // 60 px every 10 ms up-left: ~8500 px/s.
      final end = drag(1, start, const Offset(-36, -48), 5);
      up(1, end, time: 50);

      final speed = math.sqrt(
        world.vx[ball] * world.vx[ball] + world.vy[ball] * world.vy[ball],
      );
      expect(speed, closeTo(4000, 1e-6));
      expect(world.vx[ball] / world.vy[ball], closeTo(36 / 48, 0.05));
    });

    check('with reduced motion, to 800 px/s', () {
      playground.reducedMotion = true;
      final ball = topBall();
      final start = centre(ball);
      down(1, start);
      final end = drag(1, start, const Offset(0, -20), 5);
      up(1, end, time: 50);

      expect(world.vy[ball], closeTo(-800, 1e-6));
    });

    check('a cancelled pointer lets the ball go without a throw', () {
      final ball = topBall();
      final start = centre(ball);
      down(1, start);
      drag(1, start, const Offset(10, 0), 10);
      hands.cancel(const PointerCancelEvent(pointer: 1));
      expect(pinned(ball), isFalse);
      expect(world.vx[ball], 0);
    });
  });

  group('tap on empty space', () {
    /// Fastest upward speed of any ball right now.
    double fastestJump() {
      var best = 0.0;
      for (var i = 0; i < world.count; i++) {
        best = math.max(best, -world.vy[i]);
      }
      return best;
    }

    check('the balls on the floor jump, at 60 % of a full jump', () {
      down(1, empty);
      up(1, empty + const Offset(4, 3), time: 120);

      expect(playground.isAwake, isTrue);
      expect(fastestJump(), greaterThan(0.6 * 0.7 * world.jumpSpeed));
      expect(fastestJump(), lessThanOrEqualTo(0.6 * world.jumpSpeed + 1e-6));
    });

    check('a long press is not a tap', () {
      down(1, empty);
      up(1, empty, time: 300);
      expect(fastestJump(), lessThan(50), reason: 'only resting creep');
      expect(playground.isAwake, isFalse);
    });

    check('a swipe is not a tap', () {
      down(1, empty);
      move(1, empty + const Offset(15, 0), time: 50);
      up(1, empty + const Offset(15, 0), time: 100);
      expect(fastestJump(), lessThan(50), reason: 'only resting creep');
    });

    check('a tap on a ball only drops that ball', () {
      final ball = topBall();
      down(1, centre(ball));
      up(1, centre(ball), time: 80);
      expect(fastestJump(), lessThan(50), reason: 'only resting creep');
    });
  });

  check('a ball removed while held (smaller window) is forgotten', () {
    final ball = world.count - 1;
    down(1, centre(ball));
    expect(pinned(ball), isTrue);
    playground.resize(100, 100);
    expect(world.count, lessThanOrEqualTo(ball));
    move(1, const Offset(10, 10), time: 16);
    up(1, const Offset(10, 10), time: 32);
    playground.resize(400, 600);
    expect(pinned(ball), isFalse);
  });
}

/// A plain test run inside the widget binding: VelocityTracker reads its
/// (fake) sampling clock.
void check(String description, void Function() body) =>
    testWidgets(description, (_) async => body());
