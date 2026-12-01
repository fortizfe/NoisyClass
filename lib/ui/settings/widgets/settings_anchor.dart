import 'package:material_ui/material_ui.dart';

/// Marks the meter strip of the expanded layout: the settings side panel
/// opens below it, so the meter stays in view.
class SettingsAnchor extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  /// Bottom edge, in global logical px, of the anchor around [context]
  /// (as last laid out); null without one.
  static double? bottomOf(BuildContext context) {
    if (!context.mounted) return null;
    final state = context.findAncestorStateOfType<_SettingsAnchorState>();
    final box = state?.context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset(0, box.size.height)).dy;
  }

  @override
  State<SettingsAnchor> createState() => _SettingsAnchorState();
}

class _SettingsAnchorState extends State<SettingsAnchor> {
  @override
  Widget build(BuildContext context) => widget.child;
}
