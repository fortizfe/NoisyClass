import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/bunny_art_colors.dart';
import 'package:noisyclass/ui/core/theme/bunny_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/meadow_palette.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';

/// The carrot meadow of the bunny (plan 003, HU-02): the approved sketch's
/// colours, and what can be read over them.
void main() {
  const day = BunnyLandscapeColors.day;
  const night = BunnyLandscapeColors.night;
  final dayMeadow = day.details! as MeadowPalette;
  final nightMeadow = night.details! as MeadowPalette;

  /// Everything the meadow paints.
  List<Color> ground(LandscapePalette p) => [
    p.skyTop,
    p.skyBottom,
    p.orb,
    p.cloud,
    p.far,
    p.mid,
    p.meadow,
    p.flower,
    p.flowerCentre,
    ..._details(p),
  ];

  test('the colours of the approved sketch (2026-12-09)', () {
    expect(day.far, const Color(0xFFCBE9D2));
    expect(day.mid, const Color(0xFFA6DDA0));
    expect(day.meadow, const Color(0xFFC6EDA8));
    expect(day.flower, const Color(0xFFFFFFFF));
    expect(day.flowerCentre, const Color(0xFFFFD36B));
    expect(dayMeadow.carrot, const Color(0xFFFF9A3C));
    expect(dayMeadow.burrow, const Color(0xFF7A5544));
    expect(night.meadow, const Color(0xFF2E4F3F));
    expect(nightMeadow.burrowRim, const Color(0xFF66525C));
  });

  test('the same sky as the fox: sun, moon, clouds and stars', () {
    for (final (mine, fox) in [
      (day, FoxLandscapeColors.day),
      (night, FoxLandscapeColors.night),
    ]) {
      expect(mine.skyTop, fox.skyTop);
      expect(mine.skyBottom, fox.skyBottom);
      expect(mine.orb, fox.orb);
      expect(mine.glow, fox.glow);
      expect(mine.cloud, fox.cloud);
      expect(mine.stars, fox.stars);
    }
  });

  test('lerp: the carrots and the burrow go to night with the rest', () {
    expect(LandscapePalette.lerp(day, night, 0), day);
    expect(LandscapePalette.lerp(day, night, 1), night);
    final half =
        LandscapePalette.lerp(day, night, 0.5).details! as MeadowPalette;
    expect(half.carrot, Color.lerp(dayMeadow.carrot, nightMeadow.carrot, 0.5));
    expect(
      MeadowPalette.lerp(dayMeadow, nightMeadow, 0.5).leaf,
      Color.lerp(dayMeadow.leaf, nightMeadow.leaf, 0.5),
    );
  });

  test('the fox keeps its mountains: no meadow details there', () {
    expect(FoxLandscapeColors.day.details, isNull);
    expect(FoxLandscapeColors.night.details, isNull);
  });

  test('at night the moon is the brightest thing (it does not dazzle)', () {
    double lum(Color c) => c.computeLuminance();
    for (final color in ground(night)..remove(night.orb)) {
      expect(lum(color), lessThan(lum(night.orb)), reason: '$color');
    }
  });

  test("the bunny's silhouette reads 3:1 on every colour of the meadow, "
      'by day, in the sleep night of the light theme and by night (the '
      'outline or the fur)', () {
    for (final t in [0.0, FoxLandscapeColors.sleepNight, 1.0]) {
      final palette = LandscapePalette.lerp(day, night, t);
      for (final colour in [
        palette.skyTop,
        palette.skyBottom,
        palette.cloud,
        palette.far,
        palette.mid,
        palette.meadow,
        ..._details(palette),
      ]) {
        expect(
          math.max(
            _contrast(BunnyArtColors.outline, colour),
            _contrast(BunnyArtColors.fur, colour),
          ),
          greaterThanOrEqualTo(3),
          reason: '$colour at $t',
        );
      }
    }
  });

  // As over the mountains: only the alert message and the microphone
  // notices sit over the landscape, all on glass.
  group('over the glass of the alert and the notices, over any part of '
      'the meadow: text 4.5:1, the red icon 3:1', () {
    for (final (name, colors, palette) in [
      ('day', AppColors.light, day),
      ('night', AppColors.dark, night),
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

List<Color> _details(LandscapePalette p) {
  final d = p.details! as MeadowPalette;
  return [
    d.carrot,
    d.carrotLine,
    d.leaf,
    d.burrow,
    d.burrowRim,
    d.tuft,
    d.blossom,
  ];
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
