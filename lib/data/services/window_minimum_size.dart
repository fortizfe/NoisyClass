import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:noisyclass/data/services/app_window.dart';
import 'package:window_manager/window_manager.dart';

/// macOS, Windows and Linux: the app window never gets smaller than [size].
/// Nothing on the web or mobile.
///
/// Windows reports the window only once it is shown (after the first
/// frame): if it is not there yet, this tries again on the next lifecycle
/// change, once.
void keepMinimumWindowSize(
  Size size, {
  bool isWeb = kIsWeb,
  TargetPlatform? platform,
  Window? Function() currentWindow = currentAppWindow,
}) {
  final desktop = switch (platform ?? defaultTargetPlatform) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => !isWeb,
    _ => false,
  };
  if (!desktop) return;

  bool apply() {
    final window = currentWindow();
    window?.minimumSize = size.toNative();
    return window != null;
  }

  if (apply()) return;
  late final AppLifecycleListener retry;
  retry = AppLifecycleListener(
    onStateChange: (_) {
      if (apply()) retry.dispose();
    },
  );
}
