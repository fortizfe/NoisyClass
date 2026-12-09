import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet/landscape_layout.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/pet_sky.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';

/// The fox's landscape painter with its living sky (plan 002, HU-04),
/// read back as pixels.
void main() {
  const size = Size(400, 300);

  Future<ByteData> render(LandscapePainter painter) async {
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), size);
    final image = await recorder.endRecording().toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
    final bytes = (await image.toByteData())!;
    image.dispose();
    return bytes;
  }

  Color pixel(ByteData bytes, int x, int y) {
    final i = (y * size.width.toInt() + x) * 4;
    return Color.fromARGB(
      bytes.getUint8(i + 3),
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }

  PetSky settled(PetActivity activity, {bool animated = true}) =>
      PetSky(faceSeconds: 0.4, nightSeconds: 3)
        ..settle(activity: activity, animated: animated);

  void expectColor(Color actual, Color expected) {
    for (final (a, b) in [
      (actual.r, expected.r),
      (actual.g, expected.g),
      (actual.b, expected.b),
    ]) {
      expect(a, closeTo(b, 2 / 255), reason: '$actual ≠ $expected');
    }
  }

  test('light theme, the fox asleep: the night sky, as far as the light '
      "theme's glass allows", () async {
    final bytes = await render(
      LandscapePainter(
        landscape: MountainScenery.landscape,
        palette: FoxLandscapeColors.day,
        sky: settled(PetActivity.sleeping),
        layers: const {LandscapeLayer.sky},
      ),
    );
    expectColor(
      pixel(bytes, 0, 0),
      Color.lerp(
        FoxLandscapeColors.day.skyTop,
        FoxLandscapeColors.night.skyTop,
        FoxLandscapeColors.sleepNight,
      )!,
    );
  });

  test('light theme, the fox walking: the day sky', () async {
    final bytes = await render(
      LandscapePainter(
        landscape: MountainScenery.landscape,
        palette: FoxLandscapeColors.day,
        sky: settled(PetActivity.walking),
        layers: const {LandscapeLayer.sky},
      ),
    );
    expectColor(pixel(bytes, 0, 0), FoxLandscapeColors.day.skyTop);
  });

  test('dark theme: night whatever the fox does', () async {
    for (final activity in PetActivity.values) {
      final bytes = await render(
        LandscapePainter(
          landscape: MountainScenery.landscape,
          palette: FoxLandscapeColors.night,
          sky: settled(activity),
          layers: const {LandscapeLayer.sky},
        ),
      );
      expectColor(pixel(bytes, 0, 0), FoxLandscapeColors.night.skyTop);
    }
  });

  test('each face draws something different on the sun', () async {
    final layout = LandscapeLayout.of(size.width, size.height);
    final mouth = (
      layout.sunX.round(),
      (layout.sunY + layout.sunRadius * 0.3).round(),
    );
    final eye = (
      (layout.sunX - layout.sunRadius * 0.32).round(),
      (layout.sunY - layout.sunRadius * 0.1 - layout.sunRadius * 0.08).round(),
    );
    Future<(Color, Color)> face(PetActivity activity) async {
      final bytes = await render(
        LandscapePainter(
          landscape: MountainScenery.landscape,
          palette: FoxLandscapeColors.day,
          sky: settled(activity),
          layers: const {LandscapeLayer.orb},
        ),
      );
      return (pixel(bytes, mouth.$1, mouth.$2), pixel(bytes, eye.$1, eye.$2));
    }

    final happy = await face(PetActivity.walking);
    final sad = await face(PetActivity.sad);
    final asleep = await face(PetActivity.sleeping);
    // The eyes: open (ink) when awake, closed (the sun shows) asleep.
    expect(happy.$2, isNot(asleep.$2));
    // The mouth's middle: low in a smile, high in a frown.
    expect({happy.$1, sad.$1}, hasLength(2));
  });

  test('only the layers asked for are drawn', () async {
    final bytes = await render(
      const LandscapePainter(
        landscape: MountainScenery.landscape,
        palette: FoxLandscapeColors.day,
        layers: {LandscapeLayer.orb},
      ),
    );
    expect(pixel(bytes, 0, 0).a, 0);
  });

  test('the clouds drift and come back round', () async {
    final sky = PetSky(faceSeconds: 0.4, nightSeconds: 3);
    Future<ByteData> clouds() => render(
      LandscapePainter(
        landscape: MountainScenery.landscape,
        palette: FoxLandscapeColors.day,
        sky: sky,
        layers: const {LandscapeLayer.sky},
      ),
    );
    final start = await clouds();
    sky.advance(
      2.5,
      activity: PetActivity.walking,
      animated: true,
      cloudRate: 0.2,
    );
    final halfway = await clouds();
    expect(halfway.buffer.asUint8List(), isNot(start.buffer.asUint8List()));
    sky.advance(
      2.5,
      activity: PetActivity.walking,
      animated: true,
      cloudRate: 0.2,
    );
    final round = await clouds();
    expect(round.buffer.asUint8List(), start.buffer.asUint8List());
  });

  test('repaints for a new look, sky or layers', () {
    final sky = PetSky(faceSeconds: 0.4, nightSeconds: 3);
    final painter = LandscapePainter(
      landscape: MountainScenery.landscape,
      palette: FoxLandscapeColors.day,
      sky: sky,
    );
    LandscapePainter with_({
      LandscapePalette palette = FoxLandscapeColors.day,
      PetSky? sky,
      Set<LandscapeLayer> layers = const {...LandscapeLayer.values},
    }) => LandscapePainter(
      landscape: MountainScenery.landscape,
      palette: palette,
      sky: sky,
      layers: layers,
    );
    expect(painter.shouldRepaint(with_(sky: sky)), isFalse);
    expect(
      painter.shouldRepaint(with_(palette: FoxLandscapeColors.night, sky: sky)),
      isTrue,
    );
    expect(painter.shouldRepaint(with_()), isTrue);
    expect(
      painter.shouldRepaint(with_(sky: sky, layers: {LandscapeLayer.sky})),
      isTrue,
    );
  });
}
