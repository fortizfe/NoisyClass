import 'package:material_ui/material_ui.dart';

/// Effective reduced motion: the system asks for it, or the app's own
/// switch does (the app applies it as the system setting, see `App`).
bool isReducedMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    MediaQuery.reduceMotionOf(context);

/// The system's own reduced-motion setting, without the app's switch
/// (which the app adds to `MediaQuery`): the app cannot turn it off.
///
/// Reads `MediaQuery` too, so the caller rebuilds when the system setting
/// changes (the platform's features alone register no dependency).
bool isSystemReducedMotion(BuildContext context) {
  final reduceMotion = MediaQuery.reduceMotionOf(context);
  MediaQuery.disableAnimationsOf(context);
  final features = View.of(context).platformDispatcher.accessibilityFeatures;
  return features.disableAnimations || reduceMotion;
}
