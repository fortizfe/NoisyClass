import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_problem.dart';

import '../../../tool/pet_sheet/check_pet_sheet.dart';
import '../../../tool/pet_sheet/decode_pet_sheet.dart';
import '../../../tool/pet_sheet/pet_sheet_exporter.dart';
import '../../domain/pet_sheet/pet_sheet_samples.dart';
import 'pet_sheet_exporter_test.dart' show BallArt;

/// A PNG that is nearly only a header: it claims [width] × [height] pixels
/// and holds a few bytes of them. Decoding it for real would take
/// gigabytes.
Uint8List headerOnlyPng(int width, int height) {
  Uint8List chunk(String type, List<int> data) {
    final body = [...ascii.encode(type), ...data];
    return Uint8List.fromList([
      ..._be32(data.length),
      ...body,
      ..._be32(_crc32(body)),
    ]);
  }

  return Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // signature
    ...chunk('IHDR', [..._be32(width), ..._be32(height), 8, 6, 0, 0, 0]),
    ...chunk('IDAT', ZLibCodec().encode(Uint8List(64))),
    ...chunk('IEND', const []),
  ]);
}

List<int> _be32(int value) => [
  (value >> 24) & 0xFF,
  (value >> 16) & 0xFF,
  (value >> 8) & 0xFF,
  value & 0xFF,
];

int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('pet_sheet_');
    await PetSheetExporter.exportTo(BallArt(), folder.path);
  });

  tearDown(() => folder.deleteSync(recursive: true));

  String manifest() => '${folder.path}/pet.json';
  File sheet() => File('${folder.path}/sheet.png');

  test('an exported folder is valid', () async {
    expect(await checkPetSheet(manifest()), isEmpty);
  });

  test('a broken manifest reports its problems, the image unread', () async {
    final json = PetSheetSamples.json()..remove('rows');
    File(manifest()).writeAsStringSync(jsonEncode(json));
    sheet().deleteSync();

    expect(
      (await checkPetSheet(manifest())).map((issue) => issue.problem),
      contains(PetSheetProblem.missingField),
    );
  });

  test('a missing image is reported', () async {
    sheet().deleteSync();

    expect(
      (await checkPetSheet(manifest())).single.problem,
      PetSheetProblem.badValue,
    );
  });

  test('an image of absurd size is reported from its header, never '
      'decoded', () async {
    sheet().writeAsBytesSync(headerOnlyPng(30000, 30000));
    final issue = (await checkPetSheet(manifest())).single;

    expect(issue.problem, PetSheetProblem.imageSize);
    expect(issue.detail, contains('30000 × 30000'));
  });

  test('an image that is not one is reported', () async {
    sheet().writeAsStringSync('not an image');

    expect(
      (await checkPetSheet(manifest())).single.problem,
      PetSheetProblem.badValue,
    );
  });

  test('decodePetSheet refuses an image bigger than any sheet', () async {
    expect(await petSheetImageSize(headerOnlyPng(30000, 20)), (30000, 20));
    await expectLater(
      decodePetSheet(headerOnlyPng(30000, 20)),
      throwsFormatException,
    );
  });
}
