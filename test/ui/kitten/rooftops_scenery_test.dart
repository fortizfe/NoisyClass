import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/pet_sky.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/kitten_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/rooftops_palette.dart';
import 'package:noisyclass/ui/kitten/widgets/rooftops_scenery.dart';
import 'package:noisyclass/ui/pet/pets.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_preview_painter.dart';

import '../../helpers/landscape_pixels.dart';

/// The city rooftops of the kitten (plan 009, HU-02), read back as pixels.
/// A wide area 450 px high draws the wide scene at 1:1, so its points are
/// pixels; a portrait one 640 px high, the tall scene.
void main() {
  RooftopsPalette details(LandscapePalette palette) =>
      palette.details! as RooftopsPalette;

  LandscapePainter rooftops(LandscapePalette palette, {PetSky? sky}) =>
      LandscapePainter(
        landscape: RooftopsScenery.landscape,
        night: palette == KittenLandscapeColors.night ? 1 : 0,
        sky: sky,
        layers: const {LandscapeLayer.hills},
      );

  /// The same colour and opacity, give or take the antialiasing of a
  /// slanted edge, which rounds a little apart from one copy to the next
  /// (a seam or a gap would be far off).
  void alike(Color a, Color b, String where) {
    for (final (x, y) in [(a.r, b.r), (a.g, b.g), (a.b, b.b), (a.a, b.a)]) {
      expect(x, closeTo(y, 8 / 255), reason: '$where: $a ≠ $b');
    }
  }

  test('it is the landscape of the kitten (and of its card)', () {
    final preview = Pets.of(BallThemeId.kitten).preview();

    expect(
      (preview as SheetPetPreviewPainter).landscape,
      same(RooftopsScenery.landscape),
    );
  });

  for (final palette in [
    KittenLandscapeColors.day,
    KittenLandscapeColors.night,
  ]) {
    final name = palette == KittenLandscapeColors.day ? 'day' : 'night';
    test('$name, wide: the far city, the houses with their windows and '
        'chimneys, the near roofs and the wall, as in the sketch', () async {
      final image = await renderLandscape(
        rooftops(palette),
        const Size(800, 450),
      );
      final d = details(palette);
      expectColor(pixel(image, 35, 251), d.farWindow, 'far window');
      expectColor(pixel(image, 40, 260), palette.far, 'far city');
      expectColor(pixel(image, 60, 300), palette.mid, 'house roof');
      expectColor(pixel(image, 45, 345), d.peachFacade, 'peach facade');
      expectColor(pixel(image, 155, 345), d.blueFacade, 'blue facade');
      expectColor(pixel(image, 240, 340), d.lilacFacade, 'lilac facade');
      expectColor(pixel(image, 25, 337), d.glass, 'window, unlit');
      expectColor(pixel(image, 56, 337), d.litWindow, 'window, lit');
      expectColor(pixel(image, 69, 280), d.chimney, 'house chimney');
      expectColor(pixel(image, 69, 271), d.chimneyCap, 'its cap');
      expectColor(pixel(image, 205, 340), d.chimney, 'near chimney');
      expectColor(pixel(image, 205, 323), d.chimneyCap, 'its cap');
      expectColor(pixel(image, 140, 385), d.nearRoof, 'near roof');
      expectColor(pixel(image, 147, 381), d.tile, 'a row of tiles');
      expectColor(pixel(image, 400, 404), d.wallEdge, 'wall, far edge');
      expectColor(pixel(image, 400, 430), palette.meadow, 'top of the wall');
    });

    test('$name, tall (portrait areas): its own scene', () async {
      final image = await renderLandscape(
        rooftops(palette),
        const Size(360, 640),
      );
      final d = details(palette);
      expectColor(pixel(image, 35, 452), palette.far, 'far city');
      expectColor(pixel(image, 41, 545), d.peachFacade, 'peach facade');
      expectColor(pixel(image, 92, 583), d.nearRoof, 'near roof');
      expectColor(pixel(image, 180, 620), palette.meadow, 'top of the wall');
    });
  }

  test('the windows that glow at night are always the same ones: one of '
      'them glows, its neighbour does not', () async {
    const night = KittenLandscapeColors.night;
    final image = await renderLandscape(rooftops(night), const Size(800, 450));
    expectColor(pixel(image, 56, 337), details(night).litWindow, 'lit');
    expectColor(pixel(image, 25, 337), details(night).glass, 'dark');
  });

  test('a very wide area repeats the rooftops without seams or gaps: every '
      'copy alike', () async {
    final image = await renderLandscape(
      rooftops(KittenLandscapeColors.day),
      const Size(2400, 450),
    );
    for (final y in [240, 280, 300, 337, 360, 385, 404, 430, 446]) {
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
      rooftops(KittenLandscapeColors.day),
      const Size(600, 640),
    );
    for (final y in [440, 500, 545, 583, 603, 636]) {
      for (var x = 0; x < 240; x++) {
        alike(pixel(image, x + 360, y), pixel(image, x, y), '$x, $y');
      }
    }
  });

  test('the light theme, the kitten asleep: the rooftops go towards their '
      'own night, as far as the fox does, and the windows light up with '
      'the same fade', () async {
    final sky = PetSky(faceSeconds: 0.4, nightSeconds: 3)
      ..settle(activity: PetActivity.sleeping, animated: true);
    final image = await renderLandscape(
      rooftops(KittenLandscapeColors.day, sky: sky),
      const Size(800, 450),
    );
    const t = FoxLandscapeColors.sleepNight;
    expectColor(
      pixel(image, 400, 430),
      Color.lerp(
        KittenLandscapeColors.day.meadow,
        KittenLandscapeColors.night.meadow,
        t,
      )!,
    );
    expectColor(
      pixel(image, 56, 337),
      Color.lerp(
        details(KittenLandscapeColors.day).litWindow,
        details(KittenLandscapeColors.night).litWindow,
        t,
      )!,
    );
  });

  test('another landscape repaints; the same one does not', () {
    final kitten = rooftops(KittenLandscapeColors.day);
    expect(
      kitten.shouldRepaint(
        const LandscapePainter(
          landscape: RooftopsScenery.landscape,
          night: 1,
          layers: {LandscapeLayer.hills},
        ),
      ),
      isTrue,
    );
    expect(kitten.shouldRepaint(rooftops(KittenLandscapeColors.day)), isFalse);
  });

  test('the landscape fades: halfway, every colour halfway', () {
    final half = RooftopsScenery.landscape.palette(0.5);
    expect(
      half.meadow,
      Color.lerp(
        KittenLandscapeColors.day.meadow,
        KittenLandscapeColors.night.meadow,
        0.5,
      ),
    );
    expect(
      details(half).litWindow,
      Color.lerp(
        details(KittenLandscapeColors.day).litWindow,
        details(KittenLandscapeColors.night).litWindow,
        0.5,
      ),
    );
    expect(RooftopsScenery.landscape.palette(0), KittenLandscapeColors.day);
    expect(RooftopsScenery.landscape.palette(1), KittenLandscapeColors.night);
  });
}
