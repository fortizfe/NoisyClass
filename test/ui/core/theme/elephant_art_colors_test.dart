import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/elephant_art_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';

/// The colours of the elephant (plan 004, HU-02): the approved sketch, and
/// its silhouette over the landscape it walks on (the fox's mountains
/// until its savanna, HU-03).
void main() {
  test('the colours of the approved sketch (2026-12-09)', () {
    expect(ElephantArtColors.skin, const Color(0xFFCCD8EA));
    expect(ElephantArtColors.earInner, const Color(0xFFFFC2D1));
    expect(ElephantArtColors.belly, const Color(0xFFDDE6F3));
    // Darker than the sketch's 5B6A84: 3:1 on the clouds at dusk.
    expect(ElephantArtColors.outline, const Color(0xFF2F3A52));
  });

  test('its silhouette reads 3:1 on every colour of the landscape, by day, '
      'in the sleep night of the light theme and by night (the outline or '
      'the skin)', () {
    for (final t in [0.0, FoxLandscapeColors.sleepNight, 1.0]) {
      final palette = LandscapePalette.lerp(
        FoxLandscapeColors.day,
        FoxLandscapeColors.night,
        t,
      );
      for (final colour in [
        palette.skyTop,
        palette.skyBottom,
        palette.cloud,
        palette.far,
        palette.snow,
        palette.mid,
        palette.meadow,
      ]) {
        expect(
          math.max(
            _contrast(ElephantArtColors.outline, colour),
            _contrast(ElephantArtColors.skin, colour),
          ),
          greaterThanOrEqualTo(3),
          reason: '$colour at $t',
        );
      }
    }
  });
}

/// WCAG 2.x contrast ratio, computed here (not with the app's code).
double _contrast(Color a, Color b) {
  double channel(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  double luminance(Color c) =>
      0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
  final la = luminance(a);
  final lb = luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}
