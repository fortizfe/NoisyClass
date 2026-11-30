import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/services/fullscreen_service.dart';
import 'package:noisyclass/data/services/screen_awake_service.dart';

/// Source of truth for the screen during a class: whether the app fills
/// it (whoever changed it: the app, the browser's Esc, the green button of
/// macOS) and the requests to keep it on.
class ScreenRepository {
  new({
    required ScreenAwakeService screenAwake,
    required FullscreenService fullscreen,
  }) : _screenAwake = screenAwake,
       _fullscreen = fullscreen,
       _isFullscreen = ValueNotifier<bool>(fullscreen.isFullscreen) {
    _changes = fullscreen.changes.listen(
      (value) => _isFullscreen.value = value,
    );
  }

  final ScreenAwakeService _screenAwake;
  final FullscreenService _fullscreen;
  final ValueNotifier<bool> _isFullscreen;
  late final StreamSubscription<bool> _changes;

  /// False where there is no full screen (e.g. Safari on iPhone).
  bool get canFullscreen => _fullscreen.isSupported;

  ValueListenable<bool> get isFullscreen => _isFullscreen;

  /// Changes at once; if the platform refuses, goes back to what the
  /// platform says.
  Future<void> setFullscreen({required bool enabled}) async {
    if (!canFullscreen || enabled == _isFullscreen.value) return;
    _isFullscreen.value = enabled;
    try {
      enabled ? await _fullscreen.enter() : await _fullscreen.exit();
    } on Object {
      _isFullscreen.value = _fullscreen.isFullscreen;
    }
  }

  /// False when the platform cannot keep the screen on (some browsers).
  Future<bool> keepScreenOn() => _screenAwake.keepOn();

  Future<void> allowScreenOff() => _screenAwake.release();

  void dispose() {
    unawaited(_changes.cancel());
    _isFullscreen.dispose();
  }
}
