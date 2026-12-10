import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/ui/main/widgets/threshold_geometry.dart';

void main() {
  const bar = 300.0;

  group('markX (bar 300)', () {
    test('0 → 0, 50 → 150, 51 → 153, 100 → 300', () {
      expect(ThresholdGeometry.markX(threshold: 0, barWidth: bar), 0);
      expect(ThresholdGeometry.markX(threshold: 50, barWidth: bar), 150);
      expect(ThresholdGeometry.markX(threshold: 51, barWidth: bar), 153);
      expect(ThresholdGeometry.markX(threshold: 100, barWidth: bar), 300);
    });
  });

  group('textOnRight', () {
    test('keeps the previous side within 47–53, flips outside it', () {
      expect(
        ThresholdGeometry.textOnRight(threshold: 52, previous: true),
        true,
      );
      expect(
        ThresholdGeometry.textOnRight(threshold: 54, previous: true),
        false,
      );
      expect(
        ThresholdGeometry.textOnRight(threshold: 48, previous: false),
        false,
      );
      expect(
        ThresholdGeometry.textOnRight(threshold: 46, previous: false),
        true,
      );
    });

    test('with no previous side, ≤ 50 goes right', () {
      expect(ThresholdGeometry.textOnRight(threshold: 50), isTrue);
      expect(ThresholdGeometry.textOnRight(threshold: 51), isFalse);
      expect(ThresholdGeometry.textOnRight(threshold: 0), isTrue);
      expect(ThresholdGeometry.textOnRight(threshold: 100), isFalse);
    });

    test('dragging 30 → 70 and back flips once each way (54, then 46)', () {
      bool? side;
      final flips = <int>[];
      void step(int threshold) {
        final next = ThresholdGeometry.textOnRight(
          threshold: threshold,
          previous: side,
        );
        if (side != null && next != side) flips.add(threshold);
        side = next;
      }

      for (var t = 30; t <= 53; t++) {
        step(t);
      }
      expect(side, isTrue);
      step(54);
      expect(side, isFalse);
      for (var t = 55; t <= 70; t++) {
        step(t);
      }
      for (var t = 69; t >= 47; t--) {
        step(t);
      }
      expect(side, isFalse);
      step(46);
      expect(side, isTrue);
      expect(flips, [54, 46]);
    });
  });

  group('invariants for 0…100, several widths', () {
    for (final barWidth in [120.0, 300.0, 1024.0]) {
      test('bar $barWidth: the mark at N % and at least 47 % of the bar on '
          'the text side', () {
        for (var t = 0; t <= 100; t++) {
          final mark = ThresholdGeometry.markX(
            threshold: t,
            barWidth: barWidth,
          );
          expect(mark, closeTo(barWidth * t / 100, 1e-9));
          for (final previous in [null, true, false]) {
            final onRight = ThresholdGeometry.textOnRight(
              threshold: t,
              previous: previous,
            );
            expect(
              onRight ? barWidth - mark : mark,
              greaterThanOrEqualTo(barWidth * (50 - 3) / 100 - 1e-9),
              reason: 'threshold $t, previous $previous',
            );
          }
        }
      });
    }
  });

  group('valueAfterDrag', () {
    test('1 per bar %: +60 px on 300 → +20', () {
      expect(
        ThresholdGeometry.valueAfterDrag(start: 30, dx: 60, barWidth: bar),
        50,
      );
      expect(
        ThresholdGeometry.valueAfterDrag(start: 30, dx: -60, barWidth: bar),
        10,
      );
    });

    test('rounds to the nearest step', () {
      expect(
        ThresholdGeometry.valueAfterDrag(start: 30, dx: 4.4, barWidth: bar),
        31,
      );
      expect(
        ThresholdGeometry.valueAfterDrag(start: 30, dx: 4.6, barWidth: bar),
        32,
      );
    });

    test('stays within 0 and 100', () {
      expect(
        ThresholdGeometry.valueAfterDrag(start: 90, dx: 600, barWidth: bar),
        100,
      );
      expect(
        ThresholdGeometry.valueAfterDrag(start: 10, dx: -600, barWidth: bar),
        0,
      );
    });

    test('a bar 0 wide keeps the start', () {
      expect(
        ThresholdGeometry.valueAfterDrag(start: 42, dx: 50, barWidth: 0),
        42,
      );
    });
  });
}
