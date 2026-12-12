// Validates any pet sheet folder (PNG or WebP) against NoisyClass Pet
// Sheet v1 (docs/pet-sheet-v1.md):
//
//   flutter test tool/pet_sheet/validate_pet_sheet_test.dart \
//     --dart-define=PET_SHEET=path/to/pet.json
//
// It prints every problem and fails if there is any. A test, not a script,
// because decoding images needs Flutter's engine.
import 'package:flutter_test/flutter_test.dart';

import 'check_pet_sheet.dart';

const String _manifestPath = String.fromEnvironment('PET_SHEET');

void main() {
  test(
    'the pet sheet at PET_SHEET is valid',
    () async {
      final issues = await checkPetSheet(_manifestPath);
      // A command-line tool: its report goes to the terminal.
      // ignore: avoid_print
      issues.forEach(print);
      expect(issues, isEmpty, reason: '${issues.length} problems');
    },
    skip: _manifestPath.isEmpty
        ? 'Pass --dart-define=PET_SHEET=path/to/pet.json'
        : false,
  );
}
