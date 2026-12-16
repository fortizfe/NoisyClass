import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/penguin_landscape_colors.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/penguin/widgets/ice_floe_scenery.dart';
import 'package:noisyclass/ui/pet/pets.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_view.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../helpers/pump_app.dart';

/// The penguin theme on the main screen, on its polar ice floe (plan 010,
/// HU-04). What every pet shares is in `test/ui/pet/pets_test.dart`.
void main() {
  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  ListeningViewModel? listening;
  PlaygroundViewModel? playground;
  AlertViewModel? alert;
  SheetPetViewModel? penguin;

  setUp(() {
    microphone = FakeMicrophoneService();
    settings = SettingsRepository(
      initial: const AppSettings(themeId: BallThemeId.penguin),
    );
  });

  tearDown(() {
    penguin?.dispose();
    alert?.dispose();
    playground?.dispose();
    listening?.dispose();
  });

  for (final (brightness, palette) in [
    (Brightness.light, PenguinLandscapeColors.day),
    (Brightness.dark, PenguinLandscapeColors.night),
  ]) {
    testWidgets('${brightness.name}: the penguin on its ice floe', (
      tester,
    ) async {
      final listen = listening = listeningViewModel(
        microphone,
        settings: settings,
      );
      await listen.start();
      final balls = playground = playgroundViewModel(
        listen,
        settings: settings,
      );
      final alerts = alert = alertViewModel(listen, balls, settings);
      await pumpApp(
        tester,
        const MainScreen(),
        listening: listen,
        playground: balls,
        alert: alerts,
        settings: settings,
        pets: {
          BallThemeId.penguin: penguin = petViewModel(
            Pets.of(BallThemeId.penguin),
            listen,
            alerts,
            settings,
          ) as SheetPetViewModel,
        },
        brightness: brightness,
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(SheetPetView), findsOneWidget);
      final painters = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<LandscapePainter>()
          .toList();
      // No snow on the ice floe: no snow layer (plan 019, HU-02).
      expect(
        [for (final painter in painters) ...painter.layers],
        unorderedEquals([
          LandscapeLayer.sky,
          LandscapeLayer.hills,
          LandscapeLayer.orb,
        ]),
      );
      for (final painter in painters) {
        expect(painter.landscape, same(IceFloeScenery.landscape));
        expect(painter.palette, palette);
      }
    });
  }
}
