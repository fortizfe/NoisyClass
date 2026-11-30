import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/physics/ball_count.dart';

void main() {
  group('mean radius', () {
    test('grows with the area between 14 and 30', () {
      expect(meanBallRadius(390, 600), 14);
      expect(meanBallRadius(1024, 1200), closeTo(24.63, 0.01));
      // √(1920·960)/45 = 30.17 → capped at 30.
      expect(meanBallRadius(1920, 960), 30);
      expect(meanBallRadius(4000, 3000), 30);
    });

    test('scales with the theme size factor', () {
      expect(meanBallRadius(390, 600, sizeFactor: 1.2), closeTo(16.8, 1e-9));
    });
  });

  group('maximum', () {
    test('matches the plan examples', () {
      expect(maxBallCount(390, 600), 147);
      expect(maxBallCount(1024, 1200), 250);
      expect(maxBallCount(1920, 960), 250);
    });

    test('never below 25 nor above 250', () {
      expect(maxBallCount(100, 100), minBallCount);
      expect(maxBallCount(0, 0), minBallCount);
      expect(maxBallCount(8000, 8000), maxBallCountCap);
      expect(minBallCount, 25);
      expect(maxBallCountCap, 250);
    });

    test('bigger balls fit fewer', () {
      expect(
        maxBallCount(390, 600, sizeFactor: 1.2),
        lessThan(maxBallCount(390, 600)),
      );
    });
  });

  group('automatic', () {
    test('is 60 % of the maximum', () {
      expect(autoBallCount(390, 600), 88);
      expect(autoBallCount(1024, 1200), 150);
      expect(autoBallCount(1920, 960), 150);
    });

    test('never below 25', () {
      expect(autoBallCount(100, 100), 25);
    });
  });

  group('effective count', () {
    test('automatic when there is no manual value', () {
      expect(effectiveBallCount(390, 600), 88);
    });

    test('a manual value within the maximum is kept', () {
      expect(effectiveBallCount(390, 600, manual: 120), 120);
      expect(effectiveBallCount(390, 600, manual: 25), 25);
    });

    test('a manual value over the screen maximum is cut to it', () {
      expect(effectiveBallCount(390, 600, manual: 250), 147);
    });

    test('a manual value under 25 becomes 25', () {
      expect(effectiveBallCount(390, 600, manual: 3), 25);
    });
  });
}
