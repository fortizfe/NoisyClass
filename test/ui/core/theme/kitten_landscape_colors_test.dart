import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/kitten_art_colors.dart';
import 'package:noisyclass/ui/core/theme/kitten_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/theme/rooftops_palette.dart';

import '../../../helpers/contrast.dart';

/// The city rooftops of the kitten (plan 009, HU-02): the approved sketch's
/// colours, and what can be read over them.
void main() {
  const day = KittenLandscapeColors.day;
  const night = KittenLandscapeColors.night;

  /// Everything the rooftops paint.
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

  test('the colours of the approved sketch (2026-12-11)', () {
    final d = day.details! as RooftopsPalette;
    final n = night.details! as RooftopsPalette;
    for (final (actual, expected) in [
      (day.far, 0xFFDCD6EF),
      (day.mid, 0xFFA9BDE3),
      (day.meadow, 0xFFEEE2D2),
      (d.farWindow, 0xFFE8E3F6),
      (d.peachFacade, 0xFFFBE6D4),
      (d.blueFacade, 0xFFE3EEF7),
      (d.lilacFacade, 0xFFF2E4F4),
      (d.glass, 0xFFC9DFF2),
      (d.litWindow, 0xFFC9DFF2),
      (d.frame, 0xFFB9A9C9),
      (d.nearRoof, 0xFFE9ABA4),
      (d.tile, 0xFFD48F89),
      (d.chimney, 0xFFD9B4A6),
      (d.chimneyCap, 0xFFB98F82),
      (d.wallEdge, 0xFFD5C3AE),
      (night.far, 0xFF2C3767),
      (night.mid, 0xFF3C4D7E),
      (night.meadow, 0xFF4C476D),
      (n.farWindow, 0xFF3A4578),
      (n.peachFacade, 0xFF3F4573),
      (n.blueFacade, 0xFF384672),
      (n.lilacFacade, 0xFF454172),
      (n.glass, 0xFF353F6E),
      (n.litWindow, 0xFFFFD98A),
      (n.frame, 0xFF3A3766),
      (n.nearRoof, 0xFF5B4C7C),
      (n.tile, 0xFF4C3F6C),
      (n.chimney, 0xFF4C456F),
      (n.chimneyCap, 0xFF4A4468),
      (n.wallEdge, 0xFF3F3B5E),
    ]) {
      expect(actual, Color(expected));
    }
  });

  test('by day the lit windows are dark glass like the rest; by night they '
      'glow warm, brighter than the glass', () {
    final d = day.details! as RooftopsPalette;
    final n = night.details! as RooftopsPalette;
    expect(d.litWindow, d.glass);
    expect(
      n.litWindow.computeLuminance(),
      greaterThan(n.glass.computeLuminance()),
    );
  });

  test('no snow and no flowers: the hills and the ground in their own '
      'colours', () {
    for (final p in [day, night]) {
      expect(p.snow, p.far);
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

  test('lerp: the windows, the roofs and the wall go to night with the '
      'rest', () {
    final d = day.details! as RooftopsPalette;
    final n = night.details! as RooftopsPalette;
    final half = LandscapePalette.lerp(day, night, 0.5).details!;
    expect(half, isA<RooftopsPalette>());
    half as RooftopsPalette;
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

  // Checked where the scene rests: by day, by night and at the end of the
  // sleep fade. During the fade itself (a few seconds) a colour going from
  // light to dark passes through the luminances (0.16 to 0.20) where
  // neither the fur nor the outline reaches 3:1; no pair of colours could
  // avoid that, and every pet's landscape, the fox's sky included, does the
  // same (PR #37 review).
  test("the kitten's silhouette reads 3:1 on every colour of the rooftops, "
      'by day, in the sleep night of the light theme and by night (the '
      'outline or the fur)', () {
    for (final t in [0.0, FoxLandscapeColors.sleepNight, 1.0]) {
      final palette = LandscapePalette.lerp(day, night, t);
      for (final colour in [
        palette.skyTop,
        palette.skyBottom,
        palette.orb,
        palette.cloud,
        palette.far,
        palette.mid,
        palette.meadow,
        ..._details(palette),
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

  // As over the other landscapes: only the alert message and the
  // microphone notices sit over it, all on glass.
  group('over the glass of the alert and the notices, over any part of '
      'the rooftops: text 4.5:1, the red icon 3:1', () {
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

List<Color> _details(LandscapePalette p) => _all(p.details! as RooftopsPalette);

List<Color> _all(RooftopsPalette d) => [
  d.farWindow,
  d.peachFacade,
  d.blueFacade,
  d.lilacFacade,
  d.glass,
  d.litWindow,
  d.frame,
  d.nearRoof,
  d.tile,
  d.chimney,
  d.chimneyCap,
  d.wallEdge,
];
