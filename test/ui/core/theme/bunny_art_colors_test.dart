import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/ui/core/theme/bunny_art_colors.dart';
import 'package:noisyclass/ui/core/theme/fox_landscape_colors.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';

void main() {
  double ratio(Color a, Color b) {
    final (x, y) = (a.computeLuminance(), b.computeLuminance());
    return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
  }

  test('the silhouette reads 3:1 on every colour of the landscape it rests '
      'on: day, the sleep night of the light theme and the night (the '
      'outline by day, the fur by night; the fades in between are short)', () {
    for (final t in [0.0, FoxLandscapeColors.sleepNight, 1.0]) {
      final palette = LandscapePalette.lerp(
        FoxLandscapeColors.day,
        FoxLandscapeColors.night,
        t,
      );
      for (final (name, colour) in [
        ('sky top', palette.skyTop),
        ('sky bottom', palette.skyBottom),
        ('far hills', palette.far),
        ('snow', palette.snow),
        ('mid hills', palette.mid),
        ('meadow', palette.meadow),
        ('cloud', palette.cloud),
      ]) {
        final best = [
          ratio(BunnyArtColors.outline, colour),
          ratio(BunnyArtColors.fur, colour),
        ].reduce((a, b) => a > b ? a : b);
        expect(best, greaterThanOrEqualTo(3), reason: '$name at $t');
      }
    }
  });
}
