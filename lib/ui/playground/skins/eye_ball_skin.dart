import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/physics/ball_physics_profile.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/ball_art_colors.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';

/// Theme "Eyes" (HU-08, design.md §5): white eyeballs with a grey edge and
/// irises in six colours. The eye looks to one side, so its gaze turns as
/// the ball rolls. Angry: an oblique upper eyelid covers 35 % of the eye
/// (its frown) and the pupil shrinks. Same art in light and dark.
class EyeBallSkin extends BallSkin {
  const new();

  /// Where the eye looks (× radius, to the right of the centre).
  static const double _gaze = 0.22;
  static const double _iris = 0.45;
  static const double _pupil = 0.2;
  static const double _angryPupil = 0.13;

  /// The eyelid's edge goes from (−1, [_lidLeft]) to (1, [_lidRight])
  /// radii: on average 0.3 above the centre, 35 % of the eye.
  static const double _lidLeft = -0.45;
  static const double _lidRight = -0.15;

  @override
  BallThemeId get id => BallThemeId.eyes;

  @override
  BallPhysicsProfile get profile =>
      const BallPhysicsProfile(sizeFactor: 1.1, rolls: true);

  @override
  int get variantCount => BallArtColors.irisTones.length;

  @override
  void paintSprite(
    Canvas canvas,
    double radius,
    int variant,
    BallMood mood,
    Brightness brightness,
  ) {
    final tone = BallArtColors.irisTones[variant % variantCount];
    final centre = Offset(_gaze * radius, 0);
    final angry = mood == BallMood.angry;
    final edge = 0.06 * radius;
    canvas
      ..drawCircle(Offset.zero, radius, _fill(BallArtColors.sclera))
      ..drawCircle(centre, _iris * radius, _fill(tone))
      ..drawCircle(
        centre,
        (_iris - 0.03) * radius,
        _stroke(
          Color.lerp(
            tone,
            BallArtColors.irisShade,
            BallArtColors.irisShadeAmount,
          )!,
          edge,
        ),
      )
      ..drawCircle(
        centre,
        (angry ? _angryPupil : _pupil) * radius,
        _fill(BallArtColors.pupil),
      )
      ..drawCircle(
        centre + Offset(-0.1 * radius, -0.1 * radius),
        0.08 * radius,
        _fill(BallArtColors.eyeHighlight),
      );

    if (angry) {
      final lidEdgeLeft = Offset(-radius, _lidLeft * radius);
      final lidEdgeRight = Offset(radius, _lidRight * radius);
      final lid = Path()
        ..moveTo(lidEdgeLeft.dx, lidEdgeLeft.dy)
        ..lineTo(lidEdgeRight.dx, lidEdgeRight.dy)
        ..lineTo(radius, -radius)
        ..lineTo(-radius, -radius)
        ..close();
      canvas
        ..save()
        ..clipPath(
          Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: radius)),
        )
        ..drawPath(lid, _fill(BallArtColors.eyelid))
        ..drawLine(
          lidEdgeLeft,
          lidEdgeRight,
          _stroke(AppColors.ballInk, edge)..strokeCap = StrokeCap.round,
        )
        ..restore();
    }
    canvas.drawCircle(
      Offset.zero,
      radius - edge / 2,
      _stroke(BallArtColors.scleraEdge, edge),
    );
  }

  static Paint _fill(Color color) => Paint()
    ..isAntiAlias = true
    ..color = color;

  static Paint _stroke(Color color, double width) => Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color;

  @override
  String label(AppLocalizations l10n) => l10n.themeEyes;
}
