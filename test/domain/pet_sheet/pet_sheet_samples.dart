import 'dart:convert';
import 'dart:typed_data';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_mode.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_pixels.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

/// Small synthetic pet sheets for the format's tests: 64 × 64 cells, the
/// ground at 56 (margin 2, tolerance 2), no binary files.
abstract final class PetSheetSamples {
  static const int cell = 64;
  static const int ground = 56;

  /// The smallest valid manifest: the six required states and two tricks,
  /// the first one gentle. Rows: walk 4, idle 2, sad-enter 2, sad 2,
  /// sleep-enter 2, sleep 2, trick-hop 3, trick-wave 1 frames.
  static PetSheetManifest manifest({List<PetSheetRow>? rows}) =>
      PetSheetManifest(
        id: 'test-pet',
        name: (es: 'Mascota', en: 'Pet'),
        semantics: (es: 'Una mascota.', en: 'A pet.'),
        image: 'sheet.png',
        cellWidth: cell,
        cellHeight: cell,
        groundLine: ground,
        author: 'Tests',
        license: 'Own art',
        rows: rows ?? defaultRows,
      );

  static const List<PetSheetRow> defaultRows = [
    PetSheetRow(
      state: 'walk',
      durations: [100, 100, 100, 100],
      mode: PetSheetMode.loop,
    ),
    PetSheetRow(state: 'idle', durations: [900, 100], mode: PetSheetMode.loop),
    PetSheetRow(
      state: 'sad-enter',
      durations: [120, 120],
      mode: PetSheetMode.once,
    ),
    PetSheetRow(state: 'sad', durations: [200, 200], mode: PetSheetMode.loop),
    PetSheetRow(
      state: 'sleep-enter',
      durations: [120, 120],
      mode: PetSheetMode.once,
    ),
    PetSheetRow(state: 'sleep', durations: [400, 400], mode: PetSheetMode.loop),
    PetSheetRow(
      state: 'trick-hop',
      durations: [150, 150, 150],
      mode: PetSheetMode.once,
      gentle: true,
    ),
    PetSheetRow(state: 'trick-wave', durations: [300], mode: PetSheetMode.once),
  ];

  /// [manifest]'s JSON, as a map to break on purpose.
  static Map<String, Object?> json() =>
      jsonDecode(jsonEncode(manifest().toJson())) as Map<String, Object?>;

  static String encode(Map<String, Object?> json) => jsonEncode(json);
}

/// A blank sheet to draw rectangles on, the size [manifest] needs.
class SampleSheet {
  new(this.manifest)
    : width = manifest.imageWidth,
      height = manifest.imageHeight,
      rgba = Uint8List(manifest.imageWidth * manifest.imageHeight * 4);

  /// A valid sheet: in every frame a 20 × 30 block standing on the ground.
  factory valid(PetSheetManifest manifest) {
    final sheet = SampleSheet(manifest);
    for (var row = 0; row < manifest.rows.length; row++) {
      for (var frame = 0; frame < manifest.rows[row].frames; frame++) {
        sheet.figure(row, frame);
      }
    }
    return sheet;
  }

  final PetSheetManifest manifest;
  final int width;
  final int height;
  final Uint8List rgba;

  /// Clears cell ([row], [frame]).
  void clear(int row, int frame) => fill(
    row,
    frame,
    0,
    0,
    manifest.cellWidth,
    manifest.cellHeight,
    alpha: 0,
    red: 0,
  );

  /// A 20 × 30 block in cell ([row], [frame]) whose lowest pixel row is
  /// [bottom] (the last row above the ground by default).
  void figure(int row, int frame, {int? bottom}) {
    final last = bottom ?? PetSheetSamples.ground - 1;
    fill(row, frame, 22, last - 29, 20, 30);
  }

  /// Fills a [w] × [h] rectangle at ([x], [y]) in cell ([row], [frame]).
  void fill(
    int row,
    int frame,
    int x,
    int y,
    int w,
    int h, {
    int alpha = 255,
    int red = 40,
  }) {
    for (var dy = 0; dy < h; dy++) {
      for (var dx = 0; dx < w; dx++) {
        set(row, frame, x + dx, y + dy, alpha: alpha, red: red);
      }
    }
  }

  /// Sets one pixel of cell ([row], [frame]).
  void set(int row, int frame, int x, int y, {int alpha = 255, int red = 40}) {
    final px = frame * manifest.cellWidth + x;
    final py = row * manifest.cellHeight + y;
    final offset = (py * width + px) * 4;
    rgba
      ..[offset] = red
      ..[offset + 1] = alpha == 0 ? 0 : 60
      ..[offset + 2] = alpha == 0 ? 0 : 80
      ..[offset + 3] = alpha;
  }

  PetSheetPixels get pixels => PetSheetPixels(width, height, rgba);
}
