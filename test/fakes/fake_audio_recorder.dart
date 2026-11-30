import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

/// Stands in for `record`'s [AudioRecorder] so `MicrophoneService` can be
/// tested without the platform plugin.
class FakeAudioRecorder implements AudioRecorder {
  bool encoderSupported = true;
  bool permission = true;
  List<InputDevice> devices = const [InputDevice(id: 'mic', label: 'Mic')];

  /// Thrown by the matching call when set.
  Exception? supportError;
  Exception? permissionError;
  Exception? devicesError;
  Exception? startError;
  Exception? stopError;

  RecordConfig? startedWith;
  AudioEncoder? askedEncoder;
  bool? permissionRequested;
  int stopCalls = 0;
  bool disposed = false;

  final StreamController<RecordStop> stops =
      StreamController<RecordStop>.broadcast();
  final StreamController<Uint8List> pcm = StreamController<Uint8List>();

  @override
  Future<bool> isEncoderSupported(AudioEncoder encoder) async {
    askedEncoder = encoder;
    if (supportError case final error?) throw error;
    return encoderSupported;
  }

  @override
  Future<bool> hasPermission({bool request = true}) async {
    permissionRequested = request;
    if (permissionError case final error?) throw error;
    return permission;
  }

  @override
  Future<List<InputDevice>> listInputDevices() async {
    if (devicesError case final error?) throw error;
    return devices;
  }

  @override
  Future<Stream<Uint8List>> startStream(RecordConfig config) async {
    if (startError case final error?) throw error;
    startedWith = config;
    return pcm.stream;
  }

  @override
  Future<String?> stop() async {
    stopCalls++;
    if (stopError case final error?) throw error;
    return null;
  }

  @override
  Stream<RecordStop> onStopped() => stops.stream;

  @override
  Future<void> dispose() async => disposed = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
