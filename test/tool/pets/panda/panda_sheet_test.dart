import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_validator.dart';
import 'package:noisyclass/ui/core/theme/bamboo_palette.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/core/theme/panda_landscape_colors.dart';

import '../../../../tool/pet_sheet/check_pet_sheet.dart';
import '../../../../tool/pet_sheet/decode_pet_sheet.dart';
import '../../../../tool/pet_sheet/pet_sheet_exporter.dart';
import '../../../../tool/pets/panda/panda_sheet_art.dart';
import '../../../../tool/pets/panda/panda_sheet_colors.dart';
import '../../../helpers/contrast.dart';
import '../../../helpers/sheet_cell_width.dart';
import '../../../helpers/sheet_colour_count.dart';
import '../../../helpers/sheet_drift.dart';

/// Where to write the panda's sheet and contact sheet, for a look or for a
/// PR: `--dart-define=PET_SHEET_OUT=build/pet_sheets/panda`. Without it
/// nothing is written.
const String _out = String.fromEnvironment('PET_SHEET_OUT');

const String _manifestPath = 'assets/pets/panda/pet.json';

/// The Little panda (plan 017, HU-01), redone from scratch in pure profile
/// with the crear-mascota skill (redo mode), from the sketch approved on
/// 2026-12-14. Its first sheet was plan 011, HU-06.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final art = PandaSheetArt();

  test('has the six required states and four tricks, sitting to wave '
      'the gentle one, and its names', () {
    final manifest = art.manifest;

    expect(
      [for (final row in manifest.rows) row.state],
      [
        ...PetSheetFormat.requiredStates.keys,
        'trick-sit-wave',
        'trick-eat-bamboo',
        'trick-back-scratch',
        'trick-yawn-stretch',
      ],
    );
    expect(
      [
        for (final row in manifest.rows)
          if (row.gentle) row.state,
      ],
      ['trick-sit-wave'],
    );
    expect(manifest.id, 'panda');
    expect(manifest.name, (es: 'Pandita', en: 'Little panda'));
    expect(manifest.semantics, (
      es:
          'Animación decorativa: un pandita que pasea feliz y llora '
          'cuando hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a little panda that walks happily and '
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
    // Its pupils are the only pixels of exactly this colour: the outline,
    // the nose and the mouth are a different near-black.
    final ink = PandaSheetColors.eye.toARGB32() & 0xFFFFFF;
    bool isInk(int x, int y) {
      final i = ((r * m.cellHeight + y) * pixels.width + x) * 4;
      final px = pixels.rgba;
      return px[i + 3] == 255 &&
          (px[i] << 16 | px[i + 1] << 8 | px[i + 2]) == ink;
    }

    // The eyes are the blobs of pupil colour, even a far eye drawn small
    // (the first sheet's, three-quarter, was 46 px); stray anti-aliased
    // pixels are far smaller.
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
        if (size >= 30) eyes++;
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
        expect(
          sheetCellWidth(m, pixels, r, f),
          greaterThanOrEqualTo(100),
          reason: '${row.state}, frame $f',
        );
      }
    }
  });

  test('the darker black is always the far side: some in idle, and never '
      'as much as a whole near leg', () async {
    final export = await PetSheetExporter.export(art);
    final pixels = export.pixels;
    final m = art.manifest;
    int shaded(String state, int f) => sheetColourCount(
      m,
      pixels,
      m.rows.indexWhere((row) => row.state == state),
      f,
      PandaSheetColors.patchFar,
    );

    // Standing in profile, the far legs peek out beside the near ones, a
    // shade darker.
    expect(shaded('idle', 0), greaterThan(0), reason: 'idle, frame 0');
    // The far side, half hidden, never shows as much patchFar as a near
    // leg drawn whole (over 1500 px).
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

  test('its silhouette stands out ≥ 3:1 on its bamboo forest, by day, at the '
      'sleeping night and by night', () {
    for (final t in [0.0, FoxLandscapeColors.sleepNight, 1.0]) {
      final p = LandscapePalette.lerp(
        PandaLandscapeColors.day,
        PandaLandscapeColors.night,
        t,
      );
      final d = p.details! as BambooPalette;
      final ground = <Color>[
        p.skyTop,
        p.skyBottom,
        p.orb,
        p.cloud,
        p.far,
        p.snow,
        p.mid,
        p.meadow,
        d.caneFar,
        d.caneMid,
        d.caneNear,
        d.node,
        d.leaf,
        d.rock,
        d.rockShade,
        d.bush,
      ];
      for (final c in ground) {
        final ratio = [
          contrast(PandaSheetColors.outline, c),
          contrast(PandaSheetColors.body, c),
        ].reduce((a, b) => a > b ? a : b);
        expect(ratio, greaterThanOrEqualTo(3), reason: 't $t, colour $c');
      }
    }
  });
}
