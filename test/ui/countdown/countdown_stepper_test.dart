import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/localization_delegates.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_theme.dart';
import 'package:noisyclass/ui/core/widgets/control_button.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_stepper.dart';

import '../../helpers/pump_app.dart';

/// One stepper of the countdown's duration (plan 012, HU-02, design.md
/// §9, §11): − value +, the same widget for minutes and seconds.
void main() {
  late int value;
  late List<int> changes;

  /// A minutes stepper (1–99) or a seconds one (0–59) at [start].
  Future<void> pumpStepper(
    WidgetTester tester, {
    int start = 10,
    bool minutes = true,
    bool enabled = true,
    Locale locale = const Locale('en'),
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    value = start;
    changes = [];
    tester.view
      ..physicalSize = const Size(400, 400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: brightness == Brightness.light
            ? AppTheme.light()
            : AppTheme.dark(),
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
        home: Scaffold(
          body: Center(
            child: StatefulBuilder(
              builder: (context, setState) {
                final l10n = AppLocalizations.of(context);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Something before it, to Tab from.
                    TextButton(onPressed: () {}, child: const Text('Before')),
                    CountdownStepper(
                      label: minutes
                          ? l10n.countdownMinutesLabel
                          : l10n.countdownSecondsLabel,
                      value: value,
                      min: minutes ? 1 : 0,
                      max: minutes ? 99 : 59,
                      valueLabel: minutes
                          ? l10n.countdownMinutes
                          : l10n.countdownSeconds,
                      decreaseLabel: minutes
                          ? l10n.countdownMinutesDecrease
                          : l10n.countdownSecondsDecrease,
                      increaseLabel: minutes
                          ? l10n.countdownMinutesIncrease
                          : l10n.countdownSecondsIncrease,
                      onChanged: enabled
                          ? (next) => setState(() {
                              changes.add(next);
                              value = next;
                            })
                          : null,
                    ),
                    TextButton(onPressed: () {}, child: const Text('After')),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder minus() => find.byIcon(Icons.remove_rounded);
  Finder plus() => find.byIcon(Icons.add_rounded);
  ControlButton buttonOf(WidgetTester tester, Finder icon) =>
      tester.widget<ControlButton>(
        find.ancestor(of: icon, matching: find.byType(ControlButton)),
      );

  testWidgets('the label above and the value in two digits', (tester) async {
    await pumpStepper(tester, start: 5, minutes: false);
    expect(find.text('Seconds'), findsOneWidget);
    expect(find.text('05'), findsOneWidget);
    expect(
      tester.getRect(find.text('Seconds')).bottom,
      lessThanOrEqualTo(tester.getRect(find.text('05')).top),
    );
  });

  testWidgets('− and + go one at a time', (tester) async {
    await pumpStepper(tester);
    await tester.tap(plus());
    await tester.pump();
    expect(find.text('11'), findsOneWidget);
    await tester.tap(minus());
    await tester.pump();
    await tester.tap(minus());
    await tester.pump();
    expect(changes, [11, 10, 9]);
    expect(find.text('09'), findsOneWidget);
  });

  testWidgets('minutes: − disabled at 1, + disabled at 99', (tester) async {
    await pumpStepper(tester, start: 1);
    expect(buttonOf(tester, minus()).onPressed, isNull);
    expect(buttonOf(tester, plus()).onPressed, isNotNull);
    await tester.tap(minus(), warnIfMissed: false);
    expect(changes, isEmpty);
    await pumpStepper(tester, start: 99);
    expect(buttonOf(tester, plus()).onPressed, isNull);
    expect(buttonOf(tester, minus()).onPressed, isNotNull);
  });

  testWidgets('seconds: − disabled at 00, + disabled at 59', (tester) async {
    await pumpStepper(tester, start: 0, minutes: false);
    expect(find.text('00'), findsOneWidget);
    expect(buttonOf(tester, minus()).onPressed, isNull);
    await pumpStepper(tester, start: 59, minutes: false);
    expect(buttonOf(tester, plus()).onPressed, isNull);
  });

  testWidgets('without onChanged: both buttons and the value disabled, '
      'and the reader says so', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpStepper(tester, enabled: false);
    expect(buttonOf(tester, minus()).onPressed, isNull);
    expect(buttonOf(tester, plus()).onPressed, isNull);
    expect(
      tester.getSemantics(find.text('10')),
      matchesSemantics(
        value: '10 minutes',
        hasEnabledState: true,
        // Not enabled, no actions.
      ),
    );
    handle.dispose();
  });

  group('screen reader', () {
    testWidgets('English: the value with its unit and plural, no label; '
        'adjustable; − and + labelled', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpStepper(tester, start: 12);
      expect(
        tester.getSemantics(find.text('12')),
        matchesSemantics(
          value: '12 minutes',
          increasedValue: '13 minutes',
          decreasedValue: '11 minutes',
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      expect(find.bySemanticsLabel('Fewer minutes'), findsOneWidget);
      expect(find.bySemanticsLabel('More minutes'), findsOneWidget);
      // The visible label is not read: the unit says which stepper it is.
      expect(find.bySemanticsLabel('Minutes'), findsNothing);

      await pumpStepper(tester, start: 2);
      expect(
        tester.getSemantics(find.text('02')),
        matchesSemantics(
          value: '2 minutes',
          increasedValue: '3 minutes',
          decreasedValue: '1 minute',
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      await pumpStepper(tester, start: 1, minutes: false);
      expect(tester.getSemantics(find.text('01')).value, '1 second');
      handle.dispose();
    });

    testWidgets('Spanish: «12 minutos», «1 minuto», «30 segundos», '
        '«1 segundo»; «Menos minutos» / «Más segundos»', (tester) async {
      final handle = tester.ensureSemantics();
      const es = Locale('es');
      await pumpStepper(tester, start: 12, locale: es);
      expect(tester.getSemantics(find.text('12')).value, '12 minutos');
      expect(find.bySemanticsLabel('Menos minutos'), findsOneWidget);
      expect(find.bySemanticsLabel('Más minutos'), findsOneWidget);
      expect(find.text('Minutos'), findsOneWidget);
      await pumpStepper(tester, start: 1, locale: es);
      expect(tester.getSemantics(find.text('01')).value, '1 minuto');
      await pumpStepper(tester, start: 30, minutes: false, locale: es);
      expect(tester.getSemantics(find.text('30')).value, '30 segundos');
      expect(find.bySemanticsLabel('Menos segundos'), findsOneWidget);
      expect(find.bySemanticsLabel('Más segundos'), findsOneWidget);
      await pumpStepper(tester, start: 1, minutes: false, locale: es);
      expect(tester.getSemantics(find.text('01')).value, '1 segundo');
      handle.dispose();
    });

    testWidgets('the adjust actions move the value within the limits', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpStepper(tester, start: 98);
      tester.semantics.increase(find.semantics.byValue('98 minutes'));
      await tester.pump();
      expect(value, 99);
      final node = tester.getSemantics(find.text('99'));
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.increase),
        isFalse,
      );
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.decrease),
        isTrue,
      );
      handle.dispose();
    });

    testWidgets(
      'Android and web: a live region of its own says the new value after '
      '− or +, empty until then; the value itself is not live',
      (tester) async {
        final handle = tester.ensureSemantics();
        List<String> liveLabels() => find.semantics
            .byPredicate((node) => node.flagsCollection.isLiveRegion)
            .evaluate()
            .map((node) => node.label)
            .toList();
        await pumpStepper(tester);
        expect(liveLabels(), ['']);
        await tester.tap(plus());
        await tester.pumpAndSettle();
        expect(liveLabels(), ['11 minutes']);
        await tester.tap(minus());
        await tester.pumpAndSettle();
        await tester.tap(minus());
        await tester.pumpAndSettle();
        expect(liveLabels(), ['9 minutes']);
        handle.dispose();
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );

    testWidgets(
      'a change is announced with the new value (not on appear)',
      (tester) async {
        await pumpStepper(tester, start: 2);
        expect(tester.takeAnnouncements(), isEmpty);
        await tester.tap(minus());
        await tester.pumpAndSettle();
        expect(tester.takeAnnouncements().map((a) => a.message), ['1 minute']);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );
    // The reader speaks an adjustable's new value itself when it adjusts
    // it (VoiceOver swipe, TalkBack adjust): announcing it too would say
    // it twice. − and + still announce it (plan.md, HU-02 notes).
    testWidgets(
      'the adjust actions add no announcement; − and + still do',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpStepper(tester);
        tester.semantics.increase(find.semantics.byValue('10 minutes'));
        await tester.pumpAndSettle();
        expect(value, 11);
        expect(tester.takeAnnouncements(), isEmpty);
        await tester.tap(plus());
        await tester.pumpAndSettle();
        expect(tester.takeAnnouncements().map((a) => a.message), [
          '12 minutes',
        ]);
        handle.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );

    testWidgets(
      'Android and web: the adjust actions leave the live region empty; '
      '− and + fill it',
      (tester) async {
        final handle = tester.ensureSemantics();
        List<String> liveLabels() => find.semantics
            .byPredicate((node) => node.flagsCollection.isLiveRegion)
            .evaluate()
            .map((node) => node.label)
            .toList();
        await pumpStepper(tester);
        await tester.tap(plus());
        await tester.pumpAndSettle();
        expect(liveLabels(), ['11 minutes']);
        tester.semantics.decrease(find.semantics.byValue('11 minutes'));
        await tester.pumpAndSettle();
        expect(value, 10);
        expect(liveLabels(), ['']);
        // Back to 11 with +: spoken again.
        await tester.tap(plus());
        await tester.pumpAndSettle();
        expect(liveLabels(), ['11 minutes']);
        handle.dispose();
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );
  });

  group('keyboard', () {
    testWidgets('Tab reaches the value and skips − and +; ↑ and ↓ move it '
        'within the limits', (tester) async {
      await pumpStepper(tester, start: 98);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab); // Before
      await tester.sendKeyEvent(LogicalKeyboardKey.tab); // the value
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        find
            .ancestor(
              of: find.byElementPredicate((e) => e == focused),
              matching: find.byType(ControlButton),
            )
            .evaluate(),
        isEmpty,
        reason: 'not − or +',
      );
      expect(
        find
            .ancestor(
              of: find.byElementPredicate((e) => e == focused),
              matching: find.byType(CountdownStepper),
            )
            .evaluate(),
        isNotEmpty,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(changes, [99], reason: 'not past 99');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(value, 98);

      // Next Tab: past the stepper, to After.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus!.context!
            .findAncestorWidgetOfExactType<TextButton>()
            ?.child,
        isA<Text>().having((t) => t.data, 'data', 'After'),
      );
    });

    testWidgets('disabled: the value is not a Tab stop', (tester) async {
      await pumpStepper(tester, enabled: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab); // Before
      await tester.sendKeyEvent(LogicalKeyboardKey.tab); // After
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus!.context!
            .findAncestorWidgetOfExactType<TextButton>()
            ?.child,
        isA<Text>().having((t) => t.data, 'data', 'After'),
      );
    });
  });

  testWidgets('− and + are 48 targets; the value keeps the width of «00»', (
    tester,
  ) async {
    await pumpStepper(tester, start: 11);
    expect(
      tester.getSize(find.byType(ControlButton).first),
      const Size.square(AppSpacing.minTarget),
    );
    final eleven = tester.getSize(find.text('11')).width;
    await pumpStepper(tester, start: 88);
    expect(
      tester.getSize(find.byType(CountdownStepper)).width,
      CountdownStepper.rowWidth(tester.element(find.byType(CountdownStepper))),
    );
    expect(tester.getSize(find.text('88')).width, eleven);
  });

  testWidgets('text at 200 %: nothing cut, the figures at 130 %', (
    tester,
  ) async {
    await pumpStepper(tester, textScale: 2, minutes: false);
    expect(tester.takeException(), isNull);
    final text = tester.widget<Text>(find.text('10'));
    expect(text, isNotNull);
    final scaler = MediaQuery.textScalerOf(tester.element(find.text('10')));
    expect(scaler.scale(10), 13);
  });

  for (final brightness in Brightness.values) {
    testWidgets('${brightness.name}: accessibility guidelines', (tester) async {
      await pumpStepper(tester, brightness: brightness);
      await expectAccessibilityGuidelines(tester);
    });
  }
}
