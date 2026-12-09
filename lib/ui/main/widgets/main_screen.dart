import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/ball_theme_id.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/alert/widgets/alert_overlay.dart';
import 'package:noisyclass/ui/bunny/view_models/bunny_view_model.dart';
import 'package:noisyclass/ui/bunny/widgets/bunny_view.dart';
import 'package:noisyclass/ui/classroom/widgets/fullscreen_shortcuts.dart';
import 'package:noisyclass/ui/classroom/widgets/screen_on_warning.dart';
import 'package:noisyclass/ui/core/theme/app_breakpoints.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/fox/view_models/fox_view_model.dart';
import 'package:noisyclass/ui/fox/widgets/fox_view.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/main/widgets/main_compact_layout.dart';
import 'package:noisyclass/ui/main/widgets/main_expanded_layout.dart';
import 'package:noisyclass/ui/main/widgets/missing_microphone_notice.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/playground_view.dart';
import 'package:noisyclass/ui/settings/view_models/settings_view_model.dart';
import 'package:provider/provider.dart';

/// The meter screen with the bouncing balls, the threshold marker and the
/// alert over the balls. Stops listening while the app, tab or window is
/// hidden and listens again when it is shown.
class MainScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => context.read<ListeningViewModel>().pause(),
      onShow: () => context.read<ListeningViewModel>().resume(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listening = context.watch<ListeningViewModel>();
    final status = listening.status;
    void onToggleMicrophone() => listening.toggleMicrophone();
    final onRetry = listening.isStarting ? null : listening.start;
    // Read, not watched: the balls and the pets repaint by themselves,
    // never the screen. HU-13 and plan 003: a pet replaces the balls, with
    // a short cross-fade (opacity only, also with reduced motion).
    final theme = context.select<SettingsViewModel, BallThemeId>(
      (settings) => settings.settings.themeId,
    );
    final playground = AnimatedSwitcher(
      duration: MotionTokens.themeSwapIn,
      reverseDuration: MotionTokens.themeSwapOut,
      switchInCurve: MotionTokens.themeSwapCurve,
      switchOutCurve: MotionTokens.themeSwapCurve,
      child: switch (theme) {
        BallThemeId.fox => FoxView(
          key: const ValueKey('fox'),
          viewModel: context.read<FoxViewModel>(),
        ),
        BallThemeId.bunny => BunnyView(
          key: const ValueKey('bunny'),
          viewModel: context.read<BunnyViewModel>(),
        ),
        _ => PlaygroundView(
          key: const ValueKey('balls'),
          viewModel: context.read<PlaygroundViewModel>(),
        ),
      },
    );

    // HU-03: the threshold marker and the alert message over the balls.
    final alert = context.read<AlertViewModel>();
    final threshold = context.select<AlertViewModel, int>((a) => a.threshold);
    final alertEnabled = context.select<AlertViewModel, bool>(
      (a) => a.alertEnabled,
    );
    final playArea = Stack(
      fit: StackFit.expand,
      children: [
        playground,
        AlertOverlay(viewModel: alert),
        // HU-06: the saved microphone is gone and the default is in use.
        if (listening.savedDeviceMissing && status == ListeningStatus.listening)
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenCompact),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.startMaxWidth,
                ),
                child: MissingMicrophoneNotice(
                  onDismiss: listening.dismissSavedDeviceMissing,
                ),
              ),
            ),
          ),
      ],
    );

    final screen = Scaffold(
      body: SafeArea(
        child: AppBreakpoints.isExpanded(context)
            ? MainExpandedLayout(
                status: status,
                level: listening.level,
                onToggleMicrophone: onToggleMicrophone,
                attempt: listening.failedAttempts,
                onRetry: onRetry,
                playArea: playArea,
                threshold: threshold,
                alertEnabled: alertEnabled,
                onThresholdChanged: alert.setThreshold,
              )
            : MainCompactLayout(
                status: status,
                level: listening.level,
                onToggleMicrophone: onToggleMicrophone,
                attempt: listening.failedAttempts,
                onRetry: onRetry,
                playArea: playArea,
                threshold: threshold,
                alertEnabled: alertEnabled,
                onThresholdChanged: alert.setThreshold,
              ),
      ),
    );
    // HU-10: full-screen keys and the screen-on notice.
    return FullscreenShortcuts(child: ScreenOnWarning(child: screen));
  }
}
