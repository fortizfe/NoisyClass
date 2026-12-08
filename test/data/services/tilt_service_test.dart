import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/services/tilt_service.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  group('isSupported: only the Android and iOS apps tilt', () {
    for (final platform in TargetPlatform.values) {
      final expected =
          platform == TargetPlatform.android || platform == TargetPlatform.iOS;
      test('${platform.name}: $expected', () {
        debugDefaultTargetPlatformOverride = platform;
        expect(TiltService().isSupported, expected);
      });
    }
  });

  test('screenRotations: quarter turns 0–3 from the platform channel', () {
    final service = TiltService(
      rotationEvents: () => Stream<Object?>.fromIterable([0, 1, 7, 'x', 2, 3]),
    );
    expect(service.screenRotations(), emitsInOrder([0, 1, 2, 3, emitsDone]));
  });

  test('samples: each accelerometer event in m/s² with its time', () async {
    final service = TiltService(
      events: () => Stream.fromIterable([
        AccelerometerEvent(0.5, 9.8, -0.25, DateTime.utc(2026, 1, 1, 0, 0, 1)),
        AccelerometerEvent(-1, 2, 3, DateTime.utc(2026, 1, 1, 0, 0, 1, 20)),
      ]),
    );

    final samples = await service.samples().toList();

    expect(samples, hasLength(2));
    expect((samples[0].x, samples[0].y, samples[0].z), (0.5, 9.8, -0.25));
    expect((samples[1].x, samples[1].y, samples[1].z), (-1.0, 2.0, 3.0));
    expect(samples[1].seconds - samples[0].seconds, closeTo(0.02, 1e-6));
  });
}
