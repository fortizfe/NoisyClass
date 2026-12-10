import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoAlertDialog;
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/alert/widgets/alert_counter.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/session_counter.dart';
import 'package:noisyclass/ui/core/widgets/session_counter_texts.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';

/// The session's alert counter and its confirmed reset (HU-05).
void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  ListeningViewModel? listeningCreated;
  PlaygroundViewModel? playgroundCreated;
  AlertViewModel? alertCreated;

  // Created on first use inside the test body (its fake-async zone).
  ListeningViewModel listening() =>
      listeningCreated ??= listeningViewModel(microphone);
  PlaygroundViewModel playground() => playgroundCreated ??= playgroundViewModel(
    listening(),
    settings: settings,
  );
  AlertViewModel alert() => alertCreated ??= alertViewModel(
    listening(),
    playground(),
    settings,
    clock: clock.call,
  );

  setUp(() {
    microphone = FakeMicrophoneService();
    clock = FakeClock();
    // An alert every 0.5 s of noise, no pause: quick to count.
    settings = SettingsRepository(
      initial: const AppSettings(
        sustainSeconds: 0.5,
        cooldownSeconds: 0,
        themeId: BallThemeId.colorBalls,
      ),
    );
    listeningCreated = null;
    playgroundCreated = null;
    alertCreated = null;
  });

  tearDown(() {
    alertCreated?.dispose();
    playgroundCreated?.dispose();
    listeningCreated?.dispose();
  });

  Future<void> pumpCounter(
    WidgetTester tester, {
    bool pill = false,
    bool showLabel = true,
    Size size = compactSize,
    Locale locale = const Locale('en'),
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    await listening().start();
    await pumpApp(
      tester,
      Scaffold(
        body: Center(
          child: AlertCounter(pill: pill, showLabel: showLabel),
        ),
      ),
      listening: listening(),
      playground: playground(),
      alert: alert(),
      size: size,
      locale: locale,
      textScale: textScale,
      brightness: brightness,
    );
  }

  /// Noise until [count] alerts have fired.
  Future<void> alerts(WidgetTester tester, int count) async {
    while (alert().count < count) {
      clock.advance(0.1);
      microphone.emit(loudPcm(rms: 0.3));
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Finder resetButton() => findTooltip('Reset alert counter');

  /// The Material dialog's button whose text is [text].
  Finder dialogButton(String text) => find
      .ancestor(
        of: find.text(text),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      )
      .first;

  /// The focus target around "Alerts this session: N".
  Finder counterReading() => find
      .ancestor(
        of: find.bySemanticsLabel(RegExp('^Alerts this session: ')),
        matching: find.byType(Focus),
      )
      .first;

  /// Whether the keyboard focus is on the control [finder] finds (on it or
  /// on the button around it; never on a parent such as the page).
  bool focusIsOn(WidgetTester tester, Finder finder) {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null) return false;
    final target = tester.element(finder);
    bool isAncestor(BuildContext ancestor, BuildContext of) {
      if (identical(ancestor, of)) return true;
      var found = false;
      of.visitAncestorElements((element) {
        found = identical(element, ancestor);
        return !found;
      });
      return found;
    }

    return isAncestor(target, focused);
  }

  group('compact', () {
    testWidgets('starts at 0 and shows each alert that fires', (tester) async {
      await pumpCounter(tester);
      expect(find.text('Alerts'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);

      await alerts(tester, 2);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('screen readers hear "Alerts this session: N" when they '
        'focus it, never as a live region', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCounter(tester);
      await alerts(tester, 3);
      expect(find.semantics.byLabel('Alerts this session: 3'), findsOne);
      expect(
        tester.getSemantics(find.text('3')),
        isSemantics(label: 'Alerts this session: 3', isLiveRegion: false),
      );
      handle.dispose();
    });

    testWidgets(
      'no announcement of its own when it grows (the alert already speaks)',
      (tester) async {
        await pumpCounter(tester);
        tester.takeAnnouncements();
        await alerts(tester, 2);
        await tester.pumpAndSettle();
        expect(tester.takeAnnouncements(), isEmpty);
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets('speaks Spanish', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCounter(tester, locale: const Locale('es'));
      await alerts(tester, 1);
      expect(find.text('Avisos'), findsOneWidget);
      expect(find.semantics.byLabel('Avisos en esta sesión: 1'), findsOne);
      expect(findTooltip('Reiniciar contador de avisos'), findsOneWidget);

      await tester.tap(findTooltip('Reiniciar contador de avisos'));
      await tester.pumpAndSettle();
      expect(find.text('¿Reiniciar contador?'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
      expect(find.text('Reiniciar'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the reset button is 48×48 and labelled', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCounter(tester);
      expect(tester.getSize(resetButton()), const Size(48, 48));
      expect(
        tester.getSemantics(
          find.descendant(of: resetButton(), matching: find.byType(Icon)),
        ),
        isSemantics(label: 'Reset alert counter', isButton: true),
      );
      handle.dispose();
    });
  });

  group('pill (expanded strip, plan 007 HU-02)', () {
    testWidgets('"Alerts", a 24-pt number and an icon-only ↺ on a grouped '
        'capsule', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCounter(tester, pill: true, size: expandedSize);
      await alerts(tester, 2);
      expect(find.text('Alerts'), findsOneWidget);
      expect(find.text('Alerts this session'), findsNothing);
      expect(tester.widget<Text>(find.text('2')).style!.fontSize, 24);
      // No visible "Reset": an icon with its tooltip and accessible name.
      expect(find.text('Reset'), findsNothing);
      expect(tester.getSize(resetButton()), const Size(48, 48));
      expect(
        tester.getSemantics(
          find.descendant(of: resetButton(), matching: find.byType(Icon)),
        ),
        isSemantics(label: 'Reset alert counter', isButton: true),
      );
      expect(find.semantics.byLabel('Alerts this session: 2'), findsOne);
      final capsule = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(AlertCounter),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = capsule.decoration as ShapeDecoration;
      expect(decoration.shape, isA<StadiumBorder>());
      expect(decoration.color, AppColors.light.groupFill);
      // The ↺ closes the pill on the right.
      expect(
        tester.getRect(resetButton()).right,
        tester.getRect(find.byType(AlertCounter)).right,
      );
      handle.dispose();
    });

    testWidgets('speaks Spanish: "Avisos" and "Reiniciar contador de '
        'avisos"', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCounter(
        tester,
        pill: true,
        size: expandedSize,
        locale: const Locale('es'),
      );
      await alerts(tester, 1);
      expect(find.text('Avisos'), findsOneWidget);
      expect(findTooltip('Reiniciar contador de avisos'), findsOneWidget);
      expect(
        find.semantics.byLabel('Reiniciar contador de avisos'),
        isSemantics(isButton: true, isEnabled: true),
      );
      expect(find.semantics.byLabel('Avisos en esta sesión: 1'), findsOne);
      handle.dispose();
    });

    testWidgets('without its label: only the number and the ↺', (tester) async {
      await pumpCounter(
        tester,
        pill: true,
        showLabel: false,
        size: expandedSize,
      );
      await alerts(tester, 2);
      expect(find.text('Alerts'), findsNothing);
      expect(find.text('2'), findsOneWidget);
      expect(tester.getSize(resetButton()), const Size(48, 48));
    });

    testWidgets('confirmed in the dialog: back to 0 and the focus on the '
        'reading', (tester) async {
      await pumpCounter(tester, pill: true, size: expandedSize);
      await alerts(tester, 2);
      await tester.tap(resetButton());
      await tester.pumpAndSettle();
      expect(find.text('Reset counter?'), findsOneWidget);
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(alert().count, 0);
      expect(find.text('0'), findsOneWidget);
      expect(focusIsOn(tester, counterReading()), isTrue);
    });

    for (final textScale in [1.0, 2.0]) {
      for (final leading in [false, true]) {
        testWidgets('pillMinWidth is its real width without a label, '
            'text at ${textScale * 100} %, ${leading ? 'with' : 'without'} '
            'a leading badge', (tester) async {
          for (final count in [0, 7, 12]) {
            await listening().start();
            await pumpApp(
              tester,
              Scaffold(
                body: Center(
                  child: SessionCounter(
                    count: count,
                    canReset: true,
                    onReset: () {},
                    pill: true,
                    leading: leading
                        ? const SizedBox.square(dimension: AppSpacing.starBadge)
                        : null,
                    leadingWidth: leading ? AppSpacing.starBadge : 0,
                    texts: _texts,
                  ),
                ),
              ),
              listening: listening(),
              playground: playground(),
              alert: alert(),
              size: expandedSize,
              textScale: textScale,
            );
            final counter = find.byType(SessionCounter);
            expect(
              SessionCounter.pillMinWidth(
                tester.element(counter),
                count: count,
                leading: leading,
              ),
              closeTo(tester.getSize(counter).width, 0.01),
              reason: '$count',
            );
          }
        });
      }
    }
  });

  testWidgets('pill: one row, as tall as a control (it never makes the '
      'strip taller)', (tester) async {
    await pumpCounter(tester, pill: true, size: expandedSize);
    await alerts(tester, 12);
    expect(tester.getSize(find.byType(AlertCounter)).height, 48);
  });

  testWidgets('compact: one row, as tall as a control (it never makes the '
      'bar taller)', (tester) async {
    await pumpCounter(tester);
    await alerts(tester, 12);
    expect(tester.getSize(find.byType(AlertCounter)).height, 48);
  });

  testWidgets('pill with room: the whole label shows (it only fades when '
      'short of room)', (tester) async {
    await listening().start();
    await pumpApp(
      tester,
      const Scaffold(
        body: Center(
          child: SizedBox(
            width: 560,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AlertCounter(pill: true),
            ),
          ),
        ),
      ),
      listening: listening(),
      playground: playground(),
      alert: alert(),
      size: expandedSize,
    );
    await alerts(tester, 12);
    final label = tester.renderObject<RenderParagraph>(find.text('Alerts'));
    expect(label.debugHasOverflowShader, isFalse);
  });

  testWidgets('pill, narrow and at 200 %: the number and the ↺ stay whole, '
      'the label fades, nothing overflows', (tester) async {
    await listening().start();
    await pumpApp(
      tester,
      const Scaffold(
        body: Center(
          child: SizedBox(width: 180, child: AlertCounter(pill: true)),
        ),
      ),
      listening: listening(),
      playground: playground(),
      alert: alert(),
      size: expandedSize,
      textScale: 2,
    );
    await alerts(tester, 12);
    expect(tester.takeException(), isNull);
    final number = tester.renderObject<RenderParagraph>(find.text('12'));
    expect(number.debugHasOverflowShader, isFalse);
    expect(
      tester
          .renderObject<RenderParagraph>(find.text('Alerts'))
          .debugHasOverflowShader,
      isTrue,
    );
    expect(tester.getSize(resetButton()), const Size(48, 48));
    expect(tester.getSize(find.byType(AlertCounter)).height, lessThan(2 * 48));
  });

  for (final brightness in Brightness.values) {
    testWidgets('Material dialog on the elevated surface, '
        '${brightness.name} (never black on black)', (tester) async {
      await pumpCounter(tester, brightness: brightness);
      await alerts(tester, 1);
      await tester.tap(resetButton());
      await tester.pumpAndSettle();
      final surface = tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byType(Dialog),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color;
      final colors = brightness == Brightness.light
          ? AppColors.light
          : AppColors.dark;
      expect(surface, colors.glassSolid);
    });
  }

  // Nothing to reset at 0: the button is off until the first alert.
  for (final pill in [false, true]) {
    testWidgets('${pill ? 'pill' : 'compact'}: Reset is disabled at '
        '0 (no tap, no focus, announced as disabled) and on after an alert', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpCounter(
        tester,
        pill: pill,
        size: pill ? expandedSize : compactSize,
      );
      final button = find.semantics.byLabel('Reset alert counter');
      expect(
        button,
        isSemantics(isButton: true, isEnabled: false, hasTapAction: false),
      );
      final target = resetButton();
      await tester.tap(target, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Reset counter?'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      // Nothing inside the counter takes the focus.
      final focused = FocusManager.instance.primaryFocus?.context;
      var inside = false;
      focused?.visitAncestorElements((element) {
        inside = element.widget is AlertCounter;
        return !inside;
      });
      expect(inside, isFalse);

      await alerts(tester, 1);
      expect(
        button,
        isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
      );
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(find.text('Reset counter?'), findsOneWidget);
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      expect(alert().count, 0);
      expect(button, isSemantics(isButton: true, isEnabled: false));
      handle.dispose();
    });
  }

  group('reset, confirmed in a dialog', () {
    testWidgets('Cancel keeps the count; Reset puts it back to 0', (
      tester,
    ) async {
      await pumpCounter(tester);
      await alerts(tester, 2);

      await tester.tap(resetButton());
      await tester.pumpAndSettle();
      expect(find.text('Reset counter?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Reset counter?'), findsNothing);
      expect(alert().count, 2);
      expect(find.text('2'), findsOneWidget);

      await tester.tap(resetButton());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(find.text('Reset counter?'), findsNothing);
      expect(alert().count, 0);
      expect(find.text('0'), findsOneWidget);
    }, variant: TargetPlatformVariant.all());

    testWidgets('the platform dialog: Cupertino on iOS and macOS', (
      tester,
    ) async {
      await pumpCounter(tester);
      await alerts(tester, 1);
      await tester.tap(resetButton());
      await tester.pumpAndSettle();
      final apple = switch (defaultTargetPlatform) {
        TargetPlatform.iOS || TargetPlatform.macOS => true,
        _ => false,
      };
      expect(
        find.byType(CupertinoAlertDialog),
        apple ? findsOneWidget : findsNothing,
      );
      // Material's AlertDialog is a Dialog; Cupertino's is not.
      expect(find.byType(Dialog), apple ? findsNothing : findsOneWidget);
    }, variant: TargetPlatformVariant.all());

    testWidgets(
      'keyboard: Tab and Enter open it, Esc cancels and focus returns to '
      'the button',
      (tester) async {
        await pumpCounter(tester);
        await alerts(tester, 1);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(focusIsOn(tester, resetButton()), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('Reset counter?'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Reset counter?'), findsNothing);
        expect(alert().count, 1);
        expect(focusIsOn(tester, resetButton()), isTrue);
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets(
      'keyboard on Android, Windows and Linux: Tab to Reset, Enter',
      (tester) async {
        await pumpCounter(tester);
        await alerts(tester, 1);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();

        // Cancel first, then Reset.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(focusIsOn(tester, dialogButton('Cancel')), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(focusIsOn(tester, dialogButton('Reset')), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('Reset counter?'), findsNothing);
        expect(alert().count, 0);
        // Reset is now disabled (nothing to reset): the focus goes to the
        // count it just reset, not to the page.
        expect(focusIsOn(tester, counterReading()), isTrue);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.windows,
        TargetPlatform.linux,
      }),
    );

    testWidgets(
      'keyboard on iOS and macOS: Return resets (the default action), '
      'as in a native alert',
      (tester) async {
        await pumpCounter(tester);
        await alerts(tester, 1);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('Reset counter?'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('Reset counter?'), findsNothing);
        expect(alert().count, 0);
        // Reset is now disabled (nothing to reset): the focus goes to the
        // count it just reset, not to the page.
        expect(focusIsOn(tester, counterReading()), isTrue);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );

    testWidgets(
      'screen readers: a titled dialog with two buttons; tapping Reset '
      'resets',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpCounter(tester);
        await alerts(tester, 2);
        tester.semantics.tap(find.semantics.byLabel('Reset alert counter'));
        await tester.pumpAndSettle();
        expect(find.semantics.byLabel('Reset counter?'), findsOne);
        expect(
          find.semantics.byPredicate(
            (node) => node.flagsCollection.isButton && node.label == 'Cancel',
          ),
          findsOne,
        );
        final confirm = find.semantics.byPredicate(
          (node) => node.flagsCollection.isButton && node.label == 'Reset',
        );
        expect(confirm, findsOne);
        tester.semantics.tap(confirm);
        await tester.pumpAndSettle();
        expect(alert().count, 0);
        handle.dispose();
      },
      variant: TargetPlatformVariant.all(),
    );

    testWidgets('a reset brings no alert message back', (tester) async {
      await pumpCounter(tester);
      await alerts(tester, 1);
      final serial = alert().alertSerial;
      await tester.tap(resetButton());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(alert().alertSerial, serial);
    });
  });

  for (final brightness in Brightness.values) {
    for (final pill in [false, true]) {
      testWidgets('a11y guidelines, ${pill ? 'pill' : 'compact'}, '
          '${brightness.name}, also with the dialog open', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpCounter(
          tester,
          pill: pill,
          size: pill ? expandedSize : compactSize,
          brightness: brightness,
        );
        await alerts(tester, 2);
        await expectAccessibilityGuidelines(tester);
        await tester.tap(resetButton());
        await tester.pumpAndSettle();
        await expectAccessibilityGuidelines(tester);
        handle.dispose();
      });
    }
  }

  testWidgets('text at 200 %: nothing overflows, dialog included', (
    tester,
  ) async {
    for (final pill in [false, true]) {
      await pumpCounter(
        tester,
        pill: pill,
        size: pill ? expandedSize : compactSize,
        textScale: 2,
      );
      await alerts(tester, 1);
      expect(tester.takeException(), isNull);
      await tester.tap(resetButton());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    }
  });
}

/// Texts for a bare [SessionCounter], without a label.
const _texts = SessionCounterTexts(
  semantics: 'Count',
  resetLabel: 'Reset count',
  resetTitle: 'Reset count?',
  resetCancel: 'Cancel',
  resetConfirm: 'Reset',
);
