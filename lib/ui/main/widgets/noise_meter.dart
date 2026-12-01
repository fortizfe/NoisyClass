import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/alert/over_threshold.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/main/widgets/meter_status_line.dart';

/// Listens to the level and gives the meter one accessible label,
/// "Noise level: N out of 100" (", above the threshold" past it, HU-03),
/// read when focused and never announced on every change. [builder]
/// arranges the number and its caption; `value` is null when there is no
/// level (microphone off, paused, gone).
class NoiseMeter extends StatelessWidget {
  const new({
    required this.status,
    required this.level,
    required this.threshold,
    required this.alertEnabled,
    required this.builder,
    super.key,
  });

  final ListeningStatus status;
  final ValueListenable<double> level;
  final int threshold;
  final bool alertEnabled;
  final Widget Function(BuildContext context, int? value) builder;

  /// The level shown: null when not listening.
  static int? valueOf(ListeningStatus status, double level) =>
      status == ListeningStatus.listening ? shownLevel(level) : null;

  /// Past the threshold, with the alert on (a dimmed threshold is not one).
  /// The same rule as the alert ([isOverThreshold]).
  static bool isOver(
    int? value, {
    required int threshold,
    required bool alertEnabled,
  }) =>
      alertEnabled &&
      value != null &&
      isOverThreshold(value.toDouble(), threshold);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<double>(
      valueListenable: level,
      builder: (context, level, _) {
        final value = valueOf(status, level);
        return Semantics(
          container: true,
          label: value == null
              ? l10n.meterUnavailableSemantics(
                  MeterStatusLine.textFor(l10n, status),
                )
              : isOver(value, threshold: threshold, alertEnabled: alertEnabled)
              ? l10n.thresholdAboveSemantics(value)
              : l10n.meterSemantics(value),
          child: ExcludeSemantics(child: builder(context, value)),
        );
      },
    );
  }
}
