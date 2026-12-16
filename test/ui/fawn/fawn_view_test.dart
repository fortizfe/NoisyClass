import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/fawn_landscape_colors.dart';
import 'package:noisyclass/ui/fawn/widgets/snowy_forest_scenery.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/pet/pets.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_view.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../helpers/pump_app.dart';

/// The fawn theme on the main screen, on its snowy Christmas forest with
/// the snow falling (plan 019, HU-02). What every pet shares is in
/// `test/ui/pet/pets_test.dart`.
void main() {
  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  ListeningViewModel? listening;
  PlaygroundViewModel? playground;
  AlertViewModel? alert;
  SheetPetViewModel? fawn;

  setUp(() {
    microphone = FakeMicrophoneService();
    settings = SettingsRepository(
      initial: const AppSettings(themeId: BallThemeId.fawn),
    );
  });

  tearDown(() {
    fawn?.dispose();
    alert?.dispose();
    playground?.dispose();
    listening?.dispose();
  });

  for (final (brightness, palette) in [
    (Brightness.light, FawnLandscapeColors.day),
    (Brightness.dark, FawnLandscapeColors.night),
  ]) {
    testWidgets('${brightness.name}: the fawn on its snowy forest, the snow '
        'in its own layer with the living sky', (tester) async {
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
          BallThemeId.fawn: fawn = petViewModel(
            Pets.of(BallThemeId.fawn),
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
      // One painter a layer, the snow's over the forest and under the sun.
      expect(
        [for (final painter in painters) ...painter.layers],
        [
          LandscapeLayer.sky,
          LandscapeLayer.hills,
          LandscapeLayer.snow,
          LandscapeLayer.orb,
        ],
      );
      for (final painter in painters) {
        expect(painter.landscape, same(SnowyForestScenery.landscape));
        expect(painter.palette, palette);
        // The snow falls with the living sky, like the clouds.
        expect(painter.sky, same(fawn!.sky));
      }
    });
  }
}
