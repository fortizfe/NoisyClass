import 'package:noisyclass/domain/pet/pet_activity.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

/// The frame of a pet sheet to show: its `row`, which `frame` of it, and
/// whether it is drawn mirrored (facing left).
typedef PetSheetFrame = ({PetSheetRow row, int frame, bool mirrored});

/// A row played once between two postures, forwards or `backwards`.
typedef _Transition = ({
  PetSheetRow row,
  bool backwards,
  PetActivity from,
  PetActivity to,
});

/// Plays a pet sheet (NoisyClass Pet Sheet v1, plan 010, HU-03): which row
/// and frame to show, from what the pet does and the time gone by.
///
/// It rests in one of three postures, standing ([PetActivity.walking],
/// also for tricks), sad or asleep, and goes from one to another through
/// the rows played once: `sad-enter`, `sad-exit` (or `sad-enter`
/// backwards) and `sleep-enter` forwards or backwards; sad to asleep goes
/// through standing. A change halfway turns the row back from the frame it
/// is on. Tricks show the frame of the brain's progress, so they end with
/// it. Facing left every row is mirrored, except `walk-left`.
///
/// With reduced motion there are no transitions: it stands still on the
/// first frame of `idle`, or rests on the first frame of `sad` or `sleep`;
/// the trick (only the gentle one, the brain's choice) still plays.
class PetSheetPlayer {
  new(this._manifest)
    : _walk = _manifest.rowOf('walk')!,
      _walkLeft = _manifest.rowOf('walk-left'),
      _idle = _manifest.rowOf('idle')!,
      _sadEnter = _manifest.rowOf('sad-enter')!,
      _sad = _manifest.rowOf('sad')!,
      _sadExit = _manifest.rowOf('sad-exit'),
      _sleepEnter = _manifest.rowOf('sleep-enter')!,
      _sleep = _manifest.rowOf('sleep')! {
    settle(PetActivity.walking);
  }

  final PetSheetManifest _manifest;
  final PetSheetRow _walk;
  final PetSheetRow? _walkLeft;
  final PetSheetRow _idle;
  final PetSheetRow _sadEnter;
  final PetSheetRow _sad;
  final PetSheetRow? _sadExit;
  final PetSheetRow _sleepEnter;
  final PetSheetRow _sleep;

  PetActivity _posture = PetActivity.walking;
  _Transition? _transition;

  /// Microseconds into [_transition].
  int _transitionElapsed = 0;

  /// The row shown last, and microseconds into it (for loop rows).
  PetSheetRow? _shownRow;
  int _rowElapsed = 0;
  late PetSheetFrame _current;

  /// The sheet it plays.
  PetSheetManifest get manifest => _manifest;

  PetSheetFrame get current => _current;

  /// In a row between two postures: the pet does not move along its track
  /// nor take taps meanwhile.
  bool get settling => _transition != null;

  /// At rest in the posture of [activity] at once, without a transition
  /// (it comes on screen).
  void settle(PetActivity activity) {
    _posture = _postureOf(activity);
    _transition = null;
    final row = switch (_posture) {
      PetActivity.sad => _sad,
      PetActivity.sleeping => _sleep,
      _ => _walk,
    };
    _show(row, 0, mirrored: false);
  }

  /// [dt] seconds went by; the pet does [activity] ([trick], [trickProgress]
  /// 0 to 1, from its brain), facing [facing] (1 right, −1 left).
  void advance(
    double dt, {
    required PetActivity activity,
    required PetSheetRow? trick,
    required double trickProgress,
    required int facing,
    required bool reducedMotion,
  }) {
    final micros = (dt * 1e6).round();
    final want = _postureOf(activity);
    if (reducedMotion) {
      _transition = null;
      _posture = want;
    } else {
      _move(micros, want);
    }

    final transition = _transition;
    final PetSheetRow row;
    final int frame;
    if (transition != null) {
      row = transition.row;
      final total = _total(row);
      final at = transition.backwards
          ? total - _transitionElapsed
          : _transitionElapsed;
      frame = _frameAt(row, at);
    } else if (_posture == PetActivity.sad) {
      row = _sad;
      frame = reducedMotion ? 0 : _loopFrame(row, micros);
    } else if (_posture == PetActivity.sleeping) {
      row = _sleep;
      frame = reducedMotion ? 0 : _loopFrame(row, micros);
    } else if (trick != null) {
      row = trick;
      frame = _frameAt(row, (trickProgress * _total(row)).round());
    } else if (reducedMotion) {
      row = _idle;
      frame = 0;
    } else {
      row = facing < 0 ? _walkLeft ?? _walk : _walk;
      frame = _loopFrame(row, micros);
    }
    _show(row, frame, mirrored: facing < 0 && row.state != 'walk-left');
  }

  /// Plays the transition under way and starts the next one.
  void _move(int micros, PetActivity want) {
    final transition = _transition;
    if (transition != null) {
      if (want == transition.from && want != transition.to) {
        // Turn back from where it is.
        _transitionElapsed = _total(transition.row) - _transitionElapsed;
        _transition = (
          row: transition.row,
          backwards: !transition.backwards,
          from: transition.to,
          to: transition.from,
        );
      }
      _transitionElapsed += micros;
      if (_transitionElapsed >= _total(_transition!.row)) {
        _posture = _transition!.to;
        _transition = null;
      }
    }
    if (_transition == null && _posture != want) {
      _transition = _transitionTo(want);
      _transitionElapsed = 0;
    }
  }

  /// The row from [_posture] towards [want]; sad and asleep go through
  /// standing.
  _Transition _transitionTo(PetActivity want) {
    const standing = PetActivity.walking;
    return switch ((_posture, want)) {
      (standing, PetActivity.sad) => (
        row: _sadEnter,
        backwards: false,
        from: standing,
        to: PetActivity.sad,
      ),
      (standing, _) => (
        row: _sleepEnter,
        backwards: false,
        from: standing,
        to: PetActivity.sleeping,
      ),
      (PetActivity.sad, _) => (
        row: _sadExit ?? _sadEnter,
        backwards: _sadExit == null,
        from: PetActivity.sad,
        to: standing,
      ),
      _ => (
        row: _sleepEnter,
        backwards: true,
        from: PetActivity.sleeping,
        to: standing,
      ),
    };
  }

  /// The frame of a loop row, on a clock that starts again whenever the
  /// row shown changes.
  int _loopFrame(PetSheetRow row, int micros) {
    _rowElapsed = identical(row, _shownRow) ? _rowElapsed + micros : 0;
    return _frameAt(row, _rowElapsed % _total(row));
  }

  void _show(PetSheetRow row, int frame, {required bool mirrored}) {
    if (!identical(row, _shownRow)) _rowElapsed = 0;
    _shownRow = row;
    _current = (row: row, frame: frame, mirrored: mirrored);
  }

  /// The frame [micros] microseconds into [row], the last one past its end.
  static int _frameAt(PetSheetRow row, int micros) {
    var left = micros;
    for (var i = 0; i < row.durations.length; i++) {
      final duration = row.durations[i] * 1000;
      if (left < duration) return i;
      left -= duration;
    }
    return row.durations.length - 1;
  }

  static int _total(PetSheetRow row) =>
      row.durations.fold(0, (sum, ms) => sum + ms) * 1000;

  static PetActivity _postureOf(PetActivity activity) => switch (activity) {
    PetActivity.sad => PetActivity.sad,
    PetActivity.sleeping => PetActivity.sleeping,
    _ => PetActivity.walking,
  };
}
