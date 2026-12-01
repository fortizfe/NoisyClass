import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/alert/sustained_threshold_detector.dart';

void main() {
  late SustainedThresholdDetector detector;

  setUp(() => detector = SustainedThresholdDetector());

  /// Feeds one sample every [step] s of [level] from [from] s to [to] s
  /// (both included) with threshold 60, 2 s sustained and 5 s pause unless
  /// given. Returns the instants (s) at which an alert fired.
  List<double> feed(
    double level, {
    required double from,
    required double to,
    double step = 0.1,
    int threshold = 60,
    double sustain = 2,
    double cooldown = 5,
  }) {
    final fired = <double>[];
    final samples = ((to - from) / step).round();
    for (var i = 0; i <= samples; i++) {
      final now = from + i * step;
      if (detector.update(
        level,
        now,
        threshold: threshold,
        sustainSeconds: sustain,
        cooldownSeconds: cooldown,
      )) {
        fired.add(now);
      }
    }
    return fired;
  }

  group('sustained', () {
    test('over 60 for less than 2 s in a row: no alert', () {
      expect(feed(80, from: 0, to: 1.9), isEmpty);
      expect(feed(30, from: 2, to: 3), isEmpty);
      expect(feed(80, from: 3.1, to: 5), isEmpty);
    });

    test('over 60 for 2 s in a row: one alert, exactly then', () {
      final fired = feed(80, from: 0, to: 2.05);
      expect(fired, hasLength(1));
      expect(fired.single, closeTo(2, 1e-9));
    });

    test('a single dip to the threshold starts the 2 s again', () {
      expect(feed(80, from: 0, to: 1.5), isEmpty);
      expect(feed(50, from: 1.6, to: 1.6), isEmpty);
      final fired = feed(80, from: 1.7, to: 4);
      expect(fired.single, closeTo(3.7, 1e-9));
    });

    test('equal to the threshold is not over it', () {
      expect(feed(60, from: 0, to: 10), isEmpty);
      expect(feed(61, from: 10.1, to: 20), isNotEmpty);
    });

    test('60.4 with threshold 60 shows "60": not over, no alert', () {
      expect(feed(60.4, from: 0, to: 10), isEmpty);
      // 60.5 shows "61": over.
      expect(feed(60.5, from: 10.1, to: 12.1), hasLength(1));
    });
  });

  group('pause between alerts', () {
    test('still over during the 5 s after an alert: no second alert', () {
      feed(80, from: 0, to: 2);
      expect(feed(80, from: 2.1, to: 6.9), isEmpty);
    });

    test('over the whole time: the next alert comes when the pause ends', () {
      // 2 s → alert; 2 s more are met inside the pause, which ends at 7 s.
      final fired = feed(80, from: 0, to: 12.05);
      expect(fired, hasLength(3));
      expect(fired[0], closeTo(2, 1e-9));
      expect(fired[1], closeTo(7, 1e-9));
      expect(fired[2], closeTo(12, 1e-9));
    });

    test('after the pause it needs 2 new seconds in a row', () {
      feed(80, from: 0, to: 2);
      feed(30, from: 2.1, to: 7.5);
      expect(feed(80, from: 7.6, to: 9.5), isEmpty);
      expect(feed(80, from: 9.6, to: 9.6).single, closeTo(9.6, 1e-9));
    });

    test('seconds over the threshold before the pause ends are kept', () {
      feed(80, from: 0, to: 2);
      feed(30, from: 2.1, to: 5.9);
      // Over from 6 s: 2 s are met at 8 s, after the pause (7 s).
      expect(feed(80, from: 6, to: 8.05).single, closeTo(8, 1e-9));
    });
  });

  group('configurable times', () {
    test('0.5 s sustained and no pause', () {
      final fired = feed(80, from: 0, to: 1.55, sustain: 0.5, cooldown: 0);
      expect(fired, hasLength(3));
      expect(fired[0], closeTo(0.5, 1e-9));
      // Each alert needs 0.5 s more over the threshold, counted from the last.
      expect(fired[1], closeTo(1.0, 1e-9));
      expect(fired[2], closeTo(1.5, 1e-9));
    });

    test('10 s sustained and 30 s pause', () {
      final fired = feed(80, from: 0, to: 50.05, sustain: 10, cooldown: 30);
      expect(fired, hasLength(2));
      expect(fired[0], closeTo(10, 1e-9));
      expect(fired[1], closeTo(40, 1e-9));
    });

    test('the threshold of each sample is the one used', () {
      expect(feed(50, from: 0, to: 2.05), isEmpty);
      expect(feed(50, from: 2.1, to: 4.15, threshold: 40), hasLength(1));
    });
  });

  group('reset', () {
    test('forgets the time over the threshold (microphone off, hidden)', () {
      feed(80, from: 0, to: 1.5);
      detector.reset();
      expect(feed(80, from: 1.6, to: 3.5), isEmpty);
      expect(feed(80, from: 3.6, to: 3.6), hasLength(1));
    });

    test('keeps the pause after an alert', () {
      feed(80, from: 0, to: 2);
      detector.reset();
      expect(feed(80, from: 2.1, to: 6.9), isEmpty);
      expect(feed(80, from: 7, to: 7).single, closeTo(7, 1e-9));
    });
  });

  group('suppress (the alert sound is playing)', () {
    test('nothing counts until the given instant', () {
      detector.suppress(3);
      expect(feed(80, from: 0, to: 4.9), isEmpty);
      expect(feed(80, from: 5, to: 5).single, closeTo(5, 1e-9));
    });

    test('a shorter suppression never cuts a longer one', () {
      detector
        ..suppress(3)
        ..suppress(1);
      expect(feed(80, from: 0, to: 4.9), isEmpty);
    });
  });
}
