import 'dart:convert';
import 'dart:ui';

import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';

import '../../tool/pet_sheet/pet_sheet_art.dart';
import '../../tool/pet_sheet/pet_sheet_exporter.dart';
import '../domain/pet_sheet/pet_sheet_samples.dart';
import '../fakes/memory_asset_bundle.dart';

/// The small synthetic sheet of [PetSheetSamples] (64 × 64 cells, ground at
/// 56), drawn as a ball standing on the ground in every frame and exported
/// in the test: no binary file in the repository.
class SamplePetSheet implements PetSheetArt {
  new();

  static const String folder = 'assets/pets/test-pet/';

  @override
  final PetSheetManifest manifest = PetSheetSamples.manifest();

  @override
  void paint(Canvas canvas, String state, int frame) => canvas.drawCircle(
    const Offset(32, PetSheetSamples.ground - 14),
    14,
    Paint()..color = const Color(0xFF3A4A6B),
  );

  static PetSheetExport? _export;

  /// Its export, made once per test file.
  static Future<PetSheetExport> export() async =>
      _export ??= await PetSheetExporter.export(SamplePetSheet());

  /// Assets holding it at [folder]: its manifest ([json] instead, if
  /// given) and its image ([png] instead, if given).
  static Future<MemoryAssetBundle> bundle({
    String? json,
    List<int>? png,
  }) async {
    final sheet = await export();
    return MemoryAssetBundle({
      '${folder}pet.json': utf8.encode(json ?? sheet.manifestJson),
      '${folder}sheet.png': png ?? sheet.sheetPng,
    });
  }

  /// A repository over it, not loaded yet.
  static Future<PetSheetRepository> repository() async =>
      PetSheetRepository(folder: folder, bundle: await bundle());
}
