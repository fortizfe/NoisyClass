import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoAlertDialog;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/countdown/countdown.dart';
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
import 'package:noisyclass/ui/countdown/widgets/countdown_stepper.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_time_pill.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/settings/widgets/settings_anchor.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../helpers/pump_app.dart';

/// The countdown's control, opened from the time (plan 012, HU-01,
/// design.md §4–5): Start / Pause / Resume and Reset, in a popover
/// (expanded) or a sheet (compact); and the duration's steppers and Apply
/// (HU-02, design.md §9–11).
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
    Locale locale = const Locale('en'),
    int seconds = 600,
  }) async {
    clock = FakeClock();
    settings = SettingsRepository(
      initial: AppSettings(
        themeId: BallThemeId.colorBalls,
        countdownEnabled: true,
        countdownSeconds: seconds,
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
      locale: locale,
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
    await tester.pump(MotionTokens.countdownTick);
    clock.advance(Countdown.endingSeconds.toDouble());
    await tester.pump(MotionTokens.countdownTick);
    expect(countdown.status, CountdownStatus.finished);
    await open(tester);
    expect(button('Start'), findsOneWidget);
  });

  testWidgets('Reset asks first: Cancel keeps it all and the control open; '
      'Reset stops it at 10:00 and closes', (tester) async {
    await pumpMain(tester);
    countdown.start();
    clock.advance(42);
    await tester.pump(MotionTokens.countdownTick);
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

  group('the duration (HU-02)', () {
    Finder stepper(String label) => find.byWidgetPredicate(
      (w) => w is CountdownStepper && w.label == label,
    );
    Finder minutes() => stepper('Minutes');
    Finder seconds() => stepper('Seconds');
    Finder stepperButton(Finder of, IconData icon) =>
        find.descendant(of: of, matching: find.byIcon(icon));
    CapsuleButton capsule(WidgetTester tester, String label) =>
        tester.widget<CapsuleButton>(find.widgetWithText(CapsuleButton, label));

    /// Taps [of]'s − or + [times] times.
    Future<void> tapStep(
      WidgetTester tester,
      Finder of,
      IconData icon,
      int times,
    ) async {
      for (var i = 0; i < times; i++) {
        await tester.tap(stepperButton(of, icon));
        await tester.pump();
      }
    }

    /// 10:00 → 1:30 with − and +.
    Future<void> set90(WidgetTester tester) async {
      await tapStep(tester, minutes(), Icons.remove_rounded, 9);
      await tapStep(tester, seconds(), Icons.add_rounded, 30);
    }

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

    testWidgets('stopped: the steppers show the duration, «10» : «00»; '
        'Apply is shown but off; Start is on', (tester) async {
      await pumpMain(tester);
      await open(tester);
      expect(tester.widget<CountdownStepper>(minutes()).value, 10);
      expect(tester.widget<CountdownStepper>(seconds()).value, 0);
      expect(button('10'), findsOneWidget);
      expect(button('00'), findsOneWidget);
      expect(button('Minutes'), findsOneWidget);
      expect(button('Seconds'), findsOneWidget);
      expect(button(':'), findsOneWidget);
      expect(capsule(tester, 'Apply').onPressed, isNull);
      expect(capsule(tester, 'Start').onPressed, isNotNull);
      // Minutes 1–99, seconds 0–59, from AppSettings' range.
      expect(tester.widget<CountdownStepper>(minutes()).min, 1);
      expect(tester.widget<CountdownStepper>(minutes()).max, 99);
      expect(tester.widget<CountdownStepper>(seconds()).min, 0);
      expect(tester.widget<CountdownStepper>(seconds()).max, 59);
    });

    testWidgets('running: the steppers are off and there is no Apply', (
      tester,
    ) async {
      await pumpMain(tester);
      countdown.start();
      await open(tester);
      expect(tester.widget<CountdownStepper>(minutes()).onChanged, isNull);
      expect(tester.widget<CountdownStepper>(seconds()).onChanged, isNull);
      expect(button('Apply'), findsNothing);
      expect(button('Pause'), findsOneWidget);
      countdown.reset();
    });

    testWidgets('a pending change turns Start off and Apply on; undoing it '
        'turns them back', (tester) async {
      await pumpMain(tester);
      await open(tester);
      await tapStep(tester, minutes(), Icons.add_rounded, 1);
      expect(button('11'), findsOneWidget);
      expect(capsule(tester, 'Start').onPressed, isNull);
      expect(capsule(tester, 'Apply').onPressed, isNotNull);
      await tapStep(tester, minutes(), Icons.remove_rounded, 1);
      expect(capsule(tester, 'Start').onPressed, isNotNull);
      expect(capsule(tester, 'Apply').onPressed, isNull);
      expect(countdown.durationSeconds, 600, reason: 'nothing applied');
    });

    testWidgets('paused: the steppers show the duration, not what is left; '
        'a change turns Resume off', (tester) async {
      await pumpMain(tester);
      countdown.start();
      clock.advance(42);
      await tester.pump(MotionTokens.countdownTick);
      countdown.pause();
      await open(tester);
      expect(button('10'), findsOneWidget);
      expect(button('00'), findsOneWidget);
      expect(capsule(tester, 'Apply').onPressed, isNull);
      expect(capsule(tester, 'Resume').onPressed, isNotNull);
      await tapStep(tester, seconds(), Icons.add_rounded, 1);
      expect(capsule(tester, 'Resume').onPressed, isNull);
      expect(capsule(tester, 'Apply').onPressed, isNotNull);
    });

    testWidgets(
      'Apply 1:30: stopped at 01:30 and saved; the control stays open, the '
      'focus on Start and «Duration: 1 minute 30 seconds» is announced',
      (tester) async {
        await pumpMain(tester, size: boardSize);
        await open(tester);
        await set90(tester);
        expect(button('01'), findsOneWidget);
        expect(button('30'), findsOneWidget);
        tester.takeAnnouncements();
        await tester.tap(button('Apply'));
        await tester.pumpAndSettle();
        expect(countdown.status, CountdownStatus.stopped);
        expect(countdown.durationSeconds, 90);
        expect(settings.saved.value.countdownSeconds, 90);
        expect(control(), findsOneWidget, reason: 'still open');
        expect(capsule(tester, 'Apply').onPressed, isNull);
        expect(capsule(tester, 'Start').onPressed, isNotNull);
        expect(focusedIn(find.widgetWithText(CapsuleButton, 'Start')), isTrue);
        expect(
          tester.takeAnnouncements().map((a) => a.message),
          contains('Duration: 1 minute 30 seconds'),
        );
        // The ribbon shows it.
        expect(
          find.descendant(of: pill(), matching: find.text('01:30')),
          findsOneWidget,
        );
      },
      variant: const TargetPlatformVariant({TargetPlatform.macOS}),
    );

    testWidgets('Apply while paused: stopped and full with the new one', (
      tester,
    ) async {
      await pumpMain(tester);
      countdown.start();
      clock.advance(42);
      await tester.pump(MotionTokens.countdownTick);
      countdown.pause();
      await open(tester);
      await tapStep(tester, minutes(), Icons.remove_rounded, 5);
      await tester.tap(button('Apply'));
      await tester.pumpAndSettle();
      expect(countdown.status, CountdownStatus.stopped);
      expect(countdown.remainingSeconds.value, 300);
      expect(button('Start'), findsOneWidget);
    });

    testWidgets('finished: Apply is on without a change; it stops it again, '
        'and Start stays on too', (tester) async {
      await pumpMain(tester, seconds: 60);
      countdown.start();
      clock.advance(60);
      await tester.pump(MotionTokens.countdownTick);
      clock.advance(Countdown.endingSeconds.toDouble());
      await tester.pump(MotionTokens.countdownTick);
      expect(countdown.status, CountdownStatus.finished);
      await open(tester);
      expect(capsule(tester, 'Apply').onPressed, isNotNull);
      expect(capsule(tester, 'Start').onPressed, isNotNull);
      await tester.tap(button('Apply'));
      await tester.pumpAndSettle();
      expect(countdown.status, CountdownStatus.stopped);
      expect(countdown.remainingSeconds.value, 60);
      expect(capsule(tester, 'Apply').onPressed, isNull);
    });

    testWidgets('finishing with the control open turns the steppers on', (
      tester,
    ) async {
      await pumpMain(tester, seconds: 60);
      countdown.start();
      await open(tester);
      expect(tester.widget<CountdownStepper>(minutes()).onChanged, isNull);
      clock.advance(60);
      await tester.pump(MotionTokens.countdownTick);
      await tester.pump();
      expect(tester.widget<CountdownStepper>(minutes()).onChanged, isNotNull);
      expect(capsule(tester, 'Apply').onPressed, isNotNull);
      countdown.reset();
    });

    testWidgets('closed without applying (Esc, a tap outside): nothing '
        'changes; reopened, the applied duration', (tester) async {
      await pumpMain(tester, size: boardSize);
      await open(tester);
      await tapStep(tester, minutes(), Icons.add_rounded, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(control(), findsNothing);
      expect(countdown.durationSeconds, 600);
      expect(countdown.status, CountdownStatus.stopped);
      await open(tester);
      expect(button('10'), findsOneWidget);

      await tapStep(tester, seconds(), Icons.add_rounded, 2);
      await tester.tapAt(const Offset(10, 790));
      await tester.pumpAndSettle();
      expect(countdown.durationSeconds, 600);
      await open(tester);
      expect(button('00'), findsOneWidget);
    });

    testWidgets('compact, closed with back: nothing changes', (tester) async {
      await pumpMain(tester);
      await open(tester);
      await tapStep(tester, minutes(), Icons.add_rounded, 1);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(control(), findsNothing);
      expect(countdown.durationSeconds, 600);
      await open(tester);
      expect(button('10'), findsOneWidget);
    });

    testWidgets('the duration changed from outside while open (what '
        '"Reset settings" does): the steppers follow', (tester) async {
      await pumpMain(tester, size: boardSize, seconds: 90);
      await open(tester);
      expect(button('01'), findsOneWidget);
      // The theme stays still (the defaults' fox would never settle).
      await settings.update(settings.settings.copyWith(countdownSeconds: 600));
      await tester.pumpAndSettle();
      expect(button('10'), findsOneWidget);
      expect(button('00'), findsOneWidget);
      expect(countdown.durationSeconds, 600);
    });

    testWidgets('keyboard: Tab goes minutes → seconds → Apply → Start → '
        'Reset, skipping − and +; ↑ / ↓ change the value', (tester) async {
      await pumpMain(tester, size: boardSize);
      await open(tester);
      expect(focusedIn(find.widgetWithText(CapsuleButton, 'Start')), isTrue);
      // Shift+Tab back: seconds' value, then minutes' value.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.pump();
      expect(focusedIn(seconds()), isTrue, reason: 'Apply is off: no stop');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(button('01'), findsOneWidget);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.pump();
      expect(focusedIn(minutes()), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(button('09'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedIn(seconds()), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedIn(find.widgetWithText(CapsuleButton, 'Apply')), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(countdown.durationSeconds, 541);
      expect(focusedIn(find.widgetWithText(CapsuleButton, 'Start')), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        focusedIn(find.widgetWithText(LabeledControlButton, 'Reset')),
        isTrue,
      );
    });

    testWidgets('Spanish: Minutos, Segundos, Aplicar', (tester) async {
      await pumpMain(tester, locale: const Locale('es'));
      await open(tester);
      expect(button('Minutos'), findsOneWidget);
      expect(button('Segundos'), findsOneWidget);
      expect(button('Aplicar'), findsOneWidget);
    });

    testWidgets(
      'figures too wide for a row (the test font draws them a full em '
      'wide; before Roboto is loaded below): minutes above seconds, no '
      'colon, nothing shrunk',
      (tester) async {
        await pumpMain(tester, size: boardSize);
        await open(tester);
        expect(tester.takeException(), isNull);
        final m = tester.getRect(minutes());
        final s = tester.getRect(seconds());
        expect(s.top, greaterThanOrEqualTo(m.bottom));
        expect(button(':'), findsNothing);
        expect(
          tester.getSize(
            find.descendant(
              of: minutes(),
              matching: find.byIcon(Icons.add_rounded),
            ),
          ),
          const Size.square(AppSpacing.minTarget),
        );
      },
    );

    group('measured with Roboto', () {
      setUpAll(() async {
        final roboto = FontLoader('Roboto');
        for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
          final bytes = File('assets/fonts/Roboto-$weight.ttf')
              .readAsBytesSync();
          roboto.addFont(Future.value(ByteData.sublistView(bytes)));
        }
        await roboto.load();
      });

      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets('popover at ${(scale * 100).round()} %: the steppers in '
            'one row, with the colon, nothing cut', (tester) async {
          await pumpMain(tester, size: boardSize, textScale: scale);
          await open(tester);
          expect(tester.takeException(), isNull);
          final m = tester.getRect(minutes());
          final s = tester.getRect(seconds());
          expect(s.left, greaterThan(m.right));
          expect(button(':'), findsOneWidget);
          final surface = tester.getRect(
            find.byKey(CountdownPopover.surfaceKey),
          );
          expect(m.left, greaterThanOrEqualTo(surface.left + AppSpacing.md));
          expect(s.right, lessThanOrEqualTo(surface.right - AppSpacing.md));
          expect(surface.bottom, lessThanOrEqualTo(boardSize.height));
        });
      }

      for (final scale in [1.0, 2.0]) {
        testWidgets('sheet at 360 × 640, ${(scale * 100).round()} %: one row; '
            '${scale == 1 ? 'no scrolling' : 'it scrolls to Reset'}', (
          tester,
        ) async {
          await pumpMain(tester, size: const Size(360, 640), textScale: scale);
          await open(tester);
          expect(tester.takeException(), isNull);
          expect(
            tester.getRect(seconds()).left,
            greaterThan(tester.getRect(minutes()).right),
          );
          final scroll = tester.state<ScrollableState>(
            find.descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Scrollable),
            ),
          );
          if (scale == 1) {
            expect(scroll.position.maxScrollExtent, 0);
          } else {
            await tester.ensureVisible(button('Reset'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
          for (final target
              in find
                  .descendant(
                    of: control(),
                    matching: find.byIcon(Icons.add_rounded),
                  )
                  .evaluate()) {
            final size = target.size!;
            expect(size.width, greaterThanOrEqualTo(AppSpacing.minTarget));
            expect(size.height, greaterThanOrEqualTo(AppSpacing.minTarget));
          }
        });
      }
    });

    for (final brightness in Brightness.values) {
      testWidgets('${brightness.name}, a pending change: accessibility '
          'guidelines', (tester) async {
        await pumpMain(tester, size: boardSize, brightness: brightness);
        await open(tester);
        await tapStep(tester, minutes(), Icons.add_rounded, 1);
        await tester.pumpAndSettle();
        await expectAccessibilityGuidelines(tester);
      });
    }
  });

  group('in the pulse (HU-03, design.md §13)', () {
    // The pulse never settles: fixed frames instead of pumpAndSettle.
    const settle = Duration(seconds: 1);

    /// 1:00 run to 00:00: the pulse.
    Future<void> toEnd(WidgetTester tester, {Size size = compactSize}) async {
      await pumpMain(tester, seconds: 60, size: size);
      countdown.start();
      clock.advance(60);
      await tester.pump(MotionTokens.countdownTick);
      expect(countdown.status, CountdownStatus.ending);
    }

    Future<void> openPulsing(WidgetTester tester) async {
      await tester.tap(pill());
      await tester.pump();
      await tester.pump(settle);
      expect(control(), findsOneWidget);
    }

    Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pump();
      await tester.pump(settle);
    }

    CapsuleButton capsule(WidgetTester tester, String label) =>
        tester.widget<CapsuleButton>(find.widgetWithText(CapsuleButton, label));

    testWidgets('the steppers on, Apply on without a change, Start on', (
      tester,
    ) async {
      await toEnd(tester);
      await openPulsing(tester);
      for (final stepper in tester.widgetList<CountdownStepper>(
        find.byType(CountdownStepper),
      )) {
        expect(stepper.onChanged, isNotNull);
      }
      expect(capsule(tester, 'Apply').onPressed, isNotNull);
      expect(capsule(tester, 'Start').onPressed, isNotNull);
      expect(button('Pause'), findsNothing);
      countdown.reset();
    });

    testWidgets('Apply: stopped and full at once, the pulse ends', (
      tester,
    ) async {
      await toEnd(tester);
      await openPulsing(tester);
      await tapAndWait(tester, button('Apply'));
      expect(countdown.status, CountdownStatus.stopped);
      expect(countdown.remainingSeconds.value, 60);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('Start: runs from the full duration and closes', (
      tester,
    ) async {
      await toEnd(tester);
      await openPulsing(tester);
      await tapAndWait(tester, button('Start'));
      expect(countdown.status, CountdownStatus.running);
      expect(countdown.remainingSeconds.value, 60);
      expect(control(), findsNothing);
      countdown.reset();
    });

    testWidgets('Reset asks first, then stops it, full', (tester) async {
      await toEnd(tester, size: boardSize);
      await openPulsing(tester);
      await tapAndWait(tester, button('Reset'));
      await tapAndWait(tester, dialogButton('Reset'));
      expect(countdown.status, CountdownStatus.stopped);
      expect(countdown.remainingSeconds.value, 60);
      expect(control(), findsNothing);
    });

    for (final brightness in Brightness.values) {
      testWidgets('${brightness.name}: accessibility guidelines', (
        tester,
      ) async {
        await pumpMain(tester, seconds: 60, brightness: brightness);
        countdown.start();
        clock.advance(60);
        await tester.pump(MotionTokens.countdownTick);
        await openPulsing(tester);
        await expectAccessibilityGuidelines(tester);
        countdown.reset();
      });
    }
  });
}
