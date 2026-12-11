import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/panda/view_models/panda_view_model.dart';
import 'package:noisyclass/ui/panda/widgets/panda_drawing.dart';

/// Paints [viewModel]'s panda on every frame it counts (plan 008, HU-01).
class PandaPainter extends CustomPainter {
  new({required this.viewModel}) : super(repaint: viewModel.frame);

  final PandaViewModel viewModel;

  @override
  void paint(Canvas canvas, Size size) =>
      PandaDrawing.paint(canvas, viewModel.pose);

  @override
  bool shouldRepaint(PandaPainter oldDelegate) =>
      !identical(oldDelegate.viewModel, viewModel);
}
