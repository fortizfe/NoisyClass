import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/services/microphone_service.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
import 'package:noisyclass/domain/models/microphone_exception.dart';
import 'package:noisyclass/domain/models/microphone_failure.dart';
import 'package:noisyclass/domain/models/microphone_loss.dart';
import 'package:record/record.dart';

import '../../fakes/fake_audio_recorder.dart';

void main() {
  late FakeAudioRecorder recorder;
  late MicrophoneService service;

  setUp(() {
    recorder = FakeAudioRecorder();
    service = MicrophoneService(recorder: recorder);
  });

  final platformError = PlatformException(code: 'record');

  group('isSupported', () {
    test('asks for the PCM16 encoder', () async {
      expect(await service.isSupported(), isTrue);
      expect(recorder.askedEncoder, AudioEncoder.pcm16bits);
    });

    test('false without touching the recorder when the browser cannot '
        'capture (no secure context, mediaDevices or AudioWorklet)', () async {
      service = MicrophoneService(
        recorder: recorder,
        captureAvailable: () => false,
      );
      expect(await service.isSupported(), isFalse);
      expect(recorder.askedEncoder, isNull);
    });

    test('false when the encoder is missing or the check throws', () async {
      recorder.encoderSupported = false;
      expect(await service.isSupported(), isFalse);
      recorder.supportError = platformError;
      expect(await service.isSupported(), isFalse);
    });
  });

  group('requestPermission', () {
    test('asks the system and returns its answer', () async {
      expect(await service.requestPermission(), isTrue);
      expect(recorder.permissionRequested, isTrue);
      recorder.permission = false;
      expect(await service.requestPermission(), isFalse);
    });

    test('a failing request counts as denied', () async {
      recorder.permissionError = platformError;
      expect(await service.requestPermission(), isFalse);
    });
  });

  group('listInputDevices', () {
    test('every input device with its id and label', () async {
      recorder.devices = const [
        InputDevice(id: 'built-in', label: 'MacBook Microphone'),
        InputDevice(id: 'usb', label: 'USB Microphone'),
      ];
      expect(await service.listInputDevices(), const [
        InputDeviceOption(id: 'built-in', label: 'MacBook Microphone'),
        InputDeviceOption(id: 'usb', label: 'USB Microphone'),
      ]);
    });

    test(
      'empty when listing fails (Linux without pactl, revoked permission)',
      () async {
        recorder.devicesError = platformError;
        expect(await service.listInputDevices(), isEmpty);
      },
    );
  });

  group('canChooseInputDevice', () {
    test('everywhere but iOS, where the system picks the route', () {
      for (final platform in TargetPlatform.values) {
        debugDefaultTargetPlatformOverride = platform;
        expect(
          MicrophoneService(recorder: recorder).canChooseInputDevice,
          platform != TargetPlatform.iOS,
          reason: platform.name,
        );
      }
      debugDefaultTargetPlatformOverride = null;
    });

    test('can be given (web reports true on iOS browsers too)', () {
      expect(
        MicrophoneService(
          recorder: recorder,
          canChooseInputDevice: false,
        ).canChooseInputDevice,
        isFalse,
      );
    });
  });

  group('start', () {
    test(
      'streams mono PCM16 at 16 kHz with no gain control or filters',
      () async {
        await service.start();
        final config = recorder.startedWith!;
        expect(config.encoder, AudioEncoder.pcm16bits);
        expect(config.sampleRate, MicrophoneService.sampleRate);
        expect(MicrophoneService.sampleRate, 16000);
        expect(config.numChannels, 1);
        expect(config.autoGain, isFalse);
        expect(config.echoCancel, isFalse);
        expect(config.noiseSuppress, isFalse);
        expect(config.audioRouteChange, AudioRouteChangeMode.stop);
        expect(config.iosConfig.categoryOptions, [
          IosAudioCategoryOption.defaultToSpeaker,
          IosAudioCategoryOption.mixWithOthers,
          IosAudioCategoryOption.allowBluetooth,
        ]);
      },
    );

    test('the system default input unless a device is given', () async {
      await service.start();
      expect(recorder.startedWith!.device, isNull);

      await service.start(
        device: const InputDeviceOption(id: 'usb', label: 'USB Microphone'),
      );
      final device = recorder.startedWith!.device!;
      expect(device.id, 'usb');
      expect(device.label, 'USB Microphone');
      // The rest of the configuration does not change.
      expect(recorder.startedWith!.encoder, AudioEncoder.pcm16bits);
      expect(recorder.startedWith!.autoGain, isFalse);
    });

    test('a failure means no microphone by default', () async {
      recorder.startError = platformError;
      await expectLater(
        service.start(),
        throwsA(
          isA<MicrophoneException>().having(
            (e) => e.failure,
            'failure',
            MicrophoneFailure.noMicrophone,
          ),
        ),
      );
    });

    test('a failure means denied where the OS blocks it (Windows)', () async {
      recorder.startError = platformError;
      service = MicrophoneService(
        recorder: recorder,
        startFailureMeansDenied: true,
      );
      await expectLater(
        service.start(),
        throwsA(
          isA<MicrophoneException>().having(
            (e) => e.failure,
            'failure',
            MicrophoneFailure.denied,
          ),
        ),
      );
    });
  });

  test('stop stops the recorder and swallows its errors', () async {
    await service.stop();
    recorder.stopError = platformError;
    await service.stop();
    expect(recorder.stopCalls, 2);
  });

  test('onLost tells platform stops apart, ignores the app stopping', () async {
    final lost = <MicrophoneLoss>[];
    service.onLost.listen(lost.add);

    recorder.stops
      ..add(const RecordStop(reason: RecordStopReason.stop))
      ..add(const RecordStop(reason: RecordStopReason.routeChange))
      ..add(const RecordStop(reason: RecordStopReason.interruption))
      ..add(const RecordStop(reason: RecordStopReason.error));
    await pumpEventQueue();

    expect(lost, [
      MicrophoneLoss.disconnected,
      MicrophoneLoss.interrupted,
      MicrophoneLoss.disconnected,
    ]);
  });

  test('dispose disposes the recorder', () async {
    await service.dispose();
    expect(recorder.disposed, isTrue);
  });
}
