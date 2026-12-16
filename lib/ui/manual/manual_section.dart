import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/manual/manual_step.dart';

/// A section of the teacher guide: its heading and its paragraphs.
@immutable
class ManualSection {
  const new({required this.title, required this.steps});

  final String title;
  final List<ManualStep> steps;
}
