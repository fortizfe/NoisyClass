import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/domain/models/microphone_exception.dart';
import 'package:noisyclass/domain/models/microphone_failure.dart';
import 'package:noisyclass/l10n/app_localizations_en.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/manual/widgets/manual_screen.dart';
import 'package:noisyclass/ui/start/widgets/permission_instructions.dart';
import 'package:noisyclass/ui/start/widgets/start_compact_layout.dart';
import 'package:noisyclass/ui/start/widgets/start_expanded_layout.dart';
import 'package:noisyclass/ui/start/widgets/start_screen.dart';

import '../../fakes/fake_alert_sound_player.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../helpers/ball_settings.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeMicrophoneService microphone;
  ListeningViewModel? created;

  // Created on first use inside the test body, so its futures and streams
  // live in the test's fake-async zone (not in setUp's real one).
  ListeningViewModel listening() => created ??= listeningViewModel(microphone);

  setUp(() {
    microphone = FakeMicrophoneService();
    created = null;
  });

  tearDown(() => created?.dispose());

  Future<void> pumpStart(
    WidgetTester tester, {
    Size size = compactSize,
    double textScale = 1,
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
  }) => pumpApp(
    tester,
    const StartScreen(),
    listening: listening(),
    size: size,
    textScale: textScale,
    locale: locale,
    brightness: brightness,
  );

  Future<void> failWith(WidgetTester tester, ListeningStatus expected) async {
    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();
    expect(listening().status, expected);
  }

  SemanticsNode liveRegionNode(WidgetTester tester, String text) {
    final node = tester.getSemantics(find.textContaining(text));
    SemanticsNode? current = node;
    while (current != null) {
      if (current.flagsCollection.isLiveRegion) return current;
      current = current.parent;
    }
    fail('"$text" is not inside a live region');
  }

  group('idle', () {
    testWidgets('shows the name, the privacy sentence and the button (EN)', (
      tester,
    ) async {
      await pumpStart(tester);
      expect(find.text('NoisyClass'), findsOneWidget);
      expect(
        find.text(
          'The microphone only measures the noise level. '
          'Nothing is recorded or sent.',
        ),
        findsOneWidget,
      );
      expect(find.text('Start listening'), findsOneWidget);
    });

    testWidgets('speaks Spanish', (tester) async {
      await pumpStart(tester, locale: const Locale('es'));
      expect(find.text('Empezar a escuchar'), findsOneWidget);
      expect(
        find.text(
          'El micrófono solo mide el nivel de ruido. '
          'Nada se graba ni se envía.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('the button asks for the microphone', (tester) async {
      await pumpStart(tester);
      await tester.tap(find.text('Start listening'));
      await tester.pumpAndSettle();
      expect(microphone.permissionRequests, 1);
      expect(listening().status, ListeningStatus.listening);
    });

    testWidgets('the button unlocks the alert sound first, inside the tap '
        '(browsers only let sound start from a gesture, HU-04)', (
      tester,
    ) async {
      final player = FakeAlertSoundPlayer();
      int? requestsAtUnlock;
      player.onUnlock = () => requestsAtUnlock = microphone.permissionRequests;
      final alert = alertViewModel(
        listening(),
        playgroundViewModel(listening()),
        ballSettingsRepository(),
        player: player,
      );
      addTearDown(alert.dispose);
      await pumpApp(
        tester,
        const StartScreen(),
        listening: listening(),
        alert: alert,
      );

      await tester.tap(find.text('Start listening'));
      await tester.pumpAndSettle();
      expect(player.unlocks, 1);
      expect(requestsAtUnlock, 0, reason: 'before the microphone is asked');
      expect(microphone.permissionRequests, 1);
    });

    testWidgets('Tab reaches the button and Enter activates it', (
      tester,
    ) async {
      await pumpStart(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(microphone.permissionRequests, 1);
    });

    testWidgets('Space activates the focused button', (tester) async {
      await pumpStart(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(microphone.permissionRequests, 1);
    });

    testWidgets('compact below 840, expanded from 840', (tester) async {
      await pumpStart(tester, size: const Size(839, 800));
      expect(find.byType(StartCompactLayout), findsOneWidget);
      await pumpStart(tester, size: const Size(840, 800));
      expect(find.byType(StartExpandedLayout), findsOneWidget);
    });

    for (final size in [compactSize, expandedSize]) {
      for (final brightness in Brightness.values) {
        testWidgets(
          'meets the a11y guidelines at $size in ${brightness.name}',
          (tester) async {
            final handle = tester.ensureSemantics();
            await pumpStart(tester, size: size, brightness: brightness);
            await expectAccessibilityGuidelines(tester);
            handle.dispose();
          },
        );
      }

      testWidgets('text at 200 % does not overflow at $size', (tester) async {
        await pumpStart(tester, size: size, textScale: 2);
        expect(tester.takeException(), isNull);
        expect(find.text('Start listening'), findsOneWidget);
      });
    }
  });

  List<String> announcements(WidgetTester tester) =>
      tester.takeAnnouncements().map((a) => a.message).toList();

  group('busy and repeated attempts', () {
    testWidgets('an unsupported browser shows its message on opening', (
      tester,
    ) async {
      microphone.supported = false;
      await pumpStart(tester);
      await tester.pumpAndSettle();
      expect(
        find.text("This browser can't use the microphone"),
        findsOneWidget,
      );
      expect(microphone.permissionRequests, 0);
    });

    testWidgets('the button does nothing while the permission is asked', (
      tester,
    ) async {
      microphone.pendingPermission = Completer<bool>();
      await pumpStart(tester);
      await tester.tap(find.text('Start listening'));
      await tester.pump();
      await tester.tap(find.text('Start listening'));
      await tester.pump();
      expect(microphone.permissionRequests, 1);

      microphone.pendingPermission!.complete(true);
      await tester.pumpAndSettle();
    });

    testWidgets('Try again keeps the message on screen (no flicker)', (
      tester,
    ) async {
      microphone.permissionGranted = false;
      await pumpStart(tester);
      await failWith(tester, ListeningStatus.denied);

      microphone.pendingPermission = Completer<bool>();
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(
        find.text("NoisyClass can't measure without the microphone"),
        findsOneWidget,
      );
      expect(find.text('Start listening'), findsNothing);
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(microphone.permissionRequests, 2);

      microphone.pendingPermission!.complete(false);
      await tester.pumpAndSettle();
    });

    testWidgets('iOS: the message is announced, and again on every failure', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      microphone.permissionGranted = false;
      await pumpStart(tester);
      await failWith(tester, ListeningStatus.denied);
      final first = announcements(tester);
      expect(first, hasLength(1));
      expect(first.single, contains("can't measure without the microphone"));
      expect(first.single, contains('Settings > NoisyClass > Microphone'));

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(announcements(tester), hasLength(1));
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('Android relies on the live region: no extra announcement', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      microphone.permissionGranted = false;
      await pumpStart(tester);
      await failWith(tester, ListeningStatus.denied);
      expect(announcements(tester), isEmpty);
      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('errors', () {
    testWidgets('denied: explains, gives instructions and retries', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final handle = tester.ensureSemantics();
      microphone.permissionGranted = false;
      await pumpStart(tester);
      await failWith(tester, ListeningStatus.denied);

      expect(
        find.text("NoisyClass can't measure without the microphone"),
        findsOneWidget,
      );
      expect(
        find.text('To turn it on: Settings > NoisyClass > Microphone.'),
        findsOneWidget,
      );
      expect(find.text('Start listening'), findsNothing);
      liveRegionNode(tester, "can't measure");

      microphone.permissionGranted = true;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(listening().status, ListeningStatus.listening);

      handle.dispose();
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('no microphone: message and retry', (tester) async {
      final handle = tester.ensureSemantics();
      microphone.devices = const [];
      await pumpStart(tester);
      await failWith(tester, ListeningStatus.noMicrophone);

      expect(find.text('No microphone found'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.textContaining('sudo apt'), findsNothing);
      liveRegionNode(tester, 'No microphone found');
      handle.dispose();
    });

    testWidgets('no microphone on Linux: tells how to install the tools', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      microphone.startError = const MicrophoneException(
        MicrophoneFailure.noMicrophone,
      );
      await pumpStart(tester);
      await failWith(tester, ListeningStatus.noMicrophone);

      expect(
        find.text('sudo apt install pulseaudio-utils ffmpeg'),
        findsOneWidget,
      );
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('unsupported browser: recommends a compatible one', (
      tester,
    ) async {
      microphone.supported = false;
      await pumpStart(tester, locale: const Locale('es'));
      // Shown on opening: no tap needed.
      await tester.pumpAndSettle();

      expect(
        find.text('Este navegador no puede usar el micrófono'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Chrome, Edge, Firefox o Safari'),
        findsOneWidget,
      );
      expect(find.text('Reintentar'), findsOneWidget);
    });

    testWidgets('Tab reaches Try again and Space activates it', (tester) async {
      microphone.permissionGranted = false;
      await pumpStart(tester);
      await failWith(tester, ListeningStatus.denied);

      microphone.permissionGranted = true;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(listening().status, ListeningStatus.listening);
    });

    for (final size in [compactSize, expandedSize]) {
      testWidgets('error at 200 % fits and meets the guidelines at $size', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        final handle = tester.ensureSemantics();
        microphone.permissionGranted = false;
        await pumpStart(tester, size: size, textScale: 2);
        await failWith(tester, ListeningStatus.denied);
        expect(tester.takeException(), isNull);
        await expectAccessibilityGuidelines(tester);
        handle.dispose();
        debugDefaultTargetPlatformOverride = null;
      });
    }
  });

  group('user guide link (plan 020)', () {
    const link = 'How does it work? Read the guide';

    testWidgets('sits under Start listening and opens the guide', (
      tester,
    ) async {
      await pumpStart(tester);
      final button = tester.getRect(find.text('Start listening'));
      final linkBox = tester.getRect(find.text(link));
      expect(linkBox.top, greaterThan(button.bottom));

      await tester.tap(find.text(link));
      await tester.pumpAndSettle();
      expect(find.byType(ManualScreen), findsOneWidget);
      expect(microphone.permissionRequests, 0, reason: 'does not listen');
    });

    testWidgets('is still there with the permission message', (tester) async {
      microphone.permissionGranted = false;
      await pumpStart(tester);
      await failWith(tester, ListeningStatus.denied);

      expect(find.text(link), findsOneWidget);
      expect(
        tester.getRect(find.text(link)).top,
        greaterThan(tester.getRect(find.text('Try again')).bottom),
      );
    });

    testWidgets('Tab reaches it after the button; closing the guide gives '
        'it the focus back', (tester) async {
      await pumpStart(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      bool linkFocused() => Focus.of(tester.element(find.text(link))).hasFocus;
      expect(linkFocused(), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(find.byType(ManualScreen), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(ManualScreen), findsNothing);
      expect(linkFocused(), isTrue);
    });

    for (final size in [compactSize, expandedSize]) {
      testWidgets('meets the guidelines at $size', (tester) async {
        await pumpStart(tester, size: size);
        expect(find.text(link), findsOneWidget);
        await expectAccessibilityGuidelines(tester);
      });
    }
  });

  group('permission instructions per platform', () {
    final l10n = AppLocalizationsEn();

    test('one text per platform, web first', () {
      String on(TargetPlatform platform, {bool isWeb = false}) =>
          permissionInstructions(l10n, platform: platform, isWeb: isWeb);

      expect(on(TargetPlatform.iOS), l10n.deniedIos);
      expect(on(TargetPlatform.android), l10n.deniedAndroid);
      expect(on(TargetPlatform.macOS), l10n.deniedMacos);
      expect(on(TargetPlatform.windows), l10n.deniedWindows);
      expect(on(TargetPlatform.linux), l10n.deniedOther);
      expect(on(TargetPlatform.fuchsia), l10n.deniedOther);
      expect(on(TargetPlatform.iOS, isWeb: true), l10n.deniedWeb);
    });
  });
}
