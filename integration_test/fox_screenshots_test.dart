import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/widgets/capsule_button.dart';
import 'package:noisyclass/ui/fox/view_models/fox_view_model.dart';
import 'package:noisyclass/ui/fox/widgets/fox_painter.dart';
import 'package:noisyclass/ui/fox/widgets/fox_view.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:provider/provider.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/fakes/pcm.dart';

/// Screenshots of the "Little fox" theme (HU-13) for the art review of the
/// PR: walking, a trick, sad and asleep, light/dark × compact/expanded.
/// Off unless asked for:
///
/// ```sh
/// flutter test integration_test/fox_screenshots_test.dart -d macos \
///   --dart-define=NOISYCLASS_SCREENSHOTS=true
/// ```
/// The PNGs go to the app's temporary directory (inside its sandbox
/// container on macOS); the test prints where.
const bool _enabled = bool.fromEnvironment('NOISYCLASS_SCREENSHOTS');

const Map<String, Size> _sizes = {
  'compact': Size(390, 844),
  'expanded': Size(1280, 800),
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final output = Directory(
    '${Directory.systemTemp.path}/noisyclass_screenshots',
  );

  Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(
      pixelRatio: tester.view.devicePixelRatio,
    );
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    output.createSync(recursive: true);
    File('${output.path}/fox_$name.png')
        .writeAsBytesSync(png!.buffer.asUint8List());
  }

  for (final MapEntry(key: layout, value: size) in _sizes.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('fox, $layout, ${brightness.name}', (tester) async {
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
            child: App(
              microphone: microphone,
              settings: SettingsRepository(
                initial: const AppSettings(sustainSeconds: 0.5),
              ),
              tilt: FakeTiltService(),
              sounds: FakeAlertSoundPlayer(),
            ),
          ),
        );
        await tester.pump();
        await tester.tap(find.byType(CapsuleButton));
        Future<void> frames(int count) async {
          for (var i = 0; i < count; i++) {
            await tester.pump(const Duration(milliseconds: 16));
          }
        }

        await frames(60);
        final fox = Provider.of<FoxViewModel>(
          tester.element(find.byType(MainScreen)),
          listen: false,
        );
        await capture(tester, key, '${layout}_${brightness.name}_walking');

        // Taps: each of the four tricks, caught about a third of the way.
        final area = tester.getTopLeft(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is FoxPainter,
          ),
        );
        final seen = <String>{};
        for (var i = 0; i < 20 && seen.length < 4; i++) {
          await tester.tapAt(area + fox.petRect.center);
          await frames(30);
          final trick = fox.trick?.name;
          if (trick != null && seen.add(trick)) {
            await capture(tester, key, '${layout}_${brightness.name}_$trick');
          }
          await frames(160);
        }

        // Too loud: the alert fires and the fox cries.
        for (var i = 0; i < 40 && fox.activity != PetActivity.sad; i++) {
          microphone.emit(loudPcm(rms: 0.3));
          await tester.pump(const Duration(milliseconds: 100));
        }
        for (var i = 0; i < 25; i++) {
          if (i % 6 == 0) microphone.emit(loudPcm(rms: 0.3));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await capture(tester, key, '${layout}_${brightness.name}_sad');

        // Quiet, then the microphone off: asleep.
        for (var i = 0; i < 20; i++) {
          microphone.emit(silentPcm());
          await tester.pump(const Duration(milliseconds: 100));
        }
        final l10n = AppLocalizations.of(tester.element(find.byType(FoxView)));
        await tester.tap(find.bySemanticsLabel(l10n.micTurnOff));
        await frames(90);
        await capture(tester, key, '${layout}_${brightness.name}_asleep');

        // The person running it needs the folder.
        // ignore: avoid_print
        print('Fox screenshots in ${output.path}');
        await tester.pumpWidget(const SizedBox());
      }, skip: !_enabled);
    }
  }
}
