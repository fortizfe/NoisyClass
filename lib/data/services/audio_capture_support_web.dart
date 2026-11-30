import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// The browser can capture audio for `record`: secure context (HTTPS or
/// localhost), `navigator.mediaDevices` and `AudioWorkletNode`.
bool canCaptureAudio() {
  final JSObject navigator = web.window.navigator;
  return web.window.isSecureContext &&
      navigator.has('mediaDevices') &&
      globalContext.has('AudioWorkletNode');
}
