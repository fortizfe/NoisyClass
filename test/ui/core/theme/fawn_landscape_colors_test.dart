import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/fawn_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/theme/snowy_forest_palette.dart';

import '../../../../tool/pets/fawn/fawn_sheet_colors.dart';
import '../../../helpers/contrast.dart';

/// The snowy Christmas forest of the fawn (plan 019, HU-02): the approved
/// sketch's colours, and what can be read over them.
void main() {
  const day = FawnLandscapeColors.day;
  const night = FawnLandscapeColors.night;

  /// Everything the forest paints, its falling snow included (`snow`).
  List<Color> ground(LandscapePalette p) => [
    p.skyTop,
    p.skyBottom,
    p.orb,
    p.cloud,
    p.far,
    p.snow,
    p.mid,
    p.meadow,
    ..._details(p),
  ];

  test('the colours of the approved sketch (2026-12-16)', () {
    final d = day.details! as SnowyForestPalette;
    final n = night.details! as SnowyForestPalette;
    for (final (actual, expected) in [
      (day.far, 0xFF9CC3B4),
      (day.snow, 0xFFFFFFFF),
      (day.mid, 0xFF5E9C80),
      (day.meadow, 0xFFF4F8FC),
      (d.snowShade, 0xFFD6E3F0),
      (d.trunk, 0xFF8A5A3B),
      (d.christmasTree, 0xFF2F8A57),
      (d.ornament, 0xFFD9473F),
      (d.star, 0xFFF2C14E),
      (d.lights, 0xFFE8D9B0),
      (d.glow, 0x00FFD680),
      (d.giftA, 0xFFD9473F),
      (d.giftB, 0xFF4F86C6),
      (d.ribbon, 0xFFF2C14E),
      (d.wood, 0xFFB5774A),
      (d.woodDark, 0xFF7A4A2E),
      (d.window, 0xFFCFE6F5),
      (night.far, 0xFF3E4C78),
      (night.snow, 0xFFB4BEDF),
      (night.mid, 0xFF2C4A5A),
      (night.meadow, 0xFF6B7AA3),
      (n.snowShade, 0xFF4A5880),
      (n.trunk, 0xFF4A3448),
      (n.christmasTree, 0xFF1F4F4A),
      (n.ornament, 0xFF8E3A4A),
      (n.star, 0xFFFFD66B),
      (n.lights, 0xFFFFD27A),
      (n.glow, 0x59FFD680),
      (n.giftA, 0xFF7E3A52),
      (n.giftB, 0xFF354E7E),
      (n.ribbon, 0xFFB89A5A),
      (n.wood, 0xFF5C4057),
      (n.woodDark, 0xFF4A3850),
      (n.window, 0xFFFFD27A),
    ]) {
      expect(actual, Color(expected));
    }
  });

  test('by day the lights are off and nothing glows; by night the tree, '
      'its star and the window glow warm', () {
    final d = day.details! as SnowyForestPalette;
    final n = night.details! as SnowyForestPalette;
    expect(d.glow.a, 0);
    expect(n.glow.a, greaterThan(0));
    for (final lit in [n.lights, n.window, n.star]) {
      // Warm: more red than blue.
      expect(lit.r, greaterThan(lit.b), reason: '$lit');
    }
  });

  test('no flowers in the snow: the ground in its own colour', () {
    for (final p in [day, night]) {
      expect(p.flower, p.meadow);
      expect(p.flowerCentre, p.meadow);
    }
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

  test('lerp: the tree, the gifts and the cabin go to night with the '
      'rest', () {
    final d = day.details! as SnowyForestPalette;
    final n = night.details! as SnowyForestPalette;
    final half = LandscapePalette.lerp(day, night, 0.5).details!;
    expect(half, isA<SnowyForestPalette>());
    half as SnowyForestPalette;
    final (a, b, h) = (_all(d), _all(n), _all(half));
    for (var i = 0; i < a.length; i++) {
      expect(h[i], Color.lerp(a[i], b[i], 0.5));
    }
    expect(d.lerpTo(n, 0), same(d));
    expect(d.lerpTo(n, 1), same(n));
  });

  test('at night the moon is the brightest thing (it does not dazzle)', () {
    double lum(Color c) => c.computeLuminance();
    for (final color in ground(night)..remove(night.orb)) {
      expect(lum(color), lessThan(lum(night.orb)), reason: '$color');
    }
  });

  // The fawn's outline and body together cover every luminance: its
  // silhouette reads 3:1 all through the fade, not only where the scene
  // rests.
  test("the fawn's silhouette reads 3:1 on every colour of the forest and "
      'its snow, all through the fade from day to night (the outline or '
      'the body)', () {
    for (var i = 0; i <= 100; i++) {
      final palette = LandscapePalette.lerp(day, night, i / 100);
      for (final colour in ground(palette)) {
        expect(
          math.max(
            contrast(FawnSheetColors.outline, colour),
            contrast(FawnSheetColors.body, colour),
          ),
          greaterThanOrEqualTo(3),
          reason: '$colour at ${i / 100}',
        );
      }
    }
  });

  // As over the other landscapes: only the alert message, the microphone
  // notices and the settings panel sit over it, all on glass.
  group('over the glass of the alert and the notices, over any part of '
      'the forest: text 4.5:1, the red icon 3:1', () {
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
              contrast(Color.alphaBlend(ink, glass), glass),
              greaterThanOrEqualTo(minimum),
              reason: '$ink over glass over $behind',
            );
          }
        }
      });
    }
  });
}

List<Color> _details(LandscapePalette p) =>
    _all(p.details! as SnowyForestPalette);

List<Color> _all(SnowyForestPalette d) => [
  d.snowShade,
  d.trunk,
  d.christmasTree,
  d.ornament,
  d.star,
  d.lights,
  d.glow,
  d.giftA,
  d.giftB,
  d.ribbon,
  d.wood,
  d.woodDark,
  d.window,
];
