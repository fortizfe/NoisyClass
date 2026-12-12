import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/pet_sky.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/ice_floe_palette.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/penguin_landscape_colors.dart';
import 'package:noisyclass/ui/penguin/widgets/ice_floe_scenery.dart';
import 'package:noisyclass/ui/pet/pets.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_preview_painter.dart';

import '../../helpers/landscape_pixels.dart';

/// The polar ice floe of the penguin (plan 010, HU-04), read back as
/// pixels. A wide area 450 px high draws the wide scene at 1:1, so its
/// points are pixels; a portrait one 640 px high, the tall scene.
void main() {
  IceFloePalette details(LandscapePalette palette) =>
      palette.details! as IceFloePalette;

  LandscapePainter iceFloe(LandscapePalette palette, {PetSky? sky}) =>
      LandscapePainter(
        landscape: IceFloeScenery.landscape,
        night: palette == PenguinLandscapeColors.night ? 1 : 0,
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

  test('it is the landscape of the penguin, in its card too', () {
    final preview = Pets.of(BallThemeId.penguin).preview();
    expect(preview, isA<SheetPetPreviewPainter>());
    expect(
      (preview as SheetPetPreviewPainter).landscape,
      same(IceFloeScenery.landscape),
    );
  });

  for (final palette in [
    PenguinLandscapeColors.day,
    PenguinLandscapeColors.night,
  ]) {
    final name = palette == PenguinLandscapeColors.day ? 'day' : 'night';
    test('$name, wide: snowy far and near peaks, the sea with its glints '
        'and icebergs, and the ice floe, as in the sketch', () async {
      final image = await renderLandscape(
        iceFloe(palette),
        const Size(800, 450),
      );
      final d = details(palette);
      expectColor(pixel(image, 230, 180), palette.snow, 'far peak, snow');
      expectColor(pixel(image, 230, 205), palette.far, 'far mountains');
      expectColor(pixel(image, 330, 222), palette.snow, 'near peak, snow');
      expectColor(pixel(image, 330, 250), palette.mid, 'near mountains');
      expectColor(pixel(image, 400, 310), d.sea, 'sea');
      expectColor(pixel(image, 438, 315), d.glint, 'a glint');
      expectColor(pixel(image, 530, 335), palette.snow, 'iceberg, lit');
      expectColor(pixel(image, 595, 335), d.icebergShade, 'iceberg, shade');
      expectColor(pixel(image, 400, 381), d.iceEdge, 'floe, far edge');
      expectColor(pixel(image, 400, 400), palette.meadow, 'ice floe');
      expectColor(pixel(image, 300, 440), palette.meadow, 'ice, bottom');
      expectColor(pixel(image, 10, 446), palette.meadow, 'ice, left side');
      expectColor(pixel(image, 790, 446), palette.meadow, 'ice, right side');
      expectColor(pixel(image, 460, 426), d.iceEdge, 'a crack');
    });

    test('$name, tall (portrait areas): its own scene', () async {
      final image = await renderLandscape(
        iceFloe(palette),
        const Size(360, 640),
      );
      final d = details(palette);
      expectColor(pixel(image, 220, 370), palette.snow, 'far peak, snow');
      expectColor(pixel(image, 140, 440), palette.mid, 'near mountains');
      expectColor(pixel(image, 160, 495), d.sea, 'sea');
      expectColor(pixel(image, 230, 522), palette.snow, 'iceberg, lit');
      expectColor(pixel(image, 180, 600), palette.meadow, 'ice floe');
      expectColor(pixel(image, 10, 636), palette.meadow, 'ice, left side');
      expectColor(pixel(image, 350, 636), palette.meadow, 'ice, right side');
      expectColor(pixel(image, 180, 581), d.iceEdge, 'floe, far edge');
      expectColor(pixel(image, 220, 385), palette.far, 'far mountains');
      expectColor(pixel(image, 90, 420), palette.snow, 'near peak, snow');
      expectColor(pixel(image, 158, 512), d.glint, 'a glint');
      expectColor(pixel(image, 280, 520), d.icebergShade, 'iceberg, shade');
    });
  }

  test('the snow on the peaks never sticks out of the slope: just above a '
      'peak is sky', () async {
    const day = PenguinLandscapeColors.day;
    final image = await renderLandscape(iceFloe(day), const Size(800, 450));
    for (final (x, y) in [(230, 172), (330, 212), (570, 174)]) {
      final c = pixel(image, x, y);
      expect(c, isNot(day.snow), reason: '$x, $y');
      expect(c.a, 0, reason: 'only the hills layer: $x, $y is sky');
    }
  });

  test('a very wide area repeats the ice floe without seams or gaps: every '
      'copy alike', () async {
    final image = await renderLandscape(
      iceFloe(PenguinLandscapeColors.day),
      const Size(2400, 450),
    );
    for (final y in [180, 205, 240, 262, 300, 310, 335, 381, 400, 446]) {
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
      iceFloe(PenguinLandscapeColors.day),
      const Size(600, 640),
    );
    for (final y in [380, 430, 449, 490, 530, 580, 620, 636]) {
      for (var x = 0; x < 240; x++) {
        alike(pixel(image, x + 360, y), pixel(image, x, y), '$x, $y');
      }
    }
  });

  test('the light theme, the penguin asleep: the ice floe goes towards its '
      'own night, as far as the fox does', () async {
    final sky = PetSky(faceSeconds: 0.4, nightSeconds: 3)
      ..settle(activity: PetActivity.sleeping, animated: true);
    final image = await renderLandscape(
      iceFloe(PenguinLandscapeColors.day, sky: sky),
      const Size(800, 450),
    );
    const t = FoxLandscapeColors.sleepNight;
    expectColor(
      pixel(image, 400, 400),
      Color.lerp(
        PenguinLandscapeColors.day.meadow,
        PenguinLandscapeColors.night.meadow,
        t,
      )!,
    );
    expectColor(
      pixel(image, 400, 310),
      Color.lerp(
        details(PenguinLandscapeColors.day).sea,
        details(PenguinLandscapeColors.night).sea,
        t,
      )!,
    );
  });

  test('another landscape repaints; the same one does not', () {
    final penguin = iceFloe(PenguinLandscapeColors.day);
    expect(
      penguin.shouldRepaint(
        const LandscapePainter(
          landscape: IceFloeScenery.landscape,
          night: 1,
          layers: {LandscapeLayer.hills},
        ),
      ),
      isTrue,
    );
    expect(penguin.shouldRepaint(iceFloe(PenguinLandscapeColors.day)), isFalse);
  });

  test('the landscape fades: halfway, every colour halfway', () {
    final half = IceFloeScenery.landscape.palette(0.5);
    expect(
      half.meadow,
      Color.lerp(
        PenguinLandscapeColors.day.meadow,
        PenguinLandscapeColors.night.meadow,
        0.5,
      ),
    );
    expect(
      details(half).sea,
      Color.lerp(
        details(PenguinLandscapeColors.day).sea,
        details(PenguinLandscapeColors.night).sea,
        0.5,
      ),
    );
    expect(IceFloeScenery.landscape.palette(0), PenguinLandscapeColors.day);
    expect(IceFloeScenery.landscape.palette(1), PenguinLandscapeColors.night);
  });
}
