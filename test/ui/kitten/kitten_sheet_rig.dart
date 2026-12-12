import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/repositories/alert_sound_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/kitten/kitten_trick.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_pose.dart';
import 'package:noisyclass/ui/kitten/view_models/kitten_view_model.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_alert_sound_player.dart';
import '../../fakes/fake_clock.dart';
import '../../fakes/fake_microphone_service.dart';
import '../../fakes/pcm.dart';
import '../../helpers/pump_app.dart';
import 'kitten_sheet_art.dart';

/// A kitten with a fake microphone and clock, as in its own tests: what
/// [KittenSheetArt.record] drives to record the Kitten's poses.
class KittenSheetRig {
  final FakeMicrophoneService microphone = FakeMicrophoneService();
  final FakeClock clock = FakeClock();
  late final SettingsRepository settings;
  late final ListeningViewModel listening = listeningViewModel(
    microphone,
    settings: settings,
  );
  late final PlaygroundViewModel playground = playgroundViewModel(
    listening,
    settings: settings,
  );
  late final AlertViewModel alert;
  late final KittenViewModel kitten;

  Future<void> start() async {
    // Quick alerts: 0.5 s over the threshold, no pause between them.
    settings = SettingsRepository(
      initial: const AppSettings(sustainSeconds: 0.5, cooldownSeconds: 0),
    );
    alert = AlertViewModel(
      listening: listening,
      settings: settings,
      playground: playground,
      sounds: AlertSoundRepository(player: FakeAlertSoundPlayer()),
      random: math.Random(7),
      clock: clock.call,
    );
    kitten = KittenViewModel(
      listening: listening,
      alert: alert,
      settings: settings,
      random: math.Random(1),
    )..resize(800, 600);
    await listening.start();
  }

  /// [seconds] of frames every [step] s, loud or silent; with the
  /// microphone off, no samples.
  Future<void> run(
    double seconds, {
    bool loud = false,
    bool listening = true,
    double step = 0.02,
  }) async {
    for (var i = 0; i < (seconds / step).round(); i++) {
      clock.advance(step);
      if (listening) microphone.emit(loud ? loudPcm(rms: 0.3) : silentPcm());
      await pumpEventQueue();
      kitten.advance(step);
    }
  }

  Future<void> runUntil(PetActivity activity, {bool loud = false}) async {
    for (var i = 0; i < 500 && kitten.activity != activity; i++) {
      await run(0.01, loud: loud, step: 0.01);
    }
    expect(kitten.activity, activity);
  }

  /// Taps until it starts [trick].
  Future<void> startTrick(KittenTrick trick) async {
    for (var i = 0; i < 40 && kitten.trick != trick; i++) {
      if (kitten.trick == null) kitten.tap(kitten.petRect.center);
      if (kitten.trick != trick) await run(3);
    }
    expect(kitten.trick, trick);
  }

  /// [count] poses, [every] s apart, from now; each shown for [ms] s
  /// ([every] by default).
  Future<List<(int, KittenPose)>> sample(
    int count,
    double every, {
    double? ms,
    bool loud = false,
    bool listening = true,
  }) async {
    final duration = ((ms ?? every) * 1000).round();
    final poses = <(int, KittenPose)>[];
    for (var frame = 0; frame < count; frame++) {
      if (frame > 0) {
        await run(every, loud: loud, listening: listening, step: every / 4);
      }
      poses.add((duration, kitten.pose));
    }
    return poses;
  }

  void dispose() {
    kitten.dispose();
    alert.dispose();
    playground.dispose();
    listening.dispose();
  }
}
