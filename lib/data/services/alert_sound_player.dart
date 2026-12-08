import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:noisyclass/domain/models/alert_clip.dart';

/// The alert sounds (HU-04) through `audioplayers`: one low-latency player
/// per recording, each loaded once from the bundled assets (never from the
/// network) and kept loaded, so an alert only has to start it.
///
/// Platform failures (no output device, a muted browser tab) reach the
/// caller of [play].
class AlertSoundPlayer {
  /// [createPlayer], [setGlobalAudioContext], `web` and [platform] are
  /// seams for tests; by default, the real plugin on this platform.
  new({
    AudioPlayer Function()? createPlayer,
    Future<void> Function(AudioContext context)? setGlobalAudioContext,
    this._web = kIsWeb,
    TargetPlatform? platform,
  }) {
    _ready = _prepare(
      createPlayer ?? AudioPlayer.new,
      setGlobalAudioContext ?? AudioPlayer.global.setAudioContext,
      platform ?? defaultTargetPlatform,
    )..ignore();
  }

  /// Each recording, relative to `assets/` (licences: ASSETS_LICENSES.md).
  static const Map<AlertClip, String> assets = {
    AlertClip.shh1: 'sounds/shh_1.wav',
    AlertClip.shh2: 'sounds/shh_2.wav',
    AlertClip.beep: 'sounds/beep.wav',
  };

  /// iOS: `record` and this player share one audio session. Play and
  /// record, out of the speaker (not the earpiece), mixed with other audio
  /// and with Bluetooth input — the options `MicrophoneService.config`
  /// gives `record` — so playing never stops the capture and neither one
  /// undoes the other's routing. Android: no audio focus (as
  /// `mixWithOthers`: other audio keeps playing), media volume.
  static final AudioContext audioContext = AudioContext(
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playAndRecord,
      options: const {
        AVAudioSessionOptions.defaultToSpeaker,
        AVAudioSessionOptions.mixWithOthers,
        AVAudioSessionOptions.allowBluetooth,
      },
    ),
    android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
  );

  final bool _web;
  final Map<AlertClip, AudioPlayer> _players = {};
  late final Future<void> _ready;
  bool _loaded = false;
  bool _unlocked = false;

  Future<void> _prepare(
    AudioPlayer Function() createPlayer,
    Future<void> Function(AudioContext context) setGlobalAudioContext,
    TargetPlatform platform,
  ) async {
    // Before any player: on iOS and Android new players take this one.
    if (!_web &&
        (platform == TargetPlatform.iOS ||
            platform == TargetPlatform.android)) {
      await setGlobalAudioContext(audioContext);
    }
    for (final clip in AlertClip.values) {
      _players[clip] = createPlayer();
    }
    await Future.wait([
      for (final MapEntry(key: clip, value: player) in _players.entries)
        _load(player, assets[clip]!),
    ]);
    _loaded = true;
  }

  static Future<void> _load(AudioPlayer player, String asset) async {
    await player.setPlayerMode(PlayerMode.lowLatency);
    // Stop, not release, at the end: the recording stays loaded.
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setSource(AssetSource(asset));
  }

  /// Plays [clip] from its start.
  Future<void> play(AlertClip clip) async {
    await _ready;
    final player = _players[clip]!;
    await player.stop();
    await player.resume();
  }

  /// Web: call it synchronously inside a user gesture ("Start listening").
  /// Browsers only let a page play sound after one, so every recording
  /// plays once there, silently, and stops; later alerts may then sound
  /// without a gesture. Native platforms need nothing.
  void unlock() {
    if (!_web || _unlocked) return;
    _unlocked = true;
    if (_loaded) {
      _unlockAll();
    } else {
      // Tapped before the recordings loaded: as soon as they are.
      unawaited(_ready.then((_) => _unlockAll(), onError: (Object _) {}));
    }
  }

  void _unlockAll() {
    for (final player in _players.values) {
      unawaited(_playSilently(player));
    }
  }

  static Future<void> _playSilently(AudioPlayer player) async {
    try {
      await player.setVolume(0);
      await player.resume();
      await player.stop();
    } on Object {
      // Not allowed (yet): the alert will still be seen.
    }
    try {
      await player.setVolume(1);
    } on Object {
      // The player is gone: nothing to restore.
    }
  }

  Future<void> dispose() async {
    try {
      await _ready;
    } on Object {
      // Players that failed to load are released too.
    }
    await Future.wait([for (final player in _players.values) player.dispose()]);
  }
}
