import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
import 'package:noisyclass/ui/alert/widgets/alert_counter.dart';
import 'package:noisyclass/ui/core/widgets/capsule_button.dart';
import 'package:noisyclass/ui/countdown/view_models/countdown_view_model.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_control.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_stepper.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_time_pill.dart';
import 'package:noisyclass/ui/settings/widgets/settings_panel.dart';
import 'package:noisyclass/ui/settings/widgets/star_settings_section.dart';
import 'package:noisyclass/ui/settings/widgets/theme_picker.dart';
import 'package:provider/provider.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_clock.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/fakes/pcm.dart';

/// Screenshots of the main screen with the balls (light/dark ×
/// compact/expanded, resting, bouncing and with the alert of HU-03, also
/// with reduced motion), and the countdown of plan 012 in each phase, for
/// the art review of the PR.
/// Off unless asked for:
///
/// ```sh
/// flutter test integration_test/screenshots_test.dart -d macos \
///   --dart-define=NOISYCLASS_SCREENSHOTS=true
/// ```
/// The PNGs go to the app's temporary directory (inside its sandbox
/// container on macOS); the test prints where. Another theme (HU-08):
/// `--dart-define=NOISYCLASS_SCREENSHOTS_THEME=faces` (a `BallThemeId`
/// name; coloured balls by default); its name prefixes the files.
const bool _enabled = bool.fromEnvironment('NOISYCLASS_SCREENSHOTS');
const String _themeName = String.fromEnvironment(
  'NOISYCLASS_SCREENSHOTS_THEME',
  defaultValue: 'colorBalls',
);

const Map<String, Size> _sizes = {
  'compact': Size(390, 844),
  'expanded': Size(1280, 800),
};

