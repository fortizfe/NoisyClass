import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/domain/models/microphone_exception.dart';
import 'package:noisyclass/domain/models/microphone_failure.dart';
import 'package:noisyclass/domain/models/microphone_loss.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';

void main() {
  late FakeMicrophoneService microphone;
  late ListeningViewModel viewModel;

  setUp(() {
    microphone = FakeMicrophoneService();
    viewModel = ListeningViewModel(
      repository: NoiseLevelRepository(microphone: microphone),
    );
  });

  tearDown(() => viewModel.dispose());

  Future<void> startListening() async {
    await viewModel.start();
    expect(viewModel.status, ListeningStatus.listening);
  }

  test('starts idle at level 0 without touching the microphone', () {
    expect(viewModel.status, ListeningStatus.idle);
    expect(viewModel.level.value, 0);
    expect(microphone.permissionRequests, 0);
  });

  test('unsupported capture shows up on opening, without a tap', () async {
    microphone.supported = false;
    final local = ListeningViewModel(
      repository: NoiseLevelRepository(microphone: microphone),
    );
    addTearDown(local.dispose);
    await pumpEventQueue();
    expect(local.status, ListeningStatus.unsupported);
    expect(microphone.permissionRequests, 0);
  });

  group('start', () {
    test('is requesting while the permission dialog is open', () async {
      microphone.pendingPermission = Completer<bool>();
      final statuses = <ListeningStatus>[viewModel.status];
      viewModel.addListener(() {
        if (statuses.lastOrNull != viewModel.status) {
          statuses.add(viewModel.status);
        }
      });

      final starting = viewModel.start();
      await pumpEventQueue();
      expect(viewModel.status, ListeningStatus.requesting);

      microphone.pendingPermission!.complete(true);
      await starting;
      expect(statuses, [
        ListeningStatus.idle,
        ListeningStatus.requesting,
        ListeningStatus.listening,
      ]);
    });

    test('granted: listens and the level rises with sound', () async {
      await startListening();
      microphone
        ..emit(loudPcm())
        ..emit(loudPcm());
      await pumpEventQueue();
      expect(viewModel.level.value, greaterThan(30));
    });

    test('every sample is heard, even one equal to the last', () async {
      // The alert (HU-03) counts time on each sample: a steady level
      // (silence, or loud noise that settles at exactly 100) must not go
      // quiet.
      await startListening();
      var heard = 0;
      viewModel.level.addListener(() => heard++);
      microphone
        ..emit(silentPcm())
        ..emit(silentPcm())
        ..emit(silentPcm());
      await pumpEventQueue();
      expect(viewModel.level.value, 0);
      expect(heard, 3);
    });

    test('denied permission → denied', () async {
      microphone.permissionGranted = false;
      await viewModel.start();
      expect(viewModel.status, ListeningStatus.denied);
      expect(microphone.isCapturing, isFalse);
    });

    test('no microphone → noMicrophone', () async {
      microphone.deviceAvailable = false;
      await viewModel.start();
      expect(viewModel.status, ListeningStatus.noMicrophone);
    });

    test('the microphone cannot be opened → noMicrophone', () async {
      microphone.startError = const MicrophoneException(
        MicrophoneFailure.noMicrophone,
      );
      await viewModel.start();
      expect(viewModel.status, ListeningStatus.noMicrophone);
    });

    test('capture not supported → unsupported', () async {
      microphone.supported = false;
      await viewModel.start();
      expect(viewModel.status, ListeningStatus.unsupported);
    });

    test('retry after a failure starts again', () async {
      microphone.permissionGranted = false;
      await viewModel.start();
      microphone.permissionGranted = true;
      await startListening();
    });

    test('is busy while starting and ignores more starts', () async {
      microphone.pendingPermission = Completer<bool>();
      final first = viewModel.start();
      await pumpEventQueue();
      expect(viewModel.isStarting, isTrue);

      final second = viewModel.start();
      microphone.pendingPermission!.complete(false);
      await Future.wait([first, second]);

      expect(viewModel.status, ListeningStatus.denied);
      expect(viewModel.isStarting, isFalse);
      expect(microphone.permissionRequests, 1);
    });

    test(
      'retrying from an error keeps the error on screen meanwhile',
      () async {
        microphone.permissionGranted = false;
        await viewModel.start();
        microphone.pendingPermission = Completer<bool>();

        final retry = viewModel.start();
        await pumpEventQueue();
        expect(viewModel.status, ListeningStatus.denied);
        expect(viewModel.isStarting, isTrue);

        microphone.pendingPermission!.complete(true);
        await retry;
        expect(viewModel.status, ListeningStatus.listening);
      },
    );

    test(
      'every failed attempt is counted and notified, same status or not',
      () async {
        microphone.permissionGranted = false;
        var notifications = 0;
        viewModel.addListener(() => notifications++);

        await viewModel.start();
        expect(viewModel.failedAttempts, 1);
        final afterFirst = notifications;

        await viewModel.start();
        expect(viewModel.status, ListeningStatus.denied);
        expect(viewModel.failedAttempts, 2);
        expect(notifications, greaterThan(afterFirst));
      },
    );

    test('a second tap while starting opens the microphone once', () async {
      await Future.wait([viewModel.start(), viewModel.start()]);
      expect(microphone.startCalls, 1);
      expect(viewModel.status, ListeningStatus.listening);
    });
  });

  group('microphone on/off', () {
    test('off releases the microphone and drops the level to 0', () async {
      await startListening();
      microphone.emit(loudPcm());
      await pumpEventQueue();

      await viewModel.toggleMicrophone();

      expect(viewModel.status, ListeningStatus.micOff);
      expect(microphone.isCapturing, isFalse);
      expect(viewModel.level.value, 0);
    });

    test('on again resumes listening', () async {
      await startListening();
      await viewModel.toggleMicrophone();
      await viewModel.toggleMicrophone();
      expect(viewModel.status, ListeningStatus.listening);
      expect(microphone.startCalls, 2);
    });

    test('turning on fails with the microphone gone → disconnected', () async {
      await startListening();
      await viewModel.toggleMicrophone();
      microphone.deviceAvailable = false;
      await viewModel.toggleMicrophone();
      expect(viewModel.status, ListeningStatus.disconnected);
    });

    test('turning on after the permission was revoked → denied', () async {
      await startListening();
      await viewModel.toggleMicrophone();
      microphone.permissionGranted = false;
      await viewModel.toggleMicrophone();
      expect(viewModel.status, ListeningStatus.denied);
    });

    test('does nothing before listening has started', () async {
      await viewModel.toggleMicrophone();
      expect(viewModel.status, ListeningStatus.idle);
      expect(microphone.startCalls, 0);
    });
  });

  group('app lifecycle', () {
    test('hidden pauses and releases the microphone; shown resumes', () async {
      await startListening();

      await viewModel.pause();
      expect(viewModel.status, ListeningStatus.paused);
      expect(microphone.isCapturing, isFalse);
      expect(viewModel.level.value, 0);

      await viewModel.resume();
      expect(viewModel.status, ListeningStatus.listening);
      expect(microphone.isCapturing, isTrue);
    });

    test('hidden with the microphone off stays off when shown', () async {
      await startListening();
      await viewModel.toggleMicrophone();

      await viewModel.pause();
      expect(viewModel.status, ListeningStatus.micOff);
      await viewModel.resume();

      expect(viewModel.status, ListeningStatus.micOff);
      expect(microphone.startCalls, 1);
    });

    test('shown without having been paused does nothing', () async {
      await startListening();
      await viewModel.resume();
      expect(microphone.startCalls, 1);
    });

    test('hidden while the start is still running ends paused', () async {
      microphone.pendingPermission = Completer<bool>();
      final starting = viewModel.start();
      final pausing = viewModel.pause();
      microphone.pendingPermission!.complete(true);
      await Future.wait([starting, pausing]);
      // The start screen does not pause: the request finishes first.
      expect(viewModel.status, ListeningStatus.paused);
      expect(microphone.isCapturing, isFalse);
    });

    test('resuming with the microphone gone → disconnected', () async {
      await startListening();
      await viewModel.pause();
      microphone.startError = const MicrophoneException(
        MicrophoneFailure.noMicrophone,
      );
      await viewModel.resume();
      expect(viewModel.status, ListeningStatus.disconnected);
    });
  });

  group('interruption (a phone call)', () {
    test('pauses, and listens again when the app is shown', () async {
      await startListening();
      await microphone.loseMicrophone(loss: MicrophoneLoss.interrupted);
      await pumpEventQueue();
      expect(viewModel.status, ListeningStatus.paused);

      await viewModel.resume();
      expect(viewModel.status, ListeningStatus.listening);
    });

    test('the microphone switch also resumes it', () async {
      await startListening();
      await microphone.loseMicrophone(loss: MicrophoneLoss.interrupted);
      await pumpEventQueue();
      await viewModel.toggleMicrophone();
      expect(viewModel.status, ListeningStatus.listening);
    });
  });

  group('disconnection', () {
    test('losing the microphone mid-session → disconnected, level 0', () async {
      await startListening();
      microphone.emit(loudPcm());
      await pumpEventQueue();

      await microphone.loseMicrophone();
      await pumpEventQueue();

      expect(viewModel.status, ListeningStatus.disconnected);
      expect(viewModel.level.value, 0);
    });

    test('a capture error mid-session → disconnected', () async {
      await startListening();
      microphone.failStream(Exception('device error'));
      await pumpEventQueue();
      expect(viewModel.status, ListeningStatus.disconnected);
    });

    test('a failed retry from the banner is counted', () async {
      await startListening();
      await microphone.loseMicrophone();
      await pumpEventQueue();
      microphone.deviceAvailable = false;

      await viewModel.start();

      expect(viewModel.status, ListeningStatus.disconnected);
      expect(viewModel.failedAttempts, 1);
    });

    test('a lost signal while off is ignored', () async {
      await startListening();
      await viewModel.toggleMicrophone();
      await microphone.loseMicrophone();
      await pumpEventQueue();
      expect(viewModel.status, ListeningStatus.micOff);
    });

    test('the microphone switch reconnects after a disconnection', () async {
      await startListening();
      await microphone.loseMicrophone();
      await pumpEventQueue();
      await viewModel.toggleMicrophone();
      expect(viewModel.status, ListeningStatus.listening);
    });

    test('retry after a disconnection listens again', () async {
      await startListening();
      await microphone.loseMicrophone();
      await pumpEventQueue();
      await startListening();
      expect(microphone.startCalls, 2);
    });
  });

  test('dispose releases the microphone', () async {
    final local = ListeningViewModel(
      repository: NoiseLevelRepository(microphone: microphone),
    );
    await local.start();
    local.dispose();
    await pumpEventQueue();
    expect(microphone.isCapturing, isFalse);
  });
}
