import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:noisyclass/data/repositories/noise_level_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/domain/models/microphone_exception.dart';
import 'package:noisyclass/domain/models/microphone_failure.dart';
import 'package:noisyclass/domain/models/microphone_loss.dart';
import 'package:noisyclass/ui/listening/view_models/level_notifier.dart';

/// Microphone state of the app and its actions: start (and retry), on/off,
/// pause while hidden or interrupted, losing the microphone, and listening
/// to the microphone chosen in the settings (switched at once, HU-06).
///
/// The level lives in its own [ValueListenable] so ~10 updates per second
/// only rebuild the meter, not the screen.
class ListeningViewModel extends ChangeNotifier {
  /// Checks at once (no permission asked) whether this platform or browser
  /// can capture audio, so an unsupported browser says so on opening.
  new({
    required NoiseLevelRepository repository,
    required SettingsRepository settings,
  }) : _repository = repository,
       _settings = settings,
       _deviceId = settings.settings.inputDeviceId {
    _lostSubscription = repository.onLost.listen(
      (loss) => _enqueue(() => _lose(loss)),
    );
    settings.addListener(_onSettings);
    unawaited(_enqueue(_checkSupport));
  }

  final NoiseLevelRepository _repository;
  final SettingsRepository _settings;

  /// The microphone chosen in the settings (null = the system default).
  String? _deviceId;
  bool _savedDeviceMissing = false;
  final LevelNotifier _level = LevelNotifier();
  late final StreamSubscription<MicrophoneLoss> _lostSubscription;
  StreamSubscription<double>? _levels;

  /// Actions run one after another, so a quick tap or a lifecycle change
  /// never races an open or a close of the microphone.
  Future<void> _queue = Future<void>.value();
  ListeningStatus _status = ListeningStatus.idle;
  bool _starting = false;
  int _failedAttempts = 0;
  bool _disposed = false;

  ListeningStatus get status => _status;

  /// Smoothed noise level 0–100; 0 while not listening. Speaks on every
  /// sample.
  ValueListenable<double> get level => _level;

  /// A start or retry is running: its buttons are disabled meanwhile.
  bool get isStarting => _starting;

  /// Grows on every failed start or retry, even when the status stays the
  /// same, so the screen can announce the message again.
  int get failedAttempts => _failedAttempts;

  /// The saved microphone was not connected: the system default is in use
  /// (the setting is kept, so it is used again when it comes back).
  bool get savedDeviceMissing => _savedDeviceMissing;

  /// The user read the notice of [savedDeviceMissing].
  void dismissSavedDeviceMissing() => _setSavedDeviceMissing(false);

  /// "Start listening" and every "Try again". Ignored while one is running.
  Future<void> start() {
    if (_starting || _status == ListeningStatus.listening) {
      return Future<void>.value();
    }
    _setStarting(true);
    return _enqueue(() async {
      switch (_status) {
        case ListeningStatus.listening:
          return;
        case ListeningStatus.micOff ||
            ListeningStatus.paused ||
            ListeningStatus.disconnected:
          await _open(inSession: true);
        case ListeningStatus.idle || ListeningStatus.requesting:
          _setStatus(ListeningStatus.requesting);
          await _open(inSession: false);
        // An error stays on screen while retrying (no flicker).
        case ListeningStatus.denied ||
            ListeningStatus.noMicrophone ||
            ListeningStatus.unsupported:
          await _open(inSession: false);
      }
    }).whenComplete(() => _setStarting(false));
  }

  /// The microphone switch of the main screen (it also reconnects and
  /// resumes after an interruption).
  Future<void> toggleMicrophone() => _enqueue(() async {
    switch (_status) {
      case ListeningStatus.listening:
        await _close(ListeningStatus.micOff);
      case ListeningStatus.micOff ||
          ListeningStatus.disconnected ||
          ListeningStatus.paused:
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

  void _onSettings() {
    final id = _settings.settings.inputDeviceId;
    if (id == _deviceId) return;
    _deviceId = id;
    unawaited(_enqueue(_switchDevice));
  }

  /// Listening goes on with the newly chosen microphone; otherwise the next
  /// start uses it.
  Future<void> _switchDevice() async {
    if (_status != ListeningStatus.listening) return;
    unawaited(_levels?.cancel());
    _levels = null;
    await _repository.stop();
    await _open(inSession: true);
    if (_status != ListeningStatus.listening) _setLevel(0);
  }

  Future<void> _checkSupport() async {
    if (_status == ListeningStatus.idle && !await _repository.isSupported()) {
      _setStatus(ListeningStatus.unsupported);
    }
  }

  Future<void> _lose(MicrophoneLoss loss) async {
    if (_status != ListeningStatus.listening) return;
    await _close(switch (loss) {
      MicrophoneLoss.interrupted => ListeningStatus.paused,
      MicrophoneLoss.disconnected => ListeningStatus.disconnected,
    });
  }

  /// [inSession]: reopening from the main screen. There a missing microphone
  /// is a disconnection (banner with retry); a revoked permission still
  /// needs the instructions of the start screen.
  Future<void> _open({required bool inSession}) async {
    try {
      final take = await _repository.start(deviceId: _deviceId);
      _setSavedDeviceMissing(take.savedDeviceMissing);
      // The end of a take comes through onLost, with its reason.
      _levels = take.levels.listen(
        _setLevel,
        onError: (Object _) =>
            _enqueue(() => _lose(MicrophoneLoss.disconnected)),
      );
      _setStatus(ListeningStatus.listening);
    } on MicrophoneException catch (error) {
      _failedAttempts++;
      _setStatus(switch (error.failure) {
        MicrophoneFailure.denied => ListeningStatus.denied,
        _ when inSession => ListeningStatus.disconnected,
        MicrophoneFailure.unsupported => ListeningStatus.unsupported,
        MicrophoneFailure.noMicrophone => ListeningStatus.noMicrophone,
      });
      _notify();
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

  void _setSavedDeviceMissing(bool value) {
    if (value == _savedDeviceMissing) return;
    _savedDeviceMissing = value;
    _notify();
  }

  void _setStarting(bool value) {
    _starting = value;
    _notify();
  }

  void _setStatus(ListeningStatus value) {
    if (value == _status) return;
    _status = value;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(_onSettings);
    unawaited(_lostSubscription.cancel());
    unawaited(_levels?.cancel());
    unawaited(_repository.stop());
    _level.dispose();
    super.dispose();
  }
}
