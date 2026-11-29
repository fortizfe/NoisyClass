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
class Pressable extends StatefulWidget {
  const new({
    required this.child,
    required this.onPressed,
    required this.borderRadius,
    super.key,
  });

  final Widget child;
  final VoidCallback onPressed;

  /// Shape of [child], used for the focus ring.
  final BorderRadius borderRadius;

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
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = isReducedMotion(context);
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
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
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
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            onTap: _activate,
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
