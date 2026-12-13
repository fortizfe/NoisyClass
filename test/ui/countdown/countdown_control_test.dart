import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoAlertDialog;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/capsule_button.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';
import 'package:noisyclass/ui/countdown/view_models/countdown_view_model.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_control.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_popover.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_time_pill.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/settings/widgets/settings_anchor.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../helpers/pump_app.dart';

/// The countdown's control, opened from the time (plan 012, HU-01,
/// design.md §4–5): Start / Pause / Resume and Reset, in a popover
/// (expanded) or a sheet (compact).
void main() {
  late FakeClock clock;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late CountdownViewModel countdown;

  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    clock = FakeClock();
    settings = SettingsRepository(
      initial: const AppSettings(
        themeId: BallThemeId.colorBalls,
        countdownEnabled: true,
      ),
    );
    listening = listeningViewModel(FakeMicrophoneService(), settings: settings);
    countdown = CountdownViewModel(settings: settings, clock: clock.call);
    addTearDown(() {
      countdown.dispose();
      listening.dispose();
      settings.dispose();
    });
    await listening.start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening,
      settings: settings,
      countdown: countdown,
      size: size,
      textScale: textScale,
      brightness: brightness,
    );
    await tester.pumpAndSettle();
  }

  Finder pill() => find.byType(CountdownTimePill);
  Finder control() => find.byType(CountdownControl);
  Finder button(String label) =>
      find.descendant(of: control(), matching: find.text(label));

  Future<void> open(WidgetTester tester) async {
    await tester.ensureVisible(pill());
    await tester.pumpAndSettle();
    await tester.tap(pill());
    await tester.pumpAndSettle();
    expect(control(), findsOneWidget);
  }

  Finder dialogButton(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (w) => w is CupertinoAlertDialog || w is AlertDialog,
    ),
    matching: find.text(label),
  );

  testWidgets('Start when stopped: it runs and the control closes', (
    tester,
  ) async {
    await pumpMain(tester);
    await open(tester);
    expect(find.text('Countdown'), findsWidgets);
    expect(button('Start'), findsOneWidget);
    expect(button('Reset'), findsOneWidget);
    await tester.tap(button('Start'));
    await tester.pumpAndSettle();
    expect(countdown.status, CountdownStatus.running);
    expect(control(), findsNothing);
    countdown.reset();
  });

  testWidgets('Pause when running, Resume when paused, Start when finished', (
    tester,
  ) async {
    await pumpMain(tester);
    countdown.start();
    await open(tester);
    expect(button('Pause'), findsOneWidget);
    await tester.tap(button('Pause'));
    await tester.pumpAndSettle();
    expect(countdown.status, CountdownStatus.paused);
    expect(control(), findsNothing);

    await open(tester);
    expect(button('Resume'), findsOneWidget);
    await tester.tap(button('Resume'));
    await tester.pumpAndSettle();
    expect(countdown.status, CountdownStatus.running);

    clock.advance(600);
    await tester.pump(CountdownViewModel.tickInterval);
    expect(countdown.status, CountdownStatus.finished);
    await open(tester);
    expect(button('Start'), findsOneWidget);
  });

  testWidgets('Reset asks first: Cancel keeps it all and the control open; '
      'Reset stops it at 10:00 and closes', (tester) async {
    await pumpMain(tester);
    countdown.start();
    clock.advance(42);
    await tester.pump(CountdownViewModel.tickInterval);
    await open(tester);

    await tester.tap(button('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Reset the countdown?'), findsOneWidget);
    await tester.tap(dialogButton('Cancel'));
    await tester.pumpAndSettle();
    expect(countdown.status, CountdownStatus.running);
    expect(control(), findsOneWidget);

    await tester.tap(button('Reset'));
    await tester.pumpAndSettle();
    await tester.tap(dialogButton('Reset'));
    await tester.pumpAndSettle();
    expect(countdown.status, CountdownStatus.stopped);
    expect(countdown.remainingSeconds.value, 600);
    expect(control(), findsNothing);
    expect(find.text('10:00'), findsOneWidget);
  });

  group('compact: a sheet', () {
    testWidgets('360 × 640: the whole control without scrolling', (
      tester,
    ) async {
      await pumpMain(tester, size: const Size(360, 640));
      await open(tester);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(CountdownPopover), findsNothing);
      final scroll = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scroll.position.maxScrollExtent, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('text at 200 %: nothing cut, it scrolls to Reset', (
      tester,
    ) async {
      await pumpMain(tester, size: const Size(360, 640), textScale: 2);
      await open(tester);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(button('Reset'));
      await tester.pumpAndSettle();
      await tester.tap(button('Reset'));
      await tester.pumpAndSettle();
      expect(find.text('Reset the countdown?'), findsOneWidget);
    });

    testWidgets('accessibility guidelines with the sheet open', (tester) async {
      await pumpMain(tester);
      await open(tester);
      await expectAccessibilityGuidelines(tester);
    });
  });

  group('expanded: a popover', () {
    testWidgets('below the strip (never over the bar), its right edge on '
        "the time's", (tester) async {
      await pumpMain(tester, size: boardSize);
      await open(tester);
      expect(find.byType(BottomSheet), findsNothing);
      final popover = tester.getRect(
        find.descendant(
          of: find.byType(CountdownPopover),
          matching: find.byKey(CountdownPopover.surfaceKey),
        ),
      );
      final strip = tester.getRect(find.byType(SettingsAnchor));
      final time = tester.getRect(pill());
      expect(popover.top, closeTo(strip.bottom + AppSpacing.xs, 0.01));
      expect(popover.right, closeTo(time.right, 0.01));
      expect(popover.width, AppSpacing.countdownControlWidth);
    });

    testWidgets('fades in once, on the designed curve (no second linear '
        'fade from the route)', (tester) async {
      await pumpMain(tester, size: boardSize);
      await tester.ensureVisible(pill());
      await tester.pumpAndSettle();
      await tester.tap(pill());
      await tester.pump();
      await tester.pump(MotionTokens.fade ~/ 2);
      final surface = find.byKey(CountdownPopover.surfaceKey);
      final opacity = tester
          .widgetList<FadeTransition>(
            find.ancestor(of: surface, matching: find.byType(FadeTransition)),
          )
          .fold<double>(1, (total, fade) => total * fade.opacity.value);
      expect(opacity, closeTo(MotionTokens.pressCurve.transform(0.5), 0.01));
    });

    testWidgets('keyboard: Enter on the time opens it on the main action, '
        'Tab goes to Reset, Esc closes it and the focus is back on the time', (
      tester,
    ) async {
      await pumpMain(tester, size: boardSize);
      // Tab until the time has the focus.
      for (var i = 0; i < 40; i++) {
        final focused = FocusManager.instance.primaryFocus?.context;
        if (focused != null &&
            find
                .descendant(
                  of: pill(),
                  matching: find.byElementPredicate((e) => e == focused),
                )
                .evaluate()
                .isNotEmpty) {
          break;
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(control(), findsOneWidget);

      bool focusedIn(Finder finder) {
        final focused = FocusManager.instance.primaryFocus?.context;
        if (focused == null) return false;
        final targets = finder.evaluate().toSet();
        var inside = targets.contains(focused);
        focused.visitAncestorElements((a) {
          inside = inside || targets.contains(a);
          return !inside;
        });
        return inside;
      }

      expect(
        focusedIn(find.widgetWithText(CapsuleButton, 'Start')),
        isTrue,
        reason: 'main action',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        focusedIn(find.widgetWithText(LabeledControlButton, 'Reset')),
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(control(), findsNothing);
      expect(focusedIn(pill()), isTrue);

      // Space opens it too.
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(control(), findsOneWidget);
    });

    testWidgets('a tap outside closes it', (tester) async {
      await pumpMain(tester, size: boardSize);
      await open(tester);
      await tester.tapAt(const Offset(10, 790));
      await tester.pumpAndSettle();
      expect(control(), findsNothing);
    });

    for (final brightness in Brightness.values) {
      testWidgets('${brightness.name}: accessibility guidelines', (
        tester,
      ) async {
        await pumpMain(tester, size: boardSize, brightness: brightness);
        await open(tester);
        await expectAccessibilityGuidelines(tester);
      });
    }
  });
}
