import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/physics/ball_physics_profile.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/playground/skins/angry_brows.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';

/// Default theme (design.md §5): glossy spheres in the 10 tones of the
/// ball palette, falling down. Same art in light and dark. Angry: a face
/// appears, frowning brows, dot eyes and a mouth curved down.
class ColorBallSkin extends BallSkin {
  const new();

  @override
  BallThemeId get id => BallThemeId.colorBalls;

  @override
  BallPhysicsProfile get profile => const BallPhysicsProfile();

  @override
  int get variantCount => AppColors.ballPalette.length;

  @override
  void paintSprite(
    Canvas canvas,
    double radius,
    int variant,
    BallMood mood,
    Brightness brightness,
  ) {
    final tone = AppColors.ballPalette[variant % variantCount];
    final shade = Color.lerp(
      tone,
      AppColors.ballShade,
      AppColors.ballShadeAmount,
    )!;

    // Body: the tone, light from the top left, darker to the bottom right.
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..isAntiAlias = true
        ..shader = ui.Gradient.radial(
          Offset(-0.35 * radius, -0.35 * radius),
          1.45 * radius,
          [tone, tone, shade],
          [0, 0.35, 1],
        ),
    );

    // Subtle inner rim.
    final rim = 0.06 * radius;
    canvas.drawCircle(
      Offset.zero,
      radius - rim / 2,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = rim
        ..color = AppColors.ballRim,
    );

    // Elliptical specular highlight, 30 % of the radius, top left.
    final transparent = AppColors.ballHighlight.withValues(alpha: 0);
    canvas
      ..save()
      ..translate(-0.38 * radius, -0.42 * radius)
      ..rotate(-math.pi / 5)
      ..scale(1, 0.62)
      ..drawCircle(
        Offset.zero,
        0.3 * radius,
        Paint()
          ..isAntiAlias = true
          ..shader = ui.Gradient.radial(
            Offset.zero,
            0.3 * radius,
            [AppColors.ballHighlight, AppColors.ballHighlight, transparent],
            [0, 0.45, 1],
          ),
      )
      ..restore();

    if (mood == BallMood.angry) _paintAngryFace(canvas, radius);
  }

  static void _paintAngryFace(Canvas canvas, double radius) {
    paintAngryBrows(canvas, radius, AppColors.ballInk);
    final ink = Paint()
      ..isAntiAlias = true
      ..color = AppColors.ballInk;
    for (final side in const [-1.0, 1.0]) {
      canvas.drawCircle(
        Offset(side * 0.3 * radius, -0.02 * radius),
        0.1 * radius,
        ink,
      );
    }
    // Frown: the top of a circle below the centre.
    canvas.drawArc(
      Rect.fromCircle(center: Offset(0, 0.62 * radius), radius: 0.3 * radius),
      -0.8 * math.pi,
      0.6 * math.pi,
      false,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.09 * radius
        ..color = AppColors.ballInk,
    );
  }

  @override
  String label(AppLocalizations l10n) => l10n.themeColorBalls;
}
