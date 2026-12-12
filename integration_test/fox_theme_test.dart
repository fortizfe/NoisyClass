import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/sky_mood.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/pet/pet_models.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_painter.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_view.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';
import 'package:provider/provider.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/fakes/pcm.dart';

/// HU-13 end to end, in real time, with the fox drawn from its sheet since
/// plan 011, HU-03: with the "Little fox" theme (the default) its sheet
/// loads and it is drawn; an alert makes it sad, it stays sad while the
/// noise goes on, and a second of quiet makes it happy; a tap makes it do
/// one of its sheet's tricks; the microphone off puts it to sleep.
///
/// Plan 002, HU-04: the sun follows the fox (sad with the alert, smiling
/// again with the quiet) and the sky turns to night while it sleeps.
/// The fox never stops moving, so nothing settles.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('alert → sad while loud → happy after 1 s of quiet', (
    tester,
  ) async {
    final microphone = FakeMicrophoneService();
    final settings = SettingsRepository(
      // The fox is the default theme: nothing to choose.
      initial: const AppSettings(sustainSeconds: 1),
    );
    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: microphone,
        settings: settings,
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(StartScreen)));
    await tester.tap(find.text(l10n.startButton));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.byType(SheetPetView), findsOneWidget);
    final fox = Provider.of<PetModels>(
      tester.element(find.byType(MainScreen)),
      listen: false,
    ).of(BallThemeId.fox) as SheetPetViewModel;
    expect(fox.activity, PetActivity.walking);

    // Its sheet loads (decoded once, off the UI thread): then it is drawn.
    for (var i = 0; i < 50 && fox.pose == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    expect(fox.pose, isNotNull);
    expect(fox.sheet.failed, isFalse);

    /// [seconds] of loud or silent chunks, one every 100 ms.
    Future<void> sound(double seconds, {required bool loud}) async {
      for (var i = 0; i < (seconds * 10).round(); i++) {
        microphone.emit(loud ? loudPcm() : silentPcm());
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await sound(2, loud: true);
    expect(fox.activity, PetActivity.sad);
    await sound(4, loud: true);
    expect(fox.activity, PetActivity.sad, reason: 'still loud');
    expect(fox.sky.weight(SkyMood.sad), 1, reason: 'the sun is sad too');

    await sound(2, loud: false);
    expect(fox.activity, PetActivity.walking);
    expect(fox.sky.weight(SkyMood.happy), 1, reason: 'the sun smiles');

    // A tap on the fox: one of its sheet's tricks.
    final area = tester.getTopLeft(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is SheetPetPainter,
      ),
    );
    await tester.tapAt(area + fox.petRect.center);
    await tester.pump(const Duration(milliseconds: 100));
    expect(fox.activity, PetActivity.trick);
    expect(fox.trick!.state, startsWith('trick-'));

    // Microphone off: asleep.
    await tester.tap(find.bySemanticsLabel(l10n.micTurnOff));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(fox.activity, PetActivity.sleeping);
    // Night comes in 3 s.
    for (var i = 0; i < 32; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(fox.sky.night, 1);
    expect(fox.sky.weight(SkyMood.asleep), 1);
  });
}
