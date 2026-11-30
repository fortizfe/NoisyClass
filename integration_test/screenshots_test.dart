import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/ui/core/widgets/capsule_button.dart';

import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/pcm.dart';

/// Screenshots of the main screen with the balls (light/dark ×
/// compact/expanded, resting and bouncing) for the art review of the PR.
/// Off unless asked for:
///
/// ```sh
/// NOISYCLASS_REPORT_DIR=build/screenshots flutter drive -d macos \
///   --driver=test_driver/integration_test.dart \
///   --target=integration_test/screenshots_test.dart \
///   --dart-define=NOISYCLASS_SCREENSHOTS=true
/// ```
const bool _enabled = bool.fromEnvironment('NOISYCLASS_SCREENSHOTS');

const Map<String, Size> _sizes = {
  'compact': Size(390, 844),
  'expanded': Size(1280, 800),
};

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final screenshots = <String, String>{};

  Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(
      pixelRatio: tester.view.devicePixelRatio,
    );
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    screenshots[name] = base64Encode(png!.buffer.asUint8List());
  }

  for (final MapEntry(key: layout, value: size) in _sizes.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('main screen, $layout, ${brightness.name}', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.view.physicalSize = size * tester.view.devicePixelRatio;
        addTearDown(() {
          tester.platformDispatcher.clearPlatformBrightnessTestValue();
          tester.view.resetPhysicalSize();
        });
        final microphone = FakeMicrophoneService();
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: App(microphone: microphone, settings: SettingsRepository()),
          ),
        );
        await tester.pump();
        await tester.tap(find.byType(CapsuleButton));
        // The balls fall from where they appear and come to rest.
        for (var i = 0; i < 400; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await capture(tester, key, '${layout}_${brightness.name}_rest');

        // Someone talks loudly: the balls jump.
        for (var i = 0; i < 40; i++) {
          if (i % 6 == 0) microphone.emit(loudPcm(rms: 0.12));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await capture(tester, key, '${layout}_${brightness.name}_bouncing');

        await tester.pumpWidget(const SizedBox());
      }, skip: !_enabled);
    }
  }

  tearDownAll(() {
    if (_enabled) binding.reportData = {'screenshots': screenshots};
  });
}
