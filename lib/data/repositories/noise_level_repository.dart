import 'dart:async';

import 'package:noisyclass/data/services/microphone_service.dart';
import 'package:noisyclass/domain/audio/noise_level_meter.dart';
import 'package:noisyclass/domain/models/microphone_exception.dart';
import 'package:noisyclass/domain/models/microphone_failure.dart';
import 'package:noisyclass/domain/models/microphone_loss.dart';

/// The noise level 0–100 of the microphone: checks that it can listen, then
/// turns each PCM chunk into a level with [NoiseLevelMeter].
class NoiseLevelRepository {
  new({required this._microphone});

  final MicrophoneService _microphone;
  final NoiseLevelMeter _meter = NoiseLevelMeter(
    sampleRate: MicrophoneService.sampleRate,
  );

  /// Whether this platform or browser can capture audio at all (asks for
  /// no permission).
  Future<bool> isSupported() => _microphone.isSupported();

  /// Starts listening from level 0. Throws [MicrophoneException].
  Future<Stream<double>> start() async {
    if (!await _microphone.isSupported()) {
      throw const MicrophoneException(MicrophoneFailure.unsupported);
    }
    if (!await _microphone.requestPermission()) {
      throw const MicrophoneException(MicrophoneFailure.denied);
    }
    if (!await _microphone.hasInputDevice()) {
      throw const MicrophoneException(MicrophoneFailure.noMicrophone);
    }
    final pcm = await _microphone.start();
    _meter.reset();
    return pcm.map(_meter.add);
  }

  Future<void> stop() => _microphone.stop();

  /// The microphone went away while listening, and why.
  Stream<MicrophoneLoss> get onLost => _microphone.onLost;
}
