import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_view_model.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_painter.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_view.dart';
import 'package:noisyclass/ui/bunny/widgets/meadow_scenery.dart';
import 'package:noisyclass/ui/core/theme/bunny_landscape_colors.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/pet/pets.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_view.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../helpers/pump_app.dart';

/// The bunny theme on the main screen (plan 003, HU-01).
void main() {
  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  ListeningViewModel? listening;
  PlaygroundViewModel? playground;
  AlertViewModel? alert;
  BunnyViewModel? bunny;

  setUp(() {
    microphone = FakeMicrophoneService();
    settings = SettingsRepository(
      initial: const AppSettings(themeId: BallThemeId.bunny),
    );
  });

  tearDown(() {
    bunny?.dispose();
    alert?.dispose();
    playground?.dispose();
    listening?.dispose();
  });

  /// The main screen, listening, with the bunny. The bunny never stops
  /// moving, so the tests pump a time instead of settling.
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
        BallThemeId.bunny: bunny = petViewModel(
          Pets.of(BallThemeId.bunny),
          listen,
          alerts,
          settings,
        ) as BunnyViewModel,
      },
      size: size,
      brightness: brightness,
      locale: locale,
      disableAnimations: disableAnimations,
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Finder painter() => find.byWidgetPredicate(
    (w) => w is CustomPaint && w.painter is BunnyPainter,
  );

  testWidgets('the play area shows the bunny on the landscape, no balls and '
      'no fox', (tester) async {
    await pumpMain(tester);
    expect(find.byType(BunnyView), findsOneWidget);
    expect(find.byType(SheetPetView), findsNothing);
    expect(find.byType(PlaygroundView), findsNothing);
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is LandscapePainter,
      ),
      findsNWidgets(3),
    );
  });

  for (final (brightness, palette) in [
    (Brightness.light, BunnyLandscapeColors.day),
    (Brightness.dark, BunnyLandscapeColors.night),
  ]) {
    testWidgets('${brightness.name}: its own meadow (plan 003, HU-02)', (
      tester,
    ) async {
      await pumpMain(tester, brightness: brightness);
      final painters = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<LandscapePainter>()
          .toList();
      expect(painters, hasLength(LandscapeLayer.values.length));
      for (final painter in painters) {
        expect(painter.landscape, same(MeadowScenery.landscape));
        expect(painter.palette, palette);
      }
    });
  }

  testWidgets('it hops along: frames keep coming and it moves', (tester) async {
    await pumpMain(tester);
    final before = bunny!.frame.value;
    final x = bunny!.petRect.left;
    await tester.pump(const Duration(seconds: 1));
    expect(bunny!.frame.value, greaterThan(before));
    expect(bunny!.petRect.left, isNot(x));
  });

  testWidgets('a tap on the bunny makes it do a trick; elsewhere, nothing', (
    tester,
  ) async {
    await pumpMain(tester, size: expandedSize);
    final area = tester.getTopLeft(painter());
    await tester.tapAt(area + const Offset(4, 4));
    await tester.pump();
    expect(bunny!.activity, PetActivity.walking);
    await tester.tapAt(area + bunny!.petRect.center);
    await tester.pump();
    expect(bunny!.activity, PetActivity.trick);
  });

  testWidgets('fox ↔ bunny: the other pet takes its place', (tester) async {
    await pumpMain(tester);
    await settings.update(settings.settings.copyWith(themeId: BallThemeId.fox));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.byType(SheetPetView), findsOneWidget);
    expect(find.byType(BunnyView), findsNothing);
  });

  testWidgets('screen readers: one decorative node that points to the '
      'meter (ES and EN)', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMain(tester);
    expect(
      find.bySemanticsLabel(RegExp('little bunny.*meter')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('Spanish label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMain(tester, locale: const Locale('es'));
    expect(find.bySemanticsLabel(RegExp('conejito.*medidor')), findsOneWidget);
    handle.dispose();
  });

  for (final size in [compactSize, expandedSize, const Size(932, 430)]) {
    testWidgets('$size: the bunny stays inside its area', (tester) async {
      await pumpMain(tester, size: size);
      final area = tester.getRect(painter());
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 500));
        final rect = bunny!.petRect.shift(area.topLeft);
        expect(rect.left, greaterThanOrEqualTo(area.left - 0.5));
        expect(rect.right, lessThanOrEqualTo(area.right + 0.5));
        expect(rect.bottom, closeTo(area.bottom, 0.5));
        expect(rect.top - bunny!.pose.lift, greaterThanOrEqualTo(area.top));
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

  testWidgets('reduced motion: it never leaves the floor', (tester) async {
    await pumpMain(tester, disableAnimations: true);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(bunny!.pose.lift, 0);
    }
  });
}
