import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_validator.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/ice_floe_palette.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/penguin_landscape_colors.dart';

import '../../../../tool/pet_sheet/check_pet_sheet.dart';
import '../../../../tool/pet_sheet/decode_pet_sheet.dart';
import '../../../../tool/pet_sheet/pet_sheet_exporter.dart';
import '../../../../tool/pets/penguin/penguin_sheet_art.dart';
import '../../../../tool/pets/penguin/penguin_sheet_colors.dart';
import '../../../helpers/contrast.dart';
import '../../../helpers/sheet_blob_count.dart';
import '../../../helpers/sheet_cell_width.dart';
import '../../../helpers/sheet_colour_count.dart';
import '../../../helpers/sheet_drift.dart';

/// Where to write the penguin's sheet and contact sheet, for a look or for
/// a PR: `--dart-define=PET_SHEET_OUT=build/pet_sheets/penguin`. Without
/// it nothing is written.
const String _out = String.fromEnvironment('PET_SHEET_OUT');

const String _manifestPath = 'assets/pets/penguin/pet.json';

/// The Little penguin (plan 021, HU-01), redone from scratch in pure
/// profile with the crear-mascota skill (redo mode), from the sketch
/// approved on 2026-12-16. Its first sheet was plan 010, HU-03.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final art = PenguinSheetArt();

  test('has the six required states and four tricks, waving the gentle '
      'one, its names and its screen-reader text of always', () {
    final manifest = art.manifest;

    expect(
      [for (final row in manifest.rows) row.state],
      [
        ...PetSheetFormat.requiredStates.keys,
        'trick-wave',
        'trick-belly-slide',
        'trick-flap',
        'trick-fish',
      ],
    );
    expect(
      [
        for (final row in manifest.rows)
          if (row.gentle) row.state,
      ],
      ['trick-wave'],
    );
    expect(manifest.id, 'penguin');
    expect(manifest.name, (es: 'Pingüinito', en: 'Little penguin'));
    expect(manifest.semantics, (
      es:
          'Animación decorativa: un pingüinito que pasea feliz y llora '
          'cuando hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a little penguin that walks happily and '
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

  test('standing in pure profile, it shows one eye (the side view of the '
      'crear-mascota skill)', () async {
    final export = await PetSheetExporter.export(art);
    final m = art.manifest;
    // Its eye is the only blob of exactly this colour (the outline is a
    // different night blue); stray anti-aliased pixels are far smaller.
    final eyes = sheetBlobCount(
      m,
      export.pixels,
      m.rows.indexWhere((row) => row.state == 'idle'),
      0,
      PenguinSheetColors.eye,
      minSize: 30,
    );
    expect(eyes, 1);
  });

  test('it is never squashed into a sliver: every frame is at least 100 px '
      'wide (the side view of the crear-mascota skill)', () async {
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

  test('the darker tones are always the far side: some in idle (the far '
      'foot), and never as much as a whole near flipper', () async {
    final export = await PetSheetExporter.export(art);
    final pixels = export.pixels;
    final m = art.manifest;
    int far(String state, int f) {
      final row = m.rows.indexWhere((r) => r.state == state);
      return sheetColourCount(m, pixels, row, f, PenguinSheetColors.bodyFar) +
          sheetColourCount(m, pixels, row, f, PenguinSheetColors.feetFar);
    }

    // Standing in profile, the far foot peeks out behind the near one.
    expect(far('idle', 0), greaterThan(0), reason: 'idle, frame 0');
    // Half hidden behind the body, the far side never shows as much as a
    // near flipper drawn whole (about 1900 px).
    for (final row in m.rows) {
      for (var f = 0; f < row.frames; f++) {
        expect(
          far(row.state, f),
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

  test('its silhouette stands out ≥ 3:1 on its ice floe, by day, at the '
      'sleeping night and by night', () {
    for (final t in [0.0, FoxLandscapeColors.sleepNight, 1.0]) {
      final p = LandscapePalette.lerp(
        PenguinLandscapeColors.day,
        PenguinLandscapeColors.night,
        t,
      );
      final d = p.details! as IceFloePalette;
      final ground = <Color>[
        p.skyTop,
        p.skyBottom,
        p.orb,
        p.cloud,
        p.far,
        p.snow,
        p.mid,
        p.meadow,
        d.sea,
        d.glint,
        d.icebergShade,
        d.iceEdge,
      ];
      for (final c in ground) {
        final ratio = [
          contrast(PenguinSheetColors.outline, c),
          contrast(PenguinSheetColors.body, c),
        ].reduce((a, b) => a > b ? a : b);
        expect(ratio, greaterThanOrEqualTo(3), reason: 't $t, colour $c');
      }
    }
  });
}
