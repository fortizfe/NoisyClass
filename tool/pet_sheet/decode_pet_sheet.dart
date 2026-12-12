import 'dart:typed_data';
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_pixels.dart';

/// Decodes a sheet image (PNG or WebP) into the pixels the validator reads.
/// Needs Flutter's engine: run under `flutter test`.
Future<PetSheetPixels> decodePetSheet(Uint8List bytes) async {
  final codec = await instantiateImageCodec(bytes);
  try {
    final frame = await codec.getNextFrame();
    final image = frame.image;
    try {
      return await pixelsOf(image);
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

/// The RGBA pixels of [image], colour not multiplied by alpha.
Future<PetSheetPixels> pixelsOf(Image image) async {
  final data = await image.toByteData(format: ImageByteFormat.rawStraightRgba);
  return PetSheetPixels(
    image.width,
    image.height,
    Uint8List.sublistView(data!),
  );
}
