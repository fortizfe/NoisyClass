import 'dart:math' as math;

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_issue.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_mode.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_problem.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

/// Reads the fields of a manifest's JSON, noting each problem: the work of
/// [PetSheetManifest.parse], which is the way in: not for use elsewhere.
class PetSheetManifestReader {
  new(this.json);

  final Map<String, Object?> json;
  final List<PetSheetIssue> issues = [];

  PetSheetManifest read() {
    final version = _int(json, 'version');
    if (version != null && version != PetSheetFormat.version) {
      _bad('version', 'must be ${PetSheetFormat.version}, not $version');
    }
    final id = _string(json, 'id', PetSheetFormat.maxIdLength);
    if (id != null && !PetSheetFormat.idPattern.hasMatch(id)) {
      _bad('id', 'must be lower-case letters, digits and "-": "$id"');
    }
    final name = _text('name', PetSheetFormat.maxNameLength);
    final semantics = _text('semantics', PetSheetFormat.maxTextLength);
    final image = _string(json, 'image', PetSheetFormat.maxTextLength);
    if (image != null && !PetSheetFormat.imagePattern.hasMatch(image)) {
      _bad('image', 'must be a .png or .webp file name, no folders: "$image"');
    }
    final cell = _object(json, 'cell');
    final width = cell == null ? null : _cell(cell, 'width');
    final height = cell == null ? null : _cell(cell, 'height');
    final ground = _int(json, 'groundLine');
    if (ground != null && width != null && height != null) {
      final margin = PetSheetFormat.safetyMargin(width, height);
      if (ground < margin || ground > height - margin) {
        _bad(
          'groundLine',
          'must be between $margin and ${height - margin}, not $ground',
        );
      }
    }
    final author = _string(json, 'author', PetSheetFormat.maxTextLength);
    final license = _string(json, 'license', PetSheetFormat.maxTextLength);
    final rows = _rows();
    if (width != null && height != null) {
      const most = PetSheetFormat.maxImageSide;
      final columns = rows.fold(0, (most, row) => math.max(most, row.frames));
      final sheetWidth = columns * width;
      final sheetHeight = rows.length * height;
      if (sheetWidth > most || sheetHeight > most) {
        _bad(
          'cell',
          'the sheet would be $sheetWidth × $sheetHeight px ($columns '
              'columns × ${rows.length} rows); no side may pass $most px',
        );
      }
    }
    return PetSheetManifest(
      id: id ?? '',
      name: name ?? (es: '', en: ''),
      semantics: semantics ?? (es: '', en: ''),
      image: image ?? '',
      cellWidth: width ?? 0,
      cellHeight: height ?? 0,
      groundLine: ground ?? 0,
      author: author ?? '',
      license: license ?? '',
      rows: rows,
    );
  }

  List<PetSheetRow> _rows() {
    final value = json['rows'];
    if (value == null) {
      _missing('rows');
      return const [];
    }
    if (value is! List<Object?>) {
      _bad('rows', 'must be a list');
      return const [];
    }
    final rows = <PetSheetRow>[];
    for (var index = 0; index < value.length; index++) {
      final row = _row(value[index], index);
      if (row != null) rows.add(row);
    }
    _checkStates(rows, value.length);
    return List.unmodifiable(rows);
  }

  PetSheetRow? _row(Object? value, int index) {
    final at = 'rows[$index]';
    if (value is! Map<String, Object?>) {
      _bad(at, 'must be an object', row: index);
      return null;
    }
    final state = _string(value, 'state', 64, at: at, row: index);
    final modeName = _string(value, 'mode', 16, at: at, row: index);
    final mode = modeName == null ? null : PetSheetMode.named(modeName);
    if (modeName != null && mode == null) {
      _bad('$at.mode', 'must be "loop" or "once"', row: index, state: state);
    }
    final durations = _durations(value, at, index, state);
    final gentle = value['gentle'] ?? false;
    if (gentle is! bool) {
      _bad('$at.gentle', 'must be true or false', row: index, state: state);
    } else if (gentle && state != null && !PetSheetFormat.isTrick(state)) {
      _bad(
        '$at.gentle',
        'only a trick can be gentle',
        row: index,
        state: state,
      );
    }
    if (state == null || mode == null || durations == null) return null;
    final expected = PetSheetFormat.modeOf(state);
    if (expected != null && expected != mode) {
      issues.add(
        PetSheetIssue(
          PetSheetProblem.wrongMode,
          'must play "${expected.name}", not "${mode.name}"',
          state: state,
          row: index,
        ),
      );
    }
    return PetSheetRow(
      state: state,
      durations: durations,
      mode: mode,
      gentle: gentle == true,
    );
  }

