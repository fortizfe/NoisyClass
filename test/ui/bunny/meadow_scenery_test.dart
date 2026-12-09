import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/pet_sky.dart';
import 'package:noisyclass/ui/bunny/widgets/meadow_scenery.dart';
import 'package:noisyclass/ui/core/theme/bunny_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/meadow_palette.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';

/// The carrot meadow of the bunny (plan 003, HU-02), read back as pixels.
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

  LandscapePainter meadow(LandscapePalette palette, {PetSky? sky}) =>
      LandscapePainter(
        landscape: MeadowScenery.landscape,
        night: palette == BunnyLandscapeColors.night ? 1 : 0,
        sky: sky,
        layers: const {LandscapeLayer.hills},
      );

  for (final palette in [
    BunnyLandscapeColors.day,
    BunnyLandscapeColors.night,
  ]) {
    final name = palette == BunnyLandscapeColors.day ? 'day' : 'night';
    test('$name, wide: the burrow, a carrot, a daisy and the meadow, as in '
        'the sketch', () async {
      final image = await render(meadow(palette), const Size(800, 450));
      final details = palette.details! as MeadowPalette;
      expectColor(pixel(image, 250, 290), details.burrow, 'burrow hole');
      expectColor(pixel(image, 215, 300), details.burrowRim, 'burrow mound');
      expectColor(pixel(image, 110, 402), details.carrot, 'carrot');
      expectColor(pixel(image, 110, 380), details.leaf, 'carrot leaves');
      expectColor(pixel(image, 470, 424), palette.flowerCentre, 'daisy');
      expectColor(pixel(image, 400, 445), palette.meadow, 'meadow');
      expectColor(pixel(image, 760, 330), palette.mid, 'middle hills');
      expectColor(pixel(image, 450, 275), palette.far, 'far hills');
    });
  }

  test(
    'tall (portrait areas): the burrow and a carrot of its own scene',
    () async {
      final image = await render(
        meadow(BunnyLandscapeColors.day),
        const Size(360, 640),
      );
      final details = BunnyLandscapeColors.day.details! as MeadowPalette;
      expectColor(pixel(image, 250, 444), details.burrow, 'burrow hole');
      expectColor(pixel(image, 60, 568), details.carrot, 'carrot');
      expectColor(pixel(image, 180, 635), BunnyLandscapeColors.day.meadow);
    },
  );

  test('a very wide area repeats the meadow without seams or gaps', () async {
    const size = Size(2400, 450);
    final image = await render(meadow(BunnyLandscapeColors.day), size);
    for (var x = 0; x < size.width; x++) {
      expectColor(
        pixel(image, x, 446),
        BunnyLandscapeColors.day.meadow,
        'x $x',
      );
    }
    // Where two copies join, the hills meet at the same height.
    for (final y in [300, 345, 380]) {
      expect(pixel(image, 799, y), pixel(image, 801, y), reason: 'y $y');
    }
  });

  test('the light theme, the bunny asleep: the meadow goes towards its own '
      'night, as far as the fox does', () async {
    final sky = PetSky(faceSeconds: 0.4, nightSeconds: 3)
      ..settle(activity: PetActivity.sleeping, animated: true);
    final image = await render(
      meadow(BunnyLandscapeColors.day, sky: sky),
      const Size(800, 450),
    );
    expectColor(
      pixel(image, 250, 290),
      Color.lerp(
        (BunnyLandscapeColors.day.details! as MeadowPalette).burrow,
        (BunnyLandscapeColors.night.details! as MeadowPalette).burrow,
        FoxLandscapeColors.sleepNight,
      )!,
    );
  });

  test('the fox keeps its mountains, snow included', () async {
    final image = await render(
      const LandscapePainter(
        landscape: MountainScenery.landscape,
        layers: {LandscapeLayer.hills},
      ),
      const Size(800, 450),
    );
    expectColor(pixel(image, 150, 246), FoxLandscapeColors.day.snow, 'snow');
    expectColor(pixel(image, 400, 445), FoxLandscapeColors.day.meadow);
  });

  test('another landscape repaints', () {
    final bunny = meadow(BunnyLandscapeColors.day);
    expect(
      bunny.shouldRepaint(
        const LandscapePainter(
          landscape: MountainScenery.landscape,
          layers: {LandscapeLayer.hills},
        ),
      ),
      isTrue,
    );
    expect(bunny.shouldRepaint(meadow(BunnyLandscapeColors.day)), isFalse);
  });

  test('the landscape fades: halfway, every colour halfway', () {
    final half = MeadowScenery.landscape.palette(0.5);
    expect(
      half.meadow,
      Color.lerp(
        BunnyLandscapeColors.day.meadow,
        BunnyLandscapeColors.night.meadow,
        0.5,
      ),
    );
    expect(MeadowScenery.landscape.palette(0), BunnyLandscapeColors.day);
    expect(MeadowScenery.landscape.palette(1), BunnyLandscapeColors.night);
  });
}
