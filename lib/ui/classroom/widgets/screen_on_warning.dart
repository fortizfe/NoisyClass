import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/classroom/view_models/classroom_mode_view_model.dart';
import 'package:noisyclass/ui/core/theme/app_breakpoints.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/announce_on_change.dart';
import 'package:provider/provider.dart';

/// Says once per session, in a snack bar (a live region, also announced on
/// platforms whose readers skip live regions), that the screen cannot be
/// kept on — mostly browsers without the Screen Wake Lock API.
class ScreenOnWarning extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<ScreenOnWarning> createState() => _ScreenOnWarningState();
}

class _ScreenOnWarningState extends State<ScreenOnWarning> {
  ClassroomModeViewModel? _classroom;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final classroom = context.read<ClassroomModeViewModel>();
    if (classroom == _classroom) return;
    _classroom?.removeListener(_showIfPending);
    _classroom = classroom..addListener(_showIfPending);
    _showIfPending();
  }

  void _showIfPending() {
    final classroom = _classroom!;
    if (!classroom.screenOnWarningPending) return;
    classroom.screenOnWarningShown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final message = AppLocalizations.of(context).classroomScreenOnUnavailable;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          // Compact: above the control bar at the bottom, so the controls
          // stay usable while it shows. Expanded: the controls are on top.
          margin: AppBreakpoints.isExpanded(context)
              ? null
              : const EdgeInsets.fromLTRB(
                  AppSpacing.screenCompact,
                  0,
                  AppSpacing.screenCompact,
                  AppSpacing.screenCompact +
                      AppSpacing.minTarget +
                      3 * AppSpacing.xs,
                ),
          content: AnnounceOnChange(
            message: message,
            trigger: message,
            child: Text(message),
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _classroom?.removeListener(_showIfPending);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
