import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/elephant/view_models/elephant_view_model.dart';
import 'package:noisyclass/ui/elephant/widgets/elephant_drawing.dart';

/// Paints [viewModel]'s elephant on every frame it counts (plan 004,
/// HU-02).
class ElephantPainter extends CustomPainter {
  new({required this.viewModel}) : super(repaint: viewModel.frame);

  final ElephantViewModel viewModel;

  @override
  void paint(Canvas canvas, Size size) =>
      ElephantDrawing.paint(canvas, viewModel.pose);

  @override
  bool shouldRepaint(ElephantPainter oldDelegate) =>
      !identical(oldDelegate.viewModel, viewModel);
}
