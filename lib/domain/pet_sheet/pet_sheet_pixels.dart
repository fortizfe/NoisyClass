import 'dart:typed_data';

/// A decoded pet sheet: [width] × [height] pixels, four bytes each
/// (red, green, blue, alpha; colour not multiplied by alpha), row by row
/// from the top left.
class PetSheetPixels {
  /// Throws an [ArgumentError] if [rgba] is not `width × height × 4` bytes.
  new(this.width, this.height, this.rgba) {
    if (width < 0 || height < 0 || rgba.length != width * height * 4) {
      throw ArgumentError.value(
        rgba.length,
        'rgba',
        'must be width × height × 4 = ${width * height * 4} bytes',
      );
    }
  }

  final int width;
  final int height;
  final Uint8List rgba;
}
