import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/flash_meter.dart';
import '../../helpers/pump_app.dart';

/// WCAG 2.3.1 (HU-03 T03.7): the whole main screen, 2.5 s from the alert
/// (message springs in, balls jump, angry look, 12 Hz shake, message
/// leaves; with reduced motion, fades and the angry look only) never
/// flashes more than 3 times per second. The test font draws
/// solid glyphs: a worse case than real text.
void main() {
  for (final reduced in [false, true]) {
    for (final size in [compactSize, expandedSize]) {
      for (final brightness in Brightness.values) {
        final motion = reduced ? 'reduced motion' : 'full motion';
        testWidgets(
          'alert, $motion, $size, ${brightness.name}: ≤ 3 flashes/s',
          (tester) async {
            final microphone = FakeMicrophoneService();
            final clock = FakeClock();
            final settings = SettingsRepository();
            final listening = listeningViewModel(microphone);
            final playground = playgroundViewModel(
              listening,
              settings: settings,
            );
            final alert = alertViewModel(
              listening,
              playground,
              settings,
              clock: clock.call,
            );
            addTearDown(() {
              alert.dispose();
              playground.dispose();
              listening.dispose();
            });
            await listening.start();
            final key = GlobalKey();
            await pumpApp(
              tester,
              RepaintBoundary(key: key, child: const MainScreen()),
              listening: listening,
              playground: playground,
              alert: alert,
              size: size,
              brightness: brightness,
              disableAnimations: reduced,
            );
            // The balls fall and rest; then 2 s over the threshold.
            for (var i = 0; i < 400; i++) {
              await tester.pump(const Duration(milliseconds: 16));
            }
            microphone.emit(loudPcm(rms: 0.3));
            await tester.pump();
            clock.advance(2.1);
            microphone.emit(loudPcm(rms: 0.3));
            await tester.pump();
            expect(alert.alertSerial, 1);

            final boundary =
                key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final meter = FlashMeter(
              boundary.size.width.toInt(),
              boundary.size.height.toInt(),
            );
            for (var frame = 0; frame < 150; frame++) {
              await tester.pump(const Duration(milliseconds: 16));
              final rgba = await tester.runAsync(() async {
                final image = await boundary.toImage();
                final bytes = await image.toByteData();
                image.dispose();
                return bytes!;
              });
              meter.add(rgba!);
            }
            final flashes = meter.maxFlashesPerSecond();
            printOnFailure(
              '$motion $size ${brightness.name}: $flashes flashes/s',
            );
            expect(flashes, lessThanOrEqualTo(3));
            await tester.pumpWidget(const SizedBox());
          },
        );
      }
    }
  }
}
