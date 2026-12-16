import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/pet/widgets/snowfall.dart';

import '../../helpers/flash_meter.dart';

/// The falling snow of the fawn's snowy forest (plan 019, HU-02): a few
/// big flakes, placed by the sky's `snowShift` alone, so the same instant
/// always looks the same and one fall loops without a jump.
void main() {
  const snowfall = Snowfall();
  const sizes = [Size(800, 450), Size(390, 700), Size(2400, 450)];
  const snow = Color(0xFFB4BEDF);
  const sky = Color(0xFF18214A);

  Future<ByteData> render(Size size, double shift) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawRect(Offset.zero & size, Paint()..color = sky);
    snowfall.paint(canvas, size, snow, shift);
    final image = await recorder.endRecording().toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
    final bytes = (await image.toByteData())!;
    image.dispose();
    return bytes;
  }

  Color pixel(ByteData bytes, Size size, Offset at) {
    final i = (at.dy.round() * size.width.toInt() + at.dx.round()) * 4;
    return Color.fromARGB(
      bytes.getUint8(i + 3),
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }

  test('a few big flakes, the same ones in every shape of area', () {
    for (final size in sizes) {
      final flakes = snowfall.flakes(size, 0);
      expect(flakes, hasLength(10), reason: '$size');
      final unit = (size.shortestSide) / 400;
      for (final (_, radius) in flakes) {
        expect(radius / unit, inInclusiveRange(7, 11), reason: '$size');
      }
    }
  });

  test('each flake is painted in the snow colour where it is', () async {
    for (final size in sizes) {
      final bytes = await render(size, 0.3);
      for (final (centre, _) in snowfall.flakes(size, 0.3)) {
        if (!(Offset.zero & size).contains(centre)) continue;
        expect(pixel(bytes, size, centre), snow, reason: '$size $centre');
      }
    }
  });

  test('time moves them down; one fall later they are back where they '
      'were: the loop has no jump', () {
    for (final size in sizes) {
      final start = snowfall.flakes(size, 0);
      final later = snowfall.flakes(size, 0.02);
      for (var i = 0; i < start.length; i++) {
        expect(later[i].$1.dy, greaterThan(start[i].$1.dy), reason: '$i');
      }
      final again = snowfall.flakes(size, 1);
      for (var i = 0; i < start.length; i++) {
        expect(again[i].$1.dx, closeTo(start[i].$1.dx, 1e-6));
        expect(again[i].$1.dy, closeTo(start[i].$1.dy, 1e-6));
      }
    }
  });

  test('a flake leaves the area whole at the bottom and comes back whole '
      'at the top: it never pops in or out in sight', () {
    const size = Size(800, 450);
    for (var step = 0; step < 2000; step++) {
      final before = snowfall.flakes(size, step / 2000);
      final after = snowfall.flakes(size, (step + 1) / 2000);
      for (var i = 0; i < before.length; i++) {
        final (from, radius) = before[i];
        final (to, _) = after[i];
        if (to.dy >= from.dy) continue;
        // It wrapped round: out of sight on both sides of the jump.
        expect(from.dy - radius, greaterThanOrEqualTo(size.height - 1));
        expect(to.dy + radius, lessThanOrEqualTo(1));
      }
    }
  });

  test('never cut by the sides of the area, however it sways', () {
    for (final size in [...sizes, const Size(360, 640)]) {
      for (var step = 0; step <= 100; step++) {
        for (final (centre, radius) in snowfall.flakes(size, step / 100)) {
          expect(centre.dx - radius, greaterThanOrEqualTo(0));
          expect(centre.dx + radius, lessThanOrEqualTo(size.width));
        }
      }
    }
  });

  test('3 s of snow at 60 fps over the night sky: no more than 3 flashes '
      'a second (WCAG 2.3.1)', () async {
    const size = Size(800, 450);
    final meter = FlashMeter(size.width.toInt(), size.height.toInt());
    for (var frame = 0; frame < 180; frame++) {
      meter.add(await render(size, frame / 60 / MotionTokens.snowFallSeconds));
    }
    expect(meter.maxFlashesPerSecond(), lessThanOrEqualTo(3));
  });
}
