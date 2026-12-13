import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_validator.dart';
import 'package:noisyclass/ui/core/theme/elephant_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/savanna_palette.dart';

import '../../../../tool/pet_sheet/check_pet_sheet.dart';
import '../../../../tool/pet_sheet/decode_pet_sheet.dart';
import '../../../../tool/pet_sheet/pet_sheet_exporter.dart';
import '../../../../tool/pets/elephant/elephant_sheet_art.dart';
import '../../../../tool/pets/elephant/elephant_sheet_colors.dart';
import '../../../helpers/contrast.dart';
import '../../../helpers/sheet_drift.dart';

/// Where to write the elephant's sheet and contact sheet, for a look or for a
/// PR: `--dart-define=PET_SHEET_OUT=build/pet_sheets/elephant`. Without it
/// nothing is written.
const String _out = String.fromEnvironment('PET_SHEET_OUT');

const String _manifestPath = 'assets/pets/elephant/pet.json';

/// The Little elephant (plan 016, HU-01), redrawn in pure profile with the
/// crear-mascota skill (redo mode), from the sketch approved on
/// 2026-12-13. Its first sheet was plan 011, HU-05.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final art = ElephantSheetArt();

  test('has the six required states and four tricks, waving its trunk '
      'the gentle one, and its names', () {
    final manifest = art.manifest;

    expect(
      [for (final row in manifest.rows) row.state],
      [
        ...PetSheetFormat.requiredStates.keys,
        'trick-trunk-wave',
        'trick-ear-flap',
        'trick-rear-up',
        'trick-trumpet',
      ],
    );
    expect(
      [
        for (final row in manifest.rows)
          if (row.gentle) row.state,
      ],
      ['trick-trunk-wave'],
    );
    expect(manifest.id, 'elephant');
    expect(manifest.name, (es: 'Elefantito', en: 'Little elephant'));
    expect(manifest.semantics, (
      es:
          'Animación decorativa: un elefantito que pasea feliz y llora '
          'cuando hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a little elephant that walks happily and '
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
    final pixels = export.pixels;
    final m = art.manifest;
    final r = m.rows.indexWhere((row) => row.state == 'idle');
    final ink = ElephantSheetColors.ink.toARGB32() & 0xFFFFFF;
    bool isInk(int x, int y) {
      final i = ((r * m.cellHeight + y) * pixels.width + x) * 4;
      final px = pixels.rgba;
      return px[i + 3] == 255 &&
          (px[i] << 16 | px[i + 1] << 8 | px[i + 2]) == ink;
    }

    // The eyes are the blobs of ink (even a far eye drawn smaller, ~100 px);
    // the mouth's thin line is far smaller.
    final seen = <int>{};
    var eyes = 0;
    for (var y = 0; y < m.cellHeight; y++) {
      for (var x = 0; x < m.cellWidth; x++) {
        if (!isInk(x, y) || !seen.add(y * m.cellWidth + x)) continue;
        var size = 0;
        final todo = [(x, y)];
        while (todo.isNotEmpty) {
          final (cx, cy) = todo.removeLast();
          size++;
          for (final (nx, ny) in [
            (cx + 1, cy),
            (cx - 1, cy),
            (cx, cy + 1),
            (cx, cy - 1),
          ]) {
            if (nx >= 0 &&
                ny >= 0 &&
                nx < m.cellWidth &&
                ny < m.cellHeight &&
                isInk(nx, ny) &&
                seen.add(ny * m.cellWidth + nx)) {
              todo.add((nx, ny));
            }
          }
        }
        if (size >= 80) eyes++;
      }
    }
    expect(eyes, 1);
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

  test('the darker skin is always the far side: some in idle, and never as '
      'much as a whole near leg', () async {
    final export = await PetSheetExporter.export(art);
    final pixels = export.pixels;
    final m = art.manifest;
    final shade = ElephantSheetColors.bodyShade.toARGB32() & 0xFFFFFF;
    int shaded(String state, int f) {
      final r = m.rows.indexWhere((row) => row.state == state);
      var n = 0;
      for (var y = 0; y < m.cellHeight; y++) {
        for (var x = 0; x < m.cellWidth; x++) {
          final i =
              ((r * m.cellHeight + y) * pixels.width + f * m.cellWidth + x) * 4;
          final px = pixels.rgba;
          if (px[i + 3] == 255 &&
              (px[i] << 16 | px[i + 1] << 8 | px[i + 2]) == shade) {
            n++;
          }
        }
      }
      return n;
    }

    // Standing in profile, the far legs peek out beside the near ones, a
    // shade darker.
    expect(shaded('idle', 0), greaterThan(0), reason: 'idle, frame 0');
    // The far side, half hidden, never shows more than ~750 px of
    // bodyShade; a near leg, drawn whole, is over 1500 px.
    for (final row in m.rows) {
      for (var f = 0; f < row.frames; f++) {
        expect(
          shaded(row.state, f),
          lessThanOrEqualTo(1000),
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

  test('its silhouette stands out ≥ 3:1 on its savanna, by day, at the '
      'sleeping night and by night', () {
    for (final t in [0.0, FoxLandscapeColors.sleepNight, 1.0]) {
      final p = LandscapePalette.lerp(
        ElephantLandscapeColors.day,
        ElephantLandscapeColors.night,
        t,
      );
      final d = p.details! as SavannaPalette;
      final ground = <Color>[
        p.skyTop,
        p.skyBottom,
        p.orb,
        p.cloud,
        p.far,
        p.snow,
        p.mid,
        p.meadow,
        d.trunk,
        d.canopy,
        d.canopyShade,
        d.bush,
        d.bushShade,
        d.tuft,
        d.shore,
        d.water,
        d.ripple,
      ];
      for (final c in ground) {
        final ratio = [
          contrast(ElephantSheetColors.outline, c),
          contrast(ElephantSheetColors.body, c),
        ].reduce((a, b) => a > b ? a : b);
        expect(ratio, greaterThanOrEqualTo(3), reason: 't $t, colour $c');
      }
    }
  });
}
