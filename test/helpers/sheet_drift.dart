import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_pixels.dart';

/// How far a channel may be from the drawn one and still count as the same
/// pixel: the anti-aliasing of the edges differs a little between the
/// rasterizers of macOS (where the sheet is exported) and Linux (the CI).
const int sheetChannelTolerance = 64;

/// The share of a cell's pixels that may differ by more than
/// [sheetChannelTolerance]: edge noise stays far under it; a moved limb, a
/// new colour or another frame goes over it.
const double sheetCellTolerance = 0.002;

/// The cells of [committed] that are not what [drawn] draws, each as
/// `row state, frame n: k px differ` (empty when the sheet is up to date).
/// Both are the whole sheet of [manifest].
List<String> sheetDrift(
  PetSheetManifest manifest,
  PetSheetPixels committed,
  PetSheetPixels drawn,
) {
  if (committed.width != drawn.width || committed.height != drawn.height) {
    final sheet = '${committed.width} × ${committed.height}';
    final art = '${drawn.width} × ${drawn.height}';
    return ['the sheet is $sheet px, the art draws $art px'];
  }
  final w = manifest.cellWidth;
  final h = manifest.cellHeight;
  final most = (w * h * sheetCellTolerance).floor();
  final drift = <String>[];
  for (final (r, row) in manifest.rows.indexed) {
    for (var f = 0; f < row.durations.length; f++) {
      var differ = 0;
      for (var y = r * h; y < (r + 1) * h; y++) {
        for (var x = f * w; x < (f + 1) * w; x++) {
          final i = (y * drawn.width + x) * 4;
          for (var c = 0; c < 4; c++) {
            if ((committed.rgba[i + c] - drawn.rgba[i + c]).abs() >
                sheetChannelTolerance) {
              differ++;
              break;
            }
          }
        }
      }
      if (differ > most) {
        drift.add('${row.state}, frame $f: $differ px differ (most $most)');
      }
    }
  }
  return drift;
}
