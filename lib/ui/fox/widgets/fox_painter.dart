import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/fox/view_models/fox_view_model.dart';
import 'package:noisyclass/ui/fox/widgets/fox_drawing.dart';

/// Paints [viewModel]'s fox on every frame it counts (HU-13).
class FoxPainter extends CustomPainter {
  new({required this.viewModel}) : super(repaint: viewModel.frame);

  final FoxViewModel viewModel;

  @override
  void paint(Canvas canvas, Size size) =>
      FoxDrawing.paint(canvas, viewModel.pose);

  @override
  bool shouldRepaint(FoxPainter oldDelegate) =>
      !identical(oldDelegate.viewModel, viewModel);
}
