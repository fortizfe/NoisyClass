import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_art_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';

/// The mountain landscape of the fox (plan 002, HU-03): the approved
/// sketch's colours, and what can be read over them.
void main() {
  const day = FoxLandscapeColors.day;
  const night = FoxLandscapeColors.night;

  List<Color> ground(LandscapePalette p) => [
    p.skyTop,
    p.skyBottom,
    p.orb,
    p.cloud,
    p.far,
    p.snow,
    p.mid,
    p.meadow,
    p.flower,
  ];

  test('the colours of the approved sketch', () {
    expect(day.skyTop, const Color(0xFFBFE6FF));
    expect(day.skyBottom, const Color(0xFFFFF1DC));
    expect(day.orb, const Color(0xFFFFD36B));
    expect(day.far, const Color(0xFFCDBDF0));
    expect(day.mid, const Color(0xFFA9DCC6));
    expect(day.meadow, const Color(0xFFBDE7A2));
    expect(night.skyTop, const Color(0xFF18214A));
    expect(night.orb, const Color(0xFFFFF1C2));
    expect(night.meadow, const Color(0xFF2E4F3F));
  });

  test('lerp: 0 is day, 1 is night, halfway is in between', () {
    expect(LandscapePalette.lerp(day, night, 0), day);
    expect(LandscapePalette.lerp(day, night, 1), night);
    final half = LandscapePalette.lerp(day, night, 0.5);
    expect(half.skyTop, Color.lerp(day.skyTop, night.skyTop, 0.5));
    expect(half.stars, closeTo(0.5, 1e-9));
    expect(day.stars, 0);
    expect(night.stars, 1);
  });

  test('the fox stands out: the landscape is softer than its fur', () {
    double chroma(Color c) {
      final hsv = HSVColor.fromColor(c);
      return hsv.saturation * hsv.value;
    }

    for (final color in [day.far, day.mid, day.meadow]) {
      expect(
        chroma(color),
        lessThan(chroma(FoxArtColors.fur)),
        reason: '$color',
      );
    }
  });

  test('at night the moon is the brightest thing (it does not dazzle)', () {
    double lum(Color c) => c.computeLuminance();
    for (final color in ground(night)..remove(night.orb)) {
      expect(lum(color), lessThan(lum(night.orb)), reason: '$color');
    }
  });

  // Inside the play area only the alert message and the microphone
  // notices sit over the landscape, all on glass: their text needs 4.5:1,
  // the red microphone icon (the only use of `over` there) 3:1.
  group('over the glass of the alert and the notices, over any part of '
      'the landscape: text 4.5:1, the red icon 3:1', () {
    for (final (name, colors, palette) in [
      ('day', AppColors.light, day),
      ('night', AppColors.dark, night),
      // Plan 002, HU-04: the light theme turning to night while the fox
      // sleeps, and the night itself, with the light theme's glass.
      // Through the painter's own curve, every 5 % of the night.
      for (var i = 1; i <= 20; i++)
        (
          'light theme, asleep, night at ${i * 5} %',
          AppColors.light,
          LandscapePalette.lerp(
            day,
            night,
            MotionTokens.skyNightCurve.transform(i / 20) *
                FoxLandscapeColors.sleepNight,
          ),
        ),
    ]) {
      test(name, () {
        for (final behind in ground(palette)) {
          final glass = Color.alphaBlend(colors.glass, behind);
          for (final (ink, minimum) in [
            (colors.labelPrimary, 4.5),
            (colors.labelSecondary, 4.5),
            (colors.over, 3.0),
          ]) {
            expect(
              _contrast(Color.alphaBlend(ink, glass), glass),
              greaterThanOrEqualTo(minimum),
              reason: '$ink over glass over $behind',
            );
          }
        }
      });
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
