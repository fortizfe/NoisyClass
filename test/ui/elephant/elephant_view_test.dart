import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_view.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/elephant/view_models/elephant_view_model.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_painter.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_view.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/pet/pets.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../helpers/pump_app.dart';

/// The elephant theme on the main screen (plan 004, HU-02). What every pet
/// shares is in `test/ui/pet/pets_test.dart`.
void main() {
  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  ListeningViewModel? listening;
  PlaygroundViewModel? playground;
  AlertViewModel? alert;
  ElephantViewModel? elephant;

  setUp(() {
    microphone = FakeMicrophoneService();
    settings = SettingsRepository(
      initial: const AppSettings(themeId: BallThemeId.elephant),
    );
  });

  tearDown(() {
    elephant?.dispose();
    alert?.dispose();
    playground?.dispose();
    listening?.dispose();
  });

  /// The main screen, listening, with the elephant. It never stops moving,
  /// so the tests pump a time instead of settling.
  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
    bool disableAnimations = false,
  }) async {
    final listen = listening = listeningViewModel(
      microphone,
      settings: settings,
    );
    await listen.start();
    final balls = playground = playgroundViewModel(listen, settings: settings);
    final alerts = alert = alertViewModel(listen, balls, settings);
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listen,
      playground: balls,
      alert: alerts,
      settings: settings,
      pets: {
        BallThemeId.elephant: elephant = petViewModel(
          Pets.of(BallThemeId.elephant),
          listen,
          alerts,
          settings,
        ) as ElephantViewModel,
      },
      size: size,
      brightness: brightness,
      locale: locale,
      disableAnimations: disableAnimations,
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Finder painter() => find.byWidgetPredicate(
    (w) => w is CustomPaint && w.painter is ElephantPainter,
  );

  for (final (brightness, palette) in [
    (Brightness.light, FoxLandscapeColors.day),
    (Brightness.dark, FoxLandscapeColors.night),
  ]) {
    testWidgets('${brightness.name}: the elephant on the mountains of the '
        'fox, until its savanna (HU-03)', (tester) async {
      await pumpMain(tester, brightness: brightness);
      expect(find.byType(ElephantView), findsOneWidget);
      expect(painter(), findsOneWidget);
      final painters = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<LandscapePainter>()
          .toList();
      expect(painters, hasLength(LandscapeLayer.values.length));
      for (final painter in painters) {
        expect(painter.landscape, same(MountainScenery.landscape));
        expect(painter.palette, palette);
      }
    });
  }

  testWidgets('elephant ↔ bunny: the other pet takes its place', (
    tester,
  ) async {
    await pumpMain(tester);
    await settings.update(
      settings.settings.copyWith(themeId: BallThemeId.bunny),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.byType(BunnyView), findsOneWidget);
    expect(find.byType(ElephantView), findsNothing);
  });

  for (final (locale, label) in [
    (const Locale('en'), RegExp('little elephant.*meter')),
    (const Locale('es'), RegExp('elefantito.*medidor')),
  ]) {
    testWidgets('screen readers (${locale.languageCode}): one decorative '
        'node that points to the meter', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpMain(tester, locale: locale);
      expect(find.bySemanticsLabel(label), findsOneWidget);
      handle.dispose();
    });
  }

  for (final size in [compactSize, expandedSize, const Size(932, 430)]) {
    testWidgets('$size: the elephant stays inside its area', (tester) async {
      await pumpMain(tester, size: size);
      final area = tester.getRect(painter());
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 500));
        final rect = elephant!.petRect.shift(area.topLeft);
        expect(rect.left, greaterThanOrEqualTo(area.left - 0.5));
        expect(rect.right, lessThanOrEqualTo(area.right + 0.5));
        expect(rect.bottom, closeTo(area.bottom, 0.5));
      }
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in [compactSize, expandedSize]) {
    for (final brightness in Brightness.values) {
      testWidgets('$size, ${brightness.name}: meets the a11y guidelines', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpMain(tester, size: size, brightness: brightness);
        await expectAccessibilityGuidelines(tester);
        handle.dispose();
      });
    }
  }

  testWidgets('reduced motion: it walks without swaying', (tester) async {
    await pumpMain(tester, disableAnimations: true);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(elephant!.pose.sway, 0);
      expect(elephant!.pose.trunkSwing, 0);
    }
  });
}
