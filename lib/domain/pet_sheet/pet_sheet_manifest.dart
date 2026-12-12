import 'dart:convert';
import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_issue.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest_reader.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_problem.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

/// A text in the app's two languages.
typedef PetSheetText = ({String es, String en});

/// The `pet.json` of a pet sheet (NoisyClass Pet Sheet v1,
/// `docs/pet-sheet-v1.md`): what the pet is called, how big a cell is,
/// where the ground is and what each row of the image holds.
///
/// [parse] reads one and reports everything wrong with it at once; the
/// exporter writes one with [toJson].
@immutable
class PetSheetManifest {
  const new({
    required this.id,
    required this.name,
    required this.semantics,
    required this.image,
    required this.cellWidth,
    required this.cellHeight,
    required this.groundLine,
    required this.author,
    required this.license,
    required this.rows,
  });

  final String id;
  final PetSheetText name;

  /// The screen reader's label for the play area.
  final PetSheetText semantics;

  /// The sheet's file name, next to `pet.json`.
  final String image;
  final int cellWidth;
  final int cellHeight;

  /// Pixels from the top of a cell to the floor the pet stands on.
  final int groundLine;
  final String author;
  final String license;

  /// One per image row, top to bottom.
  final List<PetSheetRow> rows;

  /// As many as the longest row's frames.
  int get columns => rows.fold(0, (most, row) => math.max(most, row.frames));

  int get imageWidth => columns * cellWidth;

  int get imageHeight => rows.length * cellHeight;

  /// The row of [state], or null if the sheet has none.
  PetSheetRow? rowOf(String state) {
    for (final row in rows) {
      if (row.state == state) return row;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'version': PetSheetFormat.version,
    'id': id,
    'name': {'es': name.es, 'en': name.en},
    'semantics': {'es': semantics.es, 'en': semantics.en},
    'image': image,
    'cell': {'width': cellWidth, 'height': cellHeight},
    'groundLine': groundLine,
    'author': author,
    'license': license,
    'rows': [for (final row in rows) row.toJson()],
  };

  /// Reads a manifest. It comes back only when nothing is wrong with it;
  /// otherwise `issues` says every problem found. Sizes and counts are
  /// checked here, so an absurd manifest never reaches the pixels.
  static ({PetSheetManifest? manifest, List<PetSheetIssue> issues}) parse(
    String source,
  ) {
    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException catch (error) {
      return _failed('not JSON: ${error.message}');
    }
    if (json is! Map<String, Object?>) {
      return _failed('not a JSON object');
    }
    final reader = PetSheetManifestReader(json);
    final manifest = reader.read();
    return (
      manifest: reader.issues.isEmpty ? manifest : null,
      issues: List.unmodifiable(reader.issues),
    );
  }

  static ({PetSheetManifest? manifest, List<PetSheetIssue> issues}) _failed(
    String detail,
  ) => (
    manifest: null,
    issues: [PetSheetIssue(PetSheetProblem.notJson, detail)],
  );
}
