import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/stars/star_progress.dart';

/// Stars earned by calm time (plan 005, HU-01).
void main() {
  late StarProgress stars;

  setUp(() => stars = StarProgress());

  /// One sample every [step] s from [from] s to [to] s (both included),
  /// with a [interval] s interval. Returns the stars earned.
  int feed({
    required double from,
    required double to,
    double step = 0.1,
    double interval = 10,
  }) {
    var earned = 0;
    final samples = ((to - from) / step).round();
    for (var i = 0; i <= samples; i++) {
      earned += stars.tick(from + i * step, intervalSeconds: interval);
    }
    return earned;
  }

  test('starts at 0 stars and no progress', () {
    expect(stars.stars, 0);
    expect(stars.elapsedSeconds, 0);
    expect(stars.fraction(10), 0);
  });

  test('the default interval is 5 minutes', () {
    expect(StarProgress.defaultIntervalSeconds, 300);
  });

  test('a star for each full interval of samples, progress back to 0', () {
    expect(feed(from: 0, to: 9.9), 0);
    expect(stars.fraction(10), closeTo(0.99, 1e-9));
    expect(feed(from: 10, to: 10), 1);
    expect(stars.stars, 1);
    expect(stars.elapsedSeconds, closeTo(0, 1e-9));
    expect(feed(from: 10.1, to: 30), 2);
    expect(stars.stars, 3);
  });

  test('the first sample only starts the clock', () {
    expect(stars.tick(100, intervalSeconds: 10), 0);
    expect(stars.elapsedSeconds, 0);
  });

  test('a gap between samples counts at most maxStepSeconds', () {
    feed(from: 0, to: 5);
    // The app was hidden for a minute: no stars all at once.
    expect(stars.tick(65, intervalSeconds: 10), 0);
    expect(
      stars.elapsedSeconds,
      closeTo(5 + StarProgress.maxStepSeconds, 1e-9),
    );
  });

  test('a clock that goes back adds nothing', () {
    feed(from: 0, to: 5);
    stars.tick(3, intervalSeconds: 10);
    expect(stars.elapsedSeconds, closeTo(5, 1e-9));
  });

  test('pause: the progress stays and the time away does not count', () {
    feed(from: 0, to: 6);
    stars.pause();
    expect(stars.elapsedSeconds, closeTo(6, 1e-9));
    // Listening again 0.5 s later: the first sample only restarts the clock.
    expect(feed(from: 6.5, to: 10.4), 0);
    expect(stars.elapsedSeconds, closeTo(9.9, 1e-9));
    expect(feed(from: 10.5, to: 10.5), 1);
  });

  test('breakCalm: the progress back to 0, the stars stay', () {
    feed(from: 0, to: 25);
    expect(stars.stars, 2);
    stars.breakCalm();
    expect(stars.stars, 2);
    expect(stars.elapsedSeconds, 0);
    // The clock goes on: the next sample counts from the last one.
    expect(feed(from: 25.1, to: 34.9), 0);
    expect(feed(from: 35, to: 35), 1);
  });

  test('reset: stars and progress back to 0', () {
    feed(from: 0, to: 25);
    stars.reset();
    expect(stars.stars, 0);
    expect(stars.elapsedSeconds, 0);
    expect(feed(from: 25.1, to: 35.1), 1);
  });

  test('fraction is clamped to 0–1; a shorter interval earns one star, '
      'not several', () {
    feed(from: 0, to: 8);
    expect(stars.fraction(4), 1);
    expect(stars.tick(8.1, intervalSeconds: 4), 1);
    expect(stars.stars, 1);
    expect(stars.elapsedSeconds, 0);
  });
}
