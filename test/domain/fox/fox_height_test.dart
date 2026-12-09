import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/fox/fox_height.dart';

/// Height of the fox from the "Fox size" setting (plan 002, HU-02).
void main() {
  // A fox twice as tall as wide that jumps up to 35 % of its height.
  double height(double width, double areaHeight, {double share = 0.3}) =>
      foxHeight(
        areaWidth: width,
        areaHeight: areaHeight,
        share: share,
        minHeight: 80,
        aspectRatio: 0.5,
        maxLift: 0.35,
      );

  test('the share of the area height', () {
    expect(height(800, 600), closeTo(180, 1e-9));
    expect(height(800, 600, share: 0.2), closeTo(120, 1e-9));
    expect(height(800, 600, share: 0.45), closeTo(270, 1e-9));
  });

  test('no maximum in pixels: a big board gets a big fox', () {
    expect(height(3840, 2000, share: 0.6), closeTo(1200, 1e-9));
  });

  test('never under the minimum', () {
    expect(height(390, 300, share: 0.2), 80);
  });

  test('never taller than fits with its highest jump', () {
    // 0.6 × 100 = 60 → minimum 80; 80 × 1.35 = 108 > 100: shrinks to fit.
    expect(height(800, 100, share: 0.6), closeTo(100 / 1.35, 1e-9));
  });

  test('never wider than the area', () {
    // 0.6 × 1000 = 600 high → 300 wide > 200: shrinks to 400 high.
    expect(height(200, 1000, share: 0.6), closeTo(400, 1e-9));
  });

  test('an empty area: no fox', () {
    expect(height(0, 0), 0);
  });
}
