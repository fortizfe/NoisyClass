import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/pet_sky.dart';
import 'package:noisyclass/ui/core/theme/bamboo_palette.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/panda_landscape_colors.dart';
import 'package:noisyclass/ui/panda/widgets/bamboo_scenery.dart';
import 'package:noisyclass/ui/pet/pets.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_preview_painter.dart';

import '../../helpers/landscape_pixels.dart';

/// The bamboo forest of the panda (plan 008, HU-02), read back as pixels.
/// A wide area 450 px high draws the wide scene at 1:1, so its points are
/// pixels; a portrait one 640 px high, the tall scene.
void main() {
  BambooPalette details(LandscapePalette palette) =>
      palette.details! as BambooPalette;

  LandscapePainter forest(LandscapePalette palette, {PetSky? sky}) =>
      LandscapePainter(
        landscape: BambooScenery.landscape,
        night: palette == PandaLandscapeColors.night ? 1 : 0,
        sky: sky,
        layers: const {LandscapeLayer.hills},
      );

  /// The same colour and opacity, give or take the antialiasing of a
  /// leaning cane's edge, which rounds a little apart from one copy to the
  /// next (a seam or a gap would be far off).
  void alike(Color a, Color b, String where) {
    for (final (x, y) in [(a.r, b.r), (a.g, b.g), (a.b, b.b), (a.a, b.a)]) {
      expect(x, closeTo(y, 8 / 255), reason: '$where: $a ≠ $b');
    }
  }

  test('it is the landscape of the panda (and of its card)', () {
    final preview = Pets.of(BallThemeId.panda).preview();

    expect(
      (preview as SheetPetPreviewPainter).landscape,
      same(BambooScenery.landscape),
    );
  });

  for (final palette in [
    PandaLandscapeColors.day,
    PandaLandscapeColors.night,
  ]) {
    final name = palette == PandaLandscapeColors.day ? 'day' : 'night';
    test('$name, wide: the canes in three layers, a rock, a bush and the '
        'hills, as in the sketch', () async {
      final image = await renderLandscape(
        forest(palette),
        const Size(800, 450),
      );
      final d = details(palette);
      expectColor(pixel(image, 16, 250), d.caneNear, 'near cane');
      expectColor(pixel(image, 16, 84), d.node, 'near cane, node');
      expectColor(pixel(image, 40, 78), d.leaf, 'near cane, leaf');
      expectColor(pixel(image, 120, 200), d.caneMid, 'middle cane');
      expectColor(pixel(image, 183, 200), d.caneFar, 'far cane');
      expectColor(pixel(image, 258, 400), d.rock, 'rock');
      expectColor(pixel(image, 258, 414), d.rockShade, 'rock, shade');
      expectColor(pixel(image, 230, 320), d.bush, 'bush');
      expectColor(pixel(image, 400, 445), palette.meadow, 'ground');
      expectColor(pixel(image, 620, 330), palette.mid, 'hills');
      expectColor(pixel(image, 640, 280), palette.far, 'far hills');
    });

    test('$name, tall (portrait areas): canes and a rock of its own '
        'scene', () async {
      final image = await renderLandscape(
        forest(palette),
        const Size(360, 640),
      );
      final d = details(palette);
      expectColor(pixel(image, 14, 320), d.caneNear, 'near cane');
      expectColor(pixel(image, 109, 350), d.caneFar, 'far cane');
      expectColor(pixel(image, 250, 590), d.rock, 'rock');
      expectColor(pixel(image, 180, 635), palette.meadow, 'ground');
    });
  }

  test('a very wide area repeats the forest without seams or gaps: every '
      'copy alike, the canes at the edges too', () async {
    final image = await renderLandscape(
      forest(PandaLandscapeColors.day),
      const Size(2400, 450),
    );
    for (final y in [20, 100, 250, 305, 350, 380, 420, 446]) {
      for (var x = 0; x < 800; x++) {
        alike(pixel(image, x, y), pixel(image, x + 800, y), '$x, $y');
        alike(pixel(image, x + 800, y), pixel(image, x + 1600, y), '$x, $y');
      }
    }
  });

  test('a portrait area wider than the tall scene repeats it the same '
      'way', () async {
    // Two copies 360 wide, centred: they join at x 300.
    final image = await renderLandscape(
      forest(PandaLandscapeColors.day),
      const Size(600, 640),
    );
    for (final y in [100, 300, 440, 500, 570, 636]) {
      for (var x = 0; x < 240; x++) {
        alike(pixel(image, x, y), pixel(image, x + 360, y), '$x, $y');
      }
    }
  });

  test('the light theme, the panda asleep: the forest goes towards its own '
      'night, as far as the fox does', () async {
    final sky = PetSky(faceSeconds: 0.4, nightSeconds: 3)
      ..settle(activity: PetActivity.sleeping, animated: true);
    final image = await renderLandscape(
      forest(PandaLandscapeColors.day, sky: sky),
      const Size(800, 450),
    );
    expectColor(
      pixel(image, 258, 400),
      Color.lerp(
        details(PandaLandscapeColors.day).rock,
        details(PandaLandscapeColors.night).rock,
        FoxLandscapeColors.sleepNight,
      )!,
    );
  });

  test('another landscape repaints; the same one does not', () {
    final panda = forest(PandaLandscapeColors.day);
    expect(
      panda.shouldRepaint(
        const LandscapePainter(
          landscape: BambooScenery.landscape,
          night: 1,
          layers: {LandscapeLayer.hills},
        ),
      ),
      isTrue,
    );
    expect(panda.shouldRepaint(forest(PandaLandscapeColors.day)), isFalse);
  });

  test('the landscape fades: halfway, every colour halfway', () {
    final half = BambooScenery.landscape.palette(0.5);
    expect(
      half.meadow,
      Color.lerp(
        PandaLandscapeColors.day.meadow,
        PandaLandscapeColors.night.meadow,
        0.5,
      ),
    );
    expect(
      details(half).caneNear,
      Color.lerp(
        details(PandaLandscapeColors.day).caneNear,
        details(PandaLandscapeColors.night).caneNear,
        0.5,
      ),
    );
    expect(BambooScenery.landscape.palette(0), PandaLandscapeColors.day);
    expect(BambooScenery.landscape.palette(1), PandaLandscapeColors.night);
  });
}
