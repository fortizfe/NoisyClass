import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_colors.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';

/// A button surface: shrinks on pointer-down and springs back on release
/// (dims instead with reduced motion), reachable with Tab and activated with
/// Enter or Space, with a visible focus ring, a click cursor and a
/// selection haptic on iOS. Semantics: a button labelled by its content.
/// A null [onPressed] disables it: no taps, no focus, announced as disabled.
class Pressable extends StatefulWidget {
  const new({
    required this.child,
    required this.onPressed,
    required this.borderRadius,
    this.autofocus = false,
    this.focusNode,
    super.key,
  });

  final Widget child;
  final VoidCallback? onPressed;

  /// Shape of [child], used for the focus ring.
  final BorderRadius borderRadius;

  /// Takes the focus when first shown (the first action of a popover).
  final bool autofocus;

  /// To move the focus here from outside (the countdown's Apply).
  final FocusNode? focusNode;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;
  bool _focused = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _activate() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      unawaited(HapticFeedback.selectionClick());
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = isReducedMotion(context);
    final enabled = widget.onPressed != null;
    const ringInset = -(AppSpacing.focusRingGap + AppSpacing.focusRingWidth);

    final content = reduced
        ? AnimatedOpacity(
            opacity: _pressed ? MotionTokens.pressOpacity : 1,
            duration: MotionTokens.press,
            curve: MotionTokens.pressCurve,
            child: widget.child,
          )
        : AnimatedScale(
            scale: _pressed ? MotionTokens.pressScale : 1,
            duration: MotionTokens.press,
            curve: MotionTokens.pressCurve,
            child: widget.child,
          );

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        child: FocusableActionDetector(
          enabled: enabled,
          autofocus: widget.autofocus,
          focusNode: widget.focusNode,
          mouseCursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => _activate(),
            ),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
              onInvoke: (_) => _activate(),
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: enabled ? (_) => _setPressed(true) : null,
            onTapUp: enabled ? (_) => _setPressed(false) : null,
            onTapCancel: enabled ? () => _setPressed(false) : null,
            onTap: enabled ? _activate : null,
            child: Stack(
              // The child gets the parent's constraints: a stretched
              // button fills its row.
              fit: StackFit.passthrough,
              clipBehavior: Clip.none,
              children: [
                content,
                if (_focused)
                  Positioned.fill(
                    left: ringInset,
                    top: ringInset,
                    right: ringInset,
                    bottom: ringInset,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: widget.borderRadius.add(
                            BorderRadius.circular(-ringInset),
                          ),
                          border: Border.all(
                            color: context.appColors.focusRing,
                            width: AppSpacing.focusRingWidth,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
