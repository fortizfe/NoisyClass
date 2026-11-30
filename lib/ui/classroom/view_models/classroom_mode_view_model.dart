import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/repositories/screen_repository.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';

/// Classroom mode: the screen stays on only while the app listens (released
/// when the microphone is off, the app is hidden or the microphone fails),
/// and full screen in and out.
///
/// Where the screen cannot be kept on (some browsers) the screen warns once
/// per session.
class ClassroomModeViewModel extends ChangeNotifier {
  new({required ListeningViewModel listening, required ScreenRepository screen})
    : _listening = listening,
      _screen = screen {
    listening.addListener(_followListening);
    screen.isFullscreen.addListener(notifyListeners);
    _followListening();
  }

  final ListeningViewModel _listening;
  final ScreenRepository _screen;

  bool _keepingOn = false;
  bool _warned = false;
  bool _warningPending = false;
  bool _disposed = false;

  /// False hides the full-screen button and its shortcuts.
  bool get canFullscreen => _screen.canFullscreen;

  bool get isFullscreen => _screen.isFullscreen.value;

  /// The screen cannot be kept on: the screen must say so (once).
  bool get screenOnWarningPending => _warningPending;

  /// The screen has shown the warning.
  void screenOnWarningShown() => _warningPending = false;

  Future<void> toggleFullscreen() =>
      _screen.setFullscreen(enabled: !isFullscreen);

  /// Esc: leaves full screen (nothing otherwise).
  Future<void> exitFullscreen() async {
    if (isFullscreen) await _screen.setFullscreen(enabled: false);
  }

  void _followListening() {
    final listening = _listening.status == ListeningStatus.listening;
    if (listening == _keepingOn) return;
    _keepingOn = listening;
    unawaited(listening ? _keepOn() : _screen.allowScreenOff());
  }

  Future<void> _keepOn() async {
    final kept = await _screen.keepScreenOn();
    // A stale answer (no longer listening) says nothing.
    if (kept || !_keepingOn || _warned || _disposed) return;
    _warned = true;
    _warningPending = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _listening.removeListener(_followListening);
    _screen.isFullscreen.removeListener(notifyListeners);
    if (_keepingOn) unawaited(_screen.allowScreenOff());
    super.dispose();
  }
}
