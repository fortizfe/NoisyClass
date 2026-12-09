import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_theme.dart';

import '../../../helpers/contrast.dart';

void main() {
  test('both themes carry their colour roles', () {
    expect(AppTheme.light().extension<AppColors>(), AppColors.light);
    expect(AppTheme.dark().extension<AppColors>(), AppColors.dark);
  });

  test('lerp goes from light to dark (system theme change)', () {
    const light = AppColors.light;
    const dark = AppColors.dark;
    expect(light.lerp(dark, 0).canvas, light.canvas);
    expect(light.lerp(dark, 1).accent, dark.accent);
    expect(light.lerp(null, 0.5), same(light));
    expect(light.copyWith(), same(light));
  });

  test('the focus ring uses the accent', () {
    expect(AppColors.light.focusRing, AppColors.light.accent);
  });

  group('destructive text on glass', () {
    double ratio(Color a, Color b) {
      final (x, y) = (a.computeLuminance(), b.computeLuminance());
      return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
    }

    for (final (name, colors) in [
      ('light', AppColors.light),
      ('dark', AppColors.dark),
    ]) {
      test('$name: 4.5:1 over the glass whatever is behind it (black or '
          'white, the extremes of any ball)', () {
        // Black and white bound every background while the glass is about
        // 60 % opaque or more: the text then lies outside the whole range.
        for (final behind in const [Color(0xFF000000), Color(0xFFFFFFFF)]) {
          final background = Color.alphaBlend(colors.glass, behind);
          expect(
            ratio(colors.destructiveOnGlass, background),
            greaterThanOrEqualTo(4.5),
            reason: '$behind',
          );
        }
      });
    }

    test('lerp reaches the dark destructive red', () {
      expect(
        AppColors.light.lerp(AppColors.dark, 1).destructiveOnGlass,
        AppColors.dark.destructiveOnGlass,
      );
    });
  });

  // Plan 005: the star and its progress ring are graphics (WCAG 1.4.11).
  group('star on glass', () {
    for (final (name, colors) in [
      ('light', AppColors.light),
      ('dark', AppColors.dark),
    ]) {
      test('$name: 3:1 over the glass whatever is behind it', () {
        for (final behind in const [Color(0xFF000000), Color(0xFFFFFFFF)]) {
          final background = Color.alphaBlend(colors.glass, behind);
          expect(
            contrast(colors.star, background),
            greaterThanOrEqualTo(3),
            reason: '$behind',
          );
        }
      });
    }

    test('lerp reaches the dark star', () {
      expect(AppColors.light.lerp(AppColors.dark, 1).star, AppColors.dark.star);
    });
  });
}
