import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/physics/ball_physics_profile.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/theme/ball_art_colors.dart';
import 'package:noisyclass/ui/playground/skins/angry_brows.dart';
import 'package:noisyclass/ui/playground/skins/ball_mood.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';

/// Theme "Numbers" (HU-08, design.md §5): flat discs in the 10 tones of the
/// ball palette with the numerals 1 to 10 in w800, in the ink that reads
/// best on each (≥ 4.5:1), and a faint inner ring. They never turn: the
/// number is always upright. Angry: frowning brows over a slightly smaller
/// numeral. Same art in light and dark.
class NumberBallSkin extends BallSkin {
  const new();

  /// Numeral size, × radius (design.md §5), and the smaller one when angry.
  static const double _numeralSize = 1.05;
  static const double _angryNumeralSize = 0.92;

  /// How far (× radius) the angry numeral moves down and the brows up.
  static const double _angryNumeralDrop = 0.1;
  static const double _angryBrowsLift = 0.24;

  /// Widest numeral (× radius): "10" shrinks if a font draws it wider.
  static const double _maxNumeralWidth = 1.3;

  /// Height of the digits (× font size), to centre them on the ball.
  static const double _digitHeight = 0.72;

  @override
  BallThemeId get id => BallThemeId.numbers;

  @override
  BallPhysicsProfile get profile => const BallPhysicsProfile(sizeFactor: 1.15);

  @override
  int get variantCount => AppColors.ballPalette.length;

  /// The numeral of [variant]: "1" to "10".
  String numeralOf(int variant) => '${variant % variantCount + 1}';

  /// The ink of [variant]'s numeral: dark or white, whichever contrasts
  /// more with its ball (design.md §2.2: ≥ 4.5:1 on all ten).
  Color inkOf(int variant) {
    final ball = AppColors.ballPalette[variant % variantCount]
        .computeLuminance();
    final onDark =
        (BallArtColors.numeralLightInk.computeLuminance() + 0.05) /
        (ball + 0.05);
    final onLight =
        (ball + 0.05) /
        (BallArtColors.numeralDarkInk.computeLuminance() + 0.05);
    return onDark > onLight
        ? BallArtColors.numeralLightInk
        : BallArtColors.numeralDarkInk;
  }

  @override
  void paintSprite(
    Canvas canvas,
    double radius,
    int variant,
    BallMood mood,
    Brightness brightness,
  ) {
    final ink = inkOf(variant);
    canvas
      ..drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..isAntiAlias = true
          ..color = AppColors.ballPalette[variant % variantCount],
      )
      ..drawCircle(
        Offset.zero,
        0.86 * radius,
        Paint()
          ..isAntiAlias = true
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.06 * radius
          ..color = ink.withValues(alpha: BallArtColors.numberRingOpacity),
      );

    final angry = mood == BallMood.angry;
    _paintNumeral(
      canvas,
      numeralOf(variant),
      fontSize: (angry ? _angryNumeralSize : _numeralSize) * radius,
      centreY: angry ? _angryNumeralDrop * radius : 0,
      maxWidth: _maxNumeralWidth * radius,
      ink: ink,
    );
    if (angry) {
      canvas
        ..save()
        ..translate(0, -_angryBrowsLift * radius);
      paintAngryBrows(canvas, radius, ink);
      canvas.restore();
    }
  }

  static void _paintNumeral(
    Canvas canvas,
    String numeral, {
    required double fontSize,
    required double centreY,
    required double maxWidth,
    required Color ink,
  }) {
    final text = TextPainter(
      text: TextSpan(
        text: numeral,
        style: AppTypography.ballNumeral(fontSize: fontSize, color: ink),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final scale = math.min(1, maxWidth / text.width).toDouble();
    final baseline = text.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    canvas
      ..save()
      ..translate(0, centreY)
      ..scale(scale);
    // Centred on the digits (baseline − half their height), not on the
    // line box, which also holds room for descenders.
    text.paint(
      canvas,
      Offset(-text.width / 2, -baseline + _digitHeight * fontSize / 2),
    );
    canvas.restore();
    text.dispose();
  }

  @override
  String label(AppLocalizations l10n) => l10n.themeNumbers;
}
