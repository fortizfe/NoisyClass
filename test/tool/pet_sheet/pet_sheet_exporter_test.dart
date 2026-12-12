import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_problem.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_validator.dart';

import '../../../tool/pet_sheet/decode_pet_sheet.dart';
import '../../../tool/pet_sheet/pet_sheet_art.dart';
import '../../../tool/pet_sheet/pet_sheet_exporter.dart';
import '../../domain/pet_sheet/pet_sheet_samples.dart';

/// A test pet: a ball standing on the ground, which hops in the middle of
/// its first trick. [spill] draws it too big for its cell.
class BallArt implements PetSheetArt {
  new({this.spill = false, PetSheetManifest? manifest})
    : manifest = manifest ?? PetSheetSamples.manifest();

  final bool spill;

  @override
  final PetSheetManifest manifest;

  @override
  void paint(Canvas canvas, String state, int frame) {
    final lift = state == 'trick-hop' && frame == 1 ? 12.0 : 0.0;
    final radius = spill ? 40.0 : 14.0;
    canvas.drawCircle(
      Offset(32, PetSheetSamples.ground - radius - lift),
      radius,
      Paint()..color = const Color(0xFF3A4A6B),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('exports a sheet that passes the validator', () async {
    final export = await PetSheetExporter.export(BallArt());

    expect(export.issues, isEmpty);
    expect(export.pixels.width, 4 * 64);
    expect(export.pixels.height, 8 * 64);
  });

  test('its PNG decodes to the size the manifest says, still valid', () async {
    final export = await PetSheetExporter.export(BallArt());
    final pixels = await decodePetSheet(export.sheetPng);
    final manifest = PetSheetSamples.manifest();

    expect(
      (pixels.width, pixels.height),
      (manifest.imageWidth, manifest.imageHeight),
    );
    expect(PetSheetValidator.check(manifest, pixels), isEmpty);
  });

  test('its pet.json gives the same manifest back', () async {
    final export = await PetSheetExporter.export(BallArt());
    final parsed = PetSheetManifest.parse(export.manifestJson);

    expect(parsed.issues, isEmpty);
    expect(
      parsed.manifest!.toJson(),
      jsonDecode(jsonEncode(PetSheetSamples.manifest().toJson())),
    );
  });

  test('art that leaves its cell is clipped and touches the edge', () async {
    final export = await PetSheetExporter.export(BallArt(spill: true));

    expect(export.issues.map((issue) => issue.problem).toSet(), {
      PetSheetProblem.touchesEdge,
    });
    expect(export.issues, hasLength(18));
  });

  test('the contact sheet shows every cell at half size', () async {
    final export = await PetSheetExporter.export(BallArt());
    final contact = await decodePetSheet(export.contactSheetPng);

    // A 200 px label, then 4 columns of 32 + 12; a 40 px header, then 8
    // rows of 32 + 12.
    expect(
      (contact.width, contact.height),
      (200 + 4 * 44 + 12, 40 + 8 * 44 + 12),
    );
  });

  test('a manifest with problems is not drawn', () async {
    final broken = PetSheetSamples.manifest(
      rows: PetSheetSamples.defaultRows.sublist(1),
    );
    final export = await PetSheetExporter.export(BallArt(manifest: broken));

    expect(export.issues.single.problem, PetSheetProblem.missingState);
    expect(export.sheetPng, isEmpty);
  });

  test('a WebP image name is refused: the exporter writes PNG', () async {
    final webp = PetSheetManifest.parse(
      PetSheetSamples.encode(PetSheetSamples.json()..['image'] = 'sheet.webp'),
    ).manifest!;
    final export = await PetSheetExporter.export(BallArt(manifest: webp));

    expect(export.issues.single.problem, PetSheetProblem.badValue);
  });

  test('exportTo writes pet.json, the sheet and its contact sheet', () async {
    final folder = Directory.systemTemp.createTempSync('pet_sheet_');
    addTearDown(() => folder.deleteSync(recursive: true));

    final issues = await PetSheetExporter.exportTo(
      BallArt(),
      '${folder.path}/ball',
    );

    expect(issues, isEmpty);
    final names = [
      for (final file in Directory('${folder.path}/ball').listSync())
        file.uri.pathSegments.last,
    ]..sort();
    expect(names, ['contact-sheet.png', 'pet.json', 'sheet.png']);
  });

  test('exportTo of a broken manifest writes only pet.json', () async {
    final folder = Directory.systemTemp.createTempSync('pet_sheet_');
    addTearDown(() => folder.deleteSync(recursive: true));
    final broken = PetSheetSamples.manifest(
      rows: PetSheetSamples.defaultRows.sublist(1),
    );

    final issues = await PetSheetExporter.exportTo(
      BallArt(manifest: broken),
      folder.path,
    );

    expect(issues, isNotEmpty);
    expect(folder.listSync().map((file) => file.uri.pathSegments.last), [
      'pet.json',
    ]);
  });
}
