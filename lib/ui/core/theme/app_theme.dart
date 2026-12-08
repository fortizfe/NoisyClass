import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';

/// Light and dark [ThemeData] built from the tokens. The app follows the
/// system setting.
abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light, AppColors.light);

  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final textTheme = const TextTheme(
      headlineLarge: AppTypography.largeTitle,
      titleLarge: AppTypography.title3,
      titleMedium: AppTypography.headline,
      bodyLarge: AppTypography.body,
      bodyMedium: AppTypography.subheadline,
      bodySmall: AppTypography.footnote,
    ).apply(bodyColor: colors.labelPrimary, displayColor: colors.labelPrimary);

    return ThemeData(
      brightness: brightness,
      // Web bundles Roboto (no font requests to third parties); native
      // platforms keep their system font.
      fontFamily: kIsWeb ? 'Roboto' : null,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.accent,
        onPrimary: colors.onAccent,
        secondary: colors.accent,
        onSecondary: colors.onAccent,
        error: colors.over,
        onError: colors.onOver,
        surface: colors.canvas,
        onSurface: colors.labelPrimary,
      ),
      scaffoldBackgroundColor: colors.canvas,
      textTheme: textTheme,
      // Pressable gives the press feedback: no ripples.
      splashFactory: NoSplash.splashFactory,
      // HU-05: Material dialogs (Android, Windows, Linux) on the elevated
      // surface, never on the canvas (black on black in dark mode).
      dialogTheme: DialogThemeData(backgroundColor: colors.glassSolid),
      extensions: [colors],
    );
  }
}
