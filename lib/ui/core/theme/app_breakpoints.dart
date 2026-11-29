import 'package:material_ui/material_ui.dart';

/// Window-width breakpoint: compact < 840 ≤ expanded (CLAUDE.md).
abstract final class AppBreakpoints {
  static const double expanded = 840;

  static bool isExpanded(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= expanded;
}
