import 'package:material_ui/material_ui.dart';

/// One paragraph of the teacher guide, with the icon of the control it
/// talks about (decorative: the text already names the control).
@immutable
class ManualStep {
  const new(this.text, {this.icon});

  final String text;
  final IconData? icon;
}
