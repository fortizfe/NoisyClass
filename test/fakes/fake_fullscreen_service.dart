import 'dart:async';

import 'package:noisyclass/data/services/fullscreen_service.dart';

/// Full screen in memory. [changeOutside] plays the browser's Esc or the
/// green button of macOS.
class FakeFullscreenService implements FullscreenService {
  bool supported = true;
  bool fullscreen = false;

  /// Thrown by [enter] when set (e.g. the browser refuses).
  Exception? enterError;

  int enterCalls = 0;
  int exitCalls = 0;

  final StreamController<bool> _changes = StreamController<bool>.broadcast();

  void changeOutside({required bool fullscreen}) {
    this.fullscreen = fullscreen;
    _changes.add(fullscreen);
  }

  @override
  bool get isSupported => supported;

  @override
  bool get isFullscreen => fullscreen;

  @override
  Future<void> enter() async {
    enterCalls++;
    final error = enterError;
    if (error != null) throw error;
    fullscreen = true;
  }

  @override
  Future<void> exit() async {
    exitCalls++;
    fullscreen = false;
  }

  @override
  Stream<bool> get changes => _changes.stream;
}
