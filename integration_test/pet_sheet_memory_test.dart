import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/pet/pet_models.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_preview_painter.dart';
import 'package:noisyclass/ui/settings/widgets/settings_panel.dart';
import 'package:noisyclass/ui/settings/widgets/theme_card.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';
import 'package:provider/provider.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';

/// Plan 011, HU-04 end to end, with the real sheets: a whole sheet decoded
/// is about 50 MB, so only the pet on screen keeps its own. Opening the
/// theme picker decodes the others one at a time just to cut their still
/// image, and choosing another pet releases the first one's sheet.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the picker opened and closed, and another pet chosen: one '
      'whole sheet kept, never more than two at once', (tester) async {
    final settings = SettingsRepository();
    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: FakeMicrophoneService(),
        settings: settings,
      ),
    );
    await tester.pumpAndSettle();
    PetSheetRepository.resetCounts();

    /// Pumps in real time until [done], for at most 10 s.
    Future<void> until(bool Function() done) async {
      for (var i = 0; i < 100 && !done(); i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(done(), isTrue);
    }

    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    await tester.tap(find.text(l10n.startButton));
    await until(() => find.byType(MainScreen).evaluate().isNotEmpty);
    SheetPetViewModel pet(BallThemeId id) => Provider.of<PetModels>(
      tester.element(find.byType(MainScreen)),
      listen: false,
    ).of(id) as SheetPetViewModel;
    final fox = pet(BallThemeId.fox);
    await until(() => fox.pose != null);
    expect(PetSheetRepository.liveSheets, 1, reason: 'the fox on screen');

    // The theme picker: every sheet pet shows its still image.
    await tester.tap(find.bySemanticsLabel(l10n.settingsTitle).first);
    await until(() => find.byType(SettingsPanel).evaluate().isNotEmpty);
    await tester.ensureVisible(find.byType(ThemeCard).last);
    Iterable<SheetPetPreviewPainter> previews() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((paint) => paint.painter)
        .whereType<SheetPetPreviewPainter>();
    await until(
      () =>
          previews().length >= 3 &&
          previews().every((p) => p.sheet.preview != null),
    );
    expect(PetSheetRepository.liveSheets, 1, reason: 'only the fox, whole');
    expect(PetSheetRepository.mostLiveSheets, 2);

    // Another pet: the bunny comes on, the fox's sheet goes.
    final bunnyCard = find.widgetWithText(ThemeCard, l10n.themeBunny);
    await tester.ensureVisible(bunnyCard);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(bunnyCard);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    final bunny = pet(BallThemeId.bunny);
    await until(
      () => bunny.pose != null && find.byType(SettingsPanel).evaluate().isEmpty,
    );
    expect(fox.sheet.sheet, isNull);
    expect(PetSheetRepository.liveSheets, 1, reason: 'only the bunny');
    expect(PetSheetRepository.mostLiveSheets, 2);
    // For the PR: the sheets decoded now and at most, and their size.
    // ignore: avoid_print
    print(
      'NOISYCLASS_SHEETS live=${PetSheetRepository.liveSheets} '
      'most=${PetSheetRepository.mostLiveSheets}',
    );
  });
}
