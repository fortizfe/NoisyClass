import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/services/audio_capture_support.dart';
import 'package:noisyclass/domain/models/input_device_kind.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
import 'package:noisyclass/domain/models/microphone_exception.dart';
import 'package:noisyclass/domain/models/microphone_failure.dart';
import 'package:noisyclass/domain/models/microphone_loss.dart';
import 'package:noisyclass/domain/models/microphone_position.dart';
import 'package:record/record.dart';

/// The device microphone through `record`, as a stream of mono PCM16 chunks.
///
/// Nothing is written to disk: `startStream` keeps the audio in memory.
/// Every plugin error is turned into a plain answer or a
/// [MicrophoneException], so callers never see platform errors.
class MicrophoneService {
  new({
    AudioRecorder? recorder,
    bool? startFailureMeansDenied,
    bool? canChooseInputDevice,
    this._browser = kIsWeb,
    this._captureAvailable = canCaptureAudio,
  }) : _recorder = recorder ?? AudioRecorder(),
       _startFailureMeansDenied =
           startFailureMeansDenied ??
           (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows),
       canChooseInputDevice =
           canChooseInputDevice ??
           (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS);

  static const int sampleRate = 16000;

  /// No automatic gain, echo cancellation or noise suppression: they would
  /// flatten the level (plan.md, HU-01 Captura). If the input goes away the
  /// take stops and [onLost] fires.
  static const RecordConfig config = RecordConfig(
    encoder: AudioEncoder.pcm16bits,
    sampleRate: sampleRate,
    numChannels: 1,
    audioRouteChange: AudioRouteChangeMode.stop,
    iosConfig: IosRecordConfig(
      categoryOptions: [
        IosAudioCategoryOption.defaultToSpeaker,
        IosAudioCategoryOption.mixWithOthers,
        IosAudioCategoryOption.allowBluetooth,
      ],
    ),
  );

  final AudioRecorder _recorder;

  /// Browser check (secure context, mediaDevices, AudioWorklet); always
  /// true on native platforms.
  final bool Function() _captureAvailable;

  /// Windows has no permission prompt: its privacy setting makes the start
  /// fail, so there a failing start means "denied".
  final bool _startFailureMeansDenied;

  /// Browsers list each microphone again as "default" (and as
  /// "communications" on Windows).
  final bool _browser;

  static const Set<String> _browserAliases = {'default', 'communications'};

  bool _isBrowserAlias(String id) => _browser && _browserAliases.contains(id);

  /// Whether [start] can use a given device. Not on iOS: `record` takes
  /// the input the system routes (built-in, headset, Bluetooth).
  final bool canChooseInputDevice;

  Future<bool> isSupported() async =>
      _captureAvailable() &&
      await _answer(() => _recorder.isEncoderSupported(AudioEncoder.pcm16bits));

  /// Asks for the permission when needed.
  Future<bool> requestPermission() => _answer(_recorder.hasPermission);

  /// The input devices, each once (on the web, without the browser's
  /// "default" and "communications" aliases, and with labels once the
  /// permission is given). Empty when there are none or they cannot be
  /// listed (Linux without `pactl`).
  Future<List<InputDeviceOption>> listInputDevices() async {
    try {
      final ids = <String>{};
      return [
        for (final device in await _recorder.listInputDevices())
          if (!_isBrowserAlias(device.id) && ids.add(device.id))
            InputDeviceOption(
              id: device.id,
              label: device.label,
              kind: kindOf(device.type),
              position: _positionOf(device.id),
            ),
      ];
    } on Object {
      return const [];
    }
  }

  /// Opens [device], or the system default without one. Throws
  /// [MicrophoneException].
  Future<Stream<Uint8List>> start({InputDeviceOption? device}) async {
    try {
      return await _recorder.startStream(
        device == null
            ? config
            : config.copyWith(
                device: (
                  value: InputDevice(id: device.id, label: device.label),
                ),
              ),
      );
    } on Object {
      throw MicrophoneException(
        _startFailureMeansDenied
            ? MicrophoneFailure.denied
            : MicrophoneFailure.noMicrophone,
      );
    }
  }

  /// The kind of a `record` input device.
  static InputDeviceKind kindOf(InputDeviceType type) => switch (type) {
    InputDeviceType.builtIn => InputDeviceKind.builtIn,
    InputDeviceType.wiredHeadset => InputDeviceKind.wiredHeadset,
    InputDeviceType.lineIn => InputDeviceKind.lineIn,
    InputDeviceType.bluetoothSco ||
    InputDeviceType.bluetoothA2dp ||
    InputDeviceType.bluetoothLe => InputDeviceKind.bluetooth,
    InputDeviceType.usb => InputDeviceKind.usb,
    InputDeviceType.hdmi => InputDeviceKind.hdmi,
    InputDeviceType.airPlay => InputDeviceKind.airPlay,
    InputDeviceType.thunderbolt => InputDeviceKind.thunderbolt,
    InputDeviceType.displayPort => InputDeviceKind.displayPort,
    InputDeviceType.unknown => InputDeviceKind.unknown,
  };

  /// `record` on Android gives "type:address" ids; a built-in microphone's
  /// address says where it sits ("15:bottom").
  static final RegExp _androidAddress = RegExp(r'^\d+:(\w+)$');

  static MicrophonePosition? _positionOf(String id) {
    final address = _androidAddress.firstMatch(id)?.group(1);
    return MicrophonePosition.values
        .where((position) => position.name == address)
        .firstOrNull;
  }

  /// Releases the microphone (the system indicator turns off).
  Future<void> stop() async {
    try {
      await _recorder.stop();
    } on Object {
      // Already stopped: nothing to release.
    }
  }

  /// The platform ended the capture: unplugged or failed (disconnected),
  /// or taken by the system for a while (interrupted).
  Stream<MicrophoneLoss> get onLost => _recorder
      .onStopped()
      .where((stop) => stop.reason != RecordStopReason.stop)
      .map(
        (stop) => stop.reason == RecordStopReason.interruption
            ? MicrophoneLoss.interrupted
            : MicrophoneLoss.disconnected,
      );

  Future<void> dispose() => _recorder.dispose();

  static Future<bool> _answer(Future<bool> Function() call) async {
    try {
      return await call();
    } on Object {
      return false;
    }
  }
}
