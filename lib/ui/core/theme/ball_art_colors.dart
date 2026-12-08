import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';

/// Colours of the art of the HU-08 themes (design.md §5): faces, numbers
/// and eyes. Decorative: the balls carry no information, except the
/// numerals, whose ink is chosen for ≥ 4.5:1 (design.md §2.2).
abstract final class BallArtColors {
  /// Faces: flat discs in six system tones (yellow, orange, pink, green,
  /// cyan, purple). The first five are those of `AppColors.ballPalette`;
  /// the purple is the lighter system purple, so the ink of the face reads
  /// better on it (user decision 2026-12-01; faces only).
  static final List<Color> faceTones = [
    AppColors.ballPalette[2],
    AppColors.ballPalette[1],
    AppColors.ballPalette[9],
    AppColors.ballPalette[3],
    AppColors.ballPalette[5],
    const Color(0xFFAF52DE),
  ];

  /// Angry faces blush: red at 25 %.
  static const Color faceCheek = Color(0x40FF3B30);

  /// The tongue of the "tongue out" and "laughing" faces.
  static const Color faceTongue = Color(0xFFFF6482);

  /// Numerals on light balls (`AppColors.ballInk`)…
  static const Color numeralDarkInk = AppColors.ballInk;

  /// …and on dark ones: whichever gives the higher contrast.
  static const Color numeralLightInk = Color(0xFFFFFFFF);

  /// Inner ring of the numbers: their ink at 15 %.
  static const double numberRingOpacity = 0.15;

  /// Eyes: white sclera with a light grey edge…
  static const Color sclera = Color(0xFFFFFFFF);
  static const Color scleraEdge = Color(0xFFD1D1D6);

  /// …irises in six colours: blue, green, hazel, brown, grey, violet…
  static const List<Color> irisTones = [
    Color(0xFF2F7DD1),
    Color(0xFF3D9A5B),
    Color(0xFFA67C2E),
    Color(0xFF8E5B3A),
    Color(0xFF7A8794),
    Color(0xFF8A5CC2),
  ];

  /// …darker towards their edge by this share of black…
  static const Color irisShade = Color(0xFF000000);
  static const double irisShadeAmount = 0.35;

  /// …a black pupil and a catch light.
  static const Color pupil = Color(0xFF000000);
  static const Color eyeHighlight = Color(0xD9FFFFFF);

  /// Angry eyes: an oblique upper eyelid.
  static const Color eyelid = Color(0xFF3A3A3C);
}
