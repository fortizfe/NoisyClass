import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/services/fullscreen_service.dart';
import 'package:window_manager/window_manager.dart';

/// The desktop window: full screen on request, events pushed by the test.
class _FakeWindow extends Fake implements Window {
  @override
  bool isFullScreen = false;

  final Map<ListenerId, FutureOr<void> Function(WindowEvent)> listeners = {};
  int _nextId = 1;

  void emit(WindowEvent event) {
    for (final listener in [...listeners.values]) {
      unawaited(Future.sync(() => listener(event)));
    }
  }

  @override
  ListenerId addListener(FutureOr<void> Function(WindowEvent) callback) {
    final id = _nextId++;
    listeners[id] = callback;
    return id;
  }

  @override
  bool removeListener(ListenerId listenerId) =>
      listeners.remove(listenerId) != null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('desktop (macOS, Windows, Linux)', () {
    late _FakeWindow window;

    FullscreenService desktop(TargetPlatform platform) => FullscreenService(
      isWeb: false,
      platform: platform,
      currentWindow: () => window,
    );

    setUp(() => window = _FakeWindow());

    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      test('${platform.name}: enters and leaves full screen', () async {
        final service = desktop(platform);
        expect(service.isSupported, isTrue);
        expect(service.isFullscreen, isFalse);

        await service.enter();
        expect(window.isFullScreen, isTrue);
        expect(service.isFullscreen, isTrue);

        await service.exit();
        expect(window.isFullScreen, isFalse);
      });
    }

    test('reports changes made outside the app (green button, menu)', () {
      final service = desktop(TargetPlatform.macOS);
      expect(service.changes, emitsInOrder([true, false]));

      window
        ..emit(const WindowFocusedEvent(windowId: 1))
        ..emit(const WindowEnteredFullScreenEvent(windowId: 1))
        ..emit(const WindowExitedFullScreenEvent(windowId: 1));
    });

    test('stops listening to the window when nobody listens', () async {
      final service = desktop(TargetPlatform.linux);
      final subscription = service.changes.listen((_) {});
      expect(window.listeners, hasLength(1));
      await subscription.cancel();
      expect(window.listeners, isEmpty);
    });

    test('no window found yet (Windows, before it is shown): the button '
        'stays, entering fails and is retried later', () async {
      Window? found;
      final service = FullscreenService(
        isWeb: false,
        platform: TargetPlatform.windows,
        currentWindow: () => found,
      );
      expect(service.isSupported, isTrue);
      expect(service.isFullscreen, isFalse);
      await expectLater(service.enter(), throwsStateError);

      found = window;
      await service.enter();
      expect(window.isFullScreen, isTrue);
    });
  });

  group('mobile (Android, iOS)', () {
    late List<MethodCall> calls;

    setUp(() {
      calls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            calls.add(call);
            return null;
          });
    });

    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    List<Object?> modes() => [
      for (final call in calls)
        if (call.method == 'SystemChrome.setEnabledSystemUIMode')
          call.arguments,
    ];

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      test('${platform.name}: immersive mode hides the system bars', () async {
        final service = FullscreenService(isWeb: false, platform: platform);
        expect(service.isSupported, isTrue);
        expect(service.isFullscreen, isFalse);

        await service.enter();
        expect(service.isFullscreen, isTrue);
        await service.exit();
        expect(service.isFullscreen, isFalse);

        expect(modes(), [
          'SystemUiMode.immersiveSticky',
          'SystemUiMode.edgeToEdge',
        ]);
      });
    }

    test('the system gesture shows the bars without leaving: no change', () {
      final service = FullscreenService(
        isWeb: false,
        platform: TargetPlatform.android,
      );
      expect(service.changes, emitsDone);
    });
  });

  test('a browser that cannot (or the VM stub) is unsupported', () async {
    final service = FullscreenService(
      isWeb: true,
      platform: TargetPlatform.macOS,
    );
    expect(service.isSupported, isFalse);
    expect(service.isFullscreen, isFalse);
    expect(service.changes, emitsDone);
    await expectLater(service.enter(), throwsUnsupportedError);
    await expectLater(service.exit(), throwsUnsupportedError);
  });

  test('other platforms are unsupported', () {
    final service = FullscreenService(
      isWeb: false,
      platform: TargetPlatform.fuchsia,
    );
    expect(service.isSupported, isFalse);
    expect(service.isFullscreen, isFalse);
    expect(service.enter(), throwsUnsupportedError);
  });
}