  List<int>? _durations(
    Map<String, Object?> row,
    String at,
    int index,
    String? state,
  ) {
    final value = row['durations'];
    if (value == null) {
      _missing('$at.durations', row: index, state: state);
      return null;
    }
    if (value is! List<Object?> ||
        value.isEmpty ||
        value.length > PetSheetFormat.maxFrames) {
      _bad(
        '$at.durations',
        'must list 1 to ${PetSheetFormat.maxFrames} frame durations',
        row: index,
        state: state,
      );
      return null;
    }
    final durations = <int>[];
    for (final duration in value) {
      if (duration is! int ||
          duration < PetSheetFormat.minDuration ||
          duration > PetSheetFormat.maxDuration) {
        _bad(
          '$at.durations',
          'each must be ${PetSheetFormat.minDuration} to '
              '${PetSheetFormat.maxDuration} ms, not $duration',
          row: index,
          state: state,
        );
        return null;
      }
      durations.add(duration);
    }
    return List.unmodifiable(durations);
  }

  void _checkStates(List<PetSheetRow> rows, int declared) {
    final seen = <String>{};
    var tricks = 0;
    var gentle = 0;
    for (var index = 0; index < rows.length; index++) {
      final state = rows[index].state;
      if (PetSheetFormat.modeOf(state) == null) {
        issues.add(
          PetSheetIssue(
            PetSheetProblem.unknownState,
            'is not a v1 state',
            state: state,
            row: index,
          ),
        );
      }
      if (!seen.add(state)) {
        issues.add(
          PetSheetIssue(
            PetSheetProblem.duplicateState,
            'appears more than once',
            state: state,
            row: index,
          ),
        );
      }
      if (PetSheetFormat.isTrick(state)) {
        tricks++;
        if (rows[index].gentle) gentle++;
      }
    }
    // A row that could not be read is already reported: do not also say
    // its state is missing.
    if (rows.length < declared) return;
    for (final state in PetSheetFormat.requiredStates.keys) {
      if (!seen.contains(state)) {
        issues.add(
          PetSheetIssue(
            PetSheetProblem.missingState,
            'every sheet needs a "$state" row',
            state: state,
          ),
        );
      }
    }
    if (tricks < PetSheetFormat.minTricks ||
        tricks > PetSheetFormat.maxTricks) {
      issues.add(
        PetSheetIssue(
          PetSheetProblem.trickCount,
          'needs ${PetSheetFormat.minTricks} to ${PetSheetFormat.maxTricks} '
          'tricks, not $tricks',
        ),
      );
    }
    if (gentle != 1) {
      issues.add(
        PetSheetIssue(
          PetSheetProblem.gentleCount,
          'exactly one trick must be gentle, not $gentle',
        ),
      );
    }
  }

  PetSheetText? _text(String key, int max) {
    final object = _object(json, key);
    if (object == null) return null;
    final es = _string(object, 'es', max, at: key);
    final en = _string(object, 'en', max, at: key);
    return es == null || en == null ? null : (es: es, en: en);
  }

  Map<String, Object?>? _object(Map<String, Object?> from, String key) {
    final value = from[key];
    if (value == null) {
      _missing(key);
      return null;
    }
    if (value is! Map<String, Object?>) {
      _bad(key, 'must be an object');
      return null;
    }
    return value;
  }

  int? _cell(Map<String, Object?> cell, String key) {
    final value = _int(cell, key, at: 'cell');
    if (value == null) return null;
    if (value < PetSheetFormat.minCell || value > PetSheetFormat.maxCell) {
      _bad(
        'cell.$key',
        'must be ${PetSheetFormat.minCell} to ${PetSheetFormat.maxCell} px, '
            'not $value',
      );
      return null;
    }
    return value;
  }

  int? _int(Map<String, Object?> from, String key, {String? at}) {
    final path = at == null ? key : '$at.$key';
    final value = from[key];
    if (value == null) {
      _missing(path);
      return null;
    }
    if (value is! int) {
      _bad(path, 'must be a whole number');
      return null;
    }
    return value;
  }

  String? _string(
    Map<String, Object?> from,
    String key,
    int max, {
    String? at,
    int? row,
  }) {
    final path = at == null ? key : '$at.$key';
    final value = from[key];
    if (value == null) {
      _missing(path, row: row);
      return null;
    }
    if (value is! String || value.trim().isEmpty || value.length > max) {
      _bad(path, 'must be a text of 1 to $max characters', row: row);
      return null;
    }
    return value;
  }

  void _missing(String path, {int? row, String? state}) => issues.add(
    PetSheetIssue(
      PetSheetProblem.missingField,
      '"$path" is missing',
      row: row,
      state: state,
    ),
  );

  void _bad(String path, String detail, {int? row, String? state}) =>
      issues.add(
        PetSheetIssue(
          PetSheetProblem.badValue,
          '"$path" $detail',
          row: row,
          state: state,
        ),
      );
}
