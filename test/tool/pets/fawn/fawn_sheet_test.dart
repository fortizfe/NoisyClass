import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_validator.dart';
import 'package:noisyclass/ui/core/theme/fawn_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/snowy_forest_palette.dart';

import '../../../../tool/pet_sheet/check_pet_sheet.dart';
import '../../../../tool/pet_sheet/decode_pet_sheet.dart';
import '../../../../tool/pet_sheet/pet_sheet_exporter.dart';
import '../../../../tool/pets/fawn/fawn_sheet_art.dart';
import '../../../../tool/pets/fawn/fawn_sheet_colors.dart';
import '../../../helpers/contrast.dart';
import '../../../helpers/sheet_blob_count.dart';
import '../../../helpers/sheet_cell_width.dart';
import '../../../helpers/sheet_colour_count.dart';
import '../../../helpers/sheet_drift.dart';

/// Where to write the fawn's sheet and contact sheet, for a look or for a
/// PR: `--dart-define=PET_SHEET_OUT=build/pet_sheets/fawn`. Without it
/// nothing is written.
const String _out = String.fromEnvironment('PET_SHEET_OUT');

const String _manifestPath = 'assets/pets/fawn/pet.json';

/// The Little fawn (plan 019, HU-01): a new pet in pure profile, with its
/// Santa hat, made with the crear-mascota skill from the sketch approved on
/// 2026-12-15.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final art = FawnSheetArt();

  test('has the six required states and four tricks, catching a snowflake '
      'the gentle one, and its names', () {
    final manifest = art.manifest;

    expect(
      [for (final row in manifest.rows) row.state],
      [
        ...PetSheetFormat.requiredStates.keys,
        'trick-catch-snowflake',
        'trick-pronk',
        'trick-shake-snow',
        'trick-jingle',
      ],
    );
    expect(
      [
        for (final row in manifest.rows)
          if (row.gentle) row.state,
      ],
      ['trick-catch-snowflake'],
    );
    expect(manifest.id, 'fawn');
    expect(manifest.name, (es: 'Cervatillo', en: 'Little fawn'));
    expect(manifest.semantics, (
      es:
          'Un cervatillo con gorro de Papá Noel pasea por el bosque '
          'nevado. El nivel de ruido se lee en el medidor.',
      en:
          'A little fawn in a Santa hat walks through the snowy forest. '
          'The noise level is shown on the meter.',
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

  test('standing in pure profile, it shows one eye (the side view of the '
      'crear-mascota skill)', () async {
    final export = await PetSheetExporter.export(art);
    final m = art.manifest;
    // Its eyes are the only pixels of exactly this colour (the outline and
    // the nose are different dark browns). The eyes are its blobs, even a
    // far eye drawn small; stray anti-aliased pixels are far smaller.
    final eyes = sheetBlobCount(
      m,
      export.pixels,
      m.rows.indexWhere((row) => row.state == 'idle'),
      0,
      FawnSheetColors.eye,
      minSize: 30,
    );
    expect(eyes, 1);
  });

  test('turning, it is never squashed into a sliver: every frame is at '
      'least 100 px wide (the side view of the crear-mascota skill)', () async {
    final export = await PetSheetExporter.export(art);
    final pixels = export.pixels;
    final m = art.manifest;
    for (final (r, row) in m.rows.indexed) {
      for (var f = 0; f < row.frames; f++) {
        expect(
          sheetCellWidth(m, pixels, r, f),
          greaterThanOrEqualTo(100),
          reason: '${row.state}, frame $f',
        );
      }
    }
  });

  test('the darker fawn is always the far side: some in idle, and never '
      'as much as a whole near leg', () async {
    final export = await PetSheetExporter.export(art);
    final pixels = export.pixels;
    final m = art.manifest;
    int shaded(String state, int f) => sheetColourCount(
      m,
      pixels,
      m.rows.indexWhere((row) => row.state == state),
      f,
      FawnSheetColors.bodyFar,
    );

    // Standing in profile, the far legs peek out beside the near ones, a
    // shade darker.
    expect(shaded('idle', 0), greaterThan(0), reason: 'idle, frame 0');
    // The far side, half hidden, never shows as much bodyFar as a near leg
    // drawn whole; stepping, a far hind leg shows about half of one.
    for (final row in m.rows) {
      for (var f = 0; f < row.frames; f++) {
        expect(
          shaded(row.state, f),
          lessThanOrEqualTo(1500),
          reason: '${row.state}, frame $f',
        );
      }
    }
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

  test('its silhouette stands out ≥ 3:1 on its snowy forest (HU-02), its '
      'tree, gifts, cabin and falling snow included, by day, at the '
      'sleeping night and by night, and all through the fade', () {
    for (var i = 0; i <= 100; i++) {
      final t = i / 100;
      final p = LandscapePalette.lerp(
        FawnLandscapeColors.day,
        FawnLandscapeColors.night,
        t,
      );
      final d = p.details! as SnowyForestPalette;
      final ground = <Color>[
        p.skyTop,
        p.skyBottom,
        p.orb,
        p.cloud,
        p.far,
        p.snow,
        p.mid,
        p.meadow,
        d.snowShade,
        d.trunk,
        d.christmasTree,
        d.ornament,
        d.star,
        d.lights,
        d.giftA,
        d.giftB,
        d.ribbon,
        d.wood,
        d.woodDark,
        d.window,
      ];
      for (final c in ground) {
        final ratio = [
          contrast(FawnSheetColors.outline, c),
          contrast(FawnSheetColors.body, c),
        ].reduce((a, b) => a > b ? a : b);
        expect(ratio, greaterThanOrEqualTo(3), reason: 't $t, colour $c');
      }
    }
  });
}
