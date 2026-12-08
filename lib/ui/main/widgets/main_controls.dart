import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/alert/widgets/alert_counter.dart';
import 'package:noisyclass/ui/classroom/widgets/fullscreen_button.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/widgets/glass_surface.dart';
import 'package:noisyclass/ui/main/widgets/mic_toggle_button.dart';
import 'package:noisyclass/ui/settings/widgets/settings_button.dart';

/// Compact control bar: a glass capsule in the thumb zone: microphone, alert
/// counter (HU-05) and settings (HU-06). (HU-10 adds its button here.)
class MainControls extends StatelessWidget {
  const new({
    required this.status,
    required this.onToggleMicrophone,
    super.key,
  });

  final ListeningStatus status;
  final VoidCallback onToggleMicrophone;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      borderRadius: (AppSpacing.minTarget + 2 * AppSpacing.xs) / 2,
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MicToggleButton(status: status, onPressed: onToggleMicrophone),
          // HU-05: "Alerts 2" and its reset button; the label gives way when
          // the bar is short of room.
          const Flexible(child: AlertCounter()),
          // HU-10
          const FullscreenButton(),
          const SettingsButton(),
        ],
      ),
    );
  }
}
