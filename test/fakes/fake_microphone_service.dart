import 'dart:async';
import 'dart:typed_data';

import 'package:noisyclass/data/services/microphone_service.dart';
import 'package:noisyclass/domain/models/input_device_option.dart';
import 'package:noisyclass/domain/models/microphone_exception.dart';
import 'package:noisyclass/domain/models/microphone_loss.dart';

/// In-memory microphone: the test decides support, permission and devices,
/// then pushes PCM chunks with [emit].
class FakeMicrophoneService implements MicrophoneService {
  bool supported = true;
  bool permissionGranted = true;

  /// The input devices the platform reports; empty = no microphone.
  List<InputDeviceOption> devices = const [builtIn];
  @override
  bool canChooseInputDevice = true;

  static const InputDeviceOption builtIn = InputDeviceOption(
    id: 'built-in',
    label: 'Built-in Microphone',
  );

  /// The device of the last [start] (null = the system default).
  InputDeviceOption? startedWith;

  /// Thrown by [start] when set.
  MicrophoneException? startError;

  /// When set, [requestPermission] waits for it (to observe `requesting`).
  Completer<bool>? pendingPermission;

  int permissionRequests = 0;
  int startCalls = 0;
  int stopCalls = 0;
  bool disposed = false;

  StreamController<Uint8List>? _pcm;
  final StreamController<MicrophoneLoss> _lost =
      StreamController<MicrophoneLoss>.broadcast();

  bool get isCapturing => _pcm != null;

  void emit(Uint8List chunk) => _pcm!.add(chunk);

  /// The platform ends the take (unplugged, or [loss] says why): the stream
  /// closes and [onLost] fires, as `record` does.
  Future<void> loseMicrophone({
    MicrophoneLoss loss = MicrophoneLoss.disconnected,
  }) async {
    final pcm = _pcm;
    _pcm = null;
    // Not awaited: close() only completes once someone has listened.
    unawaited(pcm?.close());
    _lost.add(loss);
  }

  void failStream(Object error) => _pcm!.addError(error);

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return await pendingPermission?.future ?? permissionGranted;
  }

  @override
  Future<List<InputDeviceOption>> listInputDevices() async => devices;

  @override
  Future<Stream<Uint8List>> start({InputDeviceOption? device}) async {
    startCalls++;
    startedWith = device;
    final error = startError;
    if (error != null) throw error;
    final pcm = StreamController<Uint8List>();
    _pcm = pcm;
    return pcm.stream;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    final pcm = _pcm;
    _pcm = null;
    unawaited(pcm?.close());
  }

  @override
  Stream<MicrophoneLoss> get onLost => _lost.stream;

  @override
  Future<void> dispose() async {
    disposed = true;
    await stop();
    await _lost.close();
  }
}
