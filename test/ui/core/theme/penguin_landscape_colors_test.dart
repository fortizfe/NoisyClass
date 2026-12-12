import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/ice_floe_palette.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/theme/penguin_landscape_colors.dart';

import '../../../../tool/pets/penguin/penguin_sheet_colors.dart';
import '../../../helpers/contrast.dart';

/// The polar ice floe of the penguin (plan 010, HU-04): the approved
/// sketch's colours, and what can be read over them.
void main() {
  const day = PenguinLandscapeColors.day;
  const night = PenguinLandscapeColors.night;

  /// Everything the ice floe paints.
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

  test('the colours of the approved sketch (2026-12-12)', () {
    final d = day.details! as IceFloePalette;
    final n = night.details! as IceFloePalette;
    for (final (actual, expected) in [
      (day.far, 0xFFD7DEF3),
      (day.snow, 0xFFFFFFFF),
      (day.mid, 0xFFA9C0E4),
      (day.meadow, 0xFFEEF4FB),
      (d.sea, 0xFF8CC0E6),
      (d.glint, 0xFFDDF0FC),
      (d.icebergShade, 0xFFC4D8EF),
      (d.iceEdge, 0xFFCADDF1),
      (night.far, 0xFF41427A),
      (night.snow, 0xFFA9B3D6),
      (night.mid, 0xFF2B3866),
      (night.meadow, 0xFF56658F),
      (n.sea, 0xFF1B2C55),
      (n.glint, 0xFF4A6596),
      (n.icebergShade, 0xFF6E7BA6),
      (n.iceEdge, 0xFF3A4872),
    ]) {
      expect(actual, Color(expected));
    }
  });

  test('no flowers on the ice: the ground in its own colour', () {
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

  test('lerp: the sea, the icebergs and the ice go to night with the '
      'rest', () {
    final d = day.details! as IceFloePalette;
    final n = night.details! as IceFloePalette;
    final half = LandscapePalette.lerp(day, night, 0.5).details!;
    expect(half, isA<IceFloePalette>());
    half as IceFloePalette;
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

  // Unlike the other landscapes, the penguin's outline and body together
  // cover every luminance: its silhouette reads 3:1 all through the fade,
  // not only where the scene rests.
  test("the penguin's silhouette reads 3:1 on every colour of the ice "
      'floe, all through the fade from day to night (the outline or the '
      'body)', () {
    for (var i = 0; i <= 100; i++) {
      final palette = LandscapePalette.lerp(day, night, i / 100);
      for (final colour in ground(palette)) {
        expect(
          math.max(
            contrast(PenguinSheetColors.outline, colour),
            contrast(PenguinSheetColors.body, colour),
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
      'the ice floe: text 4.5:1, the red icon 3:1', () {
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

List<Color> _details(LandscapePalette p) => _all(p.details! as IceFloePalette);

List<Color> _all(IceFloePalette d) => [
  d.sea,
  d.glint,
  d.icebergShade,
  d.iceEdge,
];
