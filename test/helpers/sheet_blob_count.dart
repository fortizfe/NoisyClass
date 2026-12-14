import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_pixels.dart';

/// How many blobs (4-connected areas of opaque pixels of exactly [colour])
/// of at least [minSize] pixels frame [frame] of row [row] of the sheet
/// [pixels] of [manifest] has: the pets' tests count eyes with it.
int sheetBlobCount(
  PetSheetManifest manifest,
  PetSheetPixels pixels,
  int row,
  int frame,
  Color colour, {
  required int minSize,
}) {
  final w = manifest.cellWidth;
  final h = manifest.cellHeight;
  final rgb = colour.toARGB32() & 0xFFFFFF;
  final px = pixels.rgba;
  bool isColour(int x, int y) {
    final i = ((row * h + y) * pixels.width + frame * w + x) * 4;
    return px[i + 3] == 255 &&
        (px[i] << 16 | px[i + 1] << 8 | px[i + 2]) == rgb;
  }

  final seen = <int>{};
  var blobs = 0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (!isColour(x, y) || !seen.add(y * w + x)) continue;
      var size = 0;
      final todo = [(x, y)];
      while (todo.isNotEmpty) {
        final (cx, cy) = todo.removeLast();
        size++;
        for (final (nx, ny) in [
          (cx + 1, cy),
          (cx - 1, cy),
          (cx, cy + 1),
          (cx, cy - 1),
        ]) {
          if (nx >= 0 &&
              ny >= 0 &&
              nx < w &&
              ny < h &&
              isColour(nx, ny) &&
              seen.add(ny * w + nx)) {
            todo.add((nx, ny));
          }
        }
      }
      if (size >= minSize) blobs++;
    }
  }
  return blobs;
}
