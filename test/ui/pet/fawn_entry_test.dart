import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/l10n/app_localizations_en.dart';
import 'package:noisyclass/l10n/app_localizations_es.dart';
import 'package:noisyclass/ui/pet/pets.dart';

/// The "Little fawn" theme (plan 019, HU-01): its bundled sheet, and the
/// app's texts that must say what its manifest says.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const folder = 'assets/pets/fawn/';

  test('its bundled pet.json reads without problems', () async {
    final parsed = PetSheetManifest.parse(
      await rootBundle.loadString('${folder}pet.json'),
    );

    expect(parsed.issues, isEmpty);
    expect(parsed.manifest!.id, BallThemeId.fawn.name);
  });

  test("the app's name and screen reader label are its manifest's, in "
      'Spanish and in English', () async {
    final manifest = PetSheetManifest.parse(
      await rootBundle.loadString('${folder}pet.json'),
    ).manifest!;
    final es = AppLocalizationsEs();
    final en = AppLocalizationsEn();

    expect((es.themeFawn, en.themeFawn), (manifest.name.es, manifest.name.en));
    expect(
      (es.fawnSemantics, en.fawnSemantics),
      (manifest.semantics.es, manifest.semantics.en),
    );
  });

  test('it comes right after the little penguin in the pets', () {
    final ids = [for (final pet in Pets.all) pet.id];

    expect(ids.indexOf(BallThemeId.fawn), ids.indexOf(BallThemeId.penguin) + 1);
  });

  test('its sheet loads, decoded within the texture limit', () async {
    final repository = PetSheetRepository(folder: folder);
    await repository.load();

    final sheet = repository.sheet!;
    expect(repository.failed, isFalse);
    expect(sheet.image.width, lessThanOrEqualTo(4096));
    expect(sheet.image.height, lessThanOrEqualTo(4096));
    expect(sheet.image.width, sheet.manifest.imageWidth);
    expect(sheet.image.height, sheet.manifest.imageHeight);
  });
}
