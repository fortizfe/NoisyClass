import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:noisyclass/data/services/web_fullscreen.dart';
import 'package:window_manager/window_manager.dart';

/// Full screen on every platform, in one place (plan.md HU-10):
/// - browser: the page's Fullscreen API (`web_fullscreen.dart`);
/// - macOS, Windows, Linux: the app window through `window_manager`;
/// - Android, iOS: immersive mode (system bars hidden; a system gesture
///   shows them for a moment without leaving).
///
/// [changes] reports what happens outside the app: the browser's Esc, the
/// green button or the View menu of macOS.
class FullscreenService {
  new({
    this._isWeb = kIsWeb,
    TargetPlatform? platform,
    this._currentWindow = _appWindow,
  }) : _platform = platform ?? defaultTargetPlatform;

  final bool _isWeb;
  final TargetPlatform _platform;
  final Window? Function() _currentWindow;

  Window? _window;
  bool _immersive = false;
  StreamController<bool>? _windowChanges;
  ListenerId? _listener;

  bool get _desktop => switch (_platform) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => !_isWeb,
    _ => false,
  };

  bool get _mobile => switch (_platform) {
    TargetPlatform.android || TargetPlatform.iOS => !_isWeb,
    _ => false,
  };

  Window? get _appWindowOrNull => _window ??= _currentWindow();

  /// False hides the full-screen button (e.g. Safari on iPhone).
  bool get isSupported {
    if (_isWeb) return isWebFullscreenSupported();
    if (_desktop) return _appWindowOrNull != null;
    return _mobile;
  }

  bool get isFullscreen {
    if (_isWeb) return isWebFullscreen();
    if (_desktop) return _appWindowOrNull?.isFullScreen ?? false;
    return _immersive;
  }

  /// Throws if the platform refuses (or has no full screen).
  Future<void> enter() => _set(fullscreen: true);

  Future<void> exit() => _set(fullscreen: false);

  Future<void> _set({required bool fullscreen}) async {
    if (_isWeb) {
      return fullscreen
          ? await enterWebFullscreen()
          : await exitWebFullscreen();
    }
    if (_desktop) {
      final window = _appWindowOrNull;
      if (window == null) throw UnsupportedError('No app window');
      window.isFullScreen = fullscreen;
      return;
    }
    if (!_mobile) throw UnsupportedError('No full screen on $_platform');
    await SystemChrome.setEnabledSystemUIMode(
      fullscreen ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
    _immersive = fullscreen;
  }

  /// True when the app went full screen, false when it left. Nothing on
  /// mobile: only the app changes the immersive mode.
  Stream<bool> get changes {
    if (_isWeb) return webFullscreenChanges();
    if (!_desktop || _appWindowOrNull == null) return const Stream.empty();
    return (_windowChanges ??= StreamController<bool>.broadcast(
      onListen: _listenToWindow,
      onCancel: _stopListeningToWindow,
    )).stream;
  }

  void _listenToWindow() {
    _listener = _window!.addListener((event) {
      switch (event) {
        case WindowEnteredFullScreenEvent():
          _windowChanges?.add(true);
        case WindowExitedFullScreenEvent():
          _windowChanges?.add(false);
        case _:
          break;
      }
    });
  }

  void _stopListeningToWindow() {
    final listener = _listener;
    if (listener != null) _window!.removeListener(listener);
    _listener = null;
  }
}

/// The app's own window, or null outside a desktop app (e.g. in tests).
Window? _appWindow() {
  try {
    return WindowManager.instance.getCurrent();
  } on Object {
    return null;
  }
}
