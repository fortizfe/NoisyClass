import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/classroom/view_models/classroom_mode_view_model.dart';
import 'package:noisyclass/ui/core/widgets/control_button.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';
import 'package:provider/provider.dart';

/// Enters and leaves full screen. Icon and label say what pressing it will
/// do. Not shown where the platform has no full screen (Safari on iPhone).
class FullscreenButton extends StatelessWidget {
  const new({this.showLabel = false, super.key});

  /// Expanded layout: the label is visible next to the icon.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final classroom = context.watch<ClassroomModeViewModel>();
    if (!classroom.canFullscreen) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final full = classroom.isFullscreen;
    final icon = full
        ? Icons.fullscreen_exit_rounded
        : Icons.fullscreen_rounded;
    final label = full
        ? l10n.classroomExitFullscreen
        : l10n.classroomFullscreen;
    void onPressed() => unawaited(classroom.toggleFullscreen());

    return showLabel
        ? LabeledControlButton(icon: icon, label: label, onPressed: onPressed)
        : ControlButton(icon: icon, label: label, onPressed: onPressed);
  }
}
