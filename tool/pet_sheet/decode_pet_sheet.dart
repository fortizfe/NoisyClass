import 'dart:typed_data';
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_pixels.dart';

/// The width and height of a sheet image (PNG or WebP), read from its
/// header without decoding it.
Future<(int, int)> petSheetImageSize(Uint8List bytes) async {
  final descriptor = await _describe(bytes);
  try {
    return (descriptor.width, descriptor.height);
  } finally {
    descriptor.dispose();
  }
}

/// Decodes a sheet image (PNG or WebP) into the pixels the validator reads.
/// An image wider or higher than any sheet can be
/// ([PetSheetFormat.maxImageSide]) is refused with a [FormatException]
/// before it is decoded. Needs Flutter's engine: run under `flutter test`.
Future<PetSheetPixels> decodePetSheet(Uint8List bytes) async {
  final descriptor = await _describe(bytes);
  try {
    const most = PetSheetFormat.maxImageSide;
    if (descriptor.width > most || descriptor.height > most) {
      throw FormatException(
        'the image is ${descriptor.width} × ${descriptor.height} px; '
        'no sheet is bigger than $most × $most',
      );
    }
    final codec = await descriptor.instantiateCodec();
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
  } finally {
    descriptor.dispose();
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

Future<ImageDescriptor> _describe(Uint8List bytes) async {
  final buffer = await ImmutableBuffer.fromUint8List(bytes);
  try {
    return await ImageDescriptor.encoded(buffer);
  } finally {
    buffer.dispose();
  }
}
