import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';

/// [painter] painted on a [size] image, read back as RGBA bytes with the
/// image's width, for [pixel].
Future<(ByteData, int)> renderLandscape(
  LandscapePainter painter,
  Size size,
) async {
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

/// The colour at ([x], [y]) of an image from [renderLandscape].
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

/// [actual] is [expected], give or take rounding, at [where].
void expectColor(Color actual, Color expected, [String? where]) {
  for (final (a, b) in [
    (actual.r, expected.r),
    (actual.g, expected.g),
    (actual.b, expected.b),
  ]) {
    expect(a, closeTo(b, 2 / 255), reason: '$where: $actual ≠ $expected');
  }
}
