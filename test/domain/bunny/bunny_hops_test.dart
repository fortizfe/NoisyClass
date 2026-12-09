import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/bunny/bunny_hops.dart';

void main() {
  const hops = BunnyHops(hopSeconds: 0.4, restSeconds: 0.2);

  test('a hop in the air, then a rest on the floor, over and over', () {
    expect(hops.phase(0), 0);
    expect(hops.phase(0.2), closeTo(0.5, 1e-9));
    expect(hops.phase(0.39), closeTo(0.975, 1e-9));
    expect(hops.phase(0.45), isNull, reason: 'resting');
    expect(hops.phase(0.59), isNull, reason: 'resting');
    expect(hops.phase(0.7), closeTo(0.25, 1e-9), reason: 'the next hop');
  });

  test('it only moves in the air, and on average as fast as a steady '
      'walk', () {
    expect(hops.gait(0.1, 0.2), closeTo(1.5, 1e-9));
    expect(hops.gait(0.45, 0.55), 0);
    expect(hops.gait(0, 6), closeTo(1, 1e-9));
    // A long step that ends resting still moves it on.
    expect(hops.gait(0.1, 1.1), greaterThan(0));
    expect(hops.travelled(6), closeTo(6, 1e-9));
  });

  test('how high: 0 on the floor, 1 at the top of a hop', () {
    expect(hops.height(0), 0);
    expect(hops.height(0.2), closeTo(1, 1e-9));
    expect(hops.height(0.5), 0);
  });

  test('how far the rest is: null in the air, 0 to 1 on the floor', () {
    expect(hops.restPhase(0.2), isNull);
    expect(hops.restPhase(0.4), closeTo(0, 1e-9));
    expect(hops.restPhase(0.5), closeTo(0.5, 1e-9));
  });
}
