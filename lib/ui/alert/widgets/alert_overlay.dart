import 'dart:ui' show lerpDouble;

import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/alert/widgets/two_line_width.dart';
import 'package:noisyclass/ui/core/theme/app_breakpoints.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/app_typography.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/announce_on_change.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';

/// The alert message (HU-03, design.md §4.4): a big glass capsule in the
/// middle of the play area. It springs in, stays [MotionTokens.alertMessage]
/// and leaves shrinking slightly; with reduced motion it only fades.
///
/// Another alert while it is shown restarts the count and changes the
/// message in place (it never leaves and enters again: no blinking). Screen
/// readers hear each message as an assertive alert. Touches go through to
/// the balls.
class AlertOverlay extends StatefulWidget {
  const new({required this.viewModel, super.key});

  final AlertViewModel viewModel;

  @override
  State<AlertOverlay> createState() => _AlertOverlayState();
}

class _AlertOverlayState extends State<AlertOverlay>
    with TickerProviderStateMixin {
  /// 0 → 1 on entry; the spring overshoots 1 (the bounce of the scale).
  late final AnimationController _enter = AnimationController.unbounded(
    vsync: this,
  );

  /// Runs for the time the message stays; then the exit starts. Not an
  /// animation: the system's "remove animations" setting must not cut it
  /// to 5 % (Flutter's behaviour for animations), so it is preserved.
  late final AnimationController _hold =
      AnimationController(
        vsync: this,
        duration: MotionTokens.alertMessage,
        animationBehavior: AnimationBehavior.preserve,
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _leave();
      });

  /// 0 → 1 on exit.
  late final AnimationController _exit = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _visible = false);
      }
    });

  late int _serial;
  bool _visible = false;
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _serial = widget.viewModel.alertSerial;
    widget.viewModel.addListener(_onAlert);
  }

  @override
  void didUpdateWidget(AlertOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      oldWidget.viewModel.removeListener(_onAlert);
      widget.viewModel.addListener(_onAlert);
      _serial = widget.viewModel.alertSerial;
    }
  }

  void _onAlert() {
    if (widget.viewModel.alertSerial == _serial) return;
    _serial = widget.viewModel.alertSerial;
    _reducedMotion = isReducedMotion(context);
    if (!_visible) {
      _exit.value = 0;
      if (_reducedMotion) {
        _enter
          ..value = 0
          ..animateTo(
            1,
            duration: MotionTokens.fade,
            curve: MotionTokens.fadeCurve,
          );
      } else {
        _enter.animateWith(SpringSimulation(MotionTokens.alertIn, 0, 1, 0));
      }
    } else if (_exit.status != AnimationStatus.dismissed) {
      // Leaving (even if it has only just started): come back from where
      // it is, without entering again.
      _exit.reverse();
    }
    _hold.forward(from: 0);
    setState(() => _visible = true);
  }

  void _leave() {
    _exit
      ..duration = _reducedMotion ? MotionTokens.fade : MotionTokens.alertOut
      ..forward(from: 0);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onAlert);
    _enter.dispose();
    _hold.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final message = switch (widget.viewModel.messageIndex) {
      0 => l10n.alertMessageShh,
      1 => l10n.alertMessageTooNoisy,
      _ => l10n.alertMessageQuiet,
    };
    final style =
        (AppBreakpoints.isExpanded(context)
                ? AppTypography.alertExpanded(MediaQuery.sizeOf(context).width)
                : AppTypography.alertCompact)
            .copyWith(color: context.appColors.labelPrimary);

    return IgnorePointer(
      child: AnnounceOnChange(
        message: message,
        trigger: _serial,
        assertiveness: Assertiveness.assertive,
        child: Semantics(
          liveRegion: true,
          container: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Measured once per layout, not on every animation frame.
              final lineWidth = twoLineWidth(
                message,
                style,
                maxWidth:
                    constraints.maxWidth * AppSpacing.alertWidthShare -
                    2 * AppSpacing.xl,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: AppTypography.alertMaxTextScale),
                textDirection: Directionality.of(context),
              );
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * AppSpacing.alertWidthShare,
                    maxHeight:
                        constraints.maxHeight * AppSpacing.alertWidthShare,
                  ),
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_enter, _exit]),
                    builder: (context, _) =>
                        _capsule(message, style, lineWidth),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// The capsule at the current point of its entry or exit.
  Widget _capsule(String message, TextStyle style, double lineWidth) {
    final entered = _enter.value;
    final exitCurve = _reducedMotion
        ? MotionTokens.fadeCurve
        : MotionTokens.alertOutCurve;
    final left = exitCurve.transform(_exit.value);
    final presence = entered.clamp(0.0, 1.0) * (1 - left);
    final scale = _reducedMotion
        ? 1.0
        : lerpDouble(MotionTokens.alertInScale, 1, entered)! *
              lerpDouble(1, MotionTokens.alertOutScale, left)!;
    return Transform.scale(
      scale: scale,
      child: GlassSurface(
        borderRadius: AppRadii.alert,
        floating: true,
        presence: presence,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.sm,
        ),
        // The text fades with the glass (no Opacity layer, which would hide
        // what the blur needs to see).
        child: _text(
          message,
          style.copyWith(color: style.color!.withValues(alpha: presence)),
          lineWidth,
        ),
      ),
    );
  }

  /// At most two lines of [lineWidth] (see `twoLineWidth`: broken only
  /// between words), shrunk if still too big. Text scale is limited to
  /// 130 %: it is already large text.
  Widget _text(String message, TextStyle style, double lineWidth) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppTypography.alertMaxTextScale,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: lineWidth),
          child: Text(
            message,
            style: style,
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ),
      ),
    );
  }
}
