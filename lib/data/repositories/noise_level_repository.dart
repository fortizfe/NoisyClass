import 'dart:async';

import 'package:noisyclass/data/services/microphone_service.dart';
import 'package:noisyclass/domain/audio/noise_level_meter.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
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

  /// Whether the user can pick the microphone (not on iOS).
  bool get canChooseInputDevice => _microphone.canChooseInputDevice;

  /// The microphones to pick from (empty when there are none).
  Future<List<InputDeviceOption>> listInputDevices() =>
      _microphone.listInputDevices();

  /// Starts listening from level 0 with the saved [deviceId], or the system
  /// default without one. A saved device that is not connected falls back
  /// to the default and `savedDeviceMissing` says so (the id is not
  /// forgotten: when it comes back it is used again). Throws
  /// [MicrophoneException].
  Future<({Stream<double> levels, bool savedDeviceMissing})> start({
    String? deviceId,
  }) async {
    if (!await _microphone.isSupported()) {
      throw const MicrophoneException(MicrophoneFailure.unsupported);
    }
    if (!await _microphone.requestPermission()) {
      throw const MicrophoneException(MicrophoneFailure.denied);
    }
    // After the permission: browsers only give ids and labels then.
    final devices = await _microphone.listInputDevices();
    if (devices.isEmpty) {
      throw const MicrophoneException(MicrophoneFailure.noMicrophone);
    }
    final choose = deviceId != null && canChooseInputDevice;
    final device = choose
        ? devices.where((device) => device.id == deviceId).firstOrNull
        : null;
    final pcm = await _microphone.start(device: device);
    _meter.reset();
    return (
      levels: pcm.map(_meter.add),
      savedDeviceMissing: choose && device == null,
    );
  }

  Future<void> stop() => _microphone.stop();

  /// The microphone went away while listening, and why.
  Stream<MicrophoneLoss> get onLost => _microphone.onLost;
}
