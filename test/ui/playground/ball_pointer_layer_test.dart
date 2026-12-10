import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/tilt_repository.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/domain/physics/ball_world.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/ball_pointer_layer.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../fakes/fake_tilt_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeMicrophoneService microphone;
  late FakeTiltService sensor;
  ListeningViewModel? listeningCreated;
  PlaygroundViewModel? playgroundCreated;

  // Created inside the test body: their streams live in its fake-async zone.
  ListeningViewModel listening() =>
      listeningCreated ??= listeningViewModel(microphone);
  PlaygroundViewModel playground() => playgroundCreated ??= PlaygroundViewModel(
    level: listening().level,
    settings: ballSettingsRepository(),
    random: math.Random(1),
    tilt: TiltRepository(service: sensor),
  );
  BallWorld world() => playground().world;

  setUp(() {
    microphone = FakeMicrophoneService();
    sensor = FakeTiltService();
    listeningCreated = null;
    playgroundCreated = null;
  });

  tearDown(() {
    playgroundCreated?.dispose();
    listeningCreated?.dispose();
  });

  /// The main screen with the balls settled on the floor.
  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    double textScale = 1,
    bool disableAnimations = false,
  }) async {
    await listening().start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening(),
      playground: playground(),
      size: size,
      textScale: textScale,
      disableAnimations: disableAnimations,
    );
    for (var i = 0; i < 600 && playground().isAwake; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Offset areaOrigin(WidgetTester tester) =>
      tester.getTopLeft(find.byType(PlaygroundView));

  /// Where ball [i] is on screen.
  Offset onScreen(WidgetTester tester, int i) =>
      areaOrigin(tester) + Offset(world().x[i], world().y[i]);

  /// The highest ball of the pile (nothing on top of it).
  int topBall({int? except}) {
    var best = -1;
    for (var i = 0; i < world().count; i++) {
      if (i == except) continue;
      if (best < 0 || world().y[i] < world().y[best]) best = i;
    }
    return best;
  }

  bool pinned(int i) => world().flags[i] & BallWorld.pinnedFlag != 0;

  double fastestJump() {
    var best = 0.0;
    for (var i = 0; i < world().count; i++) {
      best = math.max(best, -world().vy[i]);
    }
    return best;
  }

  testWidgets('the layer covers the whole play area', (tester) async {
    await pumpMain(tester);
    expect(
      tester.getRect(find.byType(BallPointerLayer)),
      tester.getRect(find.byType(PlaygroundView)),
    );
  });

  testWidgets('drag a ball: it follows the finger; let go: it flies on', (
    tester,
  ) async {
    await pumpMain(tester);
    final ball = topBall();
    final start = onScreen(tester, ball);
    final gesture = await tester.startGesture(start);
    expect(pinned(ball), isTrue);

    // The top ball may lie against either side wall: drag it towards the
    // middle, 10 px every 10 ms up and across (~1400 px/s).
    final across = start.dx < areaOrigin(tester).dx + world().width / 2
        ? 10.0
        : -10.0;
    for (var t = 10; t <= 100; t += 10) {
      await gesture.moveBy(
        Offset(across, -10),
        timeStamp: Duration(milliseconds: t),
      );
      await tester.pump(const Duration(milliseconds: 10));
    }
    final held = onScreen(tester, ball);
    expect(held.dx, closeTo(start.dx + 10 * across, 1));
    expect(held.dy, closeTo(start.dy - 100, 1));

    await gesture.up(timeStamp: const Duration(milliseconds: 100));
    expect(pinned(ball), isFalse);
    expect(world().vx[ball], closeTo(100 * across, 100));
    expect(world().vy[ball], closeTo(-1000, 100));

    await tester.pump(const Duration(milliseconds: 16));
    expect((onScreen(tester, ball).dx - held.dx) * across, greaterThan(0));
  });

  testWidgets('a held ball takes the drag: the page does not scroll under '
      'it (large text in a short window); empty space still scrolls', (
    tester,
  ) async {
    // Short enough that the two-floor strip (plan 007 HU-02) still pushes
    // the balls below the fold.
    await pumpMain(tester, size: const Size(932, 360), textScale: 2);
    final page = find.byType(Scrollable).first;
    await tester.drag(page, const Offset(0, -2000));
    await tester.pumpAndSettle(const Duration(milliseconds: 16));
    final position = tester.state<ScrollableState>(page).position;
    final scrolled = position.pixels;
    expect(scrolled, greaterThan(0), reason: 'the page can scroll');

    final ball = topBall();
    final start = onScreen(tester, ball);
    final gesture = await tester.startGesture(start);
    for (var t = 10; t <= 100; t += 10) {
      await gesture.moveBy(
        const Offset(0, 10),
        timeStamp: Duration(milliseconds: t),
      );
      await tester.pump(const Duration(milliseconds: 10));
    }
    // The finger moved down (towards the top of the page): the ball, held,
    // follows it into the pile; the page stays where it was.
    expect(position.pixels, scrolled);
    expect(pinned(ball), isTrue);
    expect(onScreen(tester, ball).dy, greaterThan(start.dy));
    await gesture.up(timeStamp: const Duration(milliseconds: 100));
    await tester.pump();

    // Above the balls: the page scrolls back.
    await tester.dragFrom(
      areaOrigin(tester) + const Offset(10, 10),
      const Offset(0, 200),
    );
    await tester.pump();
    expect(position.pixels, lessThan(scrolled));
  });

  testWidgets('two fingers drag two balls at once', (tester) async {
    await pumpMain(tester);
    final first = topBall();
    final second = topBall(except: first);
    final a = await tester.startGesture(onScreen(tester, first), pointer: 1);
    final b = await tester.startGesture(onScreen(tester, second), pointer: 2);

    expect(pinned(first) && pinned(second), isTrue);
    await a.moveTo(areaOrigin(tester) + const Offset(80, 120));
    await b.moveTo(areaOrigin(tester) + const Offset(300, 120));
    await tester.pump(const Duration(milliseconds: 16));

    expect(world().x[first], closeTo(80, 2));
    expect(world().x[second], closeTo(300, 2));
    await a.up();
    await b.up();
  });

  testWidgets('a tap on empty space makes the balls on the floor jump', (
    tester,
  ) async {
    await pumpMain(tester);
    await tester.tapAt(areaOrigin(tester) + const Offset(195, 20));
    expect(fastestJump(), greaterThan(100));
    expect(playground().isAwake, isTrue);
  });

  testWidgets('a tap on a control goes to the control, never to the balls', (
    tester,
  ) async {
    await pumpMain(tester);
    expect(listening().status, ListeningStatus.listening);

    await tester.tap(find.bySemanticsLabel('Turn microphone off'));
    await tester.pump();

    expect(listening().status, ListeningStatus.micOff);
    expect(fastestJump(), lessThan(50), reason: 'nothing jumped');
    for (var i = 0; i < world().count; i++) {
      expect(pinned(i), isFalse);
    }
  });

  testWidgets('the meter keeps working while a ball is held', (tester) async {
    await pumpMain(tester);
    final gesture = await tester.startGesture(onScreen(tester, topBall()));

    for (var i = 0; i < 5; i++) {
      microphone.emit(loudPcm());
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final level = listening().level.value.round();
    expect(level, greaterThan(0));
    expect(find.text('$level'), findsOneWidget);
    await gesture.up();
  });

  testWidgets('a mouse can drag and throw too', (tester) async {
    await pumpMain(tester, size: expandedSize);
    final ball = topBall();
    final gesture = await tester.startGesture(
      onScreen(tester, ball),
      kind: PointerDeviceKind.mouse,
    );
    expect(pinned(ball), isTrue);
    await gesture.up();
    expect(pinned(ball), isFalse);
  });

  group('tilt', () {
    testWidgets('on screen and without reduced motion: the sensor is read', (
      tester,
    ) async {
      await pumpMain(tester);
      expect(sensor.isListening, isTrue);
    });

    testWidgets('reduced motion: no tilt', (tester) async {
      await pumpMain(tester, disableAnimations: true);
      expect(sensor.isListening, isFalse);
    });

    testWidgets('the play area going away closes the sensor', (tester) async {
      await pumpMain(tester);
      await tester.pumpWidget(const SizedBox());
      expect(sensor.isListening, isFalse);
    });

    testWidgets('landscape window: the rotation is taken into account', (
      tester,
    ) async {
      await pumpMain(tester, size: const Size(844, 390));
      for (var i = 1; i <= 25; i++) {
        sensor.emit(9.81, 0, 0, seconds: i * 0.02);
      }
      await tester.pump();
      expect(world().gravityX, closeTo(0, 1e-6));
      expect(world().gravityY, closeTo(1, 1e-6));
    });
  });
}
