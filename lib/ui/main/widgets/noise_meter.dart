import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/main/widgets/meter_status_line.dart';

/// Listens to the level and gives the meter one accessible label,
/// "Noise level: N out of 100", read when focused and never announced on
/// every change. [builder] arranges the number and the bar; `value` is null
/// when there is no level (microphone off, paused, gone).
class NoiseMeter extends StatelessWidget {
  const new({
    required this.status,
    required this.level,
    required this.builder,
    super.key,
  });

  final ListeningStatus status;
  final ValueListenable<double> level;
  final Widget Function(BuildContext context, int? value) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<double>(
      valueListenable: level,
      builder: (context, level, _) {
        final value = status == ListeningStatus.listening
            ? level.round()
            : null;
        return Semantics(
          container: true,
          label: value == null
              ? l10n.meterUnavailableSemantics(
                  MeterStatusLine.textFor(l10n, status),
                )
              : l10n.meterSemantics(value),
          child: ExcludeSemantics(child: builder(context, value)),
        );
      },
    );
  }
}
