import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_mode.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../../tool/pet_sheet/pet_sheet_exporter.dart';
import '../../domain/pet_sheet/pet_sheet_samples.dart';
import '../../fakes/memory_asset_bundle.dart';
import '../../helpers/sample_pet_sheet.dart';

/// A manifest of [rows] rows of 12 frames of 384 × 416 (any states: only
/// the size counts here).
PetSheetManifest _big(int rows) => PetSheetManifest(
  id: 'big',
  name: (es: 'Grande', en: 'Big'),
  semantics: (es: 'Grande.', en: 'Big.'),
  image: 'sheet.png',
  cellWidth: 384,
  cellHeight: 416,
  groundLine: 392,
  author: 'Tests',
  license: 'Own art',
  rows: [
    for (var i = 0; i < rows; i++)
      PetSheetRow(
        state: 'trick-$i',
        durations: List.filled(12, 100),
        mode: PetSheetMode.once,
      ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const folder = SamplePetSheet.folder;
  late PetSheetExport export;

  setUpAll(() async => export = await SamplePetSheet.export());

  /// Catches the errors it reports, for one test.
  List<FlutterErrorDetails> reported() {
    final errors = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = previous);
    return errors;
  }

  test('loads the manifest and the sheet, at full size under 4096 px, and '
      'tells its listeners once', () async {
    final repository = await SamplePetSheet.repository();
    var told = 0;
    repository.addListener(() => told++);

    expect(repository.sheet, isNull);
    await repository.load();

    final sheet = repository.sheet!;
    expect(sheet.manifest.id, 'test-pet');
    expect((sheet.image.width, sheet.image.height), (256, 512));
    expect((sheet.cellWidth, sheet.cellHeight), (64, 64));
    expect(repository.failed, isFalse);
    expect(told, 1);
  });

  test('loads once, however many times it is asked', () async {
    final assets = await SamplePetSheet.bundle();
    final repository = PetSheetRepository(folder: folder, bundle: assets);

    await Future.wait([repository.load(), repository.load()]);
    await repository.load();

    expect(assets.loads, 2); // pet.json and sheet.png
  });

  test('decodes scaled down to at most 4096 px a side, in whole-pixel '
      'cells', () {
    expect(PetSheetRepository.decodedCell(PetSheetSamples.manifest()), (
      width: 64,
      height: 64,
    ));
    // 12 × 10 cells: 4608 × 4160 px, scaled by 4096 / 4608.
    expect(PetSheetRepository.decodedCell(_big(10)), (width: 341, height: 369));
    // 12 × 12 cells: 4608 × 4992 px, scaled by 4096 / 4992.
    expect(PetSheetRepository.decodedCell(_big(12)), (width: 315, height: 341));
  });

  group('a sheet that cannot be loaded: no pet, an error reported, and the '
      'app goes on', () {
    final broken = <String, Future<MemoryAssetBundle> Function()>{
      'an invalid manifest': () =>
          SamplePetSheet.bundle(json: '{"id": "test-pet"}'),
      'broken JSON': () => SamplePetSheet.bundle(json: '{'),
      'a missing image': () async => MemoryAssetBundle({
        '${folder}pet.json': utf8.encode(export.manifestJson),
      }),
      'an image that is not PNG or WebP': () =>
          SamplePetSheet.bundle(png: utf8.encode('not an image')),
      'an image of another size': () => SamplePetSheet.bundle(
        json: jsonEncode(
          PetSheetSamples.manifest(
            rows: [
              ...PetSheetSamples.defaultRows,
              const PetSheetRow(
                state: 'trick-spin',
                durations: [100],
                mode: PetSheetMode.once,
              ),
            ],
          ).toJson(),
        ),
      ),
    };

    for (final MapEntry(key: name, value: assets) in broken.entries) {
      test(name, () async {
        final errors = reported();
        final repository = PetSheetRepository(
          folder: folder,
          bundle: await assets(),
        );
        var told = 0;
        repository.addListener(() => told++);

        await repository.load();

        expect(repository.sheet, isNull);
        expect(repository.failed, isTrue);
        expect(errors, hasLength(1));
        expect(errors.single.library, 'pet sheets');
        expect(told, 1);
      });
    }
  });
}
