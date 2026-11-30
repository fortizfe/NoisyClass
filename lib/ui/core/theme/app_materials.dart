import 'package:material_ui/material_ui.dart';

/// Glass material values of design.md §2.4 and §3 that are not colours.
abstract final class AppMaterials {
  /// Blur of the glass that floats over moving balls (the alert capsule).
  static const double floatingBlurSigma = 24;

  /// Shadow of small glass: 0 2 8.
  static const double shadowBlur = 8;
  static const Offset shadowOffset = Offset(0, 2);

  /// Shadow of big floating glass: 0 8 32.
  static const double shadowLargeBlur = 32;
  static const Offset shadowLargeOffset = Offset(0, 8);

  /// Hairline edge of glass; 1 px with high contrast.
  static const double edgeWidth = 0.5;
  static const double edgeWidthHighContrast = 1;
}
