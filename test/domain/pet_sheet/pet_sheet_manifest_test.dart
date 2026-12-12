import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_issue.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_mode.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_problem.dart';

import 'pet_sheet_samples.dart';

List<PetSheetIssue> issuesOf(Map<String, Object?> json) =>
    PetSheetManifest.parse(PetSheetSamples.encode(json)).issues;

List<PetSheetProblem> problemsOf(Map<String, Object?> json) => [
  for (final issue in issuesOf(json)) issue.problem,
];

List<Map<String, Object?>> rowsOf(Map<String, Object?> json) =>
    (json['rows']! as List<Object?>).cast<Map<String, Object?>>();

void main() {
  group('PetSheetManifest.parse', () {
    test('reads a valid manifest, with nothing wrong', () {
      final result = PetSheetManifest.parse(
        PetSheetSamples.encode(PetSheetSamples.json()),
      );

      expect(result.issues, isEmpty);
      final manifest = result.manifest!;
      expect(manifest.id, 'test-pet');
      expect(manifest.name, (es: 'Mascota', en: 'Pet'));
      expect(manifest.semantics.en, 'A pet.');
      expect(manifest.cellWidth, 64);
      expect(manifest.groundLine, 56);
      expect(manifest.rows, hasLength(8));
      expect(manifest.columns, 4);
      expect(manifest.imageWidth, 4 * 64);
      expect(manifest.imageHeight, 8 * 64);
      expect(manifest.rowOf('sad')!.durations, [200, 200]);
      expect(manifest.rowOf('trick-hop')!.gentle, isTrue);
      expect(manifest.rowOf('walk')!.mode, PetSheetMode.loop);
      expect(manifest.rowOf('walk-left'), isNull);
    });

    test('toJson and parse give the same manifest back', () {
      final json = PetSheetSamples.manifest().toJson();
      final again = PetSheetManifest.parse(PetSheetSamples.encode(json));

      expect(again.manifest!.toJson(), json);
    });

    test('the optional states and unknown fields are accepted', () {
      final json = PetSheetSamples.json()..['comment'] = 'ignored';
      rowsOf(json)
        ..add({
          'state': 'walk-left',
          'mode': 'loop',
          'durations': [100],
        })
        ..add({
          'state': 'sad-exit',
          'mode': 'once',
          'durations': [100],
          'extra': 1,
        });

      expect(issuesOf(json), isEmpty);
    });

    test('broken JSON, or JSON that is not an object, is notJson', () {
      expect(
        PetSheetManifest.parse('{').issues.single.problem,
        PetSheetProblem.notJson,
      );
      expect(
        PetSheetManifest.parse('[1, 2]').issues.single.problem,
        PetSheetProblem.notJson,
      );
      expect(PetSheetManifest.parse('{').manifest, isNull);
    });

    for (final field in [
      'version',
      'id',
      'name',
      'semantics',
      'image',
      'cell',
      'groundLine',
      'author',
      'license',
      'rows',
    ]) {
      test('a missing "$field" is missingField', () {
        final json = PetSheetSamples.json()..remove(field);
        final issues = issuesOf(json);

        expect(
          issues.where((i) => i.problem == PetSheetProblem.missingField),
          isNotEmpty,
        );
        expect(issues.first.detail, contains('"$field"'));
        expect(
          PetSheetManifest.parse(PetSheetSamples.encode(json)).manifest,
          isNull,
        );
      });
    }

    test('missing texts and row fields name their path', () {
      final json = PetSheetSamples.json();
      (json['name']! as Map<String, Object?>).remove('es');
      (json['cell']! as Map<String, Object?>).remove('height');
      rowsOf(json)[3].remove('durations');
      final details = [for (final issue in issuesOf(json)) issue.detail];

      expect(details, contains('"name.es" is missing'));
      expect(details, contains('"cell.height" is missing'));
      expect(details, contains('"rows[3].durations" is missing'));
    });

    test('a row issue says its row and state', () {
      final json = PetSheetSamples.json();
      rowsOf(json)[3]['durations'] = [0];
      final issue = issuesOf(json).single;

      expect(issue.problem, PetSheetProblem.badValue);
      expect(issue.row, 3);
      expect(issue.state, 'sad');
      expect(issue.toString(), startsWith('row 3 (sad): '));
    });

    group('absurd values are badValue, never a crash', () {
      final cases = <String, void Function(Map<String, Object?>)>{
        'version 2': (json) => json['version'] = 2,
        'a version that is text': (json) => json['version'] = '1',
        'an id with capitals': (json) => json['id'] = 'Kitten',
        'an id too long': (json) => json['id'] = 'a' * 40,
        'an empty name': (json) =>
            (json['name']! as Map<String, Object?>)['en'] = ' ',
        'a huge name': (json) =>
            (json['name']! as Map<String, Object?>)['es'] = 'x' * 41,
        'a huge screen-reader text': (json) =>
            (json['semantics']! as Map<String, Object?>)['en'] = 'x' * 201,
        'a name that is not an object': (json) => json['name'] = 'Pet',
        'an image in a folder': (json) => json['image'] = 'art/sheet.png',
        'an image going up': (json) => json['image'] = '../sheet.png',
        'a GIF image': (json) => json['image'] = 'sheet.gif',
        'an image with two dots': (json) => json['image'] = 'sheet..png',
        'a hidden image': (json) => json['image'] = '.png',
        'a cell 0 wide': (json) =>
            (json['cell']! as Map<String, Object?>)['width'] = 0,
        'a negative cell': (json) =>
            (json['cell']! as Map<String, Object?>)['height'] = -416,
        'a cell 100 000 high': (json) =>
            (json['cell']! as Map<String, Object?>)['height'] = 100000,
        'a cell of 63.5': (json) =>
            (json['cell']! as Map<String, Object?>)['width'] = 63.5,
        'a ground line in the margin': (json) => json['groundLine'] = 63,
        'a ground line at the top': (json) => json['groundLine'] = 1,
        'rows that are not a list': (json) => json['rows'] = 'walk',
        'a row that is not an object': (json) =>
            (json['rows']! as List<Object?>)[0] = 'walk',
        'a duration of 0': (json) => rowsOf(json)[0]['durations'] = [0],
        'a duration of a minute': (json) =>
            rowsOf(json)[0]['durations'] = [60000],
        'a duration that is text': (json) =>
            rowsOf(json)[0]['durations'] = ['100'],
        'no durations': (json) => rowsOf(json)[0]['durations'] = <int>[],
        '13 frames': (json) =>
            rowsOf(json)[0]['durations'] = List.filled(13, 100),
        'an unknown mode': (json) => rowsOf(json)[0]['mode'] = 'bounce',
        'gentle that is text': (json) => rowsOf(json)[6]['gentle'] = 'yes',
        'a gentle walk': (json) => rowsOf(json)[0]['gentle'] = true,
        'an empty author': (json) => json['author'] = '',
        'a license that is a number': (json) => json['license'] = 7,
      };
      for (final entry in cases.entries) {
        test(entry.key, () {
          final json = PetSheetSamples.json();
          entry.value(json);

          expect(problemsOf(json), contains(PetSheetProblem.badValue));
        });
      }
    });

    test('12 frames is the most a row can have', () {
      final json = PetSheetSamples.json();
      rowsOf(json)[6]['durations'] = List.filled(12, 100);

      expect(issuesOf(json), isEmpty);
    });

    test('each required state that is missing is missingState', () {
      for (final state in PetSheetFormat.requiredStates.keys) {
        final json = PetSheetSamples.json();
        rowsOf(json).removeWhere((row) => row['state'] == state);
        final issue = issuesOf(json).single;

        expect(issue.problem, PetSheetProblem.missingState, reason: state);
        expect(issue.state, state);
      }
    });

    test('a state twice is duplicateState', () {
      final json = PetSheetSamples.json();
      rowsOf(json).add(Map.of(rowsOf(json)[1]));

      expect(problemsOf(json), [PetSheetProblem.duplicateState]);
    });

    test('an unknown state is unknownState', () {
      final json = PetSheetSamples.json();
      rowsOf(json).add({
        'state': 'dance',
        'mode': 'loop',
        'durations': [100],
      });
      rowsOf(json).add({
        'state': 'trick-',
        'mode': 'once',
        'durations': [100],
      });

      expect(problemsOf(json), [
        PetSheetProblem.unknownState,
        PetSheetProblem.unknownState,
      ]);
    });

    test('a state in the wrong mode is wrongMode', () {
      final json = PetSheetSamples.json();
      rowsOf(json)[0]['mode'] = 'once';
      rowsOf(json)[7]['mode'] = 'loop';
      final issues = issuesOf(json);

      expect(issues.map((i) => i.problem), [
        PetSheetProblem.wrongMode,
        PetSheetProblem.wrongMode,
      ]);
      expect(issues.map((i) => i.state), ['walk', 'trick-wave']);
    });

    test('1 or 5 tricks is trickCount', () {
      final one = PetSheetSamples.json();
      rowsOf(one).removeLast();
      expect(problemsOf(one), [PetSheetProblem.trickCount]);

      final five = PetSheetSamples.json();
      for (final name in ['a', 'b', 'c']) {
        rowsOf(five).add({
          'state': 'trick-$name',
          'mode': 'once',
          'durations': [100],
        });
      }
      expect(problemsOf(five), [PetSheetProblem.trickCount]);
    });

    test('no gentle trick, or two, is gentleCount', () {
      final none = PetSheetSamples.json();
      rowsOf(none)[6].remove('gentle');
      expect(problemsOf(none), [PetSheetProblem.gentleCount]);

      final two = PetSheetSamples.json();
      rowsOf(two)[7]['gentle'] = true;
      expect(problemsOf(two), [PetSheetProblem.gentleCount]);
    });

    test('several problems are all reported at once', () {
      final json = PetSheetSamples.json()
        ..remove('author')
        ..['id'] = 'Bad Id';
      rowsOf(json).removeWhere((row) => row['state'] == 'sleep');

      expect(
        problemsOf(json),
        containsAll([
          PetSheetProblem.missingField,
          PetSheetProblem.badValue,
          PetSheetProblem.missingState,
        ]),
      );
    });

    test('a row that cannot be read does not also count as missing', () {
      final json = PetSheetSamples.json();
      rowsOf(json)[1].remove('mode');

      expect(problemsOf(json), [PetSheetProblem.missingField]);
    });
  });

  group('PetSheetFormat', () {
    test('an image name may have dots between its parts', () {
      expect(PetSheetFormat.imagePattern.hasMatch('kitten.v1.png'), isTrue);
      expect(PetSheetFormat.imagePattern.hasMatch('sheet.webp'), isTrue);
    });

    test('ground tolerance and safety margin of the default cell', () {
      expect(PetSheetFormat.groundTolerance(338), 4);
      expect(PetSheetFormat.safetyMargin(312, 338), 7);
    });

    test('the biggest sheet of the default cell fits in 4096 px', () {
      const side = PetSheetFormat.maxImageSide;
      const rows = 6 + 2 + PetSheetFormat.maxTricks;
      expect(
        PetSheetFormat.maxFrames * PetSheetFormat.defaultCellWidth,
        lessThanOrEqualTo(side),
      );
      expect(rows * PetSheetFormat.defaultCellHeight, lessThanOrEqualTo(side));
    });

    test('a sheet wider or taller than 4096 px is badValue at "cell"', () {
      final wide = PetSheetSamples.json()
        ..['cell'] = {'width': 512, 'height': 64};
      rowsOf(wide)[6]['durations'] = List.filled(12, 100);
      final tall = PetSheetSamples.json()
        ..['cell'] = {'width': 64, 'height': 512}
        ..['groundLine'] = 500;
      // A ninth row: 9 × 512 px.
      rowsOf(tall).add({
        'state': 'trick-flap',
        'mode': 'once',
        'durations': [100],
      });

      for (final json in [wide, tall]) {
        final issue = issuesOf(json).single;
        expect(issue.problem, PetSheetProblem.badValue);
        expect(issue.toString(), contains('no side may pass 4096 px'));
      }
    });

    test('small cells keep at least 2 px', () {
      expect(PetSheetFormat.groundTolerance(64), 2);
      expect(PetSheetFormat.safetyMargin(64, 64), 2);
    });

    test('the mode of each state', () {
      expect(PetSheetFormat.modeOf('walk'), PetSheetMode.loop);
      expect(PetSheetFormat.modeOf('sad-exit'), PetSheetMode.once);
      expect(PetSheetFormat.modeOf('trick-belly-slide'), PetSheetMode.once);
      expect(PetSheetFormat.modeOf('trick-Slide'), isNull);
      expect(PetSheetFormat.modeOf('run'), isNull);
    });
  });

  group('PetSheetIssue', () {
    test('says where the problem is', () {
      expect(
        const PetSheetIssue(
          PetSheetProblem.belowGround,
          'below',
          state: 'sad',
          row: 3,
          frame: 2,
        ).toString(),
        'row 3 (sad), frame 2: below',
      );
      expect(
        const PetSheetIssue(
          PetSheetProblem.missingState,
          'missing',
          state: 'sleep',
        ).toString(),
        'sleep: missing',
      );
      expect(
        const PetSheetIssue(PetSheetProblem.trickCount, 'tricks').toString(),
        'tricks',
      );
    });
  });
}
