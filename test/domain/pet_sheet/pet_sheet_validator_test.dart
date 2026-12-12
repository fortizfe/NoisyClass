import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_issue.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_mode.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_pixels.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_problem.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_validator.dart';

import 'pet_sheet_samples.dart';

// Rows of the sample sheet (PetSheetSamples.defaultRows).
const walk = 0;
const idle = 1;
const sadEnter = 2;
const sad = 3;
const hop = 6;
const wave = 7;

List<PetSheetIssue> check(SampleSheet sheet) =>
    PetSheetValidator.check(sheet.manifest, sheet.pixels);

SampleSheet validSheet() => SampleSheet.valid(PetSheetSamples.manifest());

void main() {
  test('a valid sheet has nothing wrong', () {
    expect(check(validSheet()), isEmpty);
  });

  test('an image of the wrong size is imageSize, and nothing else', () {
    final manifest = PetSheetSamples.manifest();
    final pixels = PetSheetPixels(64, 64, Uint8List(64 * 64 * 4));
    final issues = PetSheetValidator.check(manifest, pixels);

    expect(issues.single.problem, PetSheetProblem.imageSize);
    expect(issues.single.detail, contains('256 × 512'));
  });

  test('a pixel in an unused cell is strayPixels', () {
    final sheet = validSheet()..set(idle, 3, 30, 30);
    final issue = check(sheet).single;

    expect(issue.problem, PetSheetProblem.strayPixels);
    expect((issue.state, issue.row, issue.frame), ('idle', idle, 3));
  });

  test('hidden colour in an unused cell is strayPixels too', () {
    final sheet = validSheet()..set(wave, 2, 30, 30, alpha: 0);

    expect(check(sheet).single.problem, PetSheetProblem.strayPixels);
  });

  test('a transparent pixel with colour in a frame is hiddenColour', () {
    final sheet = validSheet()..set(sad, 1, 5, 5, alpha: 0);
    final issue = check(sheet).single;

    expect(issue.problem, PetSheetProblem.hiddenColour);
    expect((issue.row, issue.frame), (sad, 1));
  });

  test('an empty declared frame is emptyFrame', () {
    final sheet = validSheet()..clear(walk, 2);
    final issue = check(sheet).single;

    expect(issue.problem, PetSheetProblem.emptyFrame);
    expect((issue.state, issue.frame), ('walk', 2));
  });

  test('only faint pixels are still an empty frame', () {
    final sheet = validSheet()
      ..clear(walk, 2)
      ..fill(walk, 2, 20, 20, 10, 10, alpha: 127);

    expect(check(sheet).single.problem, PetSheetProblem.emptyFrame);
  });

  test('a figure under the ground line is belowGround', () {
    final sheet = validSheet()
      ..clear(sad, 0)
      ..figure(sad, 0, bottom: PetSheetSamples.ground);
    final issue = check(sheet).single;

    expect(issue.problem, PetSheetProblem.belowGround);
    expect(issue.toString(), contains('row 3 (sad), frame 0'));
  });

  test('a faint shadow under the ground does not count', () {
    final sheet = validSheet()
      ..fill(sad, 0, 22, PetSheetSamples.ground, 20, 2, alpha: 60);

    expect(check(sheet), isEmpty);
  });

  test('feet within the tolerance stand on the ground', () {
    final sheet = validSheet()
      ..clear(idle, 0)
      ..figure(idle, 0, bottom: PetSheetSamples.ground - 2);

    expect(check(sheet), isEmpty);
  });

  test('a figure floating in idle is offGround', () {
    final sheet = validSheet()
      ..clear(idle, 0)
      ..figure(idle, 0, bottom: PetSheetSamples.ground - 3);
    final issue = check(sheet).single;

    expect(issue.problem, PetSheetProblem.offGround);
    expect((issue.state, issue.frame), ('idle', 0));
  });

  test('a trick may jump in its middle frames', () {
    final sheet = validSheet()
      ..clear(hop, 1)
      ..figure(hop, 1, bottom: 40);

    expect(check(sheet), isEmpty);
  });

  test('a trick starts and ends on the ground', () {
    final sheet = validSheet()
      ..clear(hop, 0)
      ..figure(hop, 0, bottom: 40)
      ..clear(hop, 2)
      ..figure(hop, 2, bottom: 40);

    expect(check(sheet).map((issue) => (issue.problem, issue.frame)), [
      (PetSheetProblem.offGround, 0),
      (PetSheetProblem.offGround, 2),
    ]);
  });

  test('an entry row may leave the ground between its first and last '
      'frame, as a trick', () {
    final sheet = validSheet();
    final entry =
        SampleSheet.valid(
            PetSheetSamples.manifest(
              rows: [
                for (final row in PetSheetSamples.defaultRows)
                  if (row.state == 'sad-enter')
                    const PetSheetRow(
                      state: 'sad-enter',
                      durations: [120, 120, 120],
                      mode: PetSheetMode.once,
                    )
                  else
                    row,
              ],
            ),
          )
          ..clear(sadEnter, 1)
          ..figure(sadEnter, 1, bottom: 40);
    expect(check(entry), isEmpty);

    sheet
      ..clear(sadEnter, 0)
      ..figure(sadEnter, 0, bottom: 40);
    expect(check(sheet).single.problem, PetSheetProblem.offGround);
  });

  test('a looping row never leaves the ground', () {
    final sheet = validSheet()
      ..clear(walk, 1)
      ..figure(walk, 1, bottom: 40);

    expect(check(sheet).single.problem, PetSheetProblem.offGround);
  });

  test('a one-frame trick stands on the ground', () {
    final sheet = validSheet()
      ..clear(wave, 0)
      ..figure(wave, 0, bottom: 40);

    expect(check(sheet).single.problem, PetSheetProblem.offGround);
  });

  test('anything in the safety margin is touchesEdge', () {
    for (final (x, y) in [(0, 30), (63, 30), (30, 1), (30, 62)]) {
      final sheet = validSheet()..set(walk, 1, x, y, alpha: 10);
      final issue = check(sheet).single;

      expect(issue.problem, PetSheetProblem.touchesEdge, reason: '($x, $y)');
      expect((issue.row, issue.frame), (walk, 1));
    }
  });

  test('just inside the margin is fine', () {
    final sheet = validSheet()
      ..set(walk, 1, 2, 30)
      ..set(walk, 1, 61, 30);

    expect(check(sheet), isEmpty);
  });

  test('every problem of every cell is reported', () {
    final sheet = validSheet()
      ..clear(walk, 0)
      ..set(idle, 2, 30, 30)
      ..clear(sad, 1)
      ..figure(sad, 1, bottom: 60);

    expect(check(sheet).map((issue) => issue.problem), [
      PetSheetProblem.emptyFrame,
      PetSheetProblem.strayPixels,
      PetSheetProblem.belowGround,
    ]);
  });

  test('pixels of the wrong length are refused', () {
    expect(() => PetSheetPixels(2, 2, Uint8List(15)), throwsArgumentError);
    expect(() => PetSheetPixels(-1, 2, Uint8List(0)), throwsArgumentError);
  });
}
