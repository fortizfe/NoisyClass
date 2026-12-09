import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/domain/models/microphone_exception.dart';
import 'package:noisyclass/domain/models/microphone_failure.dart';
import 'package:noisyclass/domain/models/microphone_loss.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/ball_settings.dart';

void main() {
  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  late ListeningViewModel viewModel;

  setUp(() {
    microphone = FakeMicrophoneService();
    settings = ballSettingsRepository();
    viewModel = ListeningViewModel(
      repository: NoiseLevelRepository(microphone: microphone),
      settings: settings,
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
      settings: settings,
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
      microphone.devices = const [];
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
      microphone.devices = const [];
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
      microphone.devices = const [];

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

  group('input device (HU-06)', () {
    const usb = InputDeviceOption(id: 'usb', label: 'USB Microphone');

    setUp(() => microphone.devices = [FakeMicrophoneService.builtIn, usb]);

    Future<void> choose(String? id) async {
      await settings.update(
        settings.settings.copyWith(inputDeviceId: () => id),
      );
      await pumpEventQueue();
    }

    test('listens to the saved microphone', () async {
      await choose('usb');
      await startListening();
      expect(microphone.startedWith, usb);
      expect(viewModel.savedDeviceMissing, isFalse);
    });

    test('a saved microphone that is gone: the default, a notice, and the '
        'setting is kept', () async {
      await choose('unplugged');
      await startListening();

      expect(microphone.startedWith, isNull);
      expect(viewModel.savedDeviceMissing, isTrue);
      expect(settings.settings.inputDeviceId, 'unplugged');
    });

    test('the notice can be dismissed', () async {
      await choose('unplugged');
      await startListening();
      var notified = 0;
      viewModel
        ..addListener(() => notified++)
        ..dismissSavedDeviceMissing();

      expect(viewModel.savedDeviceMissing, isFalse);
      expect(notified, 1);
    });

    test('choosing another microphone while listening switches to it at '
        'once, without leaving the screen', () async {
      await startListening();
      final statuses = <ListeningStatus>[];
      viewModel.addListener(() => statuses.add(viewModel.status));

      await choose('usb');

      expect(microphone.startCalls, 2);
      expect(microphone.startedWith, usb);
      expect(viewModel.status, ListeningStatus.listening);
      expect(statuses, everyElement(ListeningStatus.listening));
      microphone.emit(loudPcm());
      await pumpEventQueue();
      expect(viewModel.level.value, greaterThan(0));
    });

    test('choosing an available microphone clears the notice', () async {
      await choose('unplugged');
      await startListening();
      await choose('usb');
      expect(viewModel.savedDeviceMissing, isFalse);
    });

    test('back to the default (or a reset) switches to it', () async {
      await choose('usb');
      await startListening();
      await settings.reset();
      await pumpEventQueue();
      expect(microphone.startCalls, 2);
      expect(microphone.startedWith, isNull);
    });

    test('a chosen microphone that fails to open → disconnected, with '
        'retry', () async {
      await startListening();
      microphone.startError = const MicrophoneException(
        MicrophoneFailure.noMicrophone,
      );
      await choose('usb');
      expect(viewModel.status, ListeningStatus.disconnected);
    });

    test(
      'while off nothing opens; turning it on uses the chosen one',
      () async {
        await startListening();
        await viewModel.toggleMicrophone();
        await choose('usb');
        expect(microphone.startCalls, 1);

        await viewModel.toggleMicrophone();
        expect(microphone.startedWith, usb);
      },
    );

    test('other settings do not touch the microphone', () async {
      await startListening();
      await settings.update(settings.settings.copyWith(threshold: 20));
      await pumpEventQueue();
      expect(microphone.startCalls, 1);
    });
  });

  test('dispose releases the microphone', () async {
    final local = ListeningViewModel(
      repository: NoiseLevelRepository(microphone: microphone),
      settings: settings,
    );
    await local.start();
    local.dispose();
    await pumpEventQueue();
    expect(microphone.isCapturing, isFalse);
  });
}
