import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/models/acceleration_sample.dart';
import 'package:noisyclass/domain/physics/tilt_gravity.dart';

/// Standard gravity, m/s².
const double g = 9.81;

/// Feeds [tilt] one second of the same reading at 50 Hz (the filter
/// settles), starting at [from] seconds. Returns the last time.
double hold(
  TiltGravity tilt,
  double x,
  double y,
  double z, {
  required bool landscape,
  double from = 0,
}) {
  var t = from;
  for (var i = 0; i < 50; i++) {
    t += 0.02;
    tilt.add(
      AccelerationSample(x: x, y: y, z: z, seconds: t),
      landscape: landscape,
    );
  }
  return t;
}

/// Angle of the screen direction, in degrees: 0 right, 90 down.
double degrees(TiltGravity tilt) {
  final d = tilt.direction!;
  return math.atan2(d.y, d.x) * 180 / math.pi;
}

void main() {
  late TiltGravity tilt;

  setUp(() => tilt = TiltGravity());

  test('no reading yet: no direction (the theme keeps its gravity)', () {
    expect(tilt.direction, isNull);
  });

  // Readings follow sensors_plus (Android convention, also on iOS): the
  // reaction to gravity, so a phone held upright reads y = +g.
  group('the four interface rotations', () {
    test('portrait, upright: down; right side lowered: down-right', () {
      hold(tilt, 0, g, 0, landscape: false);
      expect(degrees(tilt), closeTo(90, 0.5));
      hold(
        tilt,
        -g * math.sin(math.pi / 6),
        g * math.cos(math.pi / 6),
        0,
        landscape: false,
        from: 1,
      );
      expect(degrees(tilt), closeTo(60, 0.5));
    });

    test('landscape, device turned left (its left edge down): down', () {
      hold(tilt, g, 0, 0, landscape: true);
      expect(degrees(tilt), closeTo(90, 0.5));
      // Lowering the screen's right side (the device's bottom edge).
      hold(
        tilt,
        g * math.cos(math.pi / 6),
        g * math.sin(math.pi / 6),
        0,
        landscape: true,
        from: 1,
      );
      expect(degrees(tilt), closeTo(60, 0.5));
    });

    test('portrait upside down: down; right side lowered: down-right', () {
      hold(tilt, 0, -g, 0, landscape: false);
      expect(degrees(tilt), closeTo(90, 0.5));
      hold(
        tilt,
        g * math.sin(math.pi / 6),
        -g * math.cos(math.pi / 6),
        0,
        landscape: false,
        from: 1,
      );
      expect(degrees(tilt), closeTo(60, 0.5));
    });

    test('landscape, device turned right (its right edge down): down', () {
      hold(tilt, -g, 0, 0, landscape: true);
      expect(degrees(tilt), closeTo(90, 0.5));
      // Lowering the screen's right side (the device's top edge).
      hold(
        tilt,
        -g * math.cos(math.pi / 6),
        -g * math.sin(math.pi / 6),
        0,
        landscape: true,
        from: 1,
      );
      expect(degrees(tilt), closeTo(60, 0.5));
    });
  });

  group('flat', () {
    test('lying on the table: no direction', () {
      hold(tilt, 0.3, -0.2, g, landscape: false);
      expect(tilt.direction, isNull);
    });

    test('less than 0.35 g in the screen plane: no direction', () {
      final s = math.sin(math.asin(0.33));
      hold(tilt, -g * s, 0, g * math.sqrt(1 - s * s), landscape: false);
      expect(tilt.direction, isNull);
    });

    test('0.35 g or more: the balls roll that way', () {
      const s = 0.37;
      hold(tilt, -g * s, 0, g * math.sqrt(1 - s * s), landscape: false);
      expect(degrees(tilt), closeTo(0, 0.5));
    });

    test('free fall (no reading at all): no direction', () {
      hold(tilt, 0, 0, 0, landscape: false);
      expect(tilt.direction, isNull);
    });
  });

  test('only the direction: a unit vector whatever the strength', () {
    hold(tilt, -3, 4, 0, landscape: false);
    final d = tilt.direction!;
    expect(d.x * d.x + d.y * d.y, closeTo(1, 1e-9));
    expect(d.x, closeTo(0.6, 1e-6));
    expect(d.y, closeTo(0.8, 1e-6));
  });

  group('smoothing (τ 0.15 s)', () {
    test('a sudden turn is followed gradually', () {
      final t = hold(tilt, 0, g, 0, landscape: false);
      tilt.add(
        AccelerationSample(x: -g, y: 0, z: 0, seconds: t + 0.02),
        landscape: false,
      );
      // One sample of 20 ms moves the filter by 1 − e^(−0.02/0.15) ≈ 12 %.
      expect(degrees(tilt), inExclusiveRange(80, 85));
      hold(tilt, -g, 0, 0, landscape: false, from: t + 0.02);
      expect(degrees(tilt), closeTo(0, 1));
    });

    test('tiny changes (under 2°) are ignored: nothing to redraw', () {
      final t = hold(tilt, 0, g, 0, landscape: false);
      final before = tilt.direction;
      final changed = tilt.add(
        AccelerationSample(x: -0.2, y: g, z: 0, seconds: t + 0.02),
        landscape: false,
      );
      expect(changed, isFalse);
      expect(tilt.direction, before);
    });

    test('add says when the direction changed', () {
      expect(
        tilt.add(
          const AccelerationSample(x: 0, y: g, z: 0, seconds: 0),
          landscape: false,
        ),
        isTrue,
      );
      expect(
        tilt.add(
          const AccelerationSample(x: 0, y: g, z: 0, seconds: 0.02),
          landscape: false,
        ),
        isFalse,
      );
    });
  });

  group('rotation is kept while the device is nearly flat', () {
    test('landscape: a weak, noisy x does not flip left and right', () {
      final t = hold(tilt, g, 0, 0, landscape: true);
      // Almost flat, x slightly negative: still the same rotation, so the
      // device's y tilt keeps rolling the balls to the right.
      hold(tilt, -0.2, 4, 9, landscape: true, from: t);
      expect(tilt.direction!.x, greaterThan(0.9));
    });

    test('a new orientation of the interface decides again', () {
      final t = hold(tilt, g, 0, 0, landscape: true);
      hold(tilt, 0, g, 0, landscape: false, from: t);
      expect(degrees(tilt), closeTo(90, 0.5));
    });
  });

  test('reset forgets the direction and the filter', () {
    final t = hold(tilt, -g, 0, 0, landscape: false);
    tilt
      ..reset()
      ..add(
        AccelerationSample(x: 0, y: g, z: 0, seconds: t + 0.02),
        landscape: false,
      );
    expect(degrees(tilt), closeTo(90, 0.5));
  });
}
