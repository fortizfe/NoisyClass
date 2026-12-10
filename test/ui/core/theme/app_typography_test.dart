import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';

/// The meter's number and the counters' number in the expanded strip
/// (plan 007 HU-02).
void main() {
  group('meterValueExpanded: 7 % of the window height, 56 to 96', () {
    for (final (height, size) in [
      (400.0, 56.0),
      (768.0, 56.0),
      (1080.0, 75.6),
      (1440.0, 96.0),
      (2160.0, 96.0),
    ]) {
      test('$height high → $size', () {
        final style = AppTypography.meterValueExpanded(height);
        expect(style.fontSize, closeTo(size, 1e-9));
        expect(
          style.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );
      });
    }
  });

  test('counterExpanded: 24/28, w700, tabular figures', () {
    final style = AppTypography.counterExpanded;
    expect(style.fontSize, 24);
    expect(style.height, closeTo(28 / 24, 1e-9));
    expect(style.fontWeight, FontWeight.w700);
    expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
  });
}
