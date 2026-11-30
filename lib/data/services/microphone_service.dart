import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/services/audio_capture_support.dart';
import 'package:noisyclass/domain/models/microphone_exception.dart';
import 'package:noisyclass/domain/models/microphone_failure.dart';
import 'package:noisyclass/domain/models/microphone_loss.dart';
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
    this._captureAvailable = canCaptureAudio,
  }) : _recorder = recorder ?? AudioRecorder(),
       _startFailureMeansDenied =
           startFailureMeansDenied ??
           (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows);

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

  Future<bool> isSupported() async =>
      _captureAvailable() &&
      await _answer(() => _recorder.isEncoderSupported(AudioEncoder.pcm16bits));

  /// Asks for the permission when needed.
  Future<bool> requestPermission() => _answer(_recorder.hasPermission);

  Future<bool> hasInputDevice() =>
      _answer(() async => (await _recorder.listInputDevices()).isNotEmpty);

  /// Opens the microphone. Throws [MicrophoneException].
  Future<Stream<Uint8List>> start() async {
    try {
      return await _recorder.startStream(config);
    } on Object {
      throw MicrophoneException(
        _startFailureMeansDenied
            ? MicrophoneFailure.denied
            : MicrophoneFailure.noMicrophone,
      );
    }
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
