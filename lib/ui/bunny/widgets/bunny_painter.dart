import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_view_model.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_drawing.dart';

/// Paints [viewModel]'s bunny on every frame it counts (plan 003, HU-01).
class BunnyPainter extends CustomPainter {
  new({required this.viewModel}) : super(repaint: viewModel.frame);

  final BunnyViewModel viewModel;

  @override
  void paint(Canvas canvas, Size size) =>
      BunnyDrawing.paint(canvas, viewModel.pose);

  @override
  bool shouldRepaint(BunnyPainter oldDelegate) =>
      !identical(oldDelegate.viewModel, viewModel);
}
