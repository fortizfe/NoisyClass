import 'dart:io';

import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_view_model.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_painter.dart';
import 'package:noisyclass/ui/core/widgets/capsule_button.dart';
import 'package:noisyclass/ui/fox/view_models/fox_view_model.dart';
import 'package:noisyclass/ui/fox/widgets/fox_painter.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';
import 'package:provider/provider.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/fakes/pcm.dart';
import 'frame_percentiles.dart';

/// Frame timing of a pet theme (60 fps in profile mode: the fox, HU-13;
/// the bunny, plan 003) through all it does: walking with tricks, the
/// alert with the pet crying, and back to walking. Off unless asked for:
///
/// ```sh
/// NOISYCLASS_REPORT_DIR=build/perf flutter drive --profile -d macos \
///   --driver=test_driver/integration_test.dart \
///   --target=integration_test/pet_performance_test.dart \
///   --dart-define=NOISYCLASS_PERF=true --dart-define=NOISYCLASS_PET=bunny
/// ```
/// `NOISYCLASS_PET` is `fox` (the default) or `bunny`. The app is laid out
/// at 1440×900 logical px (a classroom board), scaled into the window; the
/// report goes to `report.json` in that directory.
const bool _enabled = bool.fromEnvironment('NOISYCLASS_PERF');
const String _pet = String.fromEnvironment(
  'NOISYCLASS_PET',
  defaultValue: 'fox',
);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the $_pet walking, doing tricks, crying: frame times', (
    tester,
  ) async {
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
    // Tells the host which window it is.
    // ignore: avoid_print
    print('NOISYCLASS_PID=$pid');
    tester.view.physicalSize =
        const Size(1440, 900) * tester.view.devicePixelRatio;
    addTearDown(tester.view.reset);
    final microphone = FakeMicrophoneService();
    await tester.pumpWidget(
      App(
        tilt: FakeTiltService(),
        sounds: FakeAlertSoundPlayer(),
        microphone: microphone,
        settings: SettingsRepository(
          initial: AppSettings(
            sustainSeconds: 0.5,
            themeId: BallThemeId.values.byName(_pet),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byType(CapsuleButton));
    await tester.pump(const Duration(milliseconds: 500));
    final screen = tester.element(find.byType(MainScreen));
    final pet = _pet == 'bunny'
        ? Provider.of<BunnyViewModel>(screen, listen: false)
        : Provider.of<FoxViewModel>(screen, listen: false)
              as PetViewModel<Object>;
    final area = tester.getTopLeft(
      find.byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            (w.painter is FoxPainter || w.painter is BunnyPainter),
      ),
    );

    final timings = <FrameTiming>[];
    void collect(List<FrameTiming> frames) => timings.addAll(frames);
    SchedulerBinding.instance.addTimingsCallback(collect);
    final seen = <PetActivity>{};

    /// [seconds] of chunks every 100 ms, loud or quiet; a tap on the pet
    /// every [tapEvery] chunks if given.
    Future<void> phase(
      double seconds, {
      required bool loud,
      int? tapEvery,
    }) async {
      for (var i = 0; i < (seconds * 10).round(); i++) {
        microphone.emit(loud ? loudPcm(rms: 0.3) : silentPcm());
        if (tapEvery != null && i % tapEvery == 0) {
          await tester.tapAt(area + pet.petRect.center);
        }
        await tester.pump(const Duration(milliseconds: 100));
        seen.add(pet.activity);
      }
    }

    await phase(8, loud: false, tapEvery: 25);
    await phase(8, loud: true);
    await phase(6, loud: false);
    SchedulerBinding.instance.removeTimingsCallback(collect);

    expect(seen, containsAll([PetActivity.walking, PetActivity.trick]));
    expect(seen, contains(PetActivity.sad));
    final view = tester.view;
    binding.reportData = <String, dynamic>{
      'setup': {
        'theme': _pet,
        'windowLogical': [
          view.physicalSize.width / view.devicePixelRatio,
          view.physicalSize.height / view.devicePixelRatio,
        ],
        'devicePixelRatio': view.devicePixelRatio,
        'foxHeight': pet.petRect.height,
        'activities': [for (final a in seen) a.name],
      },
      'percentiles_ms': framePercentiles(timings),
    };
  }, skip: !_enabled);
}
