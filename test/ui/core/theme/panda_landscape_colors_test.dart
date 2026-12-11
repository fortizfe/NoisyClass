import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/bamboo_palette.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/theme/panda_art_colors.dart';
import 'package:noisyclass/ui/core/theme/panda_landscape_colors.dart';

import '../../../helpers/contrast.dart';

/// The bamboo forest of the panda (plan 008, HU-02): the approved sketch's
/// colours, and what can be read over them.
void main() {
  const day = PandaLandscapeColors.day;
  const night = PandaLandscapeColors.night;

  /// Everything the forest paints.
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
    final d = day.details! as BambooPalette;
    final n = night.details! as BambooPalette;
    for (final (actual, expected) in [
      (day.far, 0xFFD3E8C6),
      (day.mid, 0xFFAFD99A),
      (day.meadow, 0xFFC4E3A4),
      (d.caneFar, 0xFFD6EBC4),
      (d.caneMid, 0xFF9ECB7F),
      (d.caneNear, 0xFF6EAD56),
      (d.node, 0xFF4E8C45),
      (d.leaf, 0xFF84BF66),
      (d.rock, 0xFFCFC9C0),
      (d.rockShade, 0xFFADA69C),
      (d.bush, 0xFF8DC271),
      (night.far, 0xFF32466A),
      (night.mid, 0xFF2F5B5E),
      (night.meadow, 0xFF2E4F3F),
      (n.caneFar, 0xFF3C566E),
      (n.caneMid, 0xFF345D53),
      (n.caneNear, 0xFF2E5945),
      (n.node, 0xFF23453A),
      (n.leaf, 0xFF3A6A50),
      (n.rock, 0xFF565B70),
      (n.rockShade, 0xFF45495B),
      (n.bush, 0xFF345D48),
    ]) {
      expect(actual, Color(expected));
    }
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

  test('lerp: the canes, the rocks and the bushes go to night with the '
      'rest', () {
    final d = day.details! as BambooPalette;
    final n = night.details! as BambooPalette;
    final half = LandscapePalette.lerp(day, night, 0.5).details!;
    expect(half, isA<BambooPalette>());
    half as BambooPalette;
    for (final (h, a, b) in [
      (half.caneFar, d.caneFar, n.caneFar),
      (half.caneMid, d.caneMid, n.caneMid),
      (half.caneNear, d.caneNear, n.caneNear),
      (half.node, d.node, n.node),
      (half.leaf, d.leaf, n.leaf),
      (half.rock, d.rock, n.rock),
      (half.rockShade, d.rockShade, n.rockShade),
      (half.bush, d.bush, n.bush),
    ]) {
      expect(h, Color.lerp(a, b, 0.5));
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

  test("the panda's silhouette reads 3:1 on every colour of the forest, by "
      'day, in the sleep night of the light theme and by night (the '
      'outline or the fur): its white on the clouds too', () {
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
            contrast(PandaArtColors.outline, colour),
            contrast(PandaArtColors.fur, colour),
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

List<Color> _details(LandscapePalette p) {
  final d = p.details! as BambooPalette;
  return [
    d.caneFar,
    d.caneMid,
    d.caneNear,
    d.node,
    d.leaf,
    d.rock,
    d.rockShade,
    d.bush,
  ];
}
