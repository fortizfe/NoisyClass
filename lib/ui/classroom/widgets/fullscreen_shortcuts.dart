import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/classroom/view_models/classroom_mode_view_model.dart';
import 'package:provider/provider.dart';

/// Full-screen keys of the main screen (spec.md): F everywhere, ⌃⌘F on
/// macOS, F11 on Windows and Linux, and Esc to leave. A sheet or dialog on
/// top gets the keys first (Esc closes it). In a browser, F11 and Esc
/// belong to the browser; the page follows them through the Fullscreen API.
class FullscreenShortcuts extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final classroom = context.watch<ClassroomModeViewModel>();
    void toggle() => unawaited(classroom.toggleFullscreen());

    return CallbackShortcuts(
      bindings: {
        if (classroom.canFullscreen) ...{
          const SingleActivator(LogicalKeyboardKey.keyF): toggle,
          if (defaultTargetPlatform == TargetPlatform.macOS)
            const SingleActivator(
              LogicalKeyboardKey.keyF,
              control: true,
              meta: true,
            ): toggle,
          if (defaultTargetPlatform == TargetPlatform.windows ||
              defaultTargetPlatform == TargetPlatform.linux)
            const SingleActivator(LogicalKeyboardKey.f11): toggle,
          if (classroom.isFullscreen)
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                unawaited(classroom.exitFullscreen()),
        },
      },
      // Holds the keyboard focus when no control has it, so the keys reach
      // the bindings; Tab goes straight to the first control.
      child: Focus(autofocus: true, skipTraversal: true, child: child),
    );
  }
}
