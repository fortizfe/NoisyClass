import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// False on iPhone Safari (no Fullscreen API for pages) and in frames that
/// are not allowed to go full screen.
bool isWebFullscreenSupported() => web.document.fullscreenEnabled;

bool isWebFullscreen() => web.document.fullscreenElement != null;

/// Needs a user gesture (a click or a key press). Throws if the browser
/// refuses.
Future<void> enterWebFullscreen() async {
  await web.document.documentElement!.requestFullscreen().toDart;
}

Future<void> exitWebFullscreen() async {
  if (isWebFullscreen()) await web.document.exitFullscreen().toDart;
}

/// Every change, including the browser's own Esc.
Stream<bool> webFullscreenChanges() {
  late final StreamController<bool> changes;
  final listener = ((web.Event _) {
    changes.add(isWebFullscreen());
  }).toJS;
  changes = StreamController<bool>.broadcast(
    onListen: () {
      web.document.addEventListener('fullscreenchange', listener);
    },
    onCancel: () {
      web.document.removeEventListener('fullscreenchange', listener);
    },
  );
  return changes.stream;
}
