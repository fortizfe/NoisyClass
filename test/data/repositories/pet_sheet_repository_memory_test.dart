import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';

import '../../helpers/sample_pet_sheet.dart';

/// The memory of the pet sheets (plan 011, HU-04): a decoded sheet is
/// about 50 MB, so the theme picker's previews keep only the still image
/// of each pet, a sheet that is not on screen is released, and never more
/// than two whole sheets are decoded at once.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(PetSheetRepository.resetCounts);

  /// A repository of the sample sheet, disposed after the test.
  Future<PetSheetRepository> fresh() async {
    final repository = await SamplePetSheet.repository();
    addTearDown(repository.dispose);
    return repository;
  }

  test('a preview keeps only the first cell of idle, at its own size, and '
      'no whole sheet', () async {
    final repository = await fresh();
    var told = 0;
    repository.addListener(() => told++);

    await repository.loadPreview();

    final preview = repository.preview!;
    final manifest = preview.manifest;
    expect(
      (preview.image.width, preview.image.height),
      (manifest.cellWidth, manifest.cellHeight),
    );
    expect(repository.sheet, isNull);
    expect(PetSheetRepository.liveSheets, 0);
    expect(PetSheetRepository.mostLiveSheets, 1);
    expect(told, 1);
  });

  test("the preview's pixels are those of the first cell of idle", () async {
    final repository = await fresh();
    await repository.load();
    await repository.loadPreview();
    final whole = repository.sheet!;
    final manifest = whole.manifest;
    final idle = manifest.rows.indexWhere((row) => row.state == 'idle');
    final w = manifest.cellWidth;
    final h = manifest.cellHeight;

    final sheetBytes = (await whole.image.toByteData())!.buffer.asUint8List();
    final previewBytes = (await repository.preview!.image.toByteData())!.buffer
        .asUint8List();
    final cell = [
      for (var y = idle * h; y < (idle + 1) * h; y++)
        ...sheetBytes.sublist(
          (y * whole.image.width) * 4,
          (y * whole.image.width + w) * 4,
        ),
    ];
    expect(previewBytes, cell);
  });

  test('a preview of a sheet already loaded is cut from it: no second '
      'decode', () async {
    final repository = await fresh();

    await repository.load();
    await repository.loadPreview();

    expect(repository.preview, isNotNull);
    expect(PetSheetRepository.liveSheets, 1);
    expect(PetSheetRepository.mostLiveSheets, 1);
  });

  test('many previews at once decode one whole sheet at a time', () async {
    final repositories = [for (var i = 0; i < 4; i++) await fresh()];

    await Future.wait([for (final r in repositories) r.loadPreview()]);

    expect(repositories.every((r) => r.preview != null), isTrue);
    expect(PetSheetRepository.liveSheets, 0);
    expect(PetSheetRepository.mostLiveSheets, 1);
  });

  test('with a sheet on screen, the previews never make it more than two '
      'whole sheets', () async {
    final chosen = await fresh();
    await chosen.load();
    final others = [for (var i = 0; i < 4; i++) await fresh()];

    await Future.wait([for (final r in others) r.loadPreview()]);

    expect(PetSheetRepository.liveSheets, 1);
    expect(PetSheetRepository.mostLiveSheets, 2);
  });

  test('released, the sheet is gone; asked again, it loads again', () async {
    final repository = await fresh();
    await repository.load();

    repository.release();

    expect(repository.sheet, isNull);
    expect(PetSheetRepository.liveSheets, 0);
    await repository.load();
    expect(repository.sheet, isNotNull);
    expect(PetSheetRepository.liveSheets, 1);
  });

  test('released and loaded again: a new image, the same manifest '
      '(plan 013)', () async {
    final repository = await fresh();
    await repository.load();
    final before = repository.sheet!;

    repository.release();
    await repository.load();

    final after = repository.sheet!;
    expect(identical(after.manifest, before.manifest), isTrue);
    expect(identical(after.image, before.image), isFalse);
    expect(PetSheetRepository.liveSheets, 1);
  });

  test('the manifest read for the preview is the one the sheet keeps '
      '(plan 013)', () async {
    final repository = await fresh();

    await repository.loadPreview();
    await repository.load();

    expect(
      identical(repository.sheet!.manifest, repository.preview!.manifest),
      isTrue,
    );
  });

  test('asked for its sheet and its preview at once: one manifest '
      '(plan 013)', () async {
    final repository = await fresh();

    await Future.wait([repository.load(), repository.loadPreview()]);

    expect(
      identical(repository.sheet!.manifest, repository.preview!.manifest),
      isTrue,
    );
    expect(PetSheetRepository.mostLiveSheets, lessThanOrEqualTo(2));
  });

  test('released while it loads, the sheet is not kept', () async {
    final repository = await fresh();

    final loading = repository.load();
    repository.release();
    await loading;

    expect(repository.sheet, isNull);
    expect(PetSheetRepository.liveSheets, 0);
  });

  test('disposed while its preview loads: the preview is freed and nobody '
      'is told', () async {
    final repository = await SamplePetSheet.repository();
    var told = 0;
    repository.addListener(() => told++);

    final loading = repository.loadPreview();
    repository.dispose();
    await loading;

    expect(repository.preview, isNull);
    expect(told, 0);
    expect(PetSheetRepository.liveSheets, 0);
  });

  test('released and asked for again while it loads: the decode under way '
      'is kept, never a second one', () async {
    final repository = await fresh();

    final first = repository.load();
    repository.release();
    final second = repository.load();
    await Future.wait([first, second]);

    expect(repository.sheet, isNotNull);
    expect(PetSheetRepository.liveSheets, 1);
    expect(PetSheetRepository.mostLiveSheets, 1);
  });

  test('the preview stays when the sheet is released', () async {
    final repository = await fresh();
    await repository.load();
    await repository.loadPreview();

    repository.release();

    expect(repository.preview, isNotNull);
  });
}
