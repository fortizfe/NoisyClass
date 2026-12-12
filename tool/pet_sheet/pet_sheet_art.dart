import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';

/// A pet drawn in code, as the exporter needs it: its manifest, and its
/// pose for each state and frame (NoisyClass Pet Sheet v1, plan 010).
abstract interface class PetSheetArt {
  PetSheetManifest get manifest;

  /// Draws frame [frame] of [state]. [canvas] arrives moved to the cell's
  /// top left and clipped to it: the cell is `manifest.cellWidth` ×
  /// `manifest.cellHeight`, the feet on `manifest.groundLine`, facing right.
  void paint(Canvas canvas, String state, int frame);
}
