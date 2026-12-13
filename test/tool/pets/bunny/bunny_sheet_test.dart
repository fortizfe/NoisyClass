import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_validator.dart';
import 'package:noisyclass/ui/core/theme/bunny_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/meadow_palette.dart';

import '../../../../tool/pet_sheet/check_pet_sheet.dart';
import '../../../../tool/pet_sheet/decode_pet_sheet.dart';
import '../../../../tool/pet_sheet/pet_sheet_exporter.dart';
import '../../../../tool/pets/bunny/bunny_sheet_art.dart';
import '../../../../tool/pets/bunny/bunny_sheet_colors.dart';
import '../../../helpers/contrast.dart';
import '../../../helpers/sheet_drift.dart';

/// Where to write the bunny's sheet and contact sheet, for a look or for a
/// PR: `--dart-define=PET_SHEET_OUT=build/pet_sheets/bunny`. Without it
/// nothing is written.
const String _out = String.fromEnvironment('PET_SHEET_OUT');

const String _manifestPath = 'assets/pets/bunny/pet.json';

/// The Little bunny (plan 015, HU-01), redrawn in pure profile with the
/// crear-mascota skill (redo mode), from the sketch approved on
/// 2026-12-13. Its first sheet was plan 011, HU-04.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final art = BunnySheetArt();

  test('has the six required states and four tricks, waving the gentle '
      'one, and its names', () {
    final manifest = art.manifest;

    expect(
      [for (final row in manifest.rows) row.state],
      [
        ...PetSheetFormat.requiredStates.keys,
        'trick-wave',
        'trick-binky',
        'trick-face-wash',
        'trick-ears-nose',
      ],
    );
    expect(
      [
        for (final row in manifest.rows)
          if (row.gentle) row.state,
      ],
      ['trick-wave'],
    );
    expect(manifest.id, 'bunny');
    expect(manifest.name, (es: 'Conejito', en: 'Little bunny'));
    expect(manifest.semantics, (
      es:
          'Animación decorativa: un conejito que salta feliz y llora cuando '
          'hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a little bunny that hops happily and cries '
          'when it is too noisy. The level is on the meter.',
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

  test('turning, it is never squashed into a sliver: every frame is at '
      'least 100 px wide (the side view of the crear-mascota skill)', () async {
    final export = await PetSheetExporter.export(art);
    final pixels = export.pixels;
    final m = art.manifest;
    for (final (r, row) in m.rows.indexed) {
      for (var f = 0; f < row.frames; f++) {
        var left = m.cellWidth;
        var right = -1;
        for (var y = 0; y < m.cellHeight; y++) {
          for (var x = 0; x < m.cellWidth; x++) {
            final px = f * m.cellWidth + x;
            final py = r * m.cellHeight + y;
            if (pixels.rgba[(py * pixels.width + px) * 4 + 3] >= 128) {
              if (x < left) left = x;
              if (x > right) right = x;
            }
          }
        }
        expect(
          right - left + 1,
          greaterThanOrEqualTo(100),
          reason: '${row.state}, frame $f',
        );
      }
    }
  });

  test(
    'the darker legs are always the far ones: facing either way, some '
    'legs take the shade, and only legs half hidden behind the body',
    () async {
      final export = await PetSheetExporter.export(art);
      final pixels = export.pixels;
      final m = art.manifest;
      final shade = BunnySheetColors.bodyShade.toARGB32() & 0xFFFFFF;
      int shaded(String state, int f) {
        final r = m.rows.indexWhere((row) => row.state == state);
        var n = 0;
        for (var y = 0; y < m.cellHeight; y++) {
          for (var x = 0; x < m.cellWidth; x++) {
            final i =
                ((r * m.cellHeight + y) * pixels.width + f * m.cellWidth + x) *
                4;
            final px = pixels.rgba;
            if (px[i + 3] == 255 &&
                (px[i] << 16 | px[i + 1] << 8 | px[i + 2]) == shade) {
              n++;
            }
          }
        }
        return n;
      }

      // Facing right (idle) and facing away to the left (the binky at 216°),
      // the far legs peek out from behind the body, a shade darker.
      expect(shaded('idle', 0), greaterThan(0), reason: 'idle, frame 0');
      expect(shaded('trick-binky', 5), greaterThan(0), reason: 'binky, 216°');
      // The far legs, behind the body, never show more than ~700 px of
      // bodyShade; the near ones, drawn whole, would show over 2000 px if
      // they took the shade when the bunny faces left.
      for (final row in m.rows) {
        for (var f = 0; f < row.frames; f++) {
          expect(
            shaded(row.state, f),
            lessThanOrEqualTo(1000),
            reason: '${row.state}, frame $f',
          );
        }
      }
    },
  );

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

  test('its silhouette stands out ≥ 3:1 on its carrot meadow, by day, at the '
      'sleeping night and by night', () {
    for (final t in [0.0, FoxLandscapeColors.sleepNight, 1.0]) {
      final p = LandscapePalette.lerp(
        BunnyLandscapeColors.day,
        BunnyLandscapeColors.night,
        t,
      );
      final d = p.details! as MeadowPalette;
      final ground = <Color>[
        p.skyTop,
        p.skyBottom,
        p.orb,
        p.cloud,
        p.far,
        p.snow,
        p.mid,
        p.meadow,
        d.carrot,
        d.carrotLine,
        d.leaf,
        d.burrow,
        d.burrowRim,
        d.tuft,
        d.blossom,
      ];
      for (final c in ground) {
        final ratio = [
          contrast(BunnySheetColors.outline, c),
          contrast(BunnySheetColors.body, c),
        ].reduce((a, b) => a > b ? a : b);
        expect(ratio, greaterThanOrEqualTo(3), reason: 't $t, colour $c');
      }
    }
  });
}
