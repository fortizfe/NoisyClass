import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/fox/landscape_layout.dart';

/// Where the mountain landscape of the fox (plan 002, HU-03) goes in a
/// play area of any shape.
void main() {
  // Phone portrait and landscape, laptop, board 16:9, short windows, the
  // smallest play area (160 px high) and a 4K full screen.
  const sizes = [
    (358.0, 520.0),
    (800.0, 300.0),
    (1232.0, 560.0),
    (1888.0, 900.0),
    (900.0, 160.0),
    (320.0, 160.0),
    (3792.0, 1800.0),
  ];

  test('wide areas use the wide scene, tall ones the tall scene', () {
    expect(LandscapeLayout.of(1232, 560).wide, isTrue);
    expect(LandscapeLayout.of(400, 400).wide, isTrue);
    expect(LandscapeLayout.of(358, 520).wide, isFalse);
  });

  for (final (w, h) in sizes) {
    group('${w.toInt()}×${h.toInt()}', () {
      final layout = LandscapeLayout.of(w, h);

      test('the scene fills the area without deforming: one scale, no gaps, '
          'standing on the bottom edge', () {
        final sceneW = layout.sceneWidth * layout.scale;
        final sceneH = layout.sceneHeight * layout.scale;
        expect(sceneW, greaterThanOrEqualTo(w - 1e-9));
        expect(sceneH, greaterThanOrEqualTo(h - 1e-9));
        // Centred across, anchored to the bottom (the meadow, where the
        // fox walks, is always in view).
        expect(layout.dx, closeTo((w - sceneW) / 2, 1e-9));
        expect(layout.dy + sceneH, closeTo(h, 1e-9));
      });

      test('the sun (or moon) is whole, glow included, in the top part', () {
        final reach = layout.sunRadius * LandscapeLayout.glowFactor;
        expect(layout.sunX - reach, greaterThanOrEqualTo(0));
        expect(layout.sunX + reach, lessThanOrEqualTo(w));
        expect(layout.sunY - reach, greaterThanOrEqualTo(0));
        expect(layout.sunY + reach, lessThanOrEqualTo(h * 0.6));
        expect(layout.sunRadius, greaterThan(0));
      });

      test('the sun stays on the right, away from where the fox starts', () {
        expect(layout.sunX, greaterThan(w / 2));
      });
    });
  }

  test('an empty area gives an empty layout, without failing', () {
    final layout = LandscapeLayout.of(0, 0);
    expect(layout.scale, 0);
    expect(layout.sunRadius, 0);
  });
}
