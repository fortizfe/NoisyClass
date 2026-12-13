import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_validator.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/kitten_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/rooftops_palette.dart';

import '../../../../tool/pet_sheet/check_pet_sheet.dart';
import '../../../../tool/pet_sheet/decode_pet_sheet.dart';
import '../../../../tool/pet_sheet/pet_sheet_exporter.dart';
import '../../../../tool/pets/kitten/kitten_sheet_art.dart';
import '../../../../tool/pets/kitten/kitten_sheet_colors.dart';
import '../../../helpers/contrast.dart';
import '../../../helpers/sheet_drift.dart';

/// Where to write the kitten's sheet and contact sheet, for a look or for a
/// PR: `--dart-define=PET_SHEET_OUT=build/pet_sheets/kitten`. Without it
/// nothing is written.
const String _out = String.fromEnvironment('PET_SHEET_OUT');

const String _manifestPath = 'assets/pets/kitten/pet.json';

/// The Kitten (plan 011, HU-07), redrawn in code as a pet sheet with
/// the crear-mascota skill (replace mode), from the sketch approved on
/// 2026-12-13.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final art = KittenSheetArt();

  test('has the six required states and four tricks, washing its face '
      'the gentle one, and its names', () {
    final manifest = art.manifest;

    expect(
      [for (final row in manifest.rows) row.state],
      [
        ...PetSheetFormat.requiredStates.keys,
        'trick-wash-face',
        'trick-chase-yarn',
        'trick-stretch',
        'trick-chase-tail',
      ],
    );
    expect(
      [
        for (final row in manifest.rows)
          if (row.gentle) row.state,
      ],
      ['trick-wash-face'],
    );
    expect(manifest.id, 'kitten');
    expect(manifest.name, (es: 'Gatito', en: 'Kitten'));
    expect(manifest.semantics, (
      es:
          'Animación decorativa: un gatito que pasea feliz y llora '
          'cuando hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a kitten that walks happily and '
          'cries when it is too noisy. The level is on the meter.',
    ));
    expect(manifest.cellWidth, PetSheetFormat.defaultCellWidth);
    expect(manifest.cellHeight, PetSheetFormat.defaultCellHeight);
    expect(manifest.groundLine, 318);
  });

  test('its exported sheet passes the validator, also once decoded', () async {
    // Written first, so the contact sheet shows whatever is wrong.
    if (_out.isNotEmpty) await PetSheetExporter.exportTo(art, _out);
    final export = await PetSheetExporter.export(art);

    expect(export.issues, isEmpty, reason: export.issues.join('\n'));
    final decoded = await decodePetSheet(export.sheetPng);
    expect(PetSheetValidator.check(art.manifest, decoded), isEmpty);
  });

  test('is deterministic: two exports give the same pixels', () async {
    final a = await PetSheetExporter.export(art);
    final b = await PetSheetExporter.export(art);

    expect(a.pixels.rgba, b.pixels.rgba);
  });

  test('the sheet in assets/ is up to date and checks clean', () async {
    final export = await PetSheetExporter.export(art);

    expect(File(_manifestPath).readAsStringSync(), export.manifestJson);
    // The pixels, not the PNG's bytes: the edges come out a little
    // different on Linux (the CI) than on macOS, where it is exported.
    final committed = await decodePetSheet(
      File(_manifestPath.replaceFirst('pet.json', 'sheet.png'))
          .readAsBytesSync(),
    );
    final drift = sheetDrift(art.manifest, committed, export.pixels);
    expect(
      drift,
      isEmpty,
      reason:
          'sheet.png is not what this art draws: export it again\n'
          '${drift.join('\n')}',
    );
    final issues = await checkPetSheet(_manifestPath);
    expect(issues, isEmpty, reason: issues.join('\n'));
  });

  test('its silhouette stands out ≥ 3:1 on its rooftops, by day, at the '
      'sleeping night and by night', () {
    for (final t in [0.0, FoxLandscapeColors.sleepNight, 1.0]) {
      final p = LandscapePalette.lerp(
        KittenLandscapeColors.day,
        KittenLandscapeColors.night,
        t,
      );
      final d = p.details! as RooftopsPalette;
      final ground = <Color>[
        p.skyTop,
        p.skyBottom,
        p.orb,
        p.cloud,
        p.far,
        p.snow,
        p.mid,
        p.meadow,
        d.farWindow,
        d.peachFacade,
        d.blueFacade,
        d.lilacFacade,
        d.glass,
        d.litWindow,
        d.frame,
        d.nearRoof,
        d.tile,
        d.chimney,
        d.chimneyCap,
        d.wallEdge,
      ];
      for (final c in ground) {
        final ratio = [
          contrast(KittenSheetColors.outline, c),
          contrast(KittenSheetColors.body, c),
        ].reduce((a, b) => a > b ? a : b);
        expect(ratio, greaterThanOrEqualTo(3), reason: 't $t, colour $c');
      }
    }
  });
}
