import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/data/repositories/tilt_repository.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_tilt_service.dart';

/// Standard gravity, m/s².
const double g = 9.81;

void main() {
  late FakeTiltService sensor;
  PlaygroundViewModel? created;
  var time = 0.0;

  // Created inside each test body: the lifecycle listener needs the
  // widget binding.
  PlaygroundViewModel playground() => created ??= PlaygroundViewModel(
    level: ValueNotifier<double>(0),
    settings: SettingsRepository(),
    random: math.Random(1),
    tilt: TiltRepository(service: sensor),
  )..resize(400, 600);

  setUp(() {
    sensor = FakeTiltService();
    created = null;
    time = 0;
  });

  tearDown(() => created?.dispose());

  /// Half a second of the same reading at 50 Hz (the filter settles).
  Future<void> hold(WidgetTester tester, double x, double y, double z) async {
    for (var i = 0; i < 25; i++) {
      time += 0.02;
      sensor.emit(x, y, z, seconds: time);
    }
    await tester.pump();
  }

  (double, double) gravity() =>
      (playground().world.gravityX, playground().world.gravityY);

  /// Puts the app in the background (or back with [visible]).
  void appHidden(WidgetTester tester, {bool visible = false}) {
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(
        visible ? AppLifecycleState.resumed : AppLifecycleState.hidden,
      );
  }

  testWidgets('web and desktop: the sensor is never opened', (tester) async {
    sensor.supported = false;
    playground().showTilt(landscape: false);
    expect(sensor.opens, 0);
    expect(gravity(), (0.0, 1.0));
  });

  testWidgets('the sensor waits for the play area to be shown', (tester) async {
    playground();
    expect(sensor.opens, 0);
    playground().showTilt(landscape: false);
    await tester.pump();
    expect(sensor.isListening, isTrue);
  });

  testWidgets('leaning the phone right makes the balls fall right', (
    tester,
  ) async {
    playground().showTilt(landscape: false);
    await tester.pump();
    _sleep(playground());

    await hold(tester, -g, 0, 0);

    expect(gravity().$1, closeTo(1, 1e-6));
    expect(gravity().$2, closeTo(0, 1e-6));
    expect(playground().isAwake, isTrue, reason: 'balls start rolling');
  });

  testWidgets('the real screen rotation wins: natural-landscape tablet', (
    tester,
  ) async {
    playground().showTilt(landscape: true);
    await tester.pump();
    expect(sensor.isListeningToRotation, isTrue);
    sensor.emitRotation(0);
    // Upright in its natural landscape: y up. Guessing from the window
    // would read x and roll the balls sideways.
    await hold(tester, 0, g, 0);
    expect(gravity().$1, closeTo(0, 1e-6));
    expect(gravity().$2, closeTo(1, 1e-6));
  });

  testWidgets('tilting off closes the rotation channel too', (tester) async {
    playground().showTilt(landscape: false);
    await tester.pump();
    playground().hideTilt();
    await tester.pump();
    expect(sensor.isListeningToRotation, isFalse);
  });

  testWidgets('landscape: the interface rotation is taken into account', (
    tester,
  ) async {
    playground().showTilt(landscape: true);
    await tester.pump();
    await hold(tester, g, 0, 0);
    expect(gravity().$1, closeTo(0, 1e-6));
    expect(gravity().$2, closeTo(1, 1e-6));
  });

  testWidgets('flat on the table: the theme gravity again', (tester) async {
    playground().showTilt(landscape: false);
    await tester.pump();
    await hold(tester, -g, 0, 0);
    await hold(tester, 0, 0, g);
    expect(gravity(), (0.0, 1.0));
  });

  testWidgets('reduced motion: tilting off and the theme gravity back', (
    tester,
  ) async {
    playground().showTilt(landscape: false);
    await tester.pump();
    await hold(tester, -g, 0, 0);

    playground().reducedMotion = true;
    await tester.pump();

    expect(sensor.isListening, isFalse);
    expect(gravity(), (0.0, 1.0));

    playground().reducedMotion = false;
    await tester.pump();
    expect(sensor.isListening, isTrue);
  });

  testWidgets('the app in the background closes the sensor', (tester) async {
    playground().showTilt(landscape: false);
    await tester.pump();

    appHidden(tester);
    await tester.pump();
    expect(sensor.isListening, isFalse);

    appHidden(tester, visible: true);
    await tester.pump();
    expect(sensor.isListening, isTrue);
  });

  testWidgets('the play area going away closes the sensor', (tester) async {
    playground().showTilt(landscape: false);
    await tester.pump();
    playground().hideTilt();
    await tester.pump();
    expect(sensor.isListening, isFalse);
  });

  testWidgets('no accelerometer: the theme gravity, no errors', (tester) async {
    playground().showTilt(landscape: false);
    await tester.pump();
    sensor.fail(PlatformException(code: 'NO_SENSOR'));
    await tester.pump();
    playground().showTilt(landscape: false);
    await tester.pump();

    expect(gravity(), (0.0, 1.0));
    expect(sensor.opens, 1, reason: 'not reopened on every frame');
  });

  testWidgets('dispose closes the sensor', (tester) async {
    playground().showTilt(landscape: false);
    await tester.pump();
    playground().dispose();
    created = null;
    await tester.pump();
    expect(sensor.isListening, isFalse);
  });
}

/// Lets the balls settle until the view model stops asking for frames.
void _sleep(PlaygroundViewModel playground) {
  for (var i = 0; i < 600 && playground.isAwake; i++) {
    playground.advance(1 / 60);
  }
  expect(playground.isAwake, isFalse);
}
