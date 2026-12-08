import 'package:window_manager/window_manager.dart';

/// The app's own desktop window, or null when there is none to address:
/// outside a desktop app (tests), or on Windows while the window is still
/// hidden or not active.
Window? currentAppWindow() {
  try {
    return WindowManager.instance.getCurrent();
  } on Object {
    return null;
  }
}
