import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';

/// Three balls of [skin] (its `previewVariants`), resting side by side:
/// the still preview of a theme.
class ThemePreviewPainter extends CustomPainter {
  const new({required this.skin, required this.brightness});

  final BallSkin skin;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.height * 0.3;
    final gap = radius * 2.2;
    final centerX = size.width / 2;
    final y = size.height - radius - size.height * 0.1;
    final variants = skin.previewVariants;
    for (var i = 0; i < variants.length; i++) {
      canvas
        ..save()
        ..translate(centerX + (i - 1) * gap, y);
      skin.paintSprite(
        canvas,
        radius,
        variants[i] % skin.variantCount,
        BallMood.calm,
        brightness,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ThemePreviewPainter oldDelegate) =>
      !identical(oldDelegate.skin, skin) ||
      oldDelegate.brightness != brightness;
}
