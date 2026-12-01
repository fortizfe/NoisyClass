import 'dart:io' show pid;
import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/physics/ball_world.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/widgets/capsule_button.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';
import 'package:provider/provider.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/fakes/pcm.dart';

/// Frame timing of the play area with the maximum of balls (HU-02: 60 fps
/// in profile mode), then with five fingers dragging balls (HU-07). Off
/// unless asked for: it needs profile mode, a real window of at least
/// ~1280×800 and 40 s.
///
/// ```sh
/// NOISYCLASS_REPORT_DIR=build/perf flutter drive --profile -d macos \
///   --driver=test_driver/integration_test.dart \
///   --target=integration_test/playground_performance_test.dart \
///   --dart-define=NOISYCLASS_PERF=true
/// ```
/// (enlarge the window while it waits; the report goes to
/// `report.json` in that directory; the app prints its PID).
///
/// With `--dart-define=NOISYCLASS_PERF_ALERT=true` the alert of HU-03 is on
/// screen the whole time (worst case): steady loud noise, 0.5 s sustained
/// and no pause, so the blurred capsule never leaves and the balls jump and
/// shake every half second.
const bool _enabled = bool.fromEnvironment('NOISYCLASS_PERF');
const bool _withAlert = bool.fromEnvironment('NOISYCLASS_PERF_ALERT');

/// Unattended runs (no one to enlarge the window): lay the app out at
/// 1440×900 logical px, scaled into the window, with
/// `--dart-define=NOISYCLASS_PERF_VIEW=true`. Physics and painting work on
/// all 250 balls; the raster has the window's pixels.
const bool _forceView = bool.fromEnvironment('NOISYCLASS_PERF_VIEW');

const Duration _measured = Duration(seconds: 20);

