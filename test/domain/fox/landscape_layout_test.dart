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

      test('the scene fills the area without deforming: one scale, its '
          'whole height (peaks and snow included), no gaps', () {
        final tile = layout.sceneWidth * layout.scale;
        expect(layout.sceneHeight * layout.scale, closeTo(h, 1e-9));
        // Side by side copies cover the width, centred: wide areas repeat
        // the mountains, narrow ones cut only the sides.
        expect(layout.dx, lessThanOrEqualTo(0));
        expect(layout.dx + layout.tiles * tile, greaterThanOrEqualTo(w - 1e-9));
        expect(layout.dx + layout.tiles * tile / 2, closeTo(w / 2, 1e-9));
        expect(layout.tiles, greaterThanOrEqualTo(1));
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

  test('a very wide area repeats the scene instead of cutting the '
      'mountains (PR #15 review)', () {
    expect(LandscapeLayout.of(900, 160).tiles, greaterThan(1));
    expect(LandscapeLayout.of(1232, 560).tiles, greaterThan(1));
    expect(LandscapeLayout.of(400, 400).tiles, 1);
  });
}
