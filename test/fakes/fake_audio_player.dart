import 'package:audioplayers/audioplayers.dart';

/// Stands in for `audioplayers`' [AudioPlayer] so `AlertSoundPlayer` can be
/// tested without the platform plugin. Every call goes to [calls], shared
/// by all the fakes of a test to see the order across players.
class FakeAudioPlayer implements AudioPlayer {
  new(this.calls);

  final List<String> calls;

  /// Thrown by [resume] when set.
  Exception? resumeError;

  PlayerMode? playerMode;
  ReleaseMode? endMode;

  /// The asset of the source, relative to `assets/`.
  String? asset;
  double currentVolume = 1;
  bool disposed = false;

  String get _id => asset ?? 'no source';

  @override
  Future<void> setPlayerMode(PlayerMode mode) async => playerMode = mode;

  @override
  Future<void> setReleaseMode(ReleaseMode releaseMode) async =>
      endMode = releaseMode;

  @override
  Future<void> setSource(Source source) async {
    asset = (source as AssetSource).path;
    calls.add('source $asset');
  }

  @override
  Future<void> setVolume(double volume) async {
    currentVolume = volume;
    calls.add('volume $volume $_id');
  }

  @override
  Future<void> resume() async {
    calls.add('resume $_id');
    if (resumeError case final error?) throw error;
  }

  @override
  Future<void> stop() async => calls.add('stop $_id');

  @override
  Future<void> dispose() async => disposed = true;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
