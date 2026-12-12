import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_issue.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_pixels.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_problem.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_validator.dart';

import 'decode_pet_sheet.dart';
import 'pet_sheet_art.dart';
import 'pet_sheet_contact_sheet.dart';

/// What [PetSheetExporter.export] makes: the sheet as a PNG, its contact
/// sheet, the `pet.json`, the sheet's pixels and everything wrong with it.
typedef PetSheetExport = ({
  Uint8List sheetPng,
  Uint8List contactSheetPng,
  String manifestJson,
  PetSheetPixels pixels,
  List<PetSheetIssue> issues,
});

/// Turns a pet drawn in code into its pet sheet (`docs/pet-sheet-v1.md`)
/// and validates it. Runs under `flutter test`, which has Flutter's engine;
/// it is never part of the app.
abstract final class PetSheetExporter {
  /// The sheet in memory. A manifest with problems is not drawn: its issues
  /// come back with empty images.
  static Future<PetSheetExport> export(PetSheetArt art) async {
    final manifest = art.manifest;
    final json = const JsonEncoder.withIndent('  ').convert(manifest.toJson());
    final manifestIssues = [
      ...PetSheetManifest.parse(json).issues,
      if (!manifest.image.endsWith('.png'))
        const PetSheetIssue(
          PetSheetProblem.badValue,
          '"image" must be a .png: the exporter writes PNG (convert it to '
          'lossless WebP afterwards)',
        ),
    ];
    if (manifestIssues.isNotEmpty) {
      return (
        sheetPng: Uint8List(0),
        contactSheetPng: Uint8List(0),
        manifestJson: json,
        pixels: PetSheetPixels(0, 0, Uint8List(0)),
        issues: manifestIssues,
      );
    }

    final image = await _draw(art);
    try {
      final pixels = await pixelsOf(image);
      final png = await image.toByteData(format: ImageByteFormat.png);
      return (
        sheetPng: Uint8List.sublistView(png!),
        contactSheetPng: await PetSheetContactSheet.render(manifest, image),
        manifestJson: '$json\n',
        pixels: pixels,
        issues: PetSheetValidator.check(manifest, pixels),
      );
    } finally {
      image.dispose();
    }
  }

  /// Exports [art] into [directory]: `pet.json`, the sheet (named by the
  /// manifest's `image`) and `contact-sheet.png`. It writes even when
  /// something is wrong, so the contact sheet shows it; the issues come
  /// back.
  static Future<List<PetSheetIssue>> exportTo(
    PetSheetArt art,
    String directory,
  ) async {
    final export = await PetSheetExporter.export(art);
    final folder = Directory(directory)..createSync(recursive: true);
    File('${folder.path}/pet.json').writeAsStringSync(export.manifestJson);
    if (export.sheetPng.isNotEmpty) {
      File('${folder.path}/${art.manifest.image}')
          .writeAsBytesSync(export.sheetPng);
      File('${folder.path}/contact-sheet.png')
          .writeAsBytesSync(export.contactSheetPng);
    }
    return export.issues;
  }

  static Future<Image> _draw(PetSheetArt art) {
    final manifest = art.manifest;
    final cell = Rect.fromLTWH(
      0,
      0,
      manifest.cellWidth.toDouble(),
      manifest.cellHeight.toDouble(),
    );
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    for (var row = 0; row < manifest.rows.length; row++) {
      final sheetRow = manifest.rows[row];
      for (var frame = 0; frame < sheetRow.frames; frame++) {
        canvas
          ..save()
          ..translate(frame * cell.width, row * cell.height)
          ..clipRect(cell);
        art.paint(canvas, sheetRow.state, frame);
        canvas.restore();
      }
    }
    return recorder.endRecording().toImage(
      manifest.imageWidth,
      manifest.imageHeight,
    );
  }
}
