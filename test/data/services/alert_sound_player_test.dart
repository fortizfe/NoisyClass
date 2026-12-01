import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noisyclass/data/services/alert_sound_player.dart';
import 'package:noisyclass/domain/models/alert_clip.dart';

import '../../fakes/fake_audio_player.dart';

void main() {
  late List<String> calls;
  late List<FakeAudioPlayer> players;
  late List<AudioContext> globalContexts;

  setUp(() {
    calls = [];
    players = [];
    globalContexts = [];
  });

  AlertSoundPlayer create({
    bool web = false,
    TargetPlatform platform = TargetPlatform.macOS,
  }) => AlertSoundPlayer(
    createPlayer: () {
      final player = FakeAudioPlayer(calls);
      players.add(player);
      return player;
    },
    setGlobalAudioContext: (context) async => globalContexts.add(context),
    web: web,
    platform: platform,
  );

  FakeAudioPlayer playerOf(AlertClip clip) => players.singleWhere(
    (player) => player.asset == AlertSoundPlayer.assets[clip],
  );

  test('every recording is a bundled WAV, PCM 16-bit mono 44.1 kHz, as long '
      'as its AlertClip says', () {
    for (final clip in AlertClip.values) {
      final file = File('assets/${AlertSoundPlayer.assets[clip]}');
      expect(file.existsSync(), isTrue, reason: clip.name);
      final wav = _Wav(file.readAsBytesSync());
      expect(wav.format, 1, reason: '${clip.name}: PCM');
      expect(wav.channels, 1, reason: '${clip.name}: mono');
      expect(wav.sampleRate, 44100, reason: clip.name);
      expect(wav.bitsPerSample, 16, reason: clip.name);
      expect(wav.seconds, closeTo(clip.seconds, 0.001), reason: clip.name);
    }
  });

  test('loads each recording once into its own low-latency player that '
      'stays loaded after playing', () async {
    final sounds = create();
    await sounds.play(AlertClip.beep);

    expect(players, hasLength(AlertClip.values.length));
    expect(
      players.map((player) => player.asset),
      unorderedEquals(AlertSoundPlayer.assets.values),
    );
    for (final player in players) {
      expect(player.playerMode, PlayerMode.lowLatency);
      expect(player.endMode, ReleaseMode.stop);
    }
    expect(calls.where((call) => call.startsWith('source')), hasLength(3));
  });

  test('play starts the recording from the beginning', () async {
    final sounds = create();
    await sounds.play(AlertClip.shh2);
    final shh2 = AlertSoundPlayer.assets[AlertClip.shh2];

    expect(calls.skipWhile((call) => call.startsWith('source')), [
      'stop $shh2',
      'resume $shh2',
    ]);
  });

  test('a platform failure reaches the caller', () async {
    final sounds = create();
    await sounds.play(AlertClip.beep);
    playerOf(AlertClip.beep).resumeError = Exception('muted');

    await expectLater(sounds.play(AlertClip.beep), throwsException);
  });

  group('audio session', () {
    test('iOS: play and record, out of the speaker, mixed with other audio '
        'and with Bluetooth input — the options of the microphone — so a '
        'sound never stops the capture', () async {
      await create(platform: TargetPlatform.iOS).play(AlertClip.beep);

      expect(globalContexts, hasLength(1));
      final iOS = globalContexts.single.iOS;
      expect(iOS.category, AVAudioSessionCategory.playAndRecord);
      expect(iOS.options, {
        AVAudioSessionOptions.defaultToSpeaker,
        AVAudioSessionOptions.mixWithOthers,
        AVAudioSessionOptions.allowBluetooth,
      });
    });

    test('Android: takes no audio focus (other audio keeps playing), from '
        'the media stream', () async {
      await create(platform: TargetPlatform.android).play(AlertClip.beep);

      final android = globalContexts.single.android;
      expect(android.audioFocus, AndroidAudioFocus.none);
      expect(android.usageType, AndroidUsageType.media);
      expect(android.isSpeakerphoneOn, isFalse);
    });

    test('set before any player exists, so every player uses it', () async {
      final sounds = create(platform: TargetPlatform.iOS);
      expect(players, isEmpty);
      await sounds.play(AlertClip.beep);
      expect(globalContexts, hasLength(1));
    });

    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      test(
        '${platform.name}: left to the system (no session to set)',
        () async {
          await create(platform: platform).play(AlertClip.beep);
          expect(globalContexts, isEmpty);
        },
      );
    }

    test('web: left to the browser', () async {
      await create(
        web: true,
        platform: TargetPlatform.iOS,
      ).play(AlertClip.beep);
      expect(globalContexts, isEmpty);
    });
  });

  group('unlock (web: the browser lets a page play sound only after a '
      'gesture)', () {
    test('plays every recording silently and stops it, then restores the '
        'volume', () async {
      final sounds = create(web: true);
      await pumpEventQueue();
      calls.clear();

      sounds.unlock();
      await pumpEventQueue();

      for (final asset in AlertSoundPlayer.assets.values) {
        expect(calls.where((call) => call.endsWith(' $asset')), [
          'volume 0.0 $asset',
          'resume $asset',
          'stop $asset',
          'volume 1.0 $asset',
        ]);
      }
    });

    test('starts at once, inside the gesture: no waiting in between', () async {
      final sounds = create(web: true);
      await pumpEventQueue();
      calls.clear();

      sounds.unlock();

      expect(calls, hasLength(AlertClip.values.length));
      expect(calls, everyElement(startsWith('volume 0.0')));
    });

    test('tapped before the recordings are loaded: unlocks them once they '
        'are', () async {
      create(web: true).unlock();
      await pumpEventQueue();

      expect(calls.where((call) => call.startsWith('resume')), hasLength(3));
      expect(players.map((player) => player.currentVolume), everyElement(1));
    });

    test('only once', () async {
      final sounds = create(web: true);
      await pumpEventQueue();
      sounds
        ..unlock()
        ..unlock();
      await pumpEventQueue();

      expect(calls.where((call) => call.startsWith('resume')), hasLength(3));
    });

    test('a failure is swallowed and the volume restored', () async {
      final sounds = create(web: true);
      await pumpEventQueue();
      for (final player in players) {
        player.resumeError = Exception('blocked');
      }

      sounds.unlock();
      await pumpEventQueue();

      expect(players.map((player) => player.currentVolume), everyElement(1));
    });

    test('native platforms need none: nothing plays', () async {
      final sounds = create();
      await pumpEventQueue();
      calls.clear();

      sounds.unlock();
      await pumpEventQueue();

      expect(calls, isEmpty);
    });
  });

  test('dispose releases every player', () async {
    final sounds = create();
    await sounds.play(AlertClip.beep);
    await sounds.dispose();
    expect(players.map((player) => player.disposed), everyElement(isTrue));
  });
}

/// The `fmt ` and `data` chunks of a RIFF/WAVE file.
class _Wav {
  new(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    var offset = 12;
    while (offset + 8 <= bytes.length) {
      final id = String.fromCharCodes(bytes, offset, offset + 4);
      final size = data.getUint32(offset + 4, Endian.little);
      if (id == 'fmt ') {
        format = data.getUint16(offset + 8, Endian.little);
        channels = data.getUint16(offset + 10, Endian.little);
        sampleRate = data.getUint32(offset + 12, Endian.little);
        bitsPerSample = data.getUint16(offset + 22, Endian.little);
      } else if (id == 'data') {
        dataBytes = size;
      }
      offset += 8 + size + size % 2;
    }
  }

  int format = 0;
  int channels = 0;
  int sampleRate = 0;
  int bitsPerSample = 0;
  int dataBytes = 0;

  double get seconds =>
      dataBytes / (channels * bitsPerSample ~/ 8) / sampleRate;
}
