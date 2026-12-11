import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_view_model.dart';
import 'package:noisyclass/ui/kitten/widgets/kitten_drawing.dart';

/// Paints [viewModel]'s kitten on every frame it counts (plan 009, HU-01).
class KittenPainter extends CustomPainter {
  new({required this.viewModel}) : super(repaint: viewModel.frame);

  final KittenViewModel viewModel;

  @override
  void paint(Canvas canvas, Size size) =>
      KittenDrawing.paint(canvas, viewModel.pose);

  @override
  bool shouldRepaint(KittenPainter oldDelegate) =>
      !identical(oldDelegate.viewModel, viewModel);
}
