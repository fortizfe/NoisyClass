import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/sheet_pet_colors.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';

/// Paints [viewModel]'s pet from its sheet on every frame it counts (plan
/// 010, HU-03): one cell of the decoded sheet, mirrored facing left,
/// moved by the alert's shake, and the "z" while it sleeps. Nothing while
/// the sheet loads or if it failed.
class SheetPetPainter extends CustomPainter {
  new({required this.viewModel}) : super(repaint: viewModel.frame);

  final SheetPetViewModel viewModel;

  @override
  void paint(Canvas canvas, Size size) {
    final pose = viewModel.pose;
    if (pose == null) return;
    final target = pose.target;
    canvas
      ..save()
      ..translate(pose.shake, 0)
      ..save();
    if (pose.mirrored) {
      final middle = target.center.dx;
      canvas
        ..translate(middle, 0)
        ..scale(-1, 1)
        ..translate(-middle, 0);
    }
    // Bilinear with mipmaps: smooth when the cell is scaled up or down.
    canvas
      ..drawImageRect(
        pose.image,
        pose.source,
        target,
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..restore();
    if (pose.snorePhase case final phase?) {
      _paintSnore(canvas, target, phase, pose.facing);
    }
    canvas.restore();
  }

  /// Two "z" rising and fading, half a cycle apart, by the head on the side
  /// it faces (never mirrored: a mirrored "z" reads badly), as the other
  /// pets'.
  static void _paintSnore(
    Canvas canvas,
    Rect target,
    double phase,
    int facing,
  ) {
    final unit = target.height / 256;
    for (var i = 0; i < 2; i++) {
      final p = (phase + i / 2) % 1;
      final size = (12 - 3.0 * i) * unit;
      final out = (12.0 * i + 8 * p) * unit;
      final x = facing > 0
          ? target.left + 0.8 * target.width + out
          : target.left + 0.2 * target.width - out - size;
      final y = target.top + 0.55 * target.height - (20.0 * i + 16 * p) * unit;
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..lineTo(x + size, y)
          ..lineTo(x, y + size)
          ..lineTo(x + size, y + size),
        Paint()
          ..color = SheetPetColors.snore.withValues(alpha: _fade(p))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4 * unit
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  static double _fade(double phase) =>
      phase < 0.15 ? phase / 0.15 : 1 - (phase - 0.15) / 0.85;

  @override
  bool shouldRepaint(SheetPetPainter oldDelegate) =>
      !identical(oldDelegate.viewModel, viewModel);
}
