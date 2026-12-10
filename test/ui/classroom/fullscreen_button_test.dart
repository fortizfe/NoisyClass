import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/classroom/view_models/classroom_mode_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/settings/widgets/settings_button.dart';

import '../../fakes/fake_fullscreen_service.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeFullscreenService fullscreen;
  ListeningViewModel? listening;
  ClassroomModeViewModel? classroom;

  setUp(() {
    fullscreen = FakeFullscreenService();
    listening = null;
    classroom = null;
  });

  tearDown(() {
    classroom?.dispose();
    listening?.dispose();
  });

  /// The main screen, listening. Created inside the test body so its
  /// futures live in the test's fake-async zone.
  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    final listen = listening = listeningViewModel(FakeMicrophoneService());
    await listen.start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listen,
      classroom: classroom = classroomViewModel(listen, fullscreen: fullscreen),
      size: size,
      locale: locale,
      brightness: brightness,
      textScale: textScale,
    );
  }

  Finder enterButton() => find.bySemanticsLabel('Full screen');
  Finder exitButton() => find.bySemanticsLabel('Exit full screen');

  group('button', () {
    testWidgets('compact: a 48×48 icon button labelled "Full screen"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpMain(tester);

      expect(findTooltip('Full screen'), findsOneWidget);
      expect(tester.getSize(findTooltip('Full screen')), const Size(48, 48));
      expect(enterButton(), findsOneWidget);

      await tester.tap(findTooltip('Full screen'));
      await tester.pumpAndSettle();
      expect(fullscreen.enterCalls, 1);
      expect(exitButton(), findsOneWidget);
      expect(findTooltip('Exit full screen'), findsOneWidget);

      await tester.tap(findTooltip('Exit full screen'));
      await tester.pumpAndSettle();
      expect(fullscreen.exitCalls, 1);
      expect(enterButton(), findsOneWidget);
      handle.dispose();
    });

    testWidgets('expanded: the label is visible text', (tester) async {
      await pumpMain(tester, size: boardSize);
      expect(find.text('Full screen'), findsOneWidget);

      await tester.tap(find.text('Full screen'));
      await tester.pumpAndSettle();
      expect(find.text('Exit full screen'), findsOneWidget);
      expect(
        tester.getSize(find.text('Exit full screen')).height,
        lessThanOrEqualTo(48),
      );
    });

    testWidgets('speaks Spanish', (tester) async {
      await pumpMain(tester, size: boardSize, locale: const Locale('es'));
      expect(find.text('Pantalla completa'), findsOneWidget);
      await tester.tap(find.text('Pantalla completa'));
      await tester.pumpAndSettle();
      expect(find.text('Salir de pantalla completa'), findsOneWidget);
    });

    testWidgets('Tab reaches it with a visible focus ring; Enter toggles', (
      tester,
    ) async {
      await pumpMain(tester);
      tester.binding.focusManager.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => tester.binding.focusManager.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final ring = find.descendant(
        of: findTooltip('Full screen'),
        matching: find.byType(Positioned),
      );

      // Threshold marker (HU-03), microphone switch, then full screen
      // (before settings, plan.md).
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.pump();
      expect(ring, findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(classroom!.isFullscreen, isTrue);
    });

    testWidgets('follows a change made outside (browser Esc, green button)', (
      tester,
    ) async {
      await pumpMain(tester, size: boardSize);
      fullscreen.changeOutside(fullscreen: true);
      await tester.pumpAndSettle();
      expect(find.text('Exit full screen'), findsOneWidget);
    });

    for (final size in [compactSize, expandedSize]) {
      testWidgets('hidden where unsupported at $size', (tester) async {
        fullscreen.supported = false;
        await pumpMain(tester, size: size);
        expect(find.text('Full screen'), findsNothing);
        expect(findTooltip('Full screen'), findsNothing);

        await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
        await tester.pumpAndSettle();
        expect(fullscreen.enterCalls, 0);
      });

      for (final brightness in Brightness.values) {
        testWidgets('in full screen meets the a11y guidelines at $size, '
            '${brightness.name}', (tester) async {
          final handle = tester.ensureSemantics();
          await pumpMain(tester, size: size, brightness: brightness);
          await classroom!.toggleFullscreen();
          await tester.pumpAndSettle();
          await expectAccessibilityGuidelines(tester);
          handle.dispose();
        });
      }

      testWidgets('text at 200 % does not overflow at $size', (tester) async {
        await pumpMain(tester, size: size, textScale: 2);
        await classroom!.toggleFullscreen();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('keyboard shortcuts', () {
    testWidgets('F toggles full screen on every platform', (tester) async {
      await pumpMain(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.pumpAndSettle();
      expect(classroom!.isFullscreen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.pumpAndSettle();
      expect(classroom!.isFullscreen, isFalse);
    }, variant: TargetPlatformVariant.all());

    testWidgets(
      'F11 toggles full screen on Windows and Linux',
      (tester) async {
        await pumpMain(tester, size: expandedSize);
        await tester.sendKeyEvent(LogicalKeyboardKey.f11);
        await tester.pumpAndSettle();
        expect(classroom!.isFullscreen, isTrue);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.windows,
        TargetPlatform.linux,
      }),
    );

    testWidgets('⌃⌘F toggles full screen on macOS (F11 does not)', (
      tester,
    ) async {
      await pumpMain(tester, size: expandedSize);
      await tester.sendKeyEvent(LogicalKeyboardKey.f11);
      await tester.pumpAndSettle();
      expect(classroom!.isFullscreen, isFalse);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(classroom!.isFullscreen, isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('F with a modifier is left alone (⌘F, Ctrl+F)', (tester) async {
      await pumpMain(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pumpAndSettle();
      expect(classroom!.isFullscreen, isFalse);
    });

    testWidgets('Esc leaves full screen, and does nothing otherwise', (
      tester,
    ) async {
      await pumpMain(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(fullscreen.exitCalls, 0);

      await classroom!.toggleFullscreen();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(classroom!.isFullscreen, isFalse);
      expect(fullscreen.exitCalls, 1);
    });

    testWidgets('with a sheet or dialog open, Esc closes it first', (
      tester,
    ) async {
      await pumpMain(tester, size: expandedSize);
      await classroom!.toggleFullscreen();
      await tester.pumpAndSettle();

      showDialog<void>(
        context: tester.element(find.byType(MainScreen)),
        builder: (context) => const AlertDialog(content: Text('A dialog')),
      );
      await tester.pumpAndSettle();
      expect(find.text('A dialog'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('A dialog'), findsNothing);
      expect(classroom!.isFullscreen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(classroom!.isFullscreen, isFalse);
    });

    testWidgets('with the settings panel open, Esc closes it first', (
      tester,
    ) async {
      await pumpMain(tester, size: expandedSize);
      await classroom!.toggleFullscreen();
      await tester.pumpAndSettle();

      await tester.tap(find.byType(SettingsButton));
      await tester.pumpAndSettle();
      expect(find.text('Reset settings'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Reset settings'), findsNothing);
      expect(classroom!.isFullscreen, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(classroom!.isFullscreen, isFalse);
    });

    testWidgets('the shortcuts still work after using a button', (
      tester,
    ) async {
      await pumpMain(tester);
      await tester.tap(findTooltip('Turn microphone off'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.pumpAndSettle();
      expect(classroom!.isFullscreen, isTrue);
    });
  });
}
