/// Full screen of the browser page (Fullscreen API on the document element):
/// `isWebFullscreenSupported()`, `isWebFullscreen()`, `enterWebFullscreen()`,
/// `exitWebFullscreen()` and `webFullscreenChanges()`. The stub answers
/// "unsupported" outside a browser.
library;

export 'web_fullscreen_stub.dart'
    if (dart.library.js_interop) 'web_fullscreen_web.dart';
