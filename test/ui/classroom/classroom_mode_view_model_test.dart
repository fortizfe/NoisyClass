import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/screen_repository.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/classroom/view_models/classroom_mode_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';

import '../../fakes/fake_fullscreen_service.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/fake_screen_awake_service.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeMicrophoneService microphone;
  late FakeScreenAwakeService awake;
  late FakeFullscreenService fullscreen;
  late ListeningViewModel listening;
  late ScreenRepository screen;
  late ClassroomModeViewModel classroom;

  setUp(() {
    microphone = FakeMicrophoneService();
    awake = FakeScreenAwakeService();
    fullscreen = FakeFullscreenService();
    listening = listeningViewModel(microphone);
  });

  void create() {
    screen = ScreenRepository(screenAwake: awake, fullscreen: fullscreen);
    classroom = ClassroomModeViewModel(listening: listening, screen: screen);
  }

  tearDown(() {
    classroom.dispose();
    screen.dispose();
    listening.dispose();
  });

  /// Lets the queued microphone actions and the wake-lock calls finish.
  Future<void> settle() => pumpEventQueue();

  group('screen always on', () {
    test('not while on the start screen', () async {
      create();
      await settle();
      expect(awake.keepOnCalls, 0);
    });

    test('kept on while listening, once', () async {
      create();
      await listening.start();
      await settle();
      expect(listening.status, ListeningStatus.listening);
      expect(awake.held, isTrue);
      expect(awake.keepOnCalls, 1);
    });

    test('released when the microphone is turned off, and back on', () async {
      create();
      await listening.start();
      await listening.toggleMicrophone();
      await settle();
      expect(awake.held, isFalse);
      expect(awake.releaseCalls, 1);

      await listening.toggleMicrophone();
      await settle();
      expect(awake.held, isTrue);
    });

    test(
      'released while the app is hidden (paused), kept on when shown',
      () async {
        create();
        await listening.start();
        await listening.pause();
        await settle();
        expect(listening.status, ListeningStatus.paused);
        expect(awake.held, isFalse);

        await listening.resume();
        await settle();
        expect(awake.held, isTrue);
      },
    );

    test('released when the microphone goes away', () async {
      create();
      await listening.start();
      await microphone.loseMicrophone();
      await settle();
      expect(listening.status, ListeningStatus.disconnected);
      expect(awake.held, isFalse);
    });

    test('never kept on when listening fails (denied)', () async {
      microphone.permissionGranted = false;
      create();
      await listening.start();
      await settle();
      expect(listening.status, ListeningStatus.denied);
      expect(awake.keepOnCalls, 0);
    });

    test('already listening when created: kept on at once', () async {
      await listening.start();
      create();
      await settle();
      expect(awake.held, isTrue);
    });

    test('released when the screen goes away while listening', () async {
      create();
      await listening.start();
      await settle();
      classroom.dispose();
      await settle();
      expect(awake.held, isFalse);
      // tearDown disposes again: make that a fresh one.
      classroom = ClassroomModeViewModel(listening: listening, screen: screen);
    });
  });

  group('browser that cannot keep the screen on', () {
    setUp(() => awake.canKeepOn = false);

    test('warns once per session', () async {
      create();
      var notified = 0;
      classroom.addListener(() => notified++);
      await listening.start();
      await settle();
      expect(classroom.screenOnWarningPending, isTrue);
      expect(notified, greaterThan(0));

      classroom.screenOnWarningShown();
      expect(classroom.screenOnWarningPending, isFalse);

      await listening.toggleMicrophone();
      await listening.toggleMicrophone();
      await settle();
      expect(awake.keepOnCalls, 2);
      expect(classroom.screenOnWarningPending, isFalse);
    });

    test('no warning if listening stopped before the answer', () async {
      final answer = awake.pendingAnswer = Completer<bool>();
      create();
      await listening.start();
      await settle();
      await listening.toggleMicrophone();
      await settle();

      answer.complete(false);
      await settle();
      expect(classroom.screenOnWarningPending, isFalse);
    });
  });

  test('a platform that keeps the screen on never warns', () async {
    create();
    await listening.start();
    await settle();
    expect(classroom.screenOnWarningPending, isFalse);
  });

  group('full screen', () {
    test('available only where the platform supports it', () {
      fullscreen.supported = false;
      create();
      expect(classroom.canFullscreen, isFalse);
    });

    test('toggles in and out, notifying the screen', () async {
      create();
      var notified = 0;
      classroom.addListener(() => notified++);
      expect(classroom.isFullscreen, isFalse);

      await classroom.toggleFullscreen();
      expect(classroom.isFullscreen, isTrue);
      expect(fullscreen.enterCalls, 1);

      await classroom.toggleFullscreen();
      expect(classroom.isFullscreen, isFalse);
      expect(fullscreen.exitCalls, 1);
      expect(notified, 2);
    });

    test('starts from the platform state (already full screen)', () {
      fullscreen.fullscreen = true;
      create();
      expect(classroom.isFullscreen, isTrue);
    });

    test('exit only leaves when in full screen', () async {
      create();
      await classroom.exitFullscreen();
      expect(fullscreen.exitCalls, 0);

      await classroom.toggleFullscreen();
      await classroom.exitFullscreen();
      expect(classroom.isFullscreen, isFalse);
      expect(fullscreen.exitCalls, 1);
    });

    test(
      "follows changes made outside: browser's Esc, macOS green button",
      () async {
        create();
        var notified = 0;
        classroom.addListener(() => notified++);

        fullscreen.changeOutside(fullscreen: true);
        await settle();
        expect(classroom.isFullscreen, isTrue);

        fullscreen.changeOutside(fullscreen: false);
        await settle();
        expect(classroom.isFullscreen, isFalse);
        expect(notified, 2);
      },
    );

    test('stays as it was when the platform refuses', () async {
      fullscreen.enterError = PlatformException(code: 'denied');
      create();
      await classroom.toggleFullscreen();
      expect(classroom.isFullscreen, isFalse);
    });

    test('does nothing where unsupported', () async {
      fullscreen.supported = false;
      create();
      await classroom.toggleFullscreen();
      expect(fullscreen.enterCalls, 0);
    });
  });
}
