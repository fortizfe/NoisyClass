import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/alert_clip.dart';
import 'package:noisyclass/domain/models/alert_sound.dart';
import 'package:noisyclass/domain/models/app_language.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/app_theme_mode.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/models/input_device_kind.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/domain/models/microphone_position.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/core/widgets/confirm_dialog.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/main/widgets/noise_meter.dart';
import 'package:noisyclass/ui/main/widgets/threshold_pill.dart';
import 'package:noisyclass/ui/main/widgets/threshold_slider.dart';
import 'package:noisyclass/ui/manual/widgets/manual_screen.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:noisyclass/ui/settings/widgets/manual_settings_section.dart';
import 'package:noisyclass/ui/settings/widgets/reset_settings_button.dart';
import 'package:noisyclass/ui/settings/widgets/settings_panel.dart';
import 'package:noisyclass/ui/settings/widgets/settings_slider_row.dart';
import 'package:noisyclass/ui/settings/widgets/theme_card.dart';
import 'package:noisyclass/ui/stars/widgets/star_counter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../fakes/fake_alert_sound_player.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late PlaygroundViewModel playground;
  late FakeAlertSoundPlayer player;
  late AlertViewModel alert;
  late SettingsViewModel panel;
  var created = false;

  setUp(() {
    microphone = FakeMicrophoneService();
    settings = ballSettingsRepository();
    created = false;
  });

  // Created inside the test body, so the view model's futures and streams
  // live in the test's fake-async zone (not in setUp's real one).
  void create() {
    listening = listeningViewModel(microphone, settings: settings);
    playground = playgroundViewModel(listening, settings: settings);
    player = FakeAlertSoundPlayer();
    alert = alertViewModel(listening, playground, settings, player: player);
    panel = settingsViewModel(settings, microphone, playground, alert: alert);
    created = true;
  }

  tearDown(() {
    if (!created) return;
    panel.dispose();
    alert.dispose();
    playground.dispose();
    listening.dispose();
  });

  /// The main screen, listening, at [size]; then the settings are opened
  /// with their button.
  Future<void> openSettings(
    WidgetTester tester, {
    Size size = compactSize,
    double textScale = 1,
    Brightness brightness = Brightness.light,
    bool disableAnimations = false,
  }) async {
    create();
    await listening.start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening,
      playground: playground,
      alert: alert,
      settings: settings,
      settingsModel: panel,
      size: size,
      textScale: textScale,
      brightness: brightness,
      disableAnimations: disableAnimations,
    );
    // Large text in a short window: the strip scrolls (plan 005 made it
    // taller with the stars), and Settings may be below the fold.
    await tester.ensureVisible(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPanel), findsOneWidget);
  }

  Finder sliderOf(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is SettingsSliderRow && widget.label == label,
    ),
    matching: find.byType(Slider),
  );

  /// Tabs through the panel until [target] (or a widget in it) has focus.
  Future<void> tabTo(WidgetTester tester, Finder target) async {
    final element = tester.element(target);
    for (var i = 0; i < 40; i++) {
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

  group('user guide row (plan 020)', () {
    for (final (name, size) in [
      ('compact', compactSize),
      ('expanded', expandedSize),
    ]) {
      testWidgets('$name: Help › User guide sits right before Reset '
          'settings and opens the guide over the settings', (tester) async {
        await openSettings(tester, size: size);
        final row = find.text('User guide');
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        expect(find.text('HELP'), findsOneWidget);
        expect(
          tester.getRect(row).bottom,
          lessThan(tester.getRect(find.text('Reset settings')).top),
        );

        await tester.tap(row);
        await tester.pumpAndSettle();
        expect(find.byType(ManualScreen), findsOneWidget);

        await tester.tap(find.bySemanticsLabel('Close').last);
        await tester.pumpAndSettle();
        expect(find.byType(ManualScreen), findsNothing);
        expect(find.byType(SettingsPanel), findsOneWidget, reason: 'open');
        expect(listening.status, ListeningStatus.listening);
      });
    }

    testWidgets('closing the guide gives the focus back to the row', (
      tester,
    ) async {
      await openSettings(tester);
      await tabTo(tester, find.byType(ManualSettingsSection));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(ManualScreen), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(ManualScreen), findsNothing);
      expect(find.byType(SettingsPanel), findsOneWidget);
      final focused = FocusManager.instance.primaryFocus!.context!;
      var inRow = false;
      focused.visitAncestorElements((a) {
        inRow = a.widget is ManualSettingsSection;
        return !inRow;
      });
      expect(inRow, isTrue);
    });
  });

  group('opens and closes', () {
    testWidgets('compact: a bottom sheet over the main screen', (tester) async {
      await openSettings(tester);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('expanded: a 400-wide side panel on the right, below the '
        'meter strip', (tester) async {
      await openSettings(tester, size: expandedSize);
      expect(find.byType(BottomSheet), findsNothing);

      final panelRect = tester.getRect(find.byType(SettingsPanel));
      final meterRect = tester.getRect(find.byType(NoiseMeter));
      expect(panelRect.width, 400);
      expect(panelRect.right, lessThanOrEqualTo(expandedSize.width));
      expect(panelRect.right, greaterThan(expandedSize.width - 40));
      expect(panelRect.top, greaterThan(meterRect.bottom));
    });

    for (final (name, size) in [
      ('compact', compactSize),
      ('expanded', expandedSize),
    ]) {
      testWidgets('$name: floating glass that blurs the balls behind it', (
        tester,
      ) async {
        await openSettings(tester, size: size);
        final glass = find.ancestor(
          of: find.byType(SettingsPanel),
          matching: find.byType(GlassSurface),
        );
        expect(glass, findsOneWidget);
        expect(tester.widget<GlassSurface>(glass).floating, isTrue);
        expect(
          find.ancestor(
            of: find.byType(SettingsPanel),
            matching: find.byType(BackdropFilter),
          ),
          findsOneWidget,
        );
      });
    }

    testWidgets('closes with its button', (tester) async {
      await openSettings(tester);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPanel), findsNothing);
    });

    for (final (name, size) in [
      ('compact', compactSize),
      ('expanded', expandedSize),
    ]) {
      testWidgets('$name: closes with Esc and with back', (tester) async {
        await openSettings(tester, size: size);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(SettingsPanel), findsNothing);

        await tester.tap(find.bySemanticsLabel('Settings'));
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(SettingsPanel), findsNothing);
      });
    }

    testWidgets('Tab goes through every control in reading order, twice '
        'round, also after scrolling', (tester) async {
      microphone.devices = const [
        FakeMicrophoneService.builtIn,
        InputDeviceOption(id: 'usb', label: 'USB Microphone'),
      ];
      await openSettings(tester);
      final stops = <String, Finder>{
        'Close': find.widgetWithText(LabeledControlButton, 'Close'),
        'Alert': find.widgetWithText(SwitchListTile, 'Alert'),
        'Threshold': sliderOf('Threshold'),
        'Time': sliderOf('Time over the threshold'),
        'Pause': sliderOf('Pause between alerts'),
        // The sounds are one stop too (HU-04).
        'Sound': find.widgetWithText(RadioListTile<AlertSound>, 'Shh'),
        // Plan 005, HU-02: right after the alert.
        'Stars': find.widgetWithText(SwitchListTile, 'Stars'),
        'Star interval': sliderOf('One star every'),
        // Plan 012, HU-01: right after the stars.
        'Countdown': find.widgetWithText(SwitchListTile, 'Countdown'),
        // One stop per theme, in picker order (HU-08), the pets first (plan
        // 004, HU-01): the fox (HU-13), the bunny (plan 003), the elephant
        // (plan 004, HU-02), the panda (plan 008, HU-01), the kitten
        // (plan 009, HU-01), the little penguin (plan 010, HU-03) and the
        // little fawn (plan 019, HU-01). The group titles are not stops.
        for (final name in [
          'Little fox',
          'Little bunny',
          'Little elephant',
          'Little panda',
          'Kitten',
          'Little penguin',
          'Little fawn',
          'Colored balls',
          'Faces',
          'Numbers',
          'Eyes',
        ])
          'Theme $name': find.widgetWithText(ThemeCard, name),
        'Sensitivity': sliderOf('Sensitivity'),
        'Automatic': find.widgetWithText(SwitchListTile, 'Automatic'),
        'Reduce motion': find.widgetWithText(SwitchListTile, 'Reduce motion'),
        'Microphone': find.byType(DropdownButton<String>),
        // Light or dark, one stop (plan 002, HU-05).
        'Appearance': find.widgetWithText(
          RadioListTile<AppThemeMode>,
          'System',
        ),
        // The languages are one stop: the arrow keys move within them.
        'Language': find.widgetWithText(RadioListTile<AppLanguage>, 'System'),
        // Plan 020: the teacher guide, right before Reset.
        'User guide': find.byType(ManualSettingsSection),
        'Reset': find.byType(ResetSettingsButton),
      };
      String? focused() {
        final element = FocusManager.instance.primaryFocus?.context;
        if (element == null) return null;
        for (final MapEntry(:key, :value) in stops.entries) {
          for (final candidate in value.evaluate()) {
            var inside = element == candidate;
            element.visitAncestorElements((ancestor) {
              inside = inside || ancestor == candidate;
              return !inside;
            });
            if (inside) return key;
          }
        }
        return '?';
      }

      final visited = <String?>[];
      for (var i = 0; i < 2 * stops.length; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        visited.add(focused());
      }
      expect(visited, [...stops.keys, ...stops.keys]);
    });

    testWidgets('focus starts at Close', (tester) async {
      await openSettings(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        find.ancestor(
          of: find.byElementPredicate((element) => element == focused),
          matching: find.bySemanticsLabel('Close'),
        ),
        findsWidgets,
      );
    });
  });

  group('sliders', () {
    testWidgets('announce name, value and unit', (tester) async {
      await openSettings(tester);
      expect(
        tester.getSemantics(sliderOf('Sensitivity')),
        isSemantics(label: 'Sensitivity', value: '100%', isSlider: true),
      );
      expect(
        tester.getSemantics(sliderOf('Threshold')),
        isSemantics(label: 'Threshold', value: '60 out of 100'),
      );
      expect(
        tester.getSemantics(sliderOf('Time over the threshold')),
        isSemantics(value: '2 seconds'),
      );
      expect(
        tester.getSemantics(sliderOf('Pause between alerts')),
        isSemantics(value: '5 seconds'),
      );
      expect(
        tester.getSemantics(sliderOf('One star every')),
        isSemantics(label: 'One star every', value: '5 minutes'),
      );
    });

    testWidgets('move with the arrow keys, one step each', (tester) async {
      await openSettings(tester);
      await tabTo(tester, sliderOf('Sensitivity'));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(settings.settings.sensitivity, closeTo(1.05, 1e-9));

      await tabTo(tester, sliderOf('Time over the threshold'));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(settings.settings.sustainSeconds, 1.5);
    });

    testWidgets('dragging writes to the device once, when let go', (
      tester,
    ) async {
      // A device already migrated to the fox (plan 002, HU-01) that chose
      // the balls, so the sensitivity slider shows.
      final store = _CountingStore({
        SettingsRepository.foxDefaultAppliedKey: true,
        AppSettings.themeIdKey: BallThemeId.colorBalls.name,
      });
      SharedPreferencesAsyncPlatform.instance = store;
      settings =
          await tester.runAsync(SettingsRepository.load) ??
          (throw StateError('no settings'));
      await openSettings(tester);

      final slider = sliderOf('Sensitivity');
      await tester.ensureVisible(slider);
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(tester.getCenter(slider));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(10, 0));
        await tester.pump();
      }
      expect(settings.settings.sensitivity, greaterThan(1));
      expect(store.writes, 0);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(store.writes, 1);
    });

    testWidgets('the threshold here is the one of the meter', (tester) async {
      await openSettings(tester);
      await tabTo(tester, sliderOf('Threshold'));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(settings.settings.threshold, 61);

      await settings.update(settings.settings.copyWith(threshold: 30));
      await tester.pump();
      expect(tester.widget<Slider>(sliderOf('Threshold')).value, 30);
    });
  });

  testWidgets('expanded: the threshold of the panel and the one of the '
      'meter (HU-03) are the same, both ways, with real gestures', (
    tester,
  ) async {
    await openSettings(tester, size: expandedSize);
    final meter = find.descendant(
      of: find.byType(ThresholdSlider),
      matching: find.byType(Slider),
    );
    double meterValue() => tester.widget<Slider>(meter).value;

    // In the panel: one step up with the keyboard, then close it.
    await tabTo(tester, sliderOf('Threshold'));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(meterValue(), 61);

    // On the meter: drag the pill, then open the panel again.
    // Only the pill moves the threshold (plan 007 HU-01): grab it.
    await tester.dragFrom(
      tester.getCenter(find.byType(ThresholdPill)),
      const Offset(-200, 0),
    );
    await tester.pumpAndSettle();
    final dragged = meterValue();
    expect(dragged, lessThan(61));
    expect(settings.settings.threshold, dragged);

    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(sliderOf('Threshold')).value, dragged);
  });

  testWidgets('expanded: the panel is modal — a tap outside it (on the '
      'meter too) closes it', (tester) async {
    await openSettings(tester, size: expandedSize);
    await tester.tapAt(tester.getCenter(find.byType(NoiseMeter)));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPanel), findsNothing);
    expect(settings.settings.threshold, 60);
  });

  testWidgets('with the alert off, the times (and the sound) are hidden', (
    tester,
  ) async {
    await openSettings(tester);
    expect(sliderOf('Pause between alerts'), findsOneWidget);

    await tester.tap(find.widgetWithText(SwitchListTile, 'Alert'));
    await tester.pumpAndSettle();

    expect(settings.settings.alertEnabled, isFalse);
    expect(sliderOf('Time over the threshold'), findsNothing);
    expect(sliderOf('Pause between alerts'), findsNothing);
    expect(find.byType(RadioListTile<AlertSound>), findsNothing);
    expect(sliderOf('Threshold'), findsOneWidget);
  });

  group('stars (plan 005, HU-02)', () {
    Finder starsSwitch() => find.widgetWithText(SwitchListTile, 'Stars');

    testWidgets('a Stars section after the alert: on, a star every 5 min', (
      tester,
    ) async {
      await openSettings(tester);
      // The section title, in capitals, and the switch.
      expect(
        find.descendant(
          of: find.byType(SettingsPanel),
          matching: find.text('STARS'),
        ),
        findsOneWidget,
      );
      expect(tester.widget<SwitchListTile>(starsSwitch()).value, isTrue);
      expect(sliderOf('One star every'), findsOneWidget);
      expect(find.text('5 min'), findsOneWidget);
      expect(
        tester.getTopLeft(starsSwitch()).dy,
        greaterThan(tester.getTopLeft(sliderOf('Pause between alerts')).dy),
      );
    });

    testWidgets('1 to 30 minutes, one step each; read with its plural', (
      tester,
    ) async {
      await settings.update(settings.settings.copyWith(starIntervalMinutes: 2));
      await openSettings(tester);
      await tabTo(tester, sliderOf('One star every'));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(settings.settings.starIntervalMinutes, 1);
      expect(find.text('1 min'), findsOneWidget);
      expect(
        tester.getSemantics(sliderOf('One star every')),
        isSemantics(value: '1 minute'),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(settings.settings.starIntervalMinutes, 1);
      final slider = tester.widget<Slider>(sliderOf('One star every'));
      expect([slider.min, slider.max, slider.divisions], [1, 30, 29]);
    });

    testWidgets('off hides the slider, and the counter on the main screen', (
      tester,
    ) async {
      await openSettings(tester);
      await tester.ensureVisible(starsSwitch());
      await tester.tap(starsSwitch());
      await tester.pumpAndSettle();
      expect(settings.settings.starsEnabled, isFalse);
      expect(sliderOf('One star every'), findsNothing);
      expect(find.byType(StarCounter), findsNothing);

      await tester.tap(starsSwitch());
      await tester.pumpAndSettle();
      expect(sliderOf('One star every'), findsOneWidget);
      expect(find.byType(StarCounter), findsOneWidget);
    });

    testWidgets('reduced motion: the slider goes at once', (tester) async {
      await openSettings(tester, disableAnimations: true);
      await tester.ensureVisible(starsSwitch());
      await tester.tap(starsSwitch());
      await tester.pump();
      expect(sliderOf('One star every'), findsNothing);
    });

    testWidgets('Spanish: Estrellas — Una estrella cada 5 min, «5 minutos»', (
      tester,
    ) async {
      create();
      await listening.start();
      await pumpApp(
        tester,
        const MainScreen(),
        listening: listening,
        playground: playground,
        settings: settings,
        settingsModel: panel,
        locale: const Locale('es'),
      );
      await tester.tap(find.bySemanticsLabel('Ajustes'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(SwitchListTile, 'Estrellas'), findsOneWidget);
      expect(find.text('Una estrella cada'), findsOneWidget);
      expect(
        tester.getSemantics(sliderOf('Una estrella cada')),
        isSemantics(value: '5 minutos'),
      );
    });
  });

  group('appearance (plan 002, HU-05)', () {
    Finder option(String name) =>
        find.widgetWithText(RadioListTile<AppThemeMode>, name);

    testWidgets('System, Light or Dark, before the language; System (the '
        'default) is read as selected', (tester) async {
      final handle = tester.ensureSemantics();
      await openSettings(tester);
      await tester.ensureVisible(option('Dark'));
      await tester.pumpAndSettle();

      expect(find.text('APPEARANCE'), findsOneWidget);
      expect(
        tester.getRect(option('Dark')).bottom,
        lessThan(tester.getRect(find.text('LANGUAGE')).top),
      );
      for (final (name, selected) in [
        ('System', true),
        ('Light', false),
        ('Dark', false),
      ]) {
        expect(
          tester.getSemantics(option(name)),
          isSemantics(
            label: name,
            isChecked: selected,
            hasCheckedState: true,
            isInMutuallyExclusiveGroup: true,
            isFocusable: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
          reason: name,
        );
        expect(tester.getSize(option(name)).height, greaterThanOrEqualTo(48));
      }
      handle.dispose();
    });

    for (final (name, size) in [
      ('compact', compactSize),
      ('expanded', expandedSize),
    ]) {
      for (final brightness in Brightness.values) {
        testWidgets('$name, ${brightness.name}: Appearance and Language '
            'meet the guidelines (contrast, 48 px targets)', (tester) async {
          await openSettings(tester, size: size, brightness: brightness);
          await tester.ensureVisible(
            find.widgetWithText(RadioListTile<AppLanguage>, 'English'),
          );
          await tester.pumpAndSettle();
          for (final label in ['System', 'Light', 'Dark']) {
            expect(
              tester.getSize(option(label)).height,
              greaterThanOrEqualTo(48),
            );
          }
          // Reset settings, the red text over the glass, is measured too.
          await tester.ensureVisible(find.text('Reset settings'));
          await tester.pumpAndSettle();
          await expectAccessibilityGuidelines(tester);
        });
      }
    }

    testWidgets('choosing one saves it', (tester) async {
      await openSettings(tester);
      await tester.ensureVisible(option('Dark'));
      await tester.pumpAndSettle();
      await tester.tap(option('Dark'));
      await tester.pumpAndSettle();
      expect(settings.settings.themeMode, AppThemeMode.dark);
      await tester.tap(option('Light'));
      await tester.pumpAndSettle();
      expect(settings.settings.themeMode, AppThemeMode.light);
    });

    testWidgets('the arrow keys change it', (tester) async {
      await openSettings(tester);
      await tabTo(tester, option('System'));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(settings.settings.themeMode, AppThemeMode.light);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(settings.settings.themeMode, AppThemeMode.dark);
    });

    testWidgets('Spanish: Apariencia — Sistema, Claro, Oscuro', (tester) async {
      create();
      await listening.start();
      await pumpApp(
        tester,
        const MainScreen(),
        listening: listening,
        playground: playground,
        settings: settings,
        settingsModel: panel,
        locale: const Locale('es'),
      );
      await tester.tap(find.bySemanticsLabel('Ajustes'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.widgetWithText(RadioListTile<AppThemeMode>, 'Oscuro'),
      );
      await tester.pumpAndSettle();
      expect(find.text('APARIENCIA'), findsOneWidget);
      for (final name in ['Sistema', 'Claro', 'Oscuro']) {
        expect(
          find.widgetWithText(RadioListTile<AppThemeMode>, name),
          findsOneWidget,
        );
      }
    });
  });

  group('alert sound (HU-04)', () {
    Finder option(String name) =>
        find.widgetWithText(RadioListTile<AlertSound>, name);

    testWidgets('Shh, Beep or No sound; the chosen one (Shh, the default) '
        'is read as selected', (tester) async {
      final handle = tester.ensureSemantics();
      await openSettings(tester);
      await tester.ensureVisible(option('No sound'));
      await tester.pumpAndSettle();

      expect(find.text('Sound'), findsOneWidget);
      for (final (name, selected) in [
        ('Shh', true),
        ('Beep', false),
        ('No sound', false),
      ]) {
        expect(
          tester.getSemantics(option(name)),
          isSemantics(
            label: name,
            isChecked: selected,
            hasCheckedState: true,
            isInMutuallyExclusiveGroup: true,
            isFocusable: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
          reason: name,
        );
      }
      handle.dispose();
    });

    testWidgets('choosing one saves it and plays a short preview', (
      tester,
    ) async {
      await openSettings(tester);
      await tester.ensureVisible(option('Beep'));
      await tester.pumpAndSettle();

      await tester.tap(option('Beep'));
      await tester.pumpAndSettle();
      expect(settings.settings.alertSound, AlertSound.beep);
      expect(player.played, [AlertClip.beep]);

      await tester.tap(option('No sound'));
      await tester.pumpAndSettle();
      expect(settings.settings.alertSound, AlertSound.none);
      expect(player.played, [AlertClip.beep], reason: 'no preview');
    });

    testWidgets('the arrow keys change it', (tester) async {
      await openSettings(tester);
      await tabTo(tester, option('Shh'));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(settings.settings.alertSound, AlertSound.beep);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(settings.settings.alertSound, AlertSound.none);
    });

    testWidgets('Spanish: Sonido — Shh, Pitido, Sin sonido', (tester) async {
      create();
      await listening.start();
      await pumpApp(
        tester,
        const MainScreen(),
        listening: listening,
        playground: playground,
        alert: alert,
        settings: settings,
        settingsModel: panel,
        locale: const Locale('es'),
      );
      await tester.tap(find.bySemanticsLabel('Ajustes'));
      await tester.pumpAndSettle();

      expect(find.text('Sonido'), findsOneWidget);
      for (final name in ['Shh', 'Pitido', 'Sin sonido']) {
        expect(option(name), findsOneWidget, reason: name);
      }
    });
  });

  group('number of balls', () {
    testWidgets('automatic hides the slider; manual shows 25 to the maximum', (
      tester,
    ) async {
      await openSettings(tester);
      expect(sliderOf('Number of balls'), findsNothing);

      await tester.ensureVisible(find.bySemanticsLabel('Automatic'));
      await tester.tap(find.bySemanticsLabel('Automatic'));
      await tester.pumpAndSettle();

      final slider = tester.widget<Slider>(sliderOf('Number of balls'));
      expect(slider.min, 25);
      expect(slider.max, playground.maxBallCount);
      expect(slider.value, playground.ballCount);
      expect(settings.settings.ballCount, playground.ballCount);
    });
  });

  group('reduce motion', () {
    testWidgets('the app switch turns it on', (tester) async {
      await openSettings(tester);
      await tester.ensureVisible(find.bySemanticsLabel('Reduce motion'));
      await tester.tap(find.bySemanticsLabel('Reduce motion'));
      await tester.pumpAndSettle();
      expect(settings.settings.reduceMotion, isTrue);
    });

    testWidgets('follows the system setting while the panel is open', (
      tester,
    ) async {
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await openSettings(tester);
      expect(find.text('Turned on by the system'), findsNothing);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      await tester.pumpAndSettle();

      expect(find.text('Turned on by the system'), findsOneWidget);
    });

    testWidgets('on and locked when the system asks for it', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await openSettings(tester);

      expect(find.text('Turned on by the system'), findsOneWidget);
      final semantics = tester.getSemantics(
        find.bySemanticsLabel(RegExp('^Reduce motion')),
      );
      expect(semantics, isSemantics(isToggled: true, isEnabled: false));
      await tester.tap(find.bySemanticsLabel(RegExp('^Reduce motion')));
      await tester.pumpAndSettle();
      expect(settings.settings.reduceMotion, isFalse);
    });
  });

  group('theme', () {
    testWidgets('lists the available themes, the chosen one marked and '
        'announced as selected', (tester) async {
      await openSettings(tester);
      final colorBalls = find.bySemanticsLabel('Colored balls');
      expect(colorBalls, findsOneWidget);
      expect(
        tester.getSemantics(colorBalls),
        isSemantics(isSelected: true, isButton: true),
      );
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('choosing one saves it', (tester) async {
      await settings.update(const AppSettings(themeId: BallThemeId.eyes));
      await openSettings(tester);
      await tester.ensureVisible(find.bySemanticsLabel('Colored balls'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Colored balls'));
      await tester.pump();
      expect(settings.settings.themeId, BallThemeId.colorBalls);
    });
  });

  group('microphone', () {
    const usb = InputDeviceOption(id: 'usb', label: 'USB Microphone');

    testWidgets('a single microphone is shown without a choice', (
      tester,
    ) async {
      await openSettings(tester);
      expect(find.text('Built-in Microphone'), findsOneWidget);
      expect(find.byType(DropdownButton<String>), findsNothing);
    });

    testWidgets('several: a list with the system default; choosing one '
        'saves it', (tester) async {
      microphone.devices = [FakeMicrophoneService.builtIn, usb];
      await openSettings(tester);
      expect(find.byType(DropdownButton<String>), findsOneWidget);
      expect(find.text('System default'), findsOneWidget);

      await tester.ensureVisible(find.byType(DropdownButton<String>));
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('USB Microphone').last);
      await tester.pumpAndSettle();

      expect(settings.settings.inputDeviceId, 'usb');
      expect(microphone.startedWith, usb);
    });

    testWidgets('microphones with the same name are told apart', (
      tester,
    ) async {
      microphone.devices = const [
        InputDeviceOption(
          id: '15:bottom',
          label: 'Pixel',
          kind: InputDeviceKind.builtIn,
          position: MicrophonePosition.bottom,
        ),
        InputDeviceOption(id: 'usb', label: 'Pixel', kind: InputDeviceKind.usb),
      ];
      await openSettings(tester);
      await tester.ensureVisible(find.byType(DropdownButton<String>));
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      expect(find.text('Built-in (bottom)'), findsWidgets);
      expect(find.text('USB'), findsWidgets);
      expect(find.text('Pixel'), findsNothing);
    });

    testWidgets('where the platform cannot choose: "System microphone" and '
        'why', (tester) async {
      microphone
        ..devices = [FakeMicrophoneService.builtIn, usb]
        ..canChooseInputDevice = false;
      await openSettings(tester);
      expect(find.text('System microphone'), findsOneWidget);
      expect(find.textContaining('the system picks'), findsOneWidget);
      expect(find.byType(DropdownButton<String>), findsNothing);
    });
  });

  group('reset', () {
    testWidgets('asks first; Cancel keeps everything', (tester) async {
      await settings.update(ballDefaults.copyWith(threshold: 20));
      await openSettings(tester);
      await tester.ensureVisible(find.text('Reset settings'));
      await tester.tap(find.text('Reset settings'));
      await tester.pumpAndSettle();

      expect(find.text('Reset settings?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(settings.settings.threshold, 20);
      expect(find.byType(SettingsPanel), findsOneWidget);
    });

    testWidgets('asks in the shared ConfirmDialog, destructive, with its '
        'message', (tester) async {
      await openSettings(tester);
      await tester.ensureVisible(find.text('Reset settings'));
      await tester.tap(find.text('Reset settings'));
      await tester.pumpAndSettle();
      final dialog = tester.widget<ConfirmDialog>(find.byType(ConfirmDialog));
      expect(dialog.destructive, isTrue);
      expect(
        find.text('Every setting goes back to its default value.'),
        findsOneWidget,
      );
    });

    testWidgets('confirmed: every setting back to its default', (tester) async {
      await settings.update(
        ballDefaults.copyWith(
          threshold: 20,
          alertEnabled: false,
          ballCount: () => 40,
          starsEnabled: false,
          starIntervalMinutes: 12,
        ),
      );
      await openSettings(tester);
      await tester.ensureVisible(find.text('Reset settings'));
      await tester.tap(find.text('Reset settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      // The defaults bring the fox (plan 002, HU-01), who never stops
      // walking: no pumpAndSettle from here.
      await tester.pump(const Duration(seconds: 1));

      expect(settings.settings, const AppSettings());
      expect(settings.settings.themeId, BallThemeId.fox);
    });
  });

  group('layouts and accessibility', () {
    for (final (name, size) in [
      ('compact', compactSize),
      ('expanded', expandedSize),
    ]) {
      for (final brightness in Brightness.values) {
        testWidgets('$name, ${brightness.name}: meets the guidelines', (
          tester,
        ) async {
          await openSettings(tester, size: size, brightness: brightness);
          await expectAccessibilityGuidelines(tester);
        });
      }
    }

    // Phone, laptop, small laptop, short windows down to the breakpoint.
    for (final size in const [
      compactSize,
      expandedSize,
      Size(1024, 600),
      Size(900, 520),
      Size(840, 480),
    ]) {
      testWidgets('${size.width.toInt()}×${size.height.toInt()} at 200 % '
          'text: title on one line, at least half of the panel for the '
          'settings, nothing overflows', (tester) async {
        await openSettings(tester, size: size, textScale: 2);
        expect(tester.takeException(), isNull);

        final title = find.descendant(
          of: find.byType(SettingsPanel),
          matching: find.text('Settings'),
        );
        expect(_lineCount(tester.renderObject<RenderParagraph>(title)), 1);

        final viewport = find.descendant(
          of: find.byType(SettingsPanel),
          matching: find.byType(Scrollable),
        );
        expect(
          tester.getSize(viewport.first).height,
          greaterThanOrEqualTo(
            tester.getSize(find.byType(SettingsPanel)).height / 2,
          ),
        );

        // Every control can still be reached by scrolling.
        await tester.ensureVisible(find.text('Reset settings'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Spanish texts', (tester) async {
      create();
      await listening.start();
      await pumpApp(
        tester,
        const MainScreen(),
        listening: listening,
        playground: playground,
        settings: settings,
        settingsModel: panel,
        locale: const Locale('es'),
      );
      await tester.tap(find.bySemanticsLabel('Ajustes'));
      await tester.pumpAndSettle();
      expect(find.text('Ajustes'), findsOneWidget);
      expect(
        tester.getSemantics(sliderOf('Sensibilidad')),
        isSemantics(value: '100 %'),
      );
      expect(
        tester.getSemantics(sliderOf('Tiempo por encima')),
        isSemantics(value: '2 segundos'),
      );
    });
  });
}

/// Lines the text of [paragraph] takes.
int _lineCount(RenderParagraph paragraph) {
  final text = paragraph.text.toPlainText();
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: text.length),
  );
  return boxes.map((box) => box.top.round()).toSet().length;
}

/// Device storage that counts its writes.
final class _CountingStore extends InMemorySharedPreferencesAsync {
  new(super.data) : super.withData();

  int writes = 0;

  @override
  Future<bool> setDouble(
    String key,
    double value,
    SharedPreferencesOptions options,
  ) {
    writes++;
    return super.setDouble(key, value, options);
  }
}
