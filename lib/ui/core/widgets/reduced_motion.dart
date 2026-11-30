import 'package:material_ui/material_ui.dart';

/// Effective reduced motion: the system asks for it. (HU-06 adds the app's
/// own switch here.)
bool isReducedMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    MediaQuery.reduceMotionOf(context);
