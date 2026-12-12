import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_validator.dart';

import '../../../tool/pet_sheet/decode_pet_sheet.dart';
import '../../../tool/pet_sheet/pet_sheet_exporter.dart';
import 'kitten_sheet_art.dart';

/// Where to write the kitten's sheet and contact sheet, for a look or for
/// a PR: `--dart-define=PET_SHEET_OUT=build/pet_sheets/kitten`. Without it
/// nothing is written.
const String _out = String.fromEnvironment('PET_SHEET_OUT');

/// The Kitten as a pet sheet: the reference sheet of plan 010, HU-01.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late KittenSheetArt art;

  setUpAll(() async => art = await KittenSheetArt.record());

  test('has the six required states and four tricks, washing its face the '
      'gentle one', () {
    final rows = art.manifest.rows;

    expect(
      [for (final row in rows) row.state],
      [
        ...PetSheetFormat.requiredStates.keys,
        'trick-chase-yarn',
        'trick-wash-face',
        'trick-stretch',
        'trick-chase-tail',
      ],
    );
    expect(
      [
        for (final row in rows)
          if (row.gentle) row.state,
      ],
      ['trick-wash-face'],
    );
    expect(art.manifest.rowOf('walk-left'), isNull);
    expect(art.manifest.rowOf('sad-exit'), isNull);
    expect(art.manifest.cellWidth, PetSheetFormat.defaultCellWidth);
    expect(art.manifest.cellHeight, PetSheetFormat.defaultCellHeight);
  });

  test('its exported sheet passes the validator, also once decoded', () async {
    // Written first, so the contact sheet shows whatever is wrong.
    if (_out.isNotEmpty) await PetSheetExporter.exportTo(art, _out);
    final export = await PetSheetExporter.export(art);

    expect(export.issues, isEmpty, reason: export.issues.join('\n'));
    final decoded = await decodePetSheet(export.sheetPng);
    expect(PetSheetValidator.check(art.manifest, decoded), isEmpty);
  });
}
