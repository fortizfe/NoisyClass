import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/domain/models/microphone_exception.dart';
import 'package:noisyclass/domain/models/microphone_failure.dart';

/// Microphone state of the app and its actions: start (and retry), on/off,
/// pause while hidden, and losing the microphone mid-session.
///
/// The level lives in its own [ValueListenable] so ~10 updates per second
/// only rebuild the meter, not the screen.
class ListeningViewModel extends ChangeNotifier {
  new({required NoiseLevelRepository repository}) : _repository = repository {
    _lostSubscription = repository.onLost.listen((_) => _enqueue(_lose));
  }

  final NoiseLevelRepository _repository;
  final ValueNotifier<double> _level = ValueNotifier<double>(0);
  late final StreamSubscription<void> _lostSubscription;
  StreamSubscription<double>? _levels;

  /// Actions run one after another, so a quick tap or a lifecycle change
  /// never races an open or a close of the microphone.
  Future<void> _queue = Future<void>.value();
  ListeningStatus _status = ListeningStatus.idle;
  bool _disposed = false;

  ListeningStatus get status => _status;

  /// Smoothed noise level 0–100; 0 while not listening.
  ValueListenable<double> get level => _level;

  /// "Start listening" and every "Try again".
  Future<void> start() => _enqueue(() async {
    switch (_status) {
      case ListeningStatus.listening:
        return;
      case ListeningStatus.micOff ||
          ListeningStatus.paused ||
          ListeningStatus.disconnected:
        await _open(inSession: true);
      case _:
        _setStatus(ListeningStatus.requesting);
        await _open(inSession: false);
    }
  });

  /// The microphone switch of the main screen (it also reconnects).
  Future<void> toggleMicrophone() => _enqueue(() async {
    switch (_status) {
      case ListeningStatus.listening:
        await _close(ListeningStatus.micOff);
      case ListeningStatus.micOff || ListeningStatus.disconnected:
        await _open(inSession: true);
      case _:
        return;
    }
  });

  /// The app is hidden: stop listening (a microphone that is off stays off).
  Future<void> pause() => _enqueue(() async {
    if (_status == ListeningStatus.listening) {
      await _close(ListeningStatus.paused);
    }
  });

  /// The app is shown again: listen again if it was paused.
  Future<void> resume() => _enqueue(() async {
    if (_status == ListeningStatus.paused) await _open(inSession: true);
  });

  Future<void> _lose() async {
    if (_status == ListeningStatus.listening) {
      await _close(ListeningStatus.disconnected);
    }
  }

  /// [inSession]: reopening from the main screen. There a missing microphone
  /// is a disconnection (banner with retry); a revoked permission still
  /// needs the instructions of the start screen.
  Future<void> _open({required bool inSession}) async {
    try {
      final levels = await _repository.start();
      _levels = levels.listen(
        _setLevel,
        onError: (Object _) => _enqueue(_lose),
        onDone: () => _enqueue(_lose),
      );
      _setStatus(ListeningStatus.listening);
    } on MicrophoneException catch (error) {
      _setStatus(switch (error.failure) {
        MicrophoneFailure.denied => ListeningStatus.denied,
        _ when inSession => ListeningStatus.disconnected,
        MicrophoneFailure.unsupported => ListeningStatus.unsupported,
        MicrophoneFailure.noMicrophone => ListeningStatus.noMicrophone,
      });
    }
  }

  Future<void> _close(ListeningStatus next) async {
    // No events arrive after cancel(); its future (the end of a closing
    // stream) is not waited for, so it can never stall the queue.
    unawaited(_levels?.cancel());
    _levels = null;
    await _repository.stop();
    _setLevel(0);
    _setStatus(next);
  }

  Future<void> _enqueue(Future<void> Function() action) {
    final next = _queue.then((_) async {
      if (!_disposed) await action();
    });
    _queue = next.catchError((Object _) {});
    return next;
  }

  void _setLevel(double value) {
    if (!_disposed) _level.value = value;
  }

  void _setStatus(ListeningStatus value) {
    if (_disposed || value == _status) return;
    _status = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_lostSubscription.cancel());
    unawaited(_levels?.cancel());
    unawaited(_repository.stop());
    _level.dispose();
    super.dispose();
  }
}
