/// `canCaptureAudio()`: whether this platform can capture audio at all.
/// Native platforms always can; a browser needs a secure context,
/// `navigator.mediaDevices` and `AudioWorkletNode` (record_web's
/// `isEncoderSupported` answers yes regardless).
library;

export 'audio_capture_support_stub.dart'
    if (dart.library.js_interop) 'audio_capture_support_web.dart';
