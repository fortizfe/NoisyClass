import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_pixels.dart';

/// How many opaque pixels of exactly [colour] frame [frame] of row [row]
/// of the sheet [pixels] of [manifest] has.
int sheetColourCount(
  PetSheetManifest manifest,
  PetSheetPixels pixels,
  int row,
  int frame,
  Color colour,
) {
  final rgb = colour.toARGB32() & 0xFFFFFF;
  final px = pixels.rgba;
  var n = 0;
  for (var y = 0; y < manifest.cellHeight; y++) {
    for (var x = 0; x < manifest.cellWidth; x++) {
      final i =
          ((row * manifest.cellHeight + y) * pixels.width +
              frame * manifest.cellWidth +
              x) *
          4;
      if (px[i + 3] == 255 &&
          (px[i] << 16 | px[i + 1] << 8 | px[i + 2]) == rgb) {
        n++;
      }
    }
  }
  return n;
}