/// Loud for 2 s (real time) until the alert fires, then 0.5 s more: the
/// message is in and the balls are in the air.
Future<void> shout(
  WidgetTester tester,
  FakeMicrophoneService microphone,
) async {
  final messages = find.byWidgetPredicate(
    (widget) => widget is Text && widget.style?.fontWeight == FontWeight.w800,
  );
  for (var i = 0; i < 40 && messages.evaluate().isEmpty; i++) {
    microphone.emit(loudPcm(rms: 0.3));
    await tester.pump(const Duration(milliseconds: 100));
  }
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final output = Directory(
    '${Directory.systemTemp.path}/noisyclass_screenshots',
  );

  Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(
      pixelRatio: tester.view.devicePixelRatio,
    );
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    output.createSync(recursive: true);
    File('${output.path}/${_themeName}_$name.png')
        .writeAsBytesSync(png!.buffer.asUint8List());
  }

  for (final MapEntry(key: layout, value: size) in _sizes.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('main screen, $layout, ${brightness.name}', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.view.physicalSize = size * tester.view.devicePixelRatio;
        addTearDown(() {
          tester.platformDispatcher.clearPlatformBrightnessTestValue();
          tester.view.resetPhysicalSize();
        });
        final microphone = FakeMicrophoneService();
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: App(
              microphone: microphone,
              settings: SettingsRepository(
                initial: AppSettings(
                  themeId: BallThemeId.values.byName(_themeName),
                ),
              ),
              tilt: FakeTiltService(),
              sounds: FakeAlertSoundPlayer(),
            ),
          ),
        );
        await tester.pump();
        await tester.tap(find.byType(CapsuleButton));
        // The balls fall from where they appear and come to rest.
        for (var i = 0; i < 400; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await capture(tester, key, '${layout}_${brightness.name}_rest');

        // Someone talks loudly: the balls jump.
        // Captured mid-jump, ~0.4 s after the noise starts.
        for (var i = 0; i < 25; i++) {
          if (i % 6 == 0) microphone.emit(loudPcm(rms: 0.12));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await capture(tester, key, '${layout}_${brightness.name}_bouncing');

        await shout(tester, microphone);
        await capture(tester, key, '${layout}_${brightness.name}_alert');

        await tester.pumpWidget(const SizedBox());
      }, skip: !_enabled);

      // HU-03 with reduced motion: the message fades in, the balls only
      // change their look (no jump, no shake).
      testWidgets('alert with reduced motion, $layout, ${brightness.name}', (
        tester,
      ) async {
        tester.platformDispatcher
          ..platformBrightnessTestValue = brightness
          ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
            disableAnimations: true,
            reduceMotion: true,
          );
        tester.view.physicalSize = size * tester.view.devicePixelRatio;
        addTearDown(() {
          tester.platformDispatcher
            ..clearPlatformBrightnessTestValue()
            ..clearAccessibilityFeaturesTestValue();
          tester.view.resetPhysicalSize();
        });
        final microphone = FakeMicrophoneService();
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: App(
              sounds: FakeAlertSoundPlayer(),
              microphone: microphone,
              settings: SettingsRepository(
                initial: AppSettings(
                  themeId: BallThemeId.values.byName(_themeName),
                ),
              ),
              tilt: FakeTiltService(),
            ),
          ),
        );
        await tester.pump();
        await tester.tap(find.byType(CapsuleButton));
        for (var i = 0; i < 400; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await shout(tester, microphone);
        await capture(
          tester,
          key,
          '${layout}_${brightness.name}_alert_reduced',
        );
        await tester.pumpWidget(const SizedBox());
      }, skip: !_enabled);
    }
  }

  // HU-06: the settings panel over the main screen (sheet in compact, side
  // panel below the strip in expanded), with two microphones to choose.
  for (final MapEntry(key: layout, value: size) in _sizes.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('settings, $layout, ${brightness.name}', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.platformDispatcher.localesTestValue = const [Locale('es')];
        tester.view.physicalSize = size * tester.view.devicePixelRatio;
        addTearDown(() {
          tester.platformDispatcher
            ..clearPlatformBrightnessTestValue()
            ..clearLocalesTestValue();
          tester.view.resetPhysicalSize();
        });
        final microphone = FakeMicrophoneService()
          ..devices = const [
            FakeMicrophoneService.builtIn,
            InputDeviceOption(id: 'usb', label: 'Micrófono USB'),
          ];
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: App(
              sounds: FakeAlertSoundPlayer(),
              microphone: microphone,
              settings: SettingsRepository(
                initial: AppSettings(
                  themeId: BallThemeId.values.byName(_themeName),
                ),
              ),
              tilt: FakeTiltService(),
            ),
          ),
        );
        await tester.pump();
        await tester.tap(find.byType(CapsuleButton));
        for (var i = 0; i < 300; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.tap(find.bySemanticsLabel('Ajustes').first);
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await capture(tester, key, 'settings_${layout}_${brightness.name}');

        // The stars (plan 005, HU-02): switch and interval, at the top.
        await Scrollable.ensureVisible(
          tester.element(find.byType(StarSettingsSection)),
        );
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await capture(
          tester,
          key,
          'settings_${layout}_${brightness.name}_stars',
        );

        // The theme picker (HU-08): the four themes, the chosen one marked.
        // Its title at the top of the panel, so both rows show.
        await Scrollable.ensureVisible(
          tester.element(find.byType(ThemePicker)),
        );
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await capture(
          tester,
          key,
          'settings_${layout}_${brightness.name}_themes',
        );

        // Further down: microphone, language and reset.
        await tester.drag(find.byType(SettingsPanel), Offset(0, -size.height));
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await capture(
          tester,
          key,
          'settings_${layout}_${brightness.name}_bottom',
        );

        await tester.pumpWidget(const SizedBox());
      }, skip: !_enabled);
    }
  }

  // HU-05: the alert counter after two alerts, and the dialog that
  // confirms its reset (Cupertino on macOS; Material as on Android,
  // Windows and Linux).
  for (final MapEntry(key: layout, value: size) in _sizes.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('alert counter and reset dialog, $layout, '
          '${brightness.name}', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.view.physicalSize = size * tester.view.devicePixelRatio;
        addTearDown(() {
          tester.platformDispatcher.clearPlatformBrightnessTestValue();
          tester.view.resetPhysicalSize();
        });
        final microphone = FakeMicrophoneService();
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: App(
              sounds: FakeAlertSoundPlayer(),
              microphone: microphone,
              tilt: FakeTiltService(),
              settings: SettingsRepository(
                initial: const AppSettings(
                  sustainSeconds: 0.5,
                  cooldownSeconds: 1,
                  themeId: BallThemeId.colorBalls,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.tap(find.byType(CapsuleButton));
        await tester.pump();
        final two = find.descendant(
          of: find.byType(AlertCounter),
          matching: find.text('2'),
        );
        for (var i = 0; i < 60 && two.evaluate().isEmpty; i++) {
          microphone.emit(loudPcm(rms: 0.3));
          await tester.pump(const Duration(milliseconds: 100));
        }
        // Quiet: the message leaves and the balls come to rest.
        for (var i = 0; i < 250; i++) {
          if (i % 6 == 0) microphone.emit(silentPcm());
          await tester.pump(const Duration(milliseconds: 16));
        }
        await capture(tester, key, '${layout}_${brightness.name}_counter');

        Future<void> dialog(String name) async {
          await tester.tap(
            find.descendant(
              of: find.byType(AlertCounter),
              matching: find.byIcon(Icons.restart_alt_rounded),
            ),
          );
          for (var i = 0; i < 30; i++) {
            await tester.pump(const Duration(milliseconds: 16));
          }
          await capture(tester, key, '${layout}_${brightness.name}_$name');
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          for (var i = 0; i < 30; i++) {
            await tester.pump(const Duration(milliseconds: 16));
          }
        }

        await dialog('reset_dialog_cupertino');
        // The theme picks the platform when it is built: rebuild it all.
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        await tester.binding.reassembleApplication();
        await tester.pump();
        await dialog('reset_dialog_material');
        debugDefaultTargetPlatformOverride = null;
        await tester.binding.reassembleApplication();
        await tester.pumpWidget(const SizedBox());
      }, skip: !_enabled);
    }
  }

  // Plan 012, HU-01: the countdown ribbon in green, amber, red, the red
  // pulse of HU-03 (start and mid-beat) and finished, and its control
  // open (popover or sheet), on a fake clock.
  // HU-02: the control's steppers finished (control), with 1:30 pending
  // (Start off), applied (stopped at 01:30) and running (steppers off).
  for (final MapEntry(key: layout, value: size) in _sizes.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('countdown, $layout, ${brightness.name}', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.view.physicalSize = size * tester.view.devicePixelRatio;
        addTearDown(() {
          tester.platformDispatcher.clearPlatformBrightnessTestValue();
          tester.view.resetPhysicalSize();
        });
        final clock = FakeClock();
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: App(
              sounds: FakeAlertSoundPlayer(),
              microphone: FakeMicrophoneService(),
              tilt: FakeTiltService(),
              countdownClock: clock.call,
              settings: SettingsRepository(
                initial: AppSettings(
                  themeId: BallThemeId.values.byName(_themeName),
                  countdownEnabled: true,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.tap(find.byType(CapsuleButton));
        for (var i = 0; i < 300; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        final countdown = tester
            .element(find.byType(CountdownTimePill))
            .read<CountdownViewModel>();

        Future<void> shot(double seconds, String name) async {
          clock.advance(seconds);
          for (var i = 0; i < 10; i++) {
            await tester.pump(const Duration(milliseconds: 16));
          }
          await capture(
            tester,
            key,
            'countdown_${layout}_${brightness.name}_$name',
          );
        }

        countdown.start();
        // 06:30, 03:30, 01:30 and 00:00.
        await shot(210, 'green');
        await shot(180, 'amber');
        await shot(120, 'red');
        // HU-03: the red pulse as it starts, at its dimmest (half a beat
        // in) and, 15 s later, spent.
        await shot(90, 'ending');
        for (var i = 0; i < 21; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await capture(
          tester,
          key,
          'countdown_${layout}_${brightness.name}_ending_mid',
        );
        await shot(15, 'finished');

        await tester.tap(find.byType(CountdownTimePill));
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await capture(
          tester,
          key,
          'countdown_${layout}_${brightness.name}_control',
        );

        Future<void> frames() async {
          for (var i = 0; i < 20; i++) {
            await tester.pump(const Duration(milliseconds: 16));
          }
        }

        Future<void> controlShot(String name) async {
          await frames();
          await capture(
            tester,
            key,
            'countdown_${layout}_${brightness.name}_control_$name',
          );
        }

        Finder step(int index, IconData icon) => find.descendant(
          of: find.byType(CountdownStepper).at(index),
          matching: find.byIcon(icon),
        );
        // 10:00 → 1:30 pending.
        for (var i = 0; i < 9; i++) {
          await tester.tap(step(0, Icons.remove_rounded));
          await tester.pump();
        }
        for (var i = 0; i < 30; i++) {
          await tester.tap(step(1, Icons.add_rounded));
          await tester.pump();
        }
        await controlShot('pending');
        final apply = find.descendant(
          of: find.byType(CountdownControl),
          matching: find.byType(CapsuleButton),
        );
        await tester.tap(apply.first);
        await controlShot('applied');
        // Start (closes), then opened again while running.
        await tester.tap(apply.at(1));
        await frames();
        clock.advance(20);
        await frames();
        await tester.tap(find.byType(CountdownTimePill));
        await controlShot('running');
        await tester.pumpWidget(const SizedBox());
      }, skip: !_enabled);
    }
  }

  tearDownAll(() {
    // ignore: avoid_print, the only way to tell the host where they are.
    if (_enabled) print('NOISYCLASS_SCREENSHOTS=${output.path}');
  });
}
