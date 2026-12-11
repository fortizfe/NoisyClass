import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/kitten_art_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';

import '../../../helpers/contrast.dart';

/// The colours of the kitten (plan 009, HU-01), as in the approved sketch.
void main() {
  test('the colours of the approved sketch (2026-12-11)', () {
    expect(KittenArtColors.fur, const Color(0xFFFDBA74));
    expect(KittenArtColors.stripe, const Color(0xFFE0884A));
    expect(KittenArtColors.cream, const Color(0xFFFFF3E2));
    // Darker than the sketch's 5A3420: 3:1 on the clouds of the sleep
    // night.
    expect(KittenArtColors.outline, const Color(0xFF4B2A19));
    expect(KittenArtColors.eye, const Color(0xFF2A1A12));
    expect(KittenArtColors.eyeShine, const Color(0xFFFFFFFF));
    expect(KittenArtColors.blush, const Color(0xCCFF9AA8));
    expect(KittenArtColors.innerEar, const Color(0xFFFF9AA8));
    expect(KittenArtColors.nose, const Color(0xFFF27C8E));
    expect(KittenArtColors.mouth, const Color(0xFFB5485C));
    expect(KittenArtColors.yarn, const Color(0xFF7FB2F0));
    expect(KittenArtColors.yarnStrand, const Color(0xFF3F79C2));
    expect(KittenArtColors.tear, const Color(0xFF8FD3FF));
    expect(KittenArtColors.snore, const Color(0xFF8E8E93));
  });

  test('the stripes read on the fur, the shine on the eye', () {
    expect(
      contrast(KittenArtColors.outline, KittenArtColors.stripe),
      greaterThanOrEqualTo(3),
    );
    expect(
      contrast(KittenArtColors.eyeShine, KittenArtColors.eye),
      greaterThanOrEqualTo(3),
    );
  });

  test("the kitten's silhouette reads 3:1 on every colour of the fox's "
      'mountains (where it walks until HU-02), by day, in the sleep night '
      'of the light theme and by night (the outline or the fur)', () {
    for (final t in [0.0, FoxLandscapeColors.sleepNight, 1.0]) {
      final p = LandscapePalette.lerp(
        FoxLandscapeColors.day,
        FoxLandscapeColors.night,
        t,
      );
      for (final colour in [
        p.skyTop,
        p.skyBottom,
        p.orb,
        p.cloud,
        p.far,
        p.snow,
        p.mid,
        p.meadow,
        p.flower,
      ]) {
        expect(
          math.max(
            contrast(KittenArtColors.outline, colour),
            contrast(KittenArtColors.fur, colour),
          ),
          greaterThanOrEqualTo(3),
          reason: '$colour at $t',
        );
      }
    }
  });
}
