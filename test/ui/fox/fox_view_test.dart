import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/localization_delegates.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet/sky_mood.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_theme.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/fox/view_models/fox_view_model.dart';
import 'package:noisyclass/ui/fox/widgets/fox_painter.dart';
import 'package:noisyclass/ui/fox/widgets/fox_view.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/pet/pets.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../helpers/pump_app.dart';

/// The fox theme on the main screen (HU-13).
void main() {
  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  ListeningViewModel? listening;
  PlaygroundViewModel? playground;
  AlertViewModel? alert;
  FoxViewModel? fox;

  setUp(() {
    microphone = FakeMicrophoneService();
    settings = SettingsRepository();
    listening = null;
  });

  tearDown(() {
    fox?.dispose();
    alert?.dispose();
    playground?.dispose();
    listening?.dispose();
  });

  /// The main screen, listening, with the fox. The fox never stops moving,
  /// so the tests pump a time instead of settling.
  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
    double textScale = 1,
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
        BallThemeId.fox: fox = petViewModel(
          Pets.of(BallThemeId.fox),
          listen,
          alerts,
          settings,
        ) as FoxViewModel,
      },
      size: size,
      brightness: brightness,
      locale: locale,
      textScale: textScale,
      disableAnimations: disableAnimations,
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('the play area shows the fox, not the balls', (tester) async {
    await pumpMain(tester);
    expect(find.byType(FoxView), findsOneWidget);
    expect(find.byType(PlaygroundView), findsNothing);
  });

  testWidgets('it walks: frames keep coming', (tester) async {
    await pumpMain(tester);
    final before = fox!.frame.value;
    final x = fox!.petRect.left;
    await tester.pump(const Duration(milliseconds: 500));
    expect(fox!.frame.value, greaterThan(before));
    expect(fox!.petRect.left, isNot(x));
  });

  testWidgets('a tap on the fox makes it do a trick; elsewhere, nothing', (
    tester,
  ) async {
    await pumpMain(tester, size: expandedSize);
    final area = tester.getTopLeft(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is FoxPainter,
      ),
    );
    await tester.tapAt(area + const Offset(4, 4));
    await tester.pump();
    expect(fox!.activity, PetActivity.walking);
    await tester.tapAt(area + fox!.petRect.center);
    await tester.pump();
    expect(fox!.activity, PetActivity.trick);
  });

  testWidgets('another theme brings the balls back', (tester) async {
    await pumpMain(tester);
    await settings.update(
      settings.settings.copyWith(themeId: BallThemeId.eyes),
    );
    // The cross-fade, then the fox is gone.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.byType(FoxView), findsNothing);
    expect(find.byType(PlaygroundView), findsOneWidget);
  });

  testWidgets('screen readers: one decorative node that points to the '
      'meter (ES and EN)', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMain(tester);
    expect(find.bySemanticsLabel(RegExp('little fox.*meter')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Spanish label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMain(tester, locale: const Locale('es'));
    expect(find.bySemanticsLabel(RegExp('zorrito.*medidor')), findsOneWidget);
    handle.dispose();
  });

  for (final size in [compactSize, expandedSize, const Size(932, 430)]) {
    testWidgets('$size: the fox stays inside its area', (tester) async {
      await pumpMain(tester, size: size);
      // Plan 002, HU-03: the fox walks in the landscape's window.
      final area = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is FoxPainter,
        ),
      );
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 500));
        final rect = fox!.petRect.shift(area.topLeft);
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

  testWidgets('reduced motion: no hops', (tester) async {
    await pumpMain(tester, disableAnimations: true);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(fox!.pose.lift, 0);
    }
  });

  group('mountain landscape (plan 002, HU-03)', () {
    LandscapePainter landscape(WidgetTester tester) => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((paint) => paint.painter)
        .whereType<LandscapePainter>()
        .singleWhere((p) => p.layers.contains(LandscapeLayer.hills));

    final hills = find.byWidgetPredicate(
      (w) =>
          w is CustomPaint &&
          w.painter is LandscapePainter &&
          (w.painter! as LandscapePainter).layers.contains(
            LandscapeLayer.hills,
          ),
    );

    Rect rectOf(WidgetTester tester, Type painter) => tester.getRect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter.runtimeType == painter,
      ),
    );

    testWidgets('light theme: the day scene behind the fox', (tester) async {
      await pumpMain(tester);
      expect(landscape(tester).palette, FoxLandscapeColors.day);
      // Plan 003, HU-02: the fox keeps its mountains.
      expect(landscape(tester).landscape, same(MountainScenery.landscape));
    });

    testWidgets('dark theme: the night scene', (tester) async {
      await pumpMain(tester, brightness: Brightness.dark);
      expect(landscape(tester).palette, FoxLandscapeColors.night);
    });

    testWidgets('a ball theme has no landscape', (tester) async {
      await settings.update(
        settings.settings.copyWith(themeId: BallThemeId.colorBalls),
      );
      await pumpMain(tester);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is LandscapePainter,
        ),
        findsNothing,
      );
    });

    for (final (size, margin) in [
      (compactSize, AppSpacing.screenCompact),
      (expandedSize, AppSpacing.screenExpanded),
    ]) {
      testWidgets('$size: a rounded window with the margin of the meter '
          'strip; the fox walks on its meadow', (tester) async {
        await pumpMain(tester, size: size);
        final area = tester.getRect(find.byType(FoxView));
        final scene = tester.getRect(hills);
        expect(scene.left, closeTo(area.left + margin, 0.01));
        expect(scene.right, closeTo(area.right - margin, 0.01));
        expect(scene.bottom, closeTo(area.bottom - margin, 0.01));
        // The fox draws in the same window: its floor is the landscape's.
        expect(rectOf(tester, FoxPainter), scene);
        expect(fox!.pose.rect.bottom + scene.top, closeTo(scene.bottom, 0.01));
        final clip = tester.widget<ClipRRect>(
          find.ancestor(of: hills, matching: find.byType(ClipRRect)),
        );
        expect(clip.borderRadius, BorderRadius.circular(AppRadii.panel));
      });
    }

    testWidgets('light ↔ dark: a short fade from day to night, no jump', (
      tester,
    ) async {
      final brightness = ValueNotifier(Brightness.light);
      final listen = listening = listeningViewModel(
        microphone,
        settings: settings,
      );
      final alerts = alert = alertViewModel(
        listen,
        playground = playgroundViewModel(listen, settings: settings),
        settings,
      );
      final model = fox = FoxViewModel(
        listening: listen,
        alert: alerts,
        settings: settings,
        random: math.Random(1),
      );
      await tester.pumpWidget(
        ValueListenableBuilder(
          valueListenable: brightness,
          builder: (context, value, _) => Theme(
            data: value == Brightness.light
                ? AppTheme.light()
                : AppTheme.dark(),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: MediaQuery(
                data: const MediaQueryData(size: compactSize),
                child: Localizations(
                  locale: const Locale('en'),
                  delegates: appLocalizationsDelegates,
                  child: FoxView(viewModel: model),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(landscape(tester).palette, FoxLandscapeColors.day);

      brightness.value = Brightness.dark;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final halfway = landscape(tester).palette;
      expect(halfway, isNot(FoxLandscapeColors.day));
      expect(halfway, isNot(FoxLandscapeColors.night));
      expect(halfway.stars, inExclusiveRange(0, 1));

      await tester.pump(const Duration(milliseconds: 400));
      expect(landscape(tester).palette, FoxLandscapeColors.night);
      brightness.dispose();
    });

    testWidgets('screen readers: the landscape adds no nodes', (tester) async {
      await pumpMain(tester);
      expect(
        find.descendant(
          of: find.byType(FoxView),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.label != null,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the still landscape has its own layer inside the fox '
        'view, apart from the fox: the fox frames do not repaint it', (
      tester,
    ) async {
      await pumpMain(tester);
      Finder boundaryOf(bool Function(CustomPainter?) painter) => find.ancestor(
        of: find.byWidgetPredicate(
          (w) => w is CustomPaint && painter(w.painter),
        ),
        matching: find.descendant(
          of: find.byType(FoxView),
          matching: find.byType(RepaintBoundary),
        ),
      );
      final scene = boundaryOf(
        (p) => p is LandscapePainter && p.layers.contains(LandscapeLayer.hills),
      );
      final walker = boundaryOf((p) => p is FoxPainter);
      expect(scene, findsOneWidget);
      expect(walker, findsOneWidget);
      expect(
        tester.renderObject(scene),
        isNot(same(tester.renderObject(walker))),
      );
      // The fox's frames repaint only its painter: the landscape's widget
      // is not even rebuilt.
      final before = landscape(tester);
      await tester.pump(const Duration(milliseconds: 200));
      expect(landscape(tester), same(before));
    });

    testWidgets('three layers, each its own: the sky and the sun follow the '
        "sky's frames, the hills the night's (plan 002, HU-04)", (
      tester,
    ) async {
      await pumpMain(tester);
      final painters = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byType(FoxView),
              matching: find.byType(CustomPaint),
            ),
          )
          .map((p) => p.painter)
          .whereType<LandscapePainter>()
          .toList();
      expect(painters.map((p) => p.layers.single), LandscapeLayer.values);
      for (final painter in painters) {
        expect(painter.sky, same(fox!.sky));
      }
      for (final layer in LandscapeLayer.values) {
        expect(
          find.ancestor(
            of: find.byWidgetPredicate(
              (w) =>
                  w is CustomPaint &&
                  w.painter is LandscapePainter &&
                  (w.painter! as LandscapePainter).layers.single == layer,
            ),
            matching: find.byType(RepaintBoundary),
          ),
          findsWidgets,
        );
      }
    });
  });

  testWidgets('asleep, back on screen with reduced motion: the sky is a '
      'still, smiling day from the first frame (PR #16 review)', (
    tester,
  ) async {
    await pumpMain(tester, disableAnimations: true);
    await listening!.toggleMicrophone();
    await tester.pump(const Duration(milliseconds: 100));
    expect(fox!.activity, PetActivity.sleeping);
    // While another theme is shown the sky does not move; coming back, it
    // must not start from the old, animated look.
    fox!.sky.settle(activity: PetActivity.sleeping, animated: true);
    fox!.reducedMotion = false;
    await settings.update(
      settings.settings.copyWith(themeId: BallThemeId.colorBalls),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.byType(FoxView), findsNothing);
    await settings.update(settings.settings.copyWith(themeId: BallThemeId.fox));
    await tester.pump();
    expect(fox!.sky.night, 0);
    expect(fox!.sky.weight(SkyMood.happy), 1);
  });
}
