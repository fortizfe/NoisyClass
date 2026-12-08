import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/physics/ball_physics_profile.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/ball_art_colors.dart';
import 'package:noisyclass/ui/playground/skins/angry_brows.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/face_pens.dart';

/// Theme "Faces" (HU-08, design.md §5): flat discs in six tones with six
/// expressions (smiling, laughing, winking, surprised, tongue out,
/// sleeping), drawn with an ink line of 8 % of the radius. They roll.
/// Angry: every face frowns, with red cheeks. Same art in light and dark.
class FaceBallSkin extends BallSkin {
  const new();

  static const int _expressions = 6;

  @override
  BallThemeId get id => BallThemeId.faces;

  @override
  BallPhysicsProfile get profile =>
      const BallPhysicsProfile(sizeFactor: 1.15, rolls: true);

  /// Variant `v`: tone `v ~/ 6`, expression `v % 6`.
  @override
  int get variantCount => BallArtColors.faceTones.length * _expressions;

  /// Smiling yellow, laughing pink, winking cyan.
  @override
  List<int> get previewVariants => const [0, 13, 26];

  @override
  void paintSprite(
    Canvas canvas,
    double radius,
    int variant,
    BallMood mood,
    Brightness brightness,
  ) {
    final v = variant % variantCount;
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..isAntiAlias = true
        ..color = BallArtColors.faceTones[v ~/ _expressions],
    );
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

    final face = FacePens(radius);
    if (mood == BallMood.angry) {
      _angry(canvas, face);
      return;
    }
    switch (v % _expressions) {
      case 0:
        _smiling(canvas, face);
      case 1:
        _laughing(canvas, face);
      case 2:
        _winking(canvas, face);
      case 3:
        _surprised(canvas, face);
      case 4:
        _tongueOut(canvas, face);
      default:
        _sleeping(canvas, face);
    }
  }

  static void _dotEyes(Canvas canvas, FacePens f, {double size = 0.1}) {
    for (final side in const [-1.0, 1.0]) {
      canvas.drawCircle(f.at(side * 0.3, -0.12), size * f.r, f.fill);
    }
  }

  /// A closed eye: ∩ when happy, ∪ when asleep.
  static void _closedEye(
    Canvas canvas,
    FacePens f,
    double x, {
    bool up = true,
  }) {
    canvas.drawArc(
      Rect.fromCircle(center: f.at(x, up ? -0.06 : -0.16), radius: 0.12 * f.r),
      up ? math.pi : 0.1 * math.pi,
      up ? math.pi : 0.8 * math.pi,
      false,
      f.line,
    );
  }

  static void _smiling(Canvas canvas, FacePens f) {
    _dotEyes(canvas, f);
    canvas.drawArc(
      Rect.fromCircle(center: f.at(0, 0.02), radius: 0.45 * f.r),
      0.2 * math.pi,
      0.6 * math.pi,
      false,
      f.line,
    );
  }

  static void _laughing(Canvas canvas, FacePens f) {
    _closedEye(canvas, f, -0.3);
    _closedEye(canvas, f, 0.3);
    // Wide open mouth: a half disc, with the tongue at its bottom.
    final mouth = Path()
      ..moveTo(-0.42 * f.r, 0.12 * f.r)
      ..arcTo(
        Rect.fromCircle(center: f.at(0, 0.12), radius: 0.42 * f.r),
        0,
        math.pi,
        false,
      )
      ..close();
    canvas
      ..drawPath(mouth, f.fill)
      ..save()
      ..clipPath(mouth)
      ..drawCircle(f.at(0, 0.56), 0.22 * f.r, f.tongue)
      ..restore();
  }

  static void _winking(Canvas canvas, FacePens f) {
    canvas.drawCircle(f.at(-0.3, -0.12), 0.1 * f.r, f.fill);
    _closedEye(canvas, f, 0.3);
    canvas.drawArc(
      Rect.fromCircle(center: f.at(0.04, 0), radius: 0.42 * f.r),
      0.18 * math.pi,
      0.55 * math.pi,
      false,
      f.line,
    );
  }

  static void _surprised(Canvas canvas, FacePens f) {
    for (final side in const [-1.0, 1.0]) {
      canvas.drawCircle(f.at(side * 0.3, -0.15), 0.13 * f.r, f.fill);
    }
    canvas.drawCircle(f.at(0, 0.38), 0.14 * f.r, f.line);
  }

  static void _tongueOut(Canvas canvas, FacePens f) {
    _dotEyes(canvas, f);
    // The tongue hangs from the middle of the mouth.
    final tongue = Path()
      ..moveTo(-0.14 * f.r, 0.36 * f.r)
      ..lineTo(-0.14 * f.r, 0.5 * f.r)
      ..arcTo(
        Rect.fromCircle(center: f.at(0, 0.5), radius: 0.14 * f.r),
        math.pi,
        -math.pi,
        false,
      )
      ..lineTo(0.14 * f.r, 0.36 * f.r);
    canvas
      ..drawPath(tongue, f.tongue)
      ..drawPath(tongue, f.thinLine)
      ..drawLine(f.at(0, 0.4), f.at(0, 0.52), f.thinLine)
      ..drawArc(
        Rect.fromCircle(center: f.at(0, -0.05), radius: 0.42 * f.r),
        0.3 * math.pi,
        0.4 * math.pi,
        false,
        f.line,
      );
  }

  static void _sleeping(Canvas canvas, FacePens f) {
    _closedEye(canvas, f, -0.3, up: false);
    _closedEye(canvas, f, 0.3, up: false);
    canvas
      ..drawCircle(f.at(0, 0.4), 0.07 * f.r, f.line)
      // A small "z" over the right eye.
      ..drawPath(
        Path()
          ..moveTo(0.4 * f.r, -0.66 * f.r)
          ..lineTo(0.58 * f.r, -0.66 * f.r)
          ..lineTo(0.4 * f.r, -0.48 * f.r)
          ..lineTo(0.58 * f.r, -0.48 * f.r),
        f.thinLine,
      );
  }

  static void _angry(Canvas canvas, FacePens f) {
    final cheek = Paint()
      ..isAntiAlias = true
      ..color = BallArtColors.faceCheek;
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..drawCircle(f.at(side * 0.55, 0.22), 0.16 * f.r, cheek)
        ..drawCircle(f.at(side * 0.3, -0.04), 0.1 * f.r, f.fill);
    }
    paintAngryBrows(canvas, f.r, AppColors.ballInk);
    canvas.drawArc(
      Rect.fromCircle(center: f.at(0, 0.62), radius: 0.3 * f.r),
      -0.8 * math.pi,
      0.6 * math.pi,
      false,
      f.line,
    );
  }

  @override
  String label(AppLocalizations l10n) => l10n.themeFaces;
}
