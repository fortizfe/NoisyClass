import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Text styles of design.md §2.3 (Apple text styles). Font weights live here
/// as tokens so a pending decision changes one line.
abstract final class AppTypography {
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  /// Alert message (HU-03): w800, confirmed by the user (design.md §2.3).
  static const FontWeight alert = FontWeight.w800;

  /// Big numbers already count as large text: they scale up to 130 % only,
  /// so they never leave their box (design.md §2.3).
  static const double numberMaxTextScale = 1.3;

  /// Large titles (the settings panel's) are large text too: up to 130 %,
  /// so the controls under them keep the room.
  static const double titleMaxTextScale = 1.3;

  /// The alert message is large text too: same limit (design.md §2.3).
  static const double alertMaxTextScale = numberMaxTextScale;

  static const TextStyle largeTitle = TextStyle(
    fontSize: 34,
    height: 41 / 34,
    fontWeight: bold,
    letterSpacing: -0.4,
  );

  static const TextStyle title3 = TextStyle(
    fontSize: 20,
    height: 25 / 20,
    fontWeight: semibold,
    letterSpacing: -0.2,
  );

  static const TextStyle headline = TextStyle(
    fontSize: 17,
    height: 22 / 17,
    fontWeight: semibold,
    letterSpacing: -0.2,
  );

  static const TextStyle body = TextStyle(
    fontSize: 17,
    height: 22 / 17,
    fontWeight: regular,
    letterSpacing: 0,
  );

  static const TextStyle subheadline = TextStyle(
    fontSize: 15,
    height: 20 / 15,
    fontWeight: regular,
    letterSpacing: 0,
  );

  static const TextStyle footnote = TextStyle(
    fontSize: 13,
    height: 18 / 13,
    fontWeight: regular,
    letterSpacing: 0.1,
  );

  static const TextStyle meterValueCompact = TextStyle(
    fontSize: 56,
    height: 1,
    fontWeight: bold,
    letterSpacing: -1.2,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// Alert message (HU-03), phone: 44/48, w800.
  static const TextStyle alertCompact = TextStyle(
    fontSize: 44,
    height: 48 / 44,
    fontWeight: alert,
    letterSpacing: -0.8,
  );

  /// Alert message on a board or desktop: 7 % of the window width, between
  /// 72 and 160, readable from the back of the classroom.
  static TextStyle alertExpanded(double windowWidth) => alertCompact.copyWith(
    fontSize: (windowWidth * 0.07).clamp(72.0, 160.0),
    height: 1.05,
    letterSpacing: -2,
  );

  /// Readable from the back of the classroom: 7 % of the window height,
  /// between 56 and 96 (plan 007 HU-02).
  static TextStyle meterValueExpanded(double windowHeight) =>
      meterValueCompact.copyWith(
        fontSize: (windowHeight * 0.07).clamp(56.0, 96.0),
        letterSpacing: -2.5,
      );

  // HU-05: the session's alert counter, with figures that do not jump.

  /// Number of alerts in the compact control bar: headline.
  static final TextStyle counterCompact = headline.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// Number of a counter's pill in the expanded meter strip (plan 007
  /// HU-02): 24/28, w700.
  static const TextStyle counterExpanded = TextStyle(
    fontSize: 24,
    height: 28 / 24,
    fontWeight: bold,
    letterSpacing: -0.2,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// "Threshold 60" in the threshold pill (plan 007 HU-01): subheadline
  /// w600, with figures that do not change the pill's width while dragging.
  static final TextStyle thresholdPill = subheadline.copyWith(
    fontWeight: semibold,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  // HU-08

  /// Numerals of the theme "Numbers" (design.md §5): w800 at [fontSize],
  /// in the font of the rest of the app (the platform's own; Roboto, which
  /// is bundled, on the web). Slightly tight so "10" stays compact.
  static TextStyle ballNumeral({
    required double fontSize,
    required Color color,
  }) {
    final platform = kIsWeb
        ? null
        : Typography.material2021(platform: defaultTargetPlatform)
              .white
              .displayLarge;
    return TextStyle(
      fontFamily: kIsWeb ? 'Roboto' : platform?.fontFamily,
      fontFamilyFallback: platform?.fontFamilyFallback,
      fontSize: fontSize,
      height: 1,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.04 * fontSize,
      color: color,
    );
  }
}
