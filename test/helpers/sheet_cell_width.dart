import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_pixels.dart';

/// How wide the figure is in frame [frame] of row [row] of the sheet
/// [pixels] of [manifest], in pixels: from its leftmost to its rightmost
/// figure pixel (alpha ≥ 128); 0 if the cell is empty.
int sheetCellWidth(
  PetSheetManifest manifest,
  PetSheetPixels pixels,
  int row,
  int frame,
) {
  var left = manifest.cellWidth;
  var right = -1;
  for (var y = 0; y < manifest.cellHeight; y++) {
    for (var x = 0; x < manifest.cellWidth; x++) {
      final px = frame * manifest.cellWidth + x;
      final py = row * manifest.cellHeight + y;
      if (pixels.rgba[(py * pixels.width + px) * 4 + 3] >= 128) {
        if (x < left) left = x;
        if (x > right) right = x;
      }
    }
  }
  return right - left + 1;
}
