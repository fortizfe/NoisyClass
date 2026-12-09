import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/pet_sky.dart';
import 'package:noisyclass/ui/core/theme/elephant_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/savanna_palette.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_view.dart';
import 'package:noisyclass/ui/elephant/widgets/savanna_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';

/// The savanna with its waterhole (plan 004, HU-03), read back as pixels.
/// A wide area 450 px high draws the wide scene at 1:1, so its points are
/// pixels; a portrait one 640 px high, the tall scene.
void main() {
  Future<(ByteData, int)> render(LandscapePainter painter, Size size) async {
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), size);
    final image = await recorder.endRecording().toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
    final bytes = (await image.toByteData())!;
    image.dispose();
    return (bytes, size.width.toInt());
  }

  Color pixel((ByteData, int) image, int x, int y) {
    final (bytes, width) = image;
    final i = (y * width + x) * 4;
    return Color.fromARGB(
      bytes.getUint8(i + 3),
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }

  void expectColor(Color actual, Color expected, [String? where]) {
    for (final (a, b) in [
      (actual.r, expected.r),
      (actual.g, expected.g),
      (actual.b, expected.b),
    ]) {
      expect(a, closeTo(b, 2 / 255), reason: '$where: $actual ≠ $expected');
    }
  }

  SavannaPalette details(LandscapePalette palette) =>
      palette.details! as SavannaPalette;

  LandscapePainter savanna(LandscapePalette palette, {PetSky? sky}) =>
      LandscapePainter(
        landscape: SavannaScenery.landscape,
        night: palette == ElephantLandscapeColors.night ? 1 : 0,
        sky: sky,
        layers: const {LandscapeLayer.hills},
      );

  test('it is the landscape of the elephant (and of its card)', () {
    expect(ElephantView.landscape, same(SavannaScenery.landscape));
  });

  for (final palette in [
    ElephantLandscapeColors.day,
    ElephantLandscapeColors.night,
  ]) {
    final name = palette == ElephantLandscapeColors.day ? 'day' : 'night';
    test('$name, wide: the waterhole, an acacia, a bush and the hills, as '
        'in the sketch', () async {
      final image = await render(savanna(palette), const Size(800, 450));
      final d = details(palette);
      expectColor(pixel(image, 250, 416), d.water, 'water');
      expectColor(pixel(image, 150, 404), d.shore, 'shore');
      expectColor(pixel(image, 150, 222), d.canopy, 'acacia crown');
      expectColor(pixel(image, 147, 280), d.trunk, 'acacia trunk');
      expectColor(pixel(image, 340, 328), d.bush, 'bush');
      expectColor(pixel(image, 400, 445), palette.meadow, 'ground');
      expectColor(pixel(image, 600, 330), palette.mid, 'golden hills');
      expectColor(pixel(image, 450, 275), palette.far, 'far hills');
    });
  }

  test('tall (portrait areas): the waterhole and an acacia of its own '
      'scene', () async {
    final image = await render(
      savanna(ElephantLandscapeColors.day),
      const Size(360, 640),
    );
    final d = details(ElephantLandscapeColors.day);
    expectColor(pixel(image, 250, 574), d.water, 'water');
    expectColor(pixel(image, 270, 352), d.canopy, 'acacia crown');
    expectColor(pixel(image, 180, 635), ElephantLandscapeColors.day.meadow);
  });

  test('a very wide area repeats the savanna without seams or gaps', () async {
    const size = Size(2400, 450);
    final image = await render(savanna(ElephantLandscapeColors.day), size);
    for (var x = 0; x < size.width; x++) {
      expectColor(
        pixel(image, x, 446),
        ElephantLandscapeColors.day.meadow,
        'x $x',
      );
    }
    // Where two copies join, the hills meet at the same height.
    for (final y in [305, 350, 380]) {
      expect(pixel(image, 799, y), pixel(image, 801, y), reason: 'y $y');
    }
  });

  test('the light theme, the elephant asleep: the savanna goes towards its '
      'own night, as far as the fox does', () async {
    final sky = PetSky(faceSeconds: 0.4, nightSeconds: 3)
      ..settle(activity: PetActivity.sleeping, animated: true);
    final image = await render(
      savanna(ElephantLandscapeColors.day, sky: sky),
      const Size(800, 450),
    );
    expectColor(
      pixel(image, 250, 416),
      Color.lerp(
        details(ElephantLandscapeColors.day).water,
        details(ElephantLandscapeColors.night).water,
        FoxLandscapeColors.sleepNight,
      )!,
    );
  });

  test('another landscape repaints; the same one does not', () {
    final elephant = savanna(ElephantLandscapeColors.day);
    expect(
      elephant.shouldRepaint(
        const LandscapePainter(
          landscape: SavannaScenery.landscape,
          night: 1,
          layers: {LandscapeLayer.hills},
        ),
      ),
      isTrue,
    );
    expect(
      elephant.shouldRepaint(savanna(ElephantLandscapeColors.day)),
      isFalse,
    );
  });

  test('the landscape fades: halfway, every colour halfway', () {
    final half = SavannaScenery.landscape.palette(0.5);
    expect(
      half.meadow,
      Color.lerp(
        ElephantLandscapeColors.day.meadow,
        ElephantLandscapeColors.night.meadow,
        0.5,
      ),
    );
    expect(
      details(half).water,
      Color.lerp(
        details(ElephantLandscapeColors.day).water,
        details(ElephantLandscapeColors.night).water,
        0.5,
      ),
    );
    expect(SavannaScenery.landscape.palette(0), ElephantLandscapeColors.day);
    expect(SavannaScenery.landscape.palette(1), ElephantLandscapeColors.night);
  });
}
