import 'dart:io';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_issue.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_problem.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_validator.dart';

import 'decode_pet_sheet.dart';

/// Everything wrong with the pet sheet folder whose `pet.json` is at
/// [manifestPath]: its manifest, then its image. The image's size is read
/// from its header and compared with the manifest before it is decoded, so
/// an image of absurd size is reported, never decoded.
Future<List<PetSheetIssue>> checkPetSheet(String manifestPath) async {
  final manifestFile = File(manifestPath);
  final parsed = PetSheetManifest.parse(manifestFile.readAsStringSync());
  final manifest = parsed.manifest;
  if (manifest == null) return parsed.issues;

  final image = File('${manifestFile.parent.path}/${manifest.image}');
  if (!image.existsSync()) {
    return [
      PetSheetIssue(
        PetSheetProblem.badValue,
        '"image" names "${manifest.image}", which is not next to pet.json',
      ),
    ];
  }
  final bytes = image.readAsBytesSync();
  final int width;
  final int height;
  try {
    (width, height) = await petSheetImageSize(bytes);
  } on Exception catch (error) {
    return [
      PetSheetIssue(
        PetSheetProblem.badValue,
        '"${manifest.image}" is not a PNG or WebP image ($error)',
      ),
    ];
  }
  if (width != manifest.imageWidth || height != manifest.imageHeight) {
    return [
      PetSheetIssue(
        PetSheetProblem.imageSize,
        'the image is $width × $height px; the manifest needs '
        '${manifest.imageWidth} × ${manifest.imageHeight}',
      ),
    ];
  }
  return PetSheetValidator.check(manifest, await decodePetSheet(bytes));
}
