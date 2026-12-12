import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_preview_painter.dart';
import 'package:noisyclass/ui/core/theme/bunny_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/elephant_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/kitten_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/panda_landscape_colors.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_preview_painter.dart';
import 'package:noisyclass/ui/fox/widgets/fox_preview_painter.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_preview_painter.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/panda/widgets/panda_preview_painter.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/skins/ball_skins.dart';
import 'package:noisyclass/ui/playground/skins/face_ball_skin.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/settings_panel.dart';
import 'package:noisyclass/ui/settings/widgets/settings_slider_row.dart';
import 'package:noisyclass/ui/settings/widgets/theme_card.dart';
import 'package:noisyclass/ui/settings/widgets/theme_preview_painter.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

/// The theme picker of the settings (HU-06) with the four themes of balls
/// (HU-08 T08.1), the fox (HU-13), the bunny (plan 003, HU-01), the
/// elephant (plan 004, HU-02), the panda (plan 008, HU-01) and the kitten
/// (plan 009, HU-01).
void main() {
  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late PlaygroundViewModel playground;
  late SettingsViewModel panel;
  var created = false;

  // Plan 004, HU-01: the pets first, then the balls.
  const englishPets = [
    'Little fox',
    'Little bunny',
    'Little elephant',
    'Little panda',
    'Kitten',
  ];
  const englishBalls = ['Colored balls', 'Faces', 'Numbers', 'Eyes'];
  const english = [...englishPets, ...englishBalls];
  const spanish = [
    'Zorrito',
    'Conejito',
    'Elefantito',
    'Pandita',
    'Gatito',
    'Bolas de colores',
    'Caras',
    'Números',
    'Ojos',
  ];

  setUp(() {
    microphone = FakeMicrophoneService();
    settings = ballSettingsRepository();
    created = false;
  });

  tearDown(() {
    if (!created) return;
    panel.dispose();
    playground.dispose();
    listening.dispose();
  });

  /// The main screen with the settings open, scrolled to the themes.
  Future<void> openThemes(
    WidgetTester tester, {
    Size size = compactSize,
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    // A pet never stops walking: with it, wait a while instead of settling.
    Future<void> settle() => settings.settings.themeId.isPet
        ? tester.pump(const Duration(seconds: 1))
        : tester.pumpAndSettle();
    listening = listeningViewModel(microphone, settings: settings);
    playground = playgroundViewModel(listening, settings: settings);
    panel = settingsViewModel(settings, microphone, playground);
    created = true;
    await listening.start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening,
      playground: playground,
      settings: settings,
      settingsModel: panel,
      size: size,
      locale: locale,
      brightness: brightness,
      textScale: textScale,
    );
    await tester.tap(
      find.bySemanticsLabel(
        locale.languageCode == 'es' ? 'Ajustes' : 'Settings',
      ),
    );
    await settle();
    expect(find.byType(SettingsPanel), findsOneWidget);
    await tester.ensureVisible(find.byType(ThemeCard).last);
    await settle();
  }

  Finder card(String name) => find.widgetWithText(ThemeCard, name);

  Finder sliderOf(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is SettingsSliderRow && widget.label == label,
    ),
    matching: find.byType(Slider),
  );

  Future<void> tabTo(WidgetTester tester, Finder target) async {
    final element = tester.element(target);
    for (var i = 0; i < 60; i++) {
      final focused = FocusManager.instance.primaryFocus?.context;
      var inside = false;
      focused?.visitAncestorElements((ancestor) {
        inside = ancestor == element;
        return !inside;
      });
      if (focused == element || inside) return;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    fail('Could not reach $target with Tab');
  }

  group('"Pet size" (plan 002, HU-02; plan 003)', () {
    testWidgets('with the fox: under the themes, announced with its value; '
        'the arrow keys move it one step of 5 %', (tester) async {
      final handle = tester.ensureSemantics();
      settings = SettingsRepository();
      await openThemes(tester);
      final slider = sliderOf('Pet size');
      expect(slider, findsOneWidget);
      expect(
        tester.getRect(slider).top,
        greaterThan(tester.getRect(find.byType(ThemeCard).last).bottom),
      );
      expect(
        tester.getSemantics(slider),
        isSemantics(label: 'Pet size', value: '30%', isSlider: true),
      );

      await tabTo(tester, slider);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(settings.settings.petSize, 0.35);
      expect(find.text('35%'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('in Spanish', (tester) async {
      settings = SettingsRepository();
      await openThemes(tester, locale: const Locale('es'));
      expect(sliderOf('Tamaño de la mascota'), findsOneWidget);
      expect(find.text('30 %'), findsOneWidget);
    });

    testWidgets('hidden with the balls; back with its value with the fox', (
      tester,
    ) async {
      await settings.update(ballDefaults.copyWith(petSize: 0.5));
      await openThemes(tester);
      expect(find.text('Pet size', skipOffstage: false), findsNothing);

      await tester.ensureVisible(card('Little fox'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(card('Little fox'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(sliderOf('Pet size'), findsOneWidget);
      expect(find.text('50%', skipOffstage: false), findsOneWidget);
    });

    for (final (name, size) in [
      ('compact', compactSize),
      ('expanded', expandedSize),
    ]) {
      testWidgets('$name at 200 % text: nothing overflows', (tester) async {
        settings = SettingsRepository();
        await openThemes(tester, size: size, textScale: 2);
        expect(tester.takeException(), isNull);
        expect(sliderOf('Pet size'), findsOneWidget);
      });
    }
  });

  group('"Animated background" (plan 002, HU-04)', () {
    Finder switchOf(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byType(SwitchListTile),
    );

    testWidgets('with the fox: on by default, announced with its state; '
        'space turns it off and saves it', (tester) async {
      final handle = tester.ensureSemantics();
      settings = SettingsRepository();
      await openThemes(tester);
      final row = switchOf('Animated background');
      expect(row, findsOneWidget);
      expect(
        tester.getSemantics(row),
        isSemantics(
          label: 'Animated background',
          hasToggledState: true,
          isToggled: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(tester.getSize(row).height, greaterThanOrEqualTo(48));

      await tabTo(tester, row);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump(const Duration(milliseconds: 300));
      expect(settings.settings.animatedBackground, isFalse);
      handle.dispose();
    });

    testWidgets('in Spanish', (tester) async {
      settings = SettingsRepository();
      await openThemes(tester, locale: const Locale('es'));
      expect(switchOf('Fondo animado'), findsOneWidget);
    });

    testWidgets('hidden with the balls; its value is kept', (tester) async {
      await settings.update(ballDefaults.copyWith(animatedBackground: false));
      await openThemes(tester);
      expect(
        find.text('Animated background', skipOffstage: false),
        findsNothing,
      );
      await tester.ensureVisible(card('Little fox'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(card('Little fox'));
      await tester.pump(const Duration(milliseconds: 500));
      final row = tester.widget<SwitchListTile>(
        switchOf('Animated background'),
      );
      expect(row.value, isFalse);
    });

    for (final (name, size) in [
      ('compact', compactSize),
      ('expanded', expandedSize),
    ]) {
      testWidgets('$name at 200 % text: nothing overflows', (tester) async {
        settings = SettingsRepository();
        await openThemes(tester, size: size, textScale: 2);
        expect(tester.takeException(), isNull);
        expect(switchOf('Animated background'), findsOneWidget);
      });
    }
  });

  group('two groups: "Pets" first, then "Balls" (plan 004, HU-01)', () {
    for (final (locale, theme, pets, balls) in [
      (const Locale('en'), 'Theme', 'Pets', 'Balls'),
      (const Locale('es'), 'Tema', 'Mascotas', 'Bolas'),
    ]) {
      testWidgets('${locale.languageCode}: each title is a heading, above '
          'its own cards', (tester) async {
        final handle = tester.ensureSemantics();
        await openThemes(tester, locale: locale);
        final names = locale.languageCode == 'en' ? english : spanish;
        final petsTitle = tester.getRect(find.text(pets));
        final ballsTitle = tester.getRect(find.text(balls));
        final fox = tester.getRect(card(names[0]));
        final bunny = tester.getRect(card(names[1]));
        final lastPet = tester.getRect(card(names[englishPets.length - 1]));
        final firstBall = tester.getRect(card(names[englishPets.length]));
        expect(petsTitle.bottom, lessThanOrEqualTo(fox.top));
        expect(bunny.top, fox.top);
        expect(ballsTitle.top, greaterThanOrEqualTo(lastPet.bottom));
        expect(ballsTitle.bottom, lessThanOrEqualTo(firstBall.top));
        // "Theme" above them is a heading too.
        for (final title in [theme, pets, balls]) {
          expect(
            tester.getSemantics(find.text(title)),
            isSemantics(label: title, isHeader: true),
            reason: title,
          );
        }
        handle.dispose();
      });
    }

    testWidgets('Tab goes from the last pet to the first ball: the titles '
        'are not stops', (tester) async {
      await openThemes(tester);
      await tabTo(tester, card('Kitten'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus!.context!;
      var inside = false;
      focused.visitAncestorElements((ancestor) {
        inside = ancestor == tester.element(card('Colored balls'));
        return !inside;
      });
      expect(inside, isTrue);
    });

    for (final size in [compactSize, expandedSize]) {
      testWidgets('$size at 200 % text: the titles fit', (tester) async {
        await openThemes(
          tester,
          size: size,
          locale: const Locale('es'),
          textScale: 2,
        );
        expect(find.text('Mascotas'), findsOneWidget);
        expect(find.text('Bolas'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('lists the nine themes', () {
    for (final (locale, names) in [
      (const Locale('en'), english),
      (const Locale('es'), spanish),
    ]) {
      testWidgets('with their names (${locale.languageCode}), two per row', (
        tester,
      ) async {
        await openThemes(tester, locale: locale);
        expect(find.byType(ThemeCard), findsNWidgets(9));
        final rects = [for (final name in names) tester.getRect(card(name))];
        // Picker order: left to right, then the next row; the pets (the
        // fox, the bunny, the elephant, the panda, then the kitten alone
        // in its row) first, the balls after them, starting a row of their
        // own.
        expect(rects[0].top, rects[1].top);
        expect(rects[0].left, lessThan(rects[1].left));
        expect(rects[2].top, greaterThan(rects[0].bottom - 1));
        expect(rects[2].left, rects[0].left);
        expect(rects[2].top, rects[3].top);
        expect(rects[4].top, greaterThan(rects[2].bottom - 1));
        expect(rects[4].left, rects[0].left);
        expect(rects[5].top, greaterThan(rects[4].bottom - 1));
        expect(rects[5].left, rects[0].left);
        expect(rects[5].top, rects[6].top);
        expect(rects[7].top, greaterThan(rects[5].bottom - 1));
        expect(rects[7].top, rects[8].top);
        expect(rects[7].left, lessThan(rects[8].left));
      });
    }
  });

  testWidgets('each card previews its own theme', (tester) async {
    await openThemes(tester);
    for (final (i, skin) in BallSkins.all.indexed) {
      final preview = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: card(englishBalls[i]),
              matching: find.byType(CustomPaint),
            ),
          )
          .map((paint) => paint.painter)
          .whereType<ThemePreviewPainter>()
          .single;
      expect(preview.skin, same(skin), reason: englishBalls[i]);
    }
  });

  group('the fox (HU-13)', () {
    testWidgets('its card previews the fox', (tester) async {
      await openThemes(tester);
      final previews = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: card('Little fox'),
              matching: find.byType(CustomPaint),
            ),
          )
          .map((paint) => paint.painter)
          .whereType<FoxPreviewPainter>();
      expect(previews, hasLength(1));
    });

    for (final (brightness, palette) in [
      (Brightness.light, FoxLandscapeColors.day),
      (Brightness.dark, FoxLandscapeColors.night),
    ]) {
      testWidgets('${brightness.name}: the fox stands on a small landscape '
          '(plan 002, HU-03)', (tester) async {
        await openThemes(tester, brightness: brightness);
        final preview = tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: card('Little fox'),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((paint) => paint.painter)
            .whereType<FoxPreviewPainter>()
            .single;
        expect(preview.palette, palette);
      });
    }

    testWidgets('choosing it saves it and marks it; sensitivity and number '
        'of balls hide, and come back unchanged with another theme', (
      tester,
    ) async {
      await settings.update(
        ballDefaults.copyWith(sensitivity: 1.5, ballCount: () => 40),
      );
      await openThemes(tester);
      expect(find.text('Sensitivity', skipOffstage: false), findsOneWidget);

      await tester.ensureVisible(card('Little fox'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(card('Little fox'));
      // The fox never stops moving: no settling.
      await tester.pump(const Duration(milliseconds: 500));
      expect(settings.settings.themeId, BallThemeId.fox);
      expect(
        find.descendant(
          of: card('Little fox'),
          matching: find.byIcon(Icons.check_circle_rounded),
        ),
        findsOneWidget,
      );
      expect(find.text('Sensitivity', skipOffstage: false), findsNothing);
      expect(find.text('Number of balls', skipOffstage: false), findsNothing);
      expect(find.text('Automatic', skipOffstage: false), findsNothing);

      await tester.ensureVisible(card('Faces'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(card('Faces'));
      // The cross-fade takes the fox away; then the balls can settle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('Sensitivity', skipOffstage: false), findsOneWidget);
      expect(find.text('Number of balls', skipOffstage: false), findsOneWidget);
      expect(settings.settings.sensitivity, 1.5);
      expect(settings.settings.ballCount, 40);
    });
  });

  group('the elephant (plan 004, HU-02)', () {
    for (final (brightness, palette) in [
      (Brightness.light, ElephantLandscapeColors.day),
      (Brightness.dark, ElephantLandscapeColors.night),
    ]) {
      testWidgets('${brightness.name}: its card previews the elephant on '
          'its savanna (HU-03)', (tester) async {
        await openThemes(tester, brightness: brightness);
        final preview = tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: card('Little elephant'),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((paint) => paint.painter)
            .whereType<ElephantPreviewPainter>()
            .single;
        expect(preview.palette, palette);
      });
    }

    testWidgets('after the bunny; choosing it saves it and marks it, with '
        'the pet rows and their shared values', (tester) async {
      await settings.update(ballDefaults.copyWith(petSize: 0.45));
      await openThemes(tester, locale: const Locale('es'));
      expect(
        tester.getRect(card('Elefantito')).top,
        greaterThan(tester.getRect(card('Conejito')).bottom - 1),
      );
      await tester.ensureVisible(card('Elefantito'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(card('Elefantito'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(settings.settings.themeId, BallThemeId.elephant);
      expect(
        find.descendant(
          of: card('Elefantito'),
          matching: find.byIcon(Icons.check_circle_rounded),
        ),
        findsOneWidget,
      );
      expect(find.text('Sensibilidad', skipOffstage: false), findsNothing);
      expect(
        tester.widget<Slider>(sliderOf('Tamaño de la mascota')).value,
        0.45,
      );
    });
  });

  group('the kitten (plan 009, HU-01)', () {
    for (final (brightness, palette) in [
      (Brightness.light, KittenLandscapeColors.day),
      (Brightness.dark, KittenLandscapeColors.night),
    ]) {
      testWidgets('${brightness.name}: its card previews the kitten on its '
          'city rooftops (HU-02)', (tester) async {
        await openThemes(tester, brightness: brightness);
        final preview = tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: card('Kitten'),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((paint) => paint.painter)
            .whereType<KittenPreviewPainter>()
            .single;
        expect(preview.palette, palette);
      });
    }

    testWidgets('after the panda; choosing it saves it and marks it, with '
        'the pet rows and their shared values', (tester) async {
      await settings.update(
        ballDefaults.copyWith(petSize: 0.45, animatedBackground: false),
      );
      await openThemes(tester, locale: const Locale('es'));
      expect(
        tester.getRect(card('Gatito')).top,
        greaterThan(tester.getRect(card('Pandita')).bottom - 1),
      );
      await tester.ensureVisible(card('Gatito'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(card('Gatito'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(settings.settings.themeId, BallThemeId.kitten);
      expect(
        find.descendant(
          of: card('Gatito'),
          matching: find.byIcon(Icons.check_circle_rounded),
        ),
        findsOneWidget,
      );
      expect(find.text('Sensibilidad', skipOffstage: false), findsNothing);
      expect(find.text('Número de bolas', skipOffstage: false), findsNothing);
      expect(
        tester.widget<Slider>(sliderOf('Tamaño de la mascota')).value,
        0.45,
      );
      expect(settings.settings.animatedBackground, isFalse);
    });
  });

  group('the panda (plan 008, HU-01)', () {
    for (final (brightness, palette) in [
      (Brightness.light, PandaLandscapeColors.day),
      (Brightness.dark, PandaLandscapeColors.night),
    ]) {
      testWidgets('${brightness.name}: its card previews the panda in its '
          'bamboo forest (HU-02)', (tester) async {
        await openThemes(tester, brightness: brightness);
        final preview = tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: card('Little panda'),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((paint) => paint.painter)
            .whereType<PandaPreviewPainter>()
            .single;
        expect(preview.palette, palette);
      });
    }

    testWidgets('after the elephant; choosing it saves it and marks it, with '
        'the pet rows and their shared values', (tester) async {
      await settings.update(
        ballDefaults.copyWith(petSize: 0.45, animatedBackground: false),
      );
      await openThemes(tester, locale: const Locale('es'));
      expect(
        tester.getRect(card('Pandita')).left,
        greaterThan(tester.getRect(card('Elefantito')).right - 1),
      );
      expect(
        tester.getRect(card('Pandita')).top,
        tester.getRect(card('Elefantito')).top,
      );
      await tester.ensureVisible(card('Pandita'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(card('Pandita'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(settings.settings.themeId, BallThemeId.panda);
      expect(
        find.descendant(
          of: card('Pandita'),
          matching: find.byIcon(Icons.check_circle_rounded),
        ),
        findsOneWidget,
      );
      expect(find.text('Sensibilidad', skipOffstage: false), findsNothing);
      expect(find.text('Número de bolas', skipOffstage: false), findsNothing);
      expect(
        tester.widget<Slider>(sliderOf('Tamaño de la mascota')).value,
        0.45,
      );
      expect(settings.settings.animatedBackground, isFalse);
    });
  });

  group('the bunny (plan 003, HU-01)', () {
    for (final (brightness, palette) in [
      (Brightness.light, BunnyLandscapeColors.day),
      (Brightness.dark, BunnyLandscapeColors.night),
    ]) {
      testWidgets('${brightness.name}: its card previews the bunny on a '
          'small copy of its meadow (HU-02)', (tester) async {
        await openThemes(tester, brightness: brightness);
        final preview = tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: card('Little bunny'),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((paint) => paint.painter)
            .whereType<BunnyPreviewPainter>()
            .single;
        expect(preview.palette, palette);
      });
    }

    testWidgets('choosing it saves it and marks it; the ball rows hide and '
        'the pet rows show, with the values of the fox', (tester) async {
      await settings.update(
        ballDefaults.copyWith(petSize: 0.45, animatedBackground: false),
      );
      await openThemes(tester);
      await tester.ensureVisible(card('Little bunny'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(card('Little bunny'));
      // The bunny never stops moving: no settling.
      await tester.pump(const Duration(milliseconds: 500));
      expect(settings.settings.themeId, BallThemeId.bunny);
      expect(
        find.descendant(
          of: card('Little bunny'),
          matching: find.byIcon(Icons.check_circle_rounded),
        ),
        findsOneWidget,
      );
      expect(find.text('Sensitivity', skipOffstage: false), findsNothing);
      expect(find.text('Number of balls', skipOffstage: false), findsNothing);
      expect(sliderOf('Pet size'), findsOneWidget);
      expect(tester.widget<Slider>(sliderOf('Pet size')).value, 0.45);
      expect(
        tester
            .widget<SwitchListTile>(
              find.widgetWithText(
                SwitchListTile,
                'Animated background',
                skipOffstage: false,
              ),
            )
            .value,
        isFalse,
      );
    });

    testWidgets('a new size with the bunny is the size of the fox too', (
      tester,
    ) async {
      await settings.update(ballDefaults.copyWith(themeId: BallThemeId.bunny));
      await openThemes(tester);
      await tester.ensureVisible(sliderOf('Pet size'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.drag(sliderOf('Pet size'), const Offset(2000, 0));
      await tester.pump(const Duration(milliseconds: 500));
      expect(settings.settings.petSize, AppSettings.maxPetSize);
      await tester.ensureVisible(card('Little fox'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(card('Little fox'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.widget<Slider>(sliderOf('Pet size')).value, 0.6);
    });
  });

  group('the preview', () {
    test('three calm balls of the skin, in its preview variants', () {
      for (final brightness in Brightness.values) {
        final spy = _SpySkin();
        final recorder = ui.PictureRecorder();
        ThemePreviewPainter(
          skin: spy,
          brightness: brightness,
        ).paint(Canvas(recorder), const Size(160, 72));
        recorder.endRecording().dispose();
        expect(spy.painted, [
          for (final v in spy.previewVariants) (v, BallMood.calm, brightness),
        ]);
      }
    });

    test('faces: three colours and three expressions', () {
      const faces = FaceBallSkin();
      final variants = faces.previewVariants;
      expect(variants, hasLength(3));
      // Variant v: tone v ~/ 6, expression v % 6.
      expect(variants.map((v) => v ~/ 6).toSet(), hasLength(3));
      expect(variants.map((v) => v % 6).toSet(), hasLength(3));
    });

    test('the others: their first three looks (1, 2, 3 for numbers)', () {
      for (final skin in BallSkins.all.where((s) => s is! FaceBallSkin)) {
        expect(skin.previewVariants, [0, 1, 2], reason: skin.id.name);
      }
    });
  });

  group('the chosen theme', () {
    for (final (i, id) in [
      BallThemeId.colorBalls,
      BallThemeId.faces,
      BallThemeId.numbers,
      BallThemeId.eyes,
    ].indexed) {
      testWidgets('${id.name}: a check mark (not colour alone), announced '
          'as selected', (tester) async {
        final handle = tester.ensureSemantics();
        await settings.update(AppSettings(themeId: id));
        await openThemes(tester);
        final check = find.byIcon(Icons.check_circle_rounded);
        expect(check, findsOneWidget);
        expect(
          find.descendant(of: card(englishBalls[i]), matching: check),
          findsOneWidget,
        );
        for (final name in english) {
          expect(
            tester.getSemantics(find.bySemanticsLabel(name)),
            isSemantics(isSelected: name == englishBalls[i], isButton: true),
            reason: name,
          );
        }
        handle.dispose();
      });
    }

    testWidgets('a new install (plan 002, HU-01): the fox, with the check '
        'mark, announced as selected; the ball rows hidden', (tester) async {
      final handle = tester.ensureSemantics();
      settings = SettingsRepository();
      await openThemes(tester);
      expect(
        find.descendant(
          of: card('Little fox'),
          matching: find.byIcon(Icons.check_circle_rounded),
        ),
        findsOneWidget,
      );
      for (final name in english) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(name)),
          isSemantics(isSelected: name == 'Little fox', isButton: true),
          reason: name,
        );
      }
      expect(find.text('Sensitivity', skipOffstage: false), findsNothing);
      expect(find.text('Number of balls', skipOffstage: false), findsNothing);
      handle.dispose();
    });

    testWidgets('announced in Spanish too', (tester) async {
      final handle = tester.ensureSemantics();
      await settings.update(const AppSettings(themeId: BallThemeId.numbers));
      await openThemes(tester, locale: const Locale('es'));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Números')),
        isSemantics(isSelected: true, isButton: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Caras')),
        isSemantics(isSelected: false, isButton: true),
      );
      handle.dispose();
    });
  });

  testWidgets('choosing a theme saves it and the balls change', (tester) async {
    await openThemes(tester);
    // The themes of balls (the fox has its own test).
    const names = englishBalls;
    for (final (i, skin) in BallSkins.all.reversed.indexed) {
      final target = card(names[names.length - 1 - i]);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(settings.settings.themeId, skin.id);
      expect(playground.skin, same(skin));
      expect(
        find.descendant(
          of: card(names[names.length - 1 - i]),
          matching: find.byIcon(Icons.check_circle_rounded),
        ),
        findsOneWidget,
      );
    }
  });

  for (final size in [compactSize, expandedSize]) {
    for (final brightness in Brightness.values) {
      testWidgets('$size, ${brightness.name}: nine cards, accessible', (
        tester,
      ) async {
        await openThemes(tester, size: size, brightness: brightness);
        expect(find.byType(ThemeCard), findsNWidgets(9));
        for (final name in english) {
          expect(tester.getSize(card(name)).height, greaterThanOrEqualTo(48));
        }
        await expectAccessibilityGuidelines(tester);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('text at 200 %: the longest name fits', (tester) async {
    await openThemes(tester, locale: const Locale('es'), textScale: 2);
    expect(card('Bolas de colores'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

/// A theme that records what it is asked to paint.
class _SpySkin extends FaceBallSkin {
  final List<(int, BallMood, Brightness)> painted = [];

  @override
  void paintSprite(
    Canvas canvas,
    double radius,
    int variant,
    BallMood mood,
    Brightness brightness,
  ) => painted.add((variant, mood, brightness));
}
