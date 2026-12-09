import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/elephant_art_colors.dart';
import 'package:noisyclass/ui/core/theme/elephant_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/meadow_palette.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/theme/savanna_palette.dart';

/// The savanna of the elephant (plan 004, HU-03): the approved sketch's
/// colours, and what can be read over them.
void main() {
  const day = ElephantLandscapeColors.day;
  const night = ElephantLandscapeColors.night;

  /// Everything the savanna paints.
  List<Color> ground(LandscapePalette p) => [
    p.skyTop,
    p.skyBottom,
    p.orb,
    p.cloud,
    p.far,
    p.mid,
    p.meadow,
    ..._details(p),
  ];

  test('the colours of the approved sketch (2026-12-09)', () {
    final d = day.details! as SavannaPalette;
    final n = night.details! as SavannaPalette;
    expect(day.far, const Color(0xFFEFD3B4));
    expect(day.mid, const Color(0xFFF2D98F));
    expect(day.meadow, const Color(0xFFE8C77A));
    expect(d.canopy, const Color(0xFF9CC47A));
    expect(d.water, const Color(0xFF8FD3FF));
    expect(night.far, const Color(0xFF463F78));
    expect(n.water, const Color(0xFF3F5F8F));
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

  test('lerp: the acacias and the water go to night with the rest', () {
    final d = day.details! as SavannaPalette;
    final n = night.details! as SavannaPalette;
    final half = LandscapePalette.lerp(day, night, 0.5).details!;
    expect(half, isA<SavannaPalette>());
    expect((half as SavannaPalette).water, Color.lerp(d.water, n.water, 0.5));
    expect(half.trunk, Color.lerp(d.trunk, n.trunk, 0.5));
  });

  test('details of two kinds never blend: each side keeps its own', () {
    const meadow = MeadowPalette(
      carrot: Color(0xFF000000),
      carrotLine: Color(0xFF000000),
      leaf: Color(0xFF000000),
      burrow: Color(0xFF000000),
      burrowRim: Color(0xFF000000),
      tuft: Color(0xFF000000),
      blossom: Color(0xFF000000),
    );
    final savanna = day.details!;
    expect(savanna.lerpTo(meadow, 0.4), same(savanna));
    expect(savanna.lerpTo(meadow, 0.6), same(meadow));
    expect(meadow.lerpTo(savanna, 0.4), same(meadow));
  });

  test('at night the moon is the brightest thing (it does not dazzle)', () {
    double lum(Color c) => c.computeLuminance();
    for (final color in ground(night)..remove(night.orb)) {
      expect(lum(color), lessThan(lum(night.orb)), reason: '$color');
    }
  });

  test("the elephant's silhouette reads 3:1 on every colour of the "
      'savanna, by day, in the sleep night of the light theme and by night '
      '(the outline or the skin)', () {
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
            _contrast(ElephantArtColors.outline, colour),
            _contrast(ElephantArtColors.skin, colour),
          ),
          greaterThanOrEqualTo(3),
          reason: '$colour at $t',
        );
      }
    }
  });

  // As over the other landscapes: only the alert message and the
  // microphone notices sit over it, all on glass.
  group('over the glass of the alert and the notices, over any part of '
      'the savanna: text 4.5:1, the red icon 3:1', () {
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
  final d = p.details! as SavannaPalette;
  return [
    d.trunk,
    d.canopy,
    d.canopyShade,
    d.bush,
    d.bushShade,
    d.tuft,
    d.shore,
    d.water,
    d.ripple,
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
