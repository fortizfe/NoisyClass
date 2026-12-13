import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/countdown/countdown_status.dart';
import 'package:noisyclass/domain/models/app_settings.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/announce_on_change.dart';
import 'package:noisyclass/ui/core/widgets/capsule_button.dart';
import 'package:noisyclass/ui/core/widgets/confirm_dialog.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';
import 'package:noisyclass/ui/countdown/view_models/countdown_view_model.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_stepper.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_steppers.dart';
import 'package:noisyclass/ui/countdown/widgets/countdown_time_pill.dart';
import 'package:provider/provider.dart';

/// What the countdown's time opens (plan 012, HU-01, design.md §4), the
/// same in the popover (expanded) and the sheet (compact): the title, the
/// duration's steppers and Apply (HU-02, design.md §9–11), the main action
/// — Start (stopped or finished), Pause (running) or Resume (paused) —
/// which acts and closes, and Reset, which asks first. The focus starts on
/// the main action.
///
/// The steppers hold a draft that only Apply makes the duration: closing
/// without applying drops it. With a pending change Start / Resume are off,
/// so it never starts with a time other than the one shown. Apply stops the
/// countdown with the new duration, keeps the control open, moves the focus
/// to Start and announces the duration.
class CountdownControl extends StatefulWidget {
  const new({super.key});

  @override
  State<CountdownControl> createState() => _CountdownControlState();
}

class _CountdownControlState extends State<CountdownControl> {
  static const int _minMinutes =
      AppSettings.minCountdownSeconds ~/ Duration.secondsPerMinute;
  static const int _maxMinutes =
      AppSettings.maxCountdownSeconds ~/ Duration.secondsPerMinute;
  static const int _maxSeconds = Duration.secondsPerMinute - 1;

  final FocusNode _mainFocus = FocusNode(debugLabel: 'countdown main action');

  /// The applied duration the draft was last taken from.
  int? _applied;
  int _minutes = 0;
  int _seconds = 0;

  /// How many times Apply was pressed: each one is announced.
  int _applies = 0;

  int get _draft => _minutes * Duration.secondsPerMinute + _seconds;

  /// The draft follows the applied duration whenever that changes (on
  /// opening, after Apply, after "Reset settings").
  void _sync(int duration) {
    if (duration == _applied) return;
    _applied = duration;
    _minutes = duration ~/ Duration.secondsPerMinute;
    _seconds = duration % Duration.secondsPerMinute;
  }

  void _apply(CountdownViewModel model) {
    unawaited(model.applyDuration(_draft));
    setState(() => _applies++);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _mainFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _mainFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = context.watch<CountdownViewModel>();
    _sync(model.durationSeconds);
    final status = model.status;
    final running = status == CountdownStatus.running;
    final pending = _draft != model.durationSeconds;
    final (label, action) = switch (status) {
      CountdownStatus.stopped ||
      CountdownStatus.finished => (l10n.countdownStart, model.start),
      CountdownStatus.running => (l10n.countdownPause, model.pause),
      CountdownStatus.paused => (l10n.countdownResume, model.start),
    };
    final applied = l10n.countdownApplied(
      CountdownTimePill.timeWords(l10n, model.durationSeconds).$1,
    );

    final minutes = CountdownStepper(
      label: l10n.countdownMinutesLabel,
      value: _minutes,
      min: _minMinutes,
      max: _maxMinutes,
      valueLabel: l10n.countdownMinutes,
      decreaseLabel: l10n.countdownMinutesDecrease,
      increaseLabel: l10n.countdownMinutesIncrease,
      onChanged: running ? null : (v) => setState(() => _minutes = v),
    );
    final seconds = CountdownStepper(
      label: l10n.countdownSecondsLabel,
      value: _seconds,
      min: 0,
      max: _maxSeconds,
      valueLabel: l10n.countdownSeconds,
      decreaseLabel: l10n.countdownSecondsDecrease,
      increaseLabel: l10n.countdownSecondsIncrease,
      onChanged: running ? null : (v) => setState(() => _seconds = v),
    );

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.countdownTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        CountdownSteppers(minutes: minutes, seconds: seconds),
        const SizedBox(height: AppSpacing.md),
        if (!running) ...[
          SizedBox(
            width: double.infinity,
            child: CapsuleButton(
              label: l10n.countdownApply,
              onPressed: pending || status == CountdownStatus.finished
                  ? () => _apply(model)
                  : null,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        // Large text: the buttons go on two lines, never cut.
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CapsuleButton(
              label: label,
              autofocus: true,
              focusNode: _mainFocus,
              onPressed: pending && !running
                  ? null
                  : () {
                      action();
                      Navigator.of(context).pop();
                    },
            ),
            LabeledControlButton(
              icon: Icons.restart_alt_rounded,
              label: l10n.countdownReset,
              onPressed: () => _reset(context, model),
            ),
          ],
        ),
      ],
    );

    return Material(
      type: MaterialType.transparency,
      child: AnnounceOnChange(
        message: applied,
        trigger: _applies,
        announceOnAppear: false,
        child: Stack(
          children: [
            content,
            // Android and the web speak a live region when its text
            // changes: the duration after Apply. A point in the corner, so
            // touch exploration never lands on it.
            Positioned(
              left: 0,
              top: 0,
              width: 1,
              height: 1,
              child: Semantics(
                liveRegion: true,
                label: _applies > 0 ? applied : '',
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Confirmed: back to the full duration and closed. Cancelled: nothing
  /// changes and the control stays open.
  Future<void> _reset(BuildContext context, CountdownViewModel model) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.countdownResetTitle,
      cancelLabel: l10n.countdownResetCancel,
      confirmLabel: l10n.countdownResetConfirm,
    );
    if (!confirmed) return;
    model.reset();
    navigator.pop();
  }
}
