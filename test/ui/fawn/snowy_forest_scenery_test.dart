import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/pet_sky.dart';
import 'package:noisyclass/ui/core/theme/fawn_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/snowy_forest_palette.dart';
import 'package:noisyclass/ui/fawn/widgets/snowy_forest_scenery.dart';
import 'package:noisyclass/ui/pet/pets.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_preview_painter.dart';

import '../../helpers/landscape_pixels.dart';

/// The snowy Christmas forest of the fawn (plan 019, HU-02), read back as
/// pixels, at the points of the approved sketch (`scene.js`). A wide area
/// 450 px high draws the wide scene at 1:1, so its points are pixels; a
/// portrait one 640 px high, the tall scene.
void main() {
  SnowyForestPalette details(LandscapePalette palette) =>
      palette.details! as SnowyForestPalette;

  LandscapePainter forest(LandscapePalette palette, {PetSky? sky}) =>
      LandscapePainter(
        landscape: SnowyForestScenery.landscape,
        night: palette == FawnLandscapeColors.night ? 1 : 0,
        sky: sky,
        layers: const {LandscapeLayer.hills},
      );

  /// The same colour and opacity, give or take the antialiasing of the
  /// ridges' slanted edges, which rounds apart from one copy to the next
  /// (up to ~0.07). A seam or a gap (sky through the hills) or one layer
  /// over the wrong one would be far off.
  void alike(Color a, Color b, String where) {
    for (final (x, y) in [(a.r, b.r), (a.g, b.g), (a.b, b.b), (a.a, b.a)]) {
      expect(x, closeTo(y, 24 / 255), reason: '$where: $a ≠ $b');
    }
  }

  test('it is the landscape of the fawn, in its card too, and it snows '
      'there', () {
    expect(SnowyForestScenery.landscape.snowfall, isNotNull);
    final preview = Pets.of(BallThemeId.fawn).preview();
    expect(preview, isA<SheetPetPreviewPainter>());
    expect(
      (preview as SheetPetPreviewPainter).landscape,
      same(SnowyForestScenery.landscape),
    );
  });

  for (final palette in [FawnLandscapeColors.day, FawnLandscapeColors.night]) {
    final name = palette == FawnLandscapeColors.day ? 'day' : 'night';
    test('$name, wide: two rows of snowy firs, the cabin, the Christmas '
        'tree and its gifts, and the snowy ground, as in the sketch', () async {
      final image = await renderLandscape(
        forest(palette),
        const Size(800, 450),
      );
      final d = details(palette);
      for (final (x, y, colour, what) in [
        (410, 272, palette.far, 'a far fir'),
        (410, 234, palette.snow, 'the snow on its tip'),
        (330, 315, palette.far, 'the far hill'),
        (470, 285, palette.mid, 'a near fir'),
        (470, 303, palette.snow, 'the snow on its tier'),
        (320, 357, palette.mid, 'the near hill'),
        (400, 381, d.snowShade, 'the far edge of the ground'),
        (400, 420, palette.meadow, 'the snowy ground'),
        (6, 442, palette.meadow, 'the ground, left side'),
        (794, 442, palette.meadow, 'the ground, right side'),
        (150, 357, d.wood, 'the cabin'),
        (150, 305, palette.snow, 'the snow on its roof'),
        (130, 347, d.window, 'its window'),
        (177, 363, d.woodDark, 'its door'),
        (590, 306, d.christmasTree, 'the Christmas tree'),
        (609, 310, d.ornament, 'a bauble'),
        (581, 304, d.lights, 'a light'),
        (590, 237, d.star, 'the star'),
        (590, 379, d.trunk, "the tree's trunk"),
        (540, 378, d.giftA, 'a red gift'),
        (634, 375, d.giftB, 'a blue gift'),
        (536, 371, d.ribbon, 'a ribbon'),
      ]) {
        expectColor(pixel(image, x, y), colour, what);
      }
    });

    test('$name, tall (portrait areas): its own scene', () async {
      final image = await renderLandscape(
        forest(palette),
        const Size(360, 640),
      );
      final d = details(palette);
      for (final (x, y, colour, what) in [
        (293, 471, palette.far, 'a far fir'),
        (130, 512, palette.far, 'the far hill'),
        (170, 500, palette.mid, 'a near fir'),
        (130, 561, palette.mid, 'the near hill'),
        (240, 581, d.snowShade, 'the far edge of the ground'),
        (200, 618, palette.meadow, 'the snowy ground'),
        (6, 635, palette.meadow, 'the ground, left side'),
        (354, 635, palette.meadow, 'the ground, right side'),
        (80, 562, d.wood, 'the cabin'),
        (80, 520, palette.snow, 'the snow on its roof'),
        (60, 553, d.window, 'its window'),
        (265, 527, d.christmasTree, 'the Christmas tree'),
        (277, 525, d.ornament, 'a bauble'),
        (254, 520, d.lights, 'a light'),
        (262, 469, d.star, 'the star'),
        (224, 579, d.giftA, 'a red gift'),
        (303, 578, d.giftB, 'a blue gift'),
      ]) {
        expectColor(pixel(image, x, y), colour, what);
      }
    });
  }

  test('by night the lights, the star and the window glow: a warm halo '
      'round them; none by day', () async {
    for (final (palette, glows) in [
      (FawnLandscapeColors.day, false),
      (FawnLandscapeColors.night, true),
    ]) {
      final image = await renderLandscape(
        forest(palette),
        const Size(800, 450),
      );
      // Just outside the star's points, on the sky (the hills layer
      // alone): see-through by day, the halo by night.
      final halo = pixel(image, 604, 245);
      expect(halo.a > 0, glows, reason: '$halo');
    }
  });

  test('a very wide area repeats the ice floe without seams or gaps: every '
      'copy alike', () async {
    final image = await renderLandscape(
      forest(FawnLandscapeColors.day),
      const Size(2400, 450),
    );
    for (final y in [234, 272, 285, 303, 315, 357, 381, 420, 446]) {
      for (var x = 0; x < 800; x++) {
        alike(pixel(image, x + 800, y), pixel(image, x, y), '$x, $y');
        alike(pixel(image, x + 1600, y), pixel(image, x + 800, y), '$x, $y');
      }
    }
  });

  test('a portrait area wider than the tall scene repeats it the same '
      'way', () async {
    // Two copies 360 wide, centred: they join at x 300.
    final image = await renderLandscape(
      forest(FawnLandscapeColors.day),
      const Size(600, 640),
    );
    for (final y in [471, 500, 512, 527, 561, 581, 618, 636]) {
      for (var x = 0; x < 240; x++) {
        alike(pixel(image, x + 360, y), pixel(image, x, y), '$x, $y');
      }
    }
  });

  test('the light theme, the fawn asleep: the forest goes towards its own '
      'night, as far as the fox does', () async {
    final sky = PetSky(faceSeconds: 0.4, nightSeconds: 3)
      ..settle(activity: PetActivity.sleeping, animated: true);
    final image = await renderLandscape(
      forest(FawnLandscapeColors.day, sky: sky),
      const Size(800, 450),
    );
    const t = FoxLandscapeColors.sleepNight;
    expectColor(
      pixel(image, 400, 420),
      Color.lerp(
        FawnLandscapeColors.day.meadow,
        FawnLandscapeColors.night.meadow,
        t,
      )!,
    );
    expectColor(
      pixel(image, 590, 306),
      Color.lerp(
        details(FawnLandscapeColors.day).christmasTree,
        details(FawnLandscapeColors.night).christmasTree,
        t,
      )!,
    );
  });

  test('another landscape repaints; the same one does not', () {
    final fawn = forest(FawnLandscapeColors.day);
    expect(
      fawn.shouldRepaint(
        const LandscapePainter(
          landscape: SnowyForestScenery.landscape,
          night: 1,
          layers: {LandscapeLayer.hills},
        ),
      ),
      isTrue,
    );
    expect(fawn.shouldRepaint(forest(FawnLandscapeColors.day)), isFalse);
  });

  test('the landscape fades: halfway, every colour halfway', () {
    final half = SnowyForestScenery.landscape.palette(0.5);
    expect(
      half.meadow,
      Color.lerp(
        FawnLandscapeColors.day.meadow,
        FawnLandscapeColors.night.meadow,
        0.5,
      ),
    );
    expect(
      details(half).window,
      Color.lerp(
        details(FawnLandscapeColors.day).window,
        details(FawnLandscapeColors.night).window,
        0.5,
      ),
    );
    expect(SnowyForestScenery.landscape.palette(0), FawnLandscapeColors.day);
    expect(SnowyForestScenery.landscape.palette(1), FawnLandscapeColors.night);
  });
}
