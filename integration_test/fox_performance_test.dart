import 'dart:io';

import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/app/app.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/fox/fox_activity.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/ui/core/widgets/capsule_button.dart';
import 'package:noisyclass/ui/fox/view_models/fox_view_model.dart';
import 'package:noisyclass/ui/fox/widgets/fox_view.dart';
import 'package:noisyclass/ui/main/widgets/main_screen.dart';
import 'package:provider/provider.dart';

import '../test/fakes/fake_alert_sound_player.dart';
import '../test/fakes/fake_microphone_service.dart';
import '../test/fakes/fake_tilt_service.dart';
import '../test/fakes/pcm.dart';
import 'frame_percentiles.dart';

/// Frame timing of the "Little fox" theme (HU-13: 60 fps in profile mode)
/// through all it does: walking with tricks, the alert with the fox
/// crying, and back to walking. Off unless asked for:
///
/// ```sh
/// NOISYCLASS_REPORT_DIR=build/perf flutter drive --profile -d macos \
///   --driver=test_driver/integration_test.dart \
///   --target=integration_test/fox_performance_test.dart \
///   --dart-define=NOISYCLASS_PERF=true
/// ```
/// The app is laid out at 1440×900 logical px (a classroom board), scaled
/// into the window; the report goes to `report.json` in that directory.
const bool _enabled = bool.fromEnvironment('NOISYCLASS_PERF');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the fox walking, doing tricks, crying: frame times', (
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
          initial: const AppSettings(
            themeId: BallThemeId.fox,
            sustainSeconds: 0.5,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byType(CapsuleButton));
    await tester.pump(const Duration(milliseconds: 500));
    final fox = Provider.of<FoxViewModel>(
      tester.element(find.byType(MainScreen)),
      listen: false,
    );
    final area = tester.getTopLeft(find.byType(FoxView));

    final timings = <FrameTiming>[];
    void collect(List<FrameTiming> frames) => timings.addAll(frames);
    SchedulerBinding.instance.addTimingsCallback(collect);
    final seen = <FoxActivity>{};

    /// [seconds] of chunks every 100 ms, loud or quiet; a tap on the fox
    /// every [tapEvery] chunks if given.
    Future<void> phase(
      double seconds, {
      required bool loud,
      int? tapEvery,
    }) async {
      for (var i = 0; i < (seconds * 10).round(); i++) {
        microphone.emit(loud ? loudPcm(rms: 0.3) : silentPcm());
        if (tapEvery != null && i % tapEvery == 0) {
          await tester.tapAt(area + fox.foxRect.center);
        }
        await tester.pump(const Duration(milliseconds: 100));
        seen.add(fox.activity);
      }
    }

    await phase(8, loud: false, tapEvery: 25);
    await phase(8, loud: true);
    await phase(6, loud: false);
    SchedulerBinding.instance.removeTimingsCallback(collect);

    expect(seen, containsAll([FoxActivity.walking, FoxActivity.trick]));
    expect(seen, contains(FoxActivity.sad));
    final view = tester.view;
    binding.reportData = <String, dynamic>{
      'setup': {
        'theme': 'fox',
        'windowLogical': [
          view.physicalSize.width / view.devicePixelRatio,
          view.physicalSize.height / view.devicePixelRatio,
        ],
        'devicePixelRatio': view.devicePixelRatio,
        'foxHeight': fox.foxRect.height,
        'activities': [for (final a in seen) a.name],
      },
      'percentiles_ms': framePercentiles(timings),
    };
  }, skip: !_enabled);
}