/// HU-07: fingers dragging balls in circles while the noise goes on.
const Duration _dragged = Duration(seconds: 10);
const int _fingers = 5;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('250 balls bouncing: frame build and raster times', (
    tester,
  ) async {
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
    // ignore: avoid_print, tells the host which window to enlarge.
    print('NOISYCLASS_PID=$pid');
    if (_forceView) {
      tester.view.physicalSize =
          const Size(1440, 900) * tester.view.devicePixelRatio;
      addTearDown(tester.view.reset);
    }
    final microphone = FakeMicrophoneService();
    final settings = SettingsRepository(
      initial: _withAlert
          ? const AppSettings(
              ballCount: BallWorld.capacity,
              sustainSeconds: 0.5,
              cooldownSeconds: 0,
            )
          : const AppSettings(ballCount: BallWorld.capacity),
    );
    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: microphone,
        settings: settings,
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byType(CapsuleButton));
    await tester.pump(const Duration(milliseconds: 500));

    final playground = Provider.of<PlaygroundViewModel>(
      tester.element(find.byType(MainScreen)),
      listen: false,
    );
    final alert = Provider.of<AlertViewModel>(
      tester.element(find.byType(MainScreen)),
      listen: false,
    );
    // Waits for a window big enough for 250 balls.
    final waited = Stopwatch()..start();
    while (playground.world.count < BallWorld.capacity &&
        waited.elapsed < const Duration(seconds: 60)) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(playground.world.count, BallWorld.capacity);

    final timings = <FrameTiming>[];
    void collect(List<FrameTiming> frames) => timings.addAll(frames);
    SchedulerBinding.instance.addTimingsCallback(collect);

    // FrameTiming only: `watchPerformance` needs a socket to the VM
    // service, which the macOS sandbox blocks (no network.client).
    final clock = Stopwatch()..start();
    var chunk = 0;
    final alertsBefore = alert.alertSerial;
    while (clock.elapsed < _measured) {
      // Talking: a level going up and down between ~40 and ~100 (with the
      // alert: steadily loud, ~99).
      final rms = _withAlert
          ? 0.3
          : 0.02 + 0.28 * (0.5 + 0.5 * math.sin(chunk / 6));
      microphone.emit(loudPcm(rms: rms));
      chunk++;
      await tester.pump(const Duration(milliseconds: 100));
    }
    SchedulerBinding.instance.removeTimingsCallback(collect);

    // HU-07: several balls dragged at once (each finger grabs the ball
    // nearest to it and draws circles), with the noise still on.
    final dragTimings = <FrameTiming>[];
    void collectDrag(List<FrameTiming> frames) => dragTimings.addAll(frames);
    SchedulerBinding.instance.addTimingsCallback(collectDrag);
    final origin = tester.getTopLeft(find.byType(PlaygroundView));
    final world = playground.world;
    Offset circle(int finger, double t) {
      final centre = Offset(
        world.width * (finger + 1) / (_fingers + 1),
        world.height / 2,
      );
      final radius = math.min(world.width / (2 * _fingers + 2), 150);
      final angle = 2 * math.pi * t + finger;
      return origin +
          centre +
          Offset(math.cos(angle), math.sin(angle)) * radius.toDouble();
    }

    final gestures = <TestGesture>[];
    var grabbed = 0;
    for (var finger = 0; finger < _fingers; finger++) {
      final start = circle(finger, 0) - origin;
      final ball = world.hitTest(start.dx, start.dy, minRadius: 100000);
      final at = origin + Offset(world.x[ball], world.y[ball]);
      gestures.add(await tester.startGesture(at, pointer: 100 + finger));
      if (world.flags[ball] & BallWorld.pinnedFlag != 0) grabbed++;
    }
    final dragClock = Stopwatch()..start();
    while (dragClock.elapsed < _dragged) {
      final t = dragClock.elapsedMilliseconds / 1000;
      for (var finger = 0; finger < _fingers; finger++) {
        await gestures[finger].moveTo(circle(finger, t));
      }
      microphone.emit(loudPcm(rms: 0.15));
      await tester.pump(const Duration(milliseconds: 16));
    }
    for (final gesture in gestures) {
      await gesture.up();
    }
    SchedulerBinding.instance.removeTimingsCallback(collectDrag);

    final view = tester.view;
    binding.reportData = <String, dynamic>{};
    binding.reportData!['setup'] = {
      'balls': playground.world.count,
      'playAreaLogical': [playground.world.width, playground.world.height],
      'windowLogical': [
        view.physicalSize.width / view.devicePixelRatio,
        view.physicalSize.height / view.devicePixelRatio,
      ],
      'devicePixelRatio': view.devicePixelRatio,
      'seconds': _measured.inSeconds,
      'reducedMotion': playground.reducedMotion,
      'alertOnScreen': _withAlert,
      'alertsDuringMeasure': alert.alertSerial - alertsBefore,
      'viewScaledIntoWindow': _forceView,
    };
    binding.reportData!['percentiles_ms'] = _percentiles(timings);
    binding.reportData!['dragging'] = {
      'fingers': _fingers,
      'ballsGrabbed': grabbed,
      'seconds': _dragged.inSeconds,
      'percentiles_ms': _percentiles(dragTimings),
    };
  }, skip: !_enabled);
}

Map<String, Object> _percentiles(List<FrameTiming> timings) {
  double ms(Duration d) => d.inMicroseconds / 1000;
  List<double> sorted(Iterable<double> values) => values.toList()..sort();
  double at(List<double> values, double p) =>
      values[((values.length - 1) * p).round()];
  Map<String, double> summary(List<double> values) => {
    'p50': at(values, 0.5),
    'p90': at(values, 0.9),
    'p99': at(values, 0.99),
    'max': values.last,
  };

  final build = sorted(timings.map((t) => ms(t.buildDuration)));
  final raster = sorted(timings.map((t) => ms(t.rasterDuration)));
  final total = sorted(timings.map((t) => ms(t.totalSpan)));
  return {
    'frames': timings.length,
    'build': summary(build),
    'raster': summary(raster),
    'total': summary(total),
    'framesOver16.7ms': total.where((t) => t > 1000 / 60).length,
  };
}
