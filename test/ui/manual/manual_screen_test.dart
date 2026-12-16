import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations_en.dart';
import 'package:noisyclass/l10n/app_localizations_es.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/manual/widgets/manual_screen.dart';
import 'package:noisyclass/ui/manual/widgets/show_manual.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  final en = AppLocalizationsEn();
  ListeningViewModel? created;

  tearDown(() {
    created?.dispose();
    created = null;
  });

  /// A screen with an "Open" button that opens the guide.
  Future<void> pumpOpener(
    WidgetTester tester, {
    Size size = compactSize,
    double textScale = 1,
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
    bool disableAnimations = false,
  }) async {
    final listening = created = listeningViewModel(FakeMicrophoneService());
    await pumpApp(
      tester,
      Scaffold(
        body: Center(
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => showManual(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
      listening: listening,
      size: size,
      textScale: textScale,
      locale: locale,
      brightness: brightness,
      disableAnimations: disableAnimations,
    );
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  bool openerFocused(WidgetTester tester) =>
      Focus.of(tester.element(find.text('Open'))).hasFocus;

  group('ManualScreen', () {
    testWidgets('shows the title, Close, the index and every section', (
      tester,
    ) async {
      await pumpOpener(tester);
      await open(tester);

      expect(find.byType(ManualScreen), findsOneWidget);
      expect(find.text(en.manualTitle), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      expect(find.text(en.manualIndexTitle.toUpperCase()), findsOneWidget);
      // Each section once in the index; its heading further down.
      expect(find.text(en.manualStartTitle), findsNWidgets(2));
      expect(find.text(en.manualTroubleTitle), findsNWidgets(2));
      await expectAccessibilityGuidelines(tester);
    });

    testWidgets('closes with Close and gives the focus back', (tester) async {
      await pumpOpener(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(openerFocused(tester), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(ManualScreen), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.byType(ManualScreen), findsNothing);
      expect(openerFocused(tester), isTrue);
    });

    testWidgets('closes with Esc and with back', (tester) async {
      await pumpOpener(tester);
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(ManualScreen), findsNothing);

      await open(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ManualScreen), findsNothing);
    });

    testWidgets('Tab goes to Close first, then to the index', (tester) async {
      await pumpOpener(tester);
      await open(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(Focus.of(tester.element(find.text('Close'))).hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        Focus.of(tester.element(find.text(en.manualStartTitle).first)).hasFocus,
        isTrue,
      );
    });

    testWidgets('an index entry scrolls to its section and announces it', (
      tester,
    ) async {
      await pumpOpener(tester);
      await open(tester);
      final heading = find.text(en.manualTroubleTitle).last;
      expect(
        tester.getTopLeft(heading).dy,
        greaterThan(compactSize.height),
        reason: 'starts below the fold',
      );
      tester.takeAnnouncements();

      await tester.tap(find.text(en.manualTroubleTitle).first);
      await tester.pumpAndSettle();

      final top = tester.getTopLeft(heading).dy;
      expect(top, greaterThanOrEqualTo(0));
      expect(top, lessThan(compactSize.height / 2));
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        contains(en.manualTroubleTitle),
      );
    });

    testWidgets('reads the title and the sections as headings', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpOpener(tester);
      await open(tester);

      for (final label in [en.manualTitle, en.manualStartTitle]) {
        expect(
          find
              .bySemanticsLabel(label)
              .evaluate()
              .where(
                (e) => tester
                    .getSemantics(find.byElementPredicate((x) => x == e))
                    .flagsCollection
                    .isHeader,
              ),
          isNotEmpty,
          reason: label,
        );
      }
      handle.dispose();
    });

    testWidgets('expanded: the text is a reading column, centred', (
      tester,
    ) async {
      await pumpOpener(tester, size: expandedSize);
      await open(tester);

      const margin = (1280 - AppSpacing.manualMaxWidth) / 2;
      for (final text in [en.manualStart1, en.manualStartTitle]) {
        final box = tester.getRect(find.text(text).last);
        expect(box.left, greaterThanOrEqualTo(margin - 1), reason: text);
        expect(box.right, lessThanOrEqualTo(1280 - margin + 1), reason: text);
      }
    });

    testWidgets('fits at 200 % text, compact and expanded', (tester) async {
      for (final size in [compactSize, expandedSize]) {
        await pumpOpener(tester, size: size, textScale: 2);
        await open(tester);
        expect(tester.takeException(), isNull, reason: '$size');
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        created?.dispose();
        created = null;
      }
    });

    testWidgets('follows the app language and the dark theme', (tester) async {
      final es = AppLocalizationsEs();
      await pumpOpener(
        tester,
        locale: const Locale('es'),
        brightness: Brightness.dark,
      );
      await open(tester);

      expect(find.text(es.manualTitle), findsOneWidget);
      expect(find.text('Cerrar'), findsOneWidget);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  });

  group('ManualRoute', () {
    double progress(WidgetTester tester) =>
        ModalRoute.of(tester.element(find.byType(ManualScreen)))!
            .animation!
            .value;

    testWidgets('slides in with the platform transition', (tester) async {
      await pumpOpener(tester);
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      expect(progress(tester), lessThan(1));
      await tester.pumpAndSettle();
    });

    testWidgets('appears at once with reduced motion', (tester) async {
      await pumpOpener(tester, disableAnimations: true);
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump();

      expect(progress(tester), 1);
    });
  });
}
