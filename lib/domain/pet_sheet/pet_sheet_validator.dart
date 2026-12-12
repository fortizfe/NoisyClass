import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_issue.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_mode.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_pixels.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_problem.dart';

/// Checks a decoded pet sheet against its manifest (section 5 of
/// `docs/pet-sheet-v1.md`): its size, and in every cell, empty frames,
/// stray pixels in unused cells, hidden colour, the ground line and the
/// safety margin. An empty list means the sheet is valid.
abstract final class PetSheetValidator {
  static List<PetSheetIssue> check(
    PetSheetManifest manifest,
    PetSheetPixels pixels,
  ) {
    final width = manifest.imageWidth;
    final height = manifest.imageHeight;
    if (pixels.width != width || pixels.height != height) {
      return [
        PetSheetIssue(
          PetSheetProblem.imageSize,
          'the image is ${pixels.width} × ${pixels.height} px; the manifest '
          'needs $width × $height (${manifest.columns} columns × '
          '${manifest.rows.length} rows of ${manifest.cellWidth} × '
          '${manifest.cellHeight})',
        ),
      ];
    }
    final issues = <PetSheetIssue>[];
    for (var row = 0; row < manifest.rows.length; row++) {
      for (var column = 0; column < manifest.columns; column++) {
        _checkCell(manifest, pixels, row, column, issues);
      }
    }
    return issues;
  }

  static void _checkCell(
    PetSheetManifest manifest,
    PetSheetPixels pixels,
    int row,
    int column,
    List<PetSheetIssue> issues,
  ) {
    final sheetRow = manifest.rows[row];
    final cellWidth = manifest.cellWidth;
    final cellHeight = manifest.cellHeight;
    final margin = PetSheetFormat.safetyMargin(cellWidth, cellHeight);
    final left = column * cellWidth;
    final top = row * cellHeight;
    final used = column < sheetRow.frames;
    final rgba = pixels.rgba;

    var anything = false;
    var hidden = false;
    var edge = false;
    var bottom = -1;
    for (var y = 0; y < cellHeight; y++) {
      var offset = ((top + y) * pixels.width + left) * 4;
      final edgeRow = y < margin || y >= cellHeight - margin;
      for (var x = 0; x < cellWidth; x++, offset += 4) {
        final alpha = rgba[offset + 3];
        if (alpha == 0) {
          if (rgba[offset] != 0 ||
              rgba[offset + 1] != 0 ||
              rgba[offset + 2] != 0) {
            hidden = true;
          }
          continue;
        }
        anything = true;
        if (edgeRow || x < margin || x >= cellWidth - margin) edge = true;
        if (alpha >= PetSheetFormat.figureAlpha) bottom = y;
      }
    }

    void report(PetSheetProblem problem, String detail) => issues.add(
      PetSheetIssue(
        problem,
        detail,
        state: sheetRow.state,
        row: row,
        frame: column,
      ),
    );

    if (!used) {
      if (anything || hidden) {
        report(
          PetSheetProblem.strayPixels,
          'an unused cell (the row has ${sheetRow.frames} frames) must be '
          'fully transparent',
        );
      }
      return;
    }
    if (hidden) {
      report(
        PetSheetProblem.hiddenColour,
        'transparent pixels must have no colour (RGB 0)',
      );
    }
    if (edge) {
      report(
        PetSheetProblem.touchesEdge,
        'nothing may be within $margin px of the cell edge',
      );
    }
    if (bottom < 0) {
      report(PetSheetProblem.emptyFrame, 'the frame has no figure pixel');
      return;
    }
    final ground = manifest.groundLine;
    if (bottom >= ground) {
      report(
        PetSheetProblem.belowGround,
        'below the ground line (bottom $bottom ≥ $ground)',
      );
      return;
    }
    final tolerance = PetSheetFormat.groundTolerance(cellHeight);
    final last = sheetRow.frames - 1;
    // Rows played once (tricks, entries and exits) start and end standing;
    // in between they may leave the ground (a hop, curling up).
    final mayLeave =
        sheetRow.mode == PetSheetMode.once && column > 0 && column < last;
    if (!mayLeave && bottom < ground - tolerance) {
      report(
        PetSheetProblem.offGround,
        'off the ground (bottom $bottom < ${ground - tolerance}: the feet '
        'must be within $tolerance px of the ground line $ground)',
      );
    }
  }
}
