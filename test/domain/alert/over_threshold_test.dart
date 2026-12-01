import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/alert/over_threshold.dart';

void main() {
  test('the level is shown as a whole number', () {
    expect(shownLevel(60.4), 60);
    expect(shownLevel(60.5), 61);
    expect(shownLevel(0), 0);
    expect(shownLevel(99.6), 100);
  });

  test('over the threshold means the number shown is above it', () {
    // What the group sees decides: "60" is not over a threshold of 60.
    expect(isOverThreshold(60.4, 60), isFalse);
    expect(isOverThreshold(60, 60), isFalse);
    expect(isOverThreshold(60.5, 60), isTrue);
    expect(isOverThreshold(100, 99), isTrue);
    expect(isOverThreshold(0, 0), isFalse);
  });
}
