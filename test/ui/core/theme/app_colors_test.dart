import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_theme.dart';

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
}
