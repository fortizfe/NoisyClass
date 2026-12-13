import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/alert/widgets/alert_counter.dart';
import 'package:noisyclass/ui/classroom/widgets/fullscreen_button.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_ribbon.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_time_pill.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/main/widgets/meter_caption.dart';
import 'package:noisyclass/ui/main/widgets/meter_strip.dart';
import 'package:noisyclass/ui/main/widgets/meter_value_text.dart';
import 'package:noisyclass/ui/main/widgets/mic_toggle_button.dart';
import 'package:noisyclass/ui/main/widgets/strip_fit.dart';
import 'package:noisyclass/ui/main/widgets/threshold_pill.dart';
import 'package:noisyclass/ui/main/widgets/threshold_slider.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';
import 'package:noisyclass/ui/settings/widgets/settings_button.dart';
import 'package:noisyclass/ui/settings/widgets/settings_panel.dart';
import 'package:noisyclass/ui/stars/view_models/stars_view_model.dart';
import 'package:noisyclass/ui/stars/widgets/star_counter.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';

/// The expanded meter strip in two floors (plan 007 HU-02): one row with
/// the number, its status, the counters' pills and the buttons, and the
/// meter bar below it, cut in three steps when short of room.
///
/// Measured with Roboto, the font the web bundles. The test font draws
/// every glyph a full em wide (about twice a real font), so with it no
/// real strip would fit what the design promises at 840 or 1376.
void main() {
  setUpAll(() async {
    final roboto = FontLoader('Roboto');
    for (final weight in [
      'Regular',
      'Medium',
      'SemiBold',
      'Bold',
      'ExtraBold',
    ]) {
      final bytes = File('assets/fonts/Roboto-$weight.ttf').readAsBytesSync();
      roboto.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await roboto.load();
  });

  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  ListeningViewModel? listeningCreated;
  PlaygroundViewModel? playgroundCreated;
  AlertViewModel? alertCreated;
  StarsViewModel? starsCreated;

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
  StarsViewModel stars() => starsCreated ??= StarsViewModel(
    listening: listening(),
    alert: alert(),
    settings: settings,
    clock: clock.call,
    secondsPerMinute: 2,
  );

  setUp(() {
    microphone = FakeMicrophoneService();
    clock = FakeClock();
    // An alert after 0.5 s of noise, no pause; a star a minute of 2 s.
    settings = SettingsRepository(
      initial: const AppSettings(
        themeId: BallThemeId.colorBalls,
        sustainSeconds: 0.5,
        cooldownSeconds: 0,
        starIntervalMinutes: 1,
      ),
    );
    listeningCreated = null;
    playgroundCreated = null;
    alertCreated = null;
    starsCreated = null;
  });

  tearDown(() {
    starsCreated?.dispose();
    alertCreated?.dispose();
    playgroundCreated?.dispose();
    listeningCreated?.dispose();
  });

  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = const Size(1376, 768),
    double textScale = 1,
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
  }) async {
    await listening().start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening(),
      playground: playground(),
      alert: alert(),
      stars: stars(),
      settings: settings,
      size: size,
      textScale: textScale,
      locale: locale,
      brightness: brightness,
    );
  }

  /// Loud until one more alert fires.
  Future<void> shout(WidgetTester tester) async {
    final before = alert().count;
    while (alert().count == before) {
      clock.advance(0.1);
      microphone.emit(loudPcm(rms: 0.3));
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  /// [seconds] of calm (fake clock), a sample every 0.1 s.
  Future<void> calm(WidgetTester tester, double seconds) async {
    for (var i = 0; i < (seconds * 10).round(); i++) {
      clock.advance(0.1);
      microphone.emit(silentPcm());
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  /// The meter's animation to its end after some noise.
  Future<void> makeNoise(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      microphone.emit(loudPcm());
    }
    await tester.pump();
    await tester.pump(MotionTokens.meterFollow * 2);
  }

  Finder glass() => find
      .ancestor(
        of: find.byType(MeterStrip),
        matching: find.byType(GlassSurface),
      )
      .first;
  Finder divider() => find.descendant(
    of: find.byType(MeterStrip),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is SizedBox &&
          widget.width == AppSpacing.stripDividerWidth &&
          widget.height == AppSpacing.stripDividerHeight,
    ),
  );

  /// "out of 100", in English or Spanish.
  Finder outOf() => find.byWidgetPredicate(
    (widget) =>
        widget is Text &&
        (widget.data == 'out of 100' || widget.data == 'de 100'),
  );
  Finder number() => find.byType(MeterValueText);
  double numberSize(WidgetTester tester) => tester
      .widget<Text>(
        find.descendant(of: number(), matching: find.byType(Text)).last,
      )
      .style!
      .fontSize!;

  Rect rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

  /// [a] and [b] share some height: they sit in the same row.
  bool sameRow(Rect a, Rect b) => a.top < b.bottom && b.top < a.bottom;

  /// Everything of the strip's top row, the pills and the threshold pill.
  Map<String, Finder> parts() => {
    'number': number(),
    'out of 100': outOf(),
    'caption': find.byType(MeterCaption),
    'alerts': find.byType(AlertCounter),
    if (find.byType(StarCounter).evaluate().isNotEmpty)
      'stars': find.byType(StarCounter),
    'divider': divider(),
    'microphone': find.byType(MicToggleButton),
    'full screen': find.byType(FullscreenButton),
    'settings': find.byType(SettingsButton),
    'threshold': find.byType(ThresholdPill),
  };

  /// No two parts overlap and every part is inside the glass.
  void expectNoOverlaps(WidgetTester tester) {
    final rects = parts().map((name, f) => MapEntry(name, rect(tester, f)));
    final strip = rect(tester, glass());
    final names = rects.keys.toList();
    for (var i = 0; i < names.length; i++) {
      final a = rects[names[i]]!;
      expect(
        strip.inflate(0.01).contains(a.topLeft) &&
            strip.inflate(0.01).contains(a.bottomRight),
        isTrue,
        reason: '${names[i]} $a outside the strip $strip',
      );
      for (var j = i + 1; j < names.length; j++) {
        final b = rects[names[j]]!;
        expect(
          a.overlaps(b),
          isFalse,
          reason: '${names[i]} $a overlaps ${names[j]} $b',
        );
      }
    }
  }

  for (final (locale, textScale) in [
    (const Locale('en'), 1.0),
    (const Locale('es'), 1.0),
    (const Locale('en'), 1.5),
  ]) {
    testWidgets('any width from 840 to 2000, $locale at ${textScale * 100} '
        '%: nothing overflows or overlaps, the pills never squeezed below '
        'their number and ↺', (tester) async {
      await pumpMain(tester, locale: locale, textScale: textScale);
      await shout(tester);
      await calm(tester, 2.5);
      expect(stars().stars, greaterThan(0));
      for (var width = 840.0; width <= 2000; width += 6) {
        tester.view.physicalSize = Size(width, 768);
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$width');
        expectNoOverlaps(tester);
        for (final counter in [AlertCounter, StarCounter]) {
          final count = find.descendant(
            of: find.byType(counter),
            matching: find.byWidgetPredicate(
              (w) => w is Text && RegExp(r'^\d+$').hasMatch(w.data ?? ''),
            ),
          );
          expect(
            tester.renderObject<RenderParagraph>(count).didExceedMaxLines,
            isFalse,
            reason: '$counter at $width',
          );
          expect(
            tester.getSize(count).width,
            greaterThanOrEqualTo(
              tester
                      .renderObject<RenderParagraph>(count)
                      .getMaxIntrinsicWidth(double.infinity) -
                  0.01,
            ),
            reason: '$counter at $width',
          );
        }
      }
    });
  }

  group('1376 × 768, text at 100 %', () {
    testWidgets('one row and the bar below: at most 120 high (it was ~200)', (
      tester,
    ) async {
      await pumpMain(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(glass()).height, lessThanOrEqualTo(120));

      // Left to right: number, "out of 100", pills, divider, buttons.
      final order = [
        number(),
        outOf(),
        find.byType(AlertCounter),
        find.byType(StarCounter),
        divider(),
        find.byType(MicToggleButton),
        find.byType(FullscreenButton),
        find.byType(SettingsButton),
      ].map((f) => rect(tester, f)).toList();
      for (var i = 1; i < order.length; i++) {
        expect(order[i - 1].right, lessThanOrEqualTo(order[i].left));
        expect(sameRow(order[0], order[i]), isTrue, reason: '$i');
      }
      // The bar spans the strip, 13.5 inside the control on each side.
      final strip = rect(tester, glass());
      final bar = rect(tester, find.byType(MeterBar));
      expect(bar.left, closeTo(strip.left + AppSpacing.md + 13.5, 0.01));
      expect(bar.right, closeTo(strip.right - AppSpacing.md - 13.5, 0.01));
      expect(bar.top, greaterThanOrEqualTo(order.first.bottom));
      expect(tester.getSize(find.byType(MeterBar)).height, 24);
      expectNoOverlaps(tester);
    });

    testWidgets('room to spare: whole labels and labelled buttons', (
      tester,
    ) async {
      await pumpMain(tester);
      for (final label in ['Alerts', 'Stars']) {
        expect(
          tester
              .renderObject<RenderParagraph>(find.text(label))
              .debugHasOverflowShader,
          isFalse,
          reason: label,
        );
      }
      expect(find.text('Turn microphone off'), findsOneWidget);
      expect(find.text('Full screen'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('the number never moves what is around it when its digits '
        'change', (tester) async {
      await pumpMain(tester);
      final before = rect(tester, outOf());
      final pills = rect(tester, find.byType(AlertCounter));
      await makeNoise(tester);
      expect(listening().level.value.round(), greaterThan(9));
      expect(rect(tester, outOf()), before);
      expect(rect(tester, find.byType(AlertCounter)), pills);
    });
  });

  testWidgets('the level rebuilds only the number, its caption and the '
      'bar: never the row, its measures or the pills', (tester) async {
    await pumpMain(tester);
    final pill = tester.widget(find.byType(AlertCounter));
    final button = tester.widget(find.byType(SettingsButton));
    await makeNoise(tester);
    expect(listening().level.value.round(), greaterThan(0));
    expect(identical(tester.widget(find.byType(AlertCounter)), pill), isTrue);
    expect(
      identical(tester.widget(find.byType(SettingsButton)), button),
      isTrue,
    );
  });

  group('the number: 7 % of the window height, 56 to 96', () {
    testWidgets('56 at 768 high', (tester) async {
      await pumpMain(tester);
      expect(numberSize(tester), 56);
    });

    testWidgets('96 at 1440 high: the strip at most 160', (tester) async {
      await pumpMain(tester, size: const Size(1376, 1440));
      expect(numberSize(tester), 96);
      expect(tester.getSize(glass()).height, lessThanOrEqualTo(160));
      expectNoOverlaps(tester);
    });

    testWidgets('recomputed when the window height changes (full screen)', (
      tester,
    ) async {
      await pumpMain(tester);
      expect(numberSize(tester), 56);
      tester.view.physicalSize = const Size(1376, 1200);
      await tester.pump();
      expect(numberSize(tester), closeTo(84, 1e-9));
      expect(tester.takeException(), isNull);
    });
  });

  for (final size in [const Size(1000, 768), const Size(840, 800)]) {
    testWidgets('$size, text at 100 %: still one row, icon-only buttons and '
        'pills without labels', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpMain(tester, size: size);
      expect(tester.takeException(), isNull);
      expect(find.text('Settings'), findsNothing);
      expect(find.text('Turn microphone off'), findsNothing);
      expect(tester.getSize(findTooltip('Settings')), const Size(48, 48));
      expect(find.semantics.byLabel('Settings'), isSemantics(isButton: true));
      // Labels go first and never come back with icon-only buttons.
      expect(find.text('Alerts'), findsNothing);
      expect(find.text('Stars'), findsNothing);
      final numberRect = rect(tester, number());
      for (final part in parts().entries) {
        if (part.key == 'threshold') continue;
        expect(
          sameRow(numberRect, rect(tester, part.value)),
          isTrue,
          reason: part.key,
        );
      }
      expectNoOverlaps(tester);
      handle.dispose();
    });
  }

  for (final size in [const Size(840, 800), const Size(1376, 768)]) {
    testWidgets('$size, text at 200 %: nothing cut or overlapping, the '
        'balls keep their minimum height', (tester) async {
      await pumpMain(tester, size: size, textScale: 2);
      expect(tester.takeException(), isNull);
      expectNoOverlaps(tester);
      if (size.width == 840) {
        // Two rows: the pills and the buttons below the number.
        final numberRect = rect(tester, number());
        expect(
          rect(tester, find.byType(AlertCounter)).top,
          greaterThanOrEqualTo(numberRect.bottom),
        );
        expect(
          rect(tester, find.byType(SettingsButton)).top,
          greaterThanOrEqualTo(numberRect.bottom),
        );
      }
      final balls = find.byType(PlaygroundView, skipOffstage: false);
      await tester.ensureVisible(balls);
      await tester.pumpAndSettle();
      expect(
        tester.getSize(balls).height,
        greaterThanOrEqualTo(AppSpacing.playAreaMinHeight),
      );
    });
  }

  testWidgets('two rows in a short window at 200 %: the page scrolls, and '
      'the threshold pill still follows the finger from the first move', (
    tester,
  ) async {
    await pumpMain(tester, size: const Size(840, 340), textScale: 2);
    final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(page.position.maxScrollExtent, greaterThan(0));
    await tester.ensureVisible(find.byType(ThresholdPill));
    await tester.pumpAndSettle();
    final scrolled = page.position.pixels;
    final bar = rect(tester, find.byType(MeterBar));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ThresholdPill)),
    );
    // A diagonal move: the pill takes it, the page does not scroll.
    await gesture.moveBy(Offset(bar.width * 0.10, 12));
    await tester.pump();
    expect(settings.settings.threshold, 70);
    expect(page.position.pixels, scrolled);
    await gesture.up();
  });

  testWidgets('over the threshold: "▲ Above the threshold" in red under '
      '"out of 100", and no button moves', (tester) async {
    await settings.update(settings.settings.copyWith(threshold: 10));
    await pumpMain(tester);
    final buttons = [
      find.byType(MicToggleButton),
      find.byType(FullscreenButton),
      find.byType(SettingsButton),
    ];
    final before = buttons.map((f) => rect(tester, f)).toList();
    await makeNoise(tester);
    final above = find.text('Above the threshold');
    expect(above, findsOneWidget);
    expect(tester.widget<Text>(above).style!.color, AppColors.light.over);
    expect(
      rect(tester, above).top,
      greaterThanOrEqualTo(rect(tester, outOf()).bottom),
    );
    expect(
      find.descendant(
        of: find.byType(MeterCaption),
        matching: find.byIcon(Icons.arrow_drop_up_rounded),
      ),
      findsOneWidget,
    );
    expect(buttons.map((f) => rect(tester, f)).toList(), before);
  });

  testWidgets('microphone off: "—", and "Microphone off" with its icon under '
      '"out of 100"', (tester) async {
    await pumpMain(tester);
    await tester.tap(find.byType(MicToggleButton));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: number(), matching: find.text('—')),
      findsOneWidget,
    );
    final reason = find.text('Microphone off');
    expect(reason, findsOneWidget);
    expect(
      rect(tester, reason).top,
      greaterThanOrEqualTo(rect(tester, outOf()).bottom),
    );
    expect(find.text('Noise level'), findsNothing);
    expect(find.byIcon(Icons.mic_off_rounded), findsWidgets);
    expect(tester.widget<MeterBar>(find.byType(MeterBar)).value, isNull);
  });

  testWidgets('stars off: no stars pill and no gap for it', (tester) async {
    await settings.update(settings.settings.copyWith(starsEnabled: false));
    await pumpMain(tester);
    expect(find.byType(StarCounter), findsNothing);
    expect(
      rect(tester, divider()).left,
      closeTo(
        rect(tester, find.byType(AlertCounter)).right + AppSpacing.sm,
        0.01,
      ),
    );
  });

  testWidgets('the settings panel opens just below the strip', (tester) async {
    await pumpMain(tester);
    await tester.tap(find.byType(SettingsButton));
    await tester.pumpAndSettle();
    expect(
      rect(tester, find.byType(SettingsPanel)).top,
      greaterThanOrEqualTo(rect(tester, glass()).bottom),
    );
  });

  /// Frames for the dialog to come and go (the balls may never settle).
  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  /// The cut the strip shows now.
  StripFit stepOf(WidgetTester tester) {
    if (rect(tester, find.byType(AlertCounter)).top >=
        rect(tester, number()).bottom) {
      return StripFit.twoRows;
    }
    return find.byType(LabeledControlButton).evaluate().isNotEmpty
        ? StripFit.labelled
        : StripFit.iconButtons;
  }

  /// The edge between [better] and the next cut at [textScale], searched
  /// from 840 to 2000 px: the narrowest width that still takes [better].
  Future<double> edgeOf(
    WidgetTester tester,
    StripFit better, {
    double textScale = 1,
  }) async {
    for (var width = 840.0; width <= 2000; width++) {
      tester.view.physicalSize = Size(width, 768);
      await tester.pump();
      if (stepOf(tester).index <= better.index) return width;
    }
    fail('No $better up to 2000 px');
  }

  testWidgets('a counter growing from 9 to 10 never changes the cut at its '
      'edge width: no button moves (PR #32 review)', (tester) async {
    await pumpMain(tester);
    while (alert().count < 9) {
      await shout(tester);
    }
    await calm(tester, 0.3);
    final edge = await edgeOf(tester, StripFit.labelled);
    expect(stepOf(tester), StripFit.labelled);
    final settingsButton = rect(tester, find.byType(SettingsButton));
    await shout(tester);
    await calm(tester, 0.3);
    expect(alert().count, 10);
    expect(stepOf(tester), StripFit.labelled, reason: 'at $edge px');
    expect(rect(tester, find.byType(SettingsButton)), settingsButton);
  });

  testWidgets('a reset from 10 at the edge of two rows keeps the cut and '
      'leaves the focus on the reading (PR #32 review)', (tester) async {
    await pumpMain(tester, textScale: 2);
    while (alert().count < 10) {
      await shout(tester);
    }
    await calm(tester, 0.3);
    // The widest window that still takes two rows with 10 alerts.
    final edge = await edgeOf(tester, StripFit.iconButtons, textScale: 2);
    tester.view.physicalSize = Size(edge - 1, 768);
    await tester.pump();
    expect(stepOf(tester), StripFit.twoRows);

    await tester.ensureVisible(findTooltip('Reset alert counter'));
    await frames(tester);
    await tester.tap(findTooltip('Reset alert counter'));
    await frames(tester);
    await tester.tap(find.text('Reset'));
    await frames(tester);
    expect(alert().count, 0);
    expect(stepOf(tester), StripFit.twoRows, reason: 'at ${edge - 1} px');
    final reading = find
        .ancestor(
          of: find.bySemanticsLabel('Alerts this session: 0'),
          matching: find.byType(Focus),
        )
        .first;
    final focused = FocusManager.instance.primaryFocus?.context;
    expect(focused, isNotNull);
    var inside = identical(focused, tester.element(reading));
    focused!.visitAncestorElements((element) {
      inside = inside || identical(element, tester.element(reading));
      return !inside;
    });
    expect(inside, isTrue);
  });

  testWidgets('labelled, the microphone button is as wide as its longer '
      'label: turning it off or on moves nothing (PR #32 review)', (
    tester,
  ) async {
    await pumpMain(tester, locale: const Locale('es'));
    expect(stepOf(tester), StripFit.labelled);
    final mic = rect(tester, find.byType(MicToggleButton));
    final pill = rect(tester, find.byType(AlertCounter));
    final line = rect(tester, divider());
    await tester.tap(find.byType(MicToggleButton));
    await tester.pumpAndSettle();
    expect(find.text('Encender micrófono'), findsOneWidget);
    expect(rect(tester, find.byType(MicToggleButton)), mic);
    expect(rect(tester, divider()), line);
    expect(rect(tester, find.byType(AlertCounter)), pill);
  });

  testWidgets('Tab follows the reading order: ↺ alerts, ↺ stars, '
      'microphone, full screen, settings, threshold', (tester) async {
    await pumpMain(tester);
    await shout(tester);
    await calm(tester, 0.5);
    expect(alert().count, greaterThan(0));
    expect(stars().canReset, isTrue);

    bool focusIn(Finder finder) {
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused == null) return false;
      final target = tester.element(finder);
      if (identical(focused, target)) return true;
      var inside = false;
      focused.visitAncestorElements((element) {
        inside = identical(element, target);
        return !inside;
      });
      return inside;
    }

    for (final (name, finder) in [
      ('↺ alerts', findTooltip('Reset alert counter')),
      ('↺ stars', findTooltip('Reset stars')),
      ('microphone', find.byType(MicToggleButton)),
      ('full screen', find.byType(FullscreenButton)),
      ('settings', find.byType(SettingsButton)),
      ('threshold', find.byType(ThresholdSlider)),
    ]) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusIn(finder), isTrue, reason: name);
    }
  });

  for (final size in [const Size(840, 800), const Size(1376, 768)]) {
    for (final brightness in Brightness.values) {
      testWidgets('a11y guidelines at $size in ${brightness.name}', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpMain(tester, size: size, brightness: brightness);
        await shout(tester);
        await calm(tester, 0.5);
        await expectAccessibilityGuidelines(tester);
        handle.dispose();
      });
    }
  }

  // Plan 012, HU-01 (design.md §1, §8): the countdown's 48 row under the
  // bar, across the strip; the strip grows by that row and nothing else.
  group('countdown ribbon', () {
    testWidgets('1376 × 768: off 116 high, on 164; the row under the bar, '
        "the clock and the time inside the bar's edges", (tester) async {
      await pumpMain(tester);
      expect(find.byType(CountdownTimePill), findsNothing);
      final off = tester.getSize(glass()).height;
      expect(off, closeTo(116, 0.5));

      await settings.update(settings.settings.copyWith(countdownEnabled: true));
      await tester.pump();
      await tester.pump(MotionTokens.fade * 2);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(glass()).height, closeTo(off + 48, 0.01));

      final bar = rect(tester, find.byType(MeterBar));
      final ribbon = rect(tester, find.byType(CountdownRibbon));
      final clock = rect(tester, find.byIcon(Icons.timer_outlined));
      final time = rect(tester, find.byType(CountdownTimePill));
      expect(ribbon.height, 48);
      expect(ribbon.top, greaterThanOrEqualTo(bar.bottom));
      expect(clock.left, closeTo(bar.left, 0.01));
      expect(time.right, closeTo(bar.right, 0.01));
      expectNoOverlaps(tester);
    });
  });
}
