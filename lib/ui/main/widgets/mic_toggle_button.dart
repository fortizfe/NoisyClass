import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/widgets/control_button.dart';
import 'package:noisyclass/ui/core/widgets/labeled_control_button.dart';

/// Turns the microphone off and on (and reconnects a lost one). Icon and
/// label say what pressing it will do.
class MicToggleButton extends StatelessWidget {
  const new({
    required this.status,
    required this.onPressed,
    this.showLabel = false,
    super.key,
  });

  final ListeningStatus status;
  final VoidCallback onPressed;

  /// Expanded layout: the label is visible next to the icon.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final on = status == ListeningStatus.listening;
    final icon = on ? Icons.mic_rounded : Icons.mic_off_rounded;
    final label = on ? l10n.micTurnOff : l10n.micTurnOn;

    return showLabel
        ? LabeledControlButton(icon: icon, label: label, onPressed: onPressed)
        : ControlButton(icon: icon, label: label, onPressed: onPressed);
  }
}
