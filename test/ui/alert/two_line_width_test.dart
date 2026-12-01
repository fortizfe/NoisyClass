import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/alert/widgets/two_line_width.dart';

void main() {
  // The test font draws every glyph 1 em wide: 10 px at size 10.
  const style = TextStyle(fontSize: 10, fontFamily: 'FlutterTest');

  double width(String message, double maxWidth, {double scale = 1}) =>
      twoLineWidth(
        message,
        style,
        maxWidth: maxWidth,
        textScaler: TextScaler.linear(scale),
        textDirection: TextDirection.ltr,
      );

  testWidgets('fits as it is: the width offered', (tester) async {
    expect(width('Shhh!', 300), 300);
    expect(width('Too noisy!', 60), 60, reason: '"Too" / "noisy!"');
  });

  testWidgets('a word wider than the line is never split', (tester) async {
    expect(width('Demasiado', 50), 90);
  });

  testWidgets('three lines at the width offered: the best 2-line break', (
    tester,
  ) async {
    // "Quiet," / "please!" at 70 → 70; at 40 it would take 3+ lines.
    expect(width('Quiet, please!', 40), 70);
    // "¡Bajad" (60) / "la voz!" (70) beats "¡Bajad la" (90) / "voz!" (40).
    expect(width('¡Bajad la voz!', 30), 70);
  });

  testWidgets('follows the text scale', (tester) async {
    expect(width('Demasiado', 50, scale: 2), 180);
  });
}
