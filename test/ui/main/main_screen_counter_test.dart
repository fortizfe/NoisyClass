import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/alert/widgets/alert_counter.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_controls.dart';
import 'package:noisyclass/ui/main/widgets/main_counters.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';
import 'package:noisyclass/ui/stars/widgets/star_counter.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

/// The alert counter (HU-05) and the stars (plan 005) on the real main
/// screen.
void main() {
  late FakeMicrophoneService microphone;
  late FakeClock clock;
  late SettingsRepository settings;
  ListeningViewModel? listeningCreated;
  PlaygroundViewModel? playgroundCreated;
  AlertViewModel? alertCreated;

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
    settings = ballSettingsRepository();
    listeningCreated = null;
    playgroundCreated = null;
    alertCreated = null;
  });

  tearDown(() {
    alertCreated?.dispose();
    playgroundCreated?.dispose();
    listeningCreated?.dispose();
  });

  Future<void> pumpMain(
    WidgetTester tester, {
    Size size = compactSize,
    Brightness brightness = Brightness.light,
  }) async {
    await listening().start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening(),
      playground: playground(),
      alert: alert(),
      settings: settings,
      size: size,
      brightness: brightness,
    );
  }

  /// Loud for 2 s (fake clock): the alert fires and settles on screen.
  Future<void> shout(WidgetTester tester) async {
    final before = alert().count;
    while (alert().count == before) {
      clock.advance(0.1);
      microphone.emit(loudPcm(rms: 0.3));
      await tester.pump(const Duration(milliseconds: 16));
    }
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  /// The dialog's entry or exit (the balls never settle).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Finder inCounter(String text) =>
      find.descendant(of: find.byType(AlertCounter), matching: find.text(text));

  Finder strip() => find
      .ancestor(of: find.byType(MeterBar), matching: find.byType(GlassSurface))
      .last;

  testWidgets('compact: alerts and stars together just above the control '
      'bar, at 0 when the screen opens', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMain(tester);
    for (final counter in [AlertCounter, StarCounter]) {
      expect(
        find.descendant(
          of: find.byType(MainCounters),
          matching: find.byType(counter),
        ),
        findsOneWidget,
      );
    }
    final counters = tester.getRect(find.byType(MainCounters));
    final bar = tester.getRect(find.byType(MainControls));
    expect(counters.bottom, lessThanOrEqualTo(bar.top));
    expect(counters.center.dx, closeTo(bar.center.dx, 1));
    expect(find.semantics.byLabel('Stars: 0'), findsOne);
    expect(tester.getSize(findTooltip('Reset stars')), const Size(48, 48));
    expect(find.semantics.byLabel('Alerts this session: 0'), findsOne);
    expect(
      tester.getSize(findTooltip('Reset alert counter')),
      const Size(48, 48),
    );
    handle.dispose();
  });

  testWidgets('expanded: pills in the meter strip, "Alerts 0 ↺" and '
      '"★ Stars 0 ↺", the ↺ icon-only (plan 007 HU-02)', (tester) async {
    await pumpMain(tester, size: const Size(1376, 768));
    expect(
      find.descendant(of: strip(), matching: find.byType(AlertCounter)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: strip(), matching: find.byType(StarCounter)),
      findsOneWidget,
    );
    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('Stars'), findsOneWidget);
    expect(find.text('Reset'), findsNothing);
    for (final reset in ['Reset alert counter', 'Reset stars']) {
      expect(tester.getSize(findTooltip(reset)), const Size(48, 48));
    }
  });

  for (final (name, size) in [
    ('compact', compactSize),
    ('expanded', expandedSize),
  ]) {
    testWidgets('$name: stars off hides their counter, the alerts stay; on '
        'again it comes back (plan 005, HU-02)', (tester) async {
      await settings.update(settings.settings.copyWith(starsEnabled: false));
      await pumpMain(tester, size: size);
      expect(find.byType(StarCounter), findsNothing);
      expect(find.byType(AlertCounter), findsOneWidget);
      expect(find.text('Reset stars'), findsNothing);

      await settings.update(settings.settings.copyWith(starsEnabled: true));
      await tester.pump();
      expect(find.byType(StarCounter), findsOneWidget);
    });
  }

  for (final size in [compactSize, expandedSize]) {
    testWidgets('at $size it never covers the balls or the alert, and the '
        'strip keeps its height', (tester) async {
      await pumpMain(tester, size: size);
      final stripHeight = tester.getSize(strip()).height;
      final area = tester.getRect(find.byType(PlaygroundView));
      for (final counter in [AlertCounter, StarCounter]) {
        expect(tester.getRect(find.byType(counter)).overlaps(area), isFalse);
      }

      await shout(tester);
      expect(inCounter('1'), findsOneWidget);
      expect(tester.getSize(strip()).height, stripHeight);
    });
  }

  testWidgets(
    'when an alert fires, screen readers hear the message only once and '
    'nothing about the counter',
    (tester) async {
      await pumpMain(tester);
      tester.takeAnnouncements();
      await shout(tester);
      final announcements = tester.takeAnnouncements();
      expect(announcements, hasLength(1));
      expect(announcements.single.assertiveness, Assertiveness.assertive);
      expect(announcements.single.message, isNot(contains('Alerts')));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets('Android: the alert is the only live region that speaks; the '
      "stars' one is empty until a new star", (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMain(tester);
    await shout(tester);
    final live = find.semantics.byPredicate(
      (node) => node.flagsCollection.isLiveRegion,
    );
    final labels = live.evaluate().map((node) => node.label).toList();
    expect(labels.where((label) => label.isNotEmpty), hasLength(1));
    expect(labels, everyElement(isNot(contains('Stars'))));
    expect(defaultTargetPlatform, TargetPlatform.android);
    handle.dispose();
  });

  testWidgets(
    'small phone 320×640, text at 200 %, with two more buttons in the bar '
    '(HU-06, HU-10): the number and Reset stay whole, nothing overflows',
    (tester) async {
      final handle = tester.ensureSemantics();
      await listening().start();
      await pumpApp(
        tester,
        // The bar as it will be: microphone, counter, full screen and
        // settings (stand-ins), between the screen margins.
        const Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(dimension: 48),
                  Flexible(child: AlertCounter()),
                  SizedBox.square(dimension: 48),
                  SizedBox.square(dimension: 48),
                ],
              ),
            ),
          ),
        ),
        listening: listening(),
        playground: playground(),
        alert: alert(),
        size: const Size(320, 640),
        textScale: 2,
        locale: const Locale('es'),
      );
      await shout(tester);
      expect(tester.takeException(), isNull);
      final screen = Offset.zero & const Size(320, 640);
      final number = tester.getRect(inCounter('1'));
      expect(screen.contains(number.topLeft), isTrue);
      expect(screen.contains(number.bottomRight), isTrue);
      final reset = tester.getRect(findTooltip('Reiniciar contador de avisos'));
      expect(reset.size, const Size(48, 48));
      expect(screen.contains(reset.bottomRight), isTrue);
      // The full text stays with screen readers.
      expect(find.semantics.byLabel('Avisos en esta sesión: 1'), findsOne);
      handle.dispose();
    },
  );

  testWidgets('the real bar at 320×640, text at 200 %: microphone, counter '
      'and settings fit whole', (tester) async {
    await listening().start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening(),
      playground: playground(),
      alert: alert(),
      size: const Size(320, 640),
      textScale: 2,
      locale: const Locale('es'),
    );
    await shout(tester);
    expect(tester.takeException(), isNull);
    final screen = Offset.zero & const Size(320, 640);
    for (final control in [
      findTooltip('Apagar micrófono'),
      findTooltip('Reiniciar contador de avisos'),
      findTooltip('Reiniciar estrellas'),
      find.descendant(of: find.byType(StarCounter), matching: find.text('0')),
      findTooltip('Ajustes'),
      inCounter('1'),
    ]) {
      final rect = tester.getRect(control);
      expect(screen.contains(rect.topLeft), isTrue);
      expect(screen.contains(rect.bottomRight), isTrue);
    }
    expect(tester.getSize(findTooltip('Ajustes')), const Size(48, 48));
  });

  testWidgets('the counters at 320×640, text at 200 %: both whole, nothing '
      'overflows', (tester) async {
    await listening().start();
    await pumpApp(
      tester,
      const MainScreen(),
      listening: listening(),
      playground: playground(),
      alert: alert(),
      size: const Size(320, 640),
      textScale: 2,
    );
    await shout(tester);
    expect(tester.takeException(), isNull);
    final screen = Offset.zero & const Size(320, 640);
    final counters = tester.getRect(find.byType(MainCounters));
    expect(screen.contains(counters.topLeft), isTrue);
    expect(screen.contains(counters.bottomRight), isTrue);
  });

  testWidgets('reset from the main screen, after confirming', (tester) async {
    await pumpMain(tester);
    await shout(tester);
    await shout(tester);
    expect(alert().count, 2);
    expect(inCounter('2'), findsOneWidget);
    await tester.tap(findTooltip('Reset alert counter'));
    await settle(tester);
    await tester.tap(find.text('Reset'));
    await settle(tester);
    expect(alert().count, 0);
    expect(inCounter('0'), findsOneWidget);
  });
}
