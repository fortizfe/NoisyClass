import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/domain/models/listening_status.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/main/widgets/meter_bar.dart';
import 'package:noisyclass/ui/main/widgets/noise_meter.dart';
import 'package:noisyclass/ui/main/widgets/threshold_label.dart';
import 'package:noisyclass/ui/main/widgets/threshold_slider.dart';

/// The meter bar with the threshold marker over it and its label below
/// (HU-03). The bar turns to "over" past the threshold; the caption and
/// the meter's label say so in words too.
class MeterTrack extends StatelessWidget {
  const new({
    required this.status,
    required this.level,
    required this.thickness,
    required this.threshold,
    required this.alertEnabled,
    required this.onThresholdChanged,
    super.key,
  });

  final ListeningStatus status;
  final ValueListenable<double> level;
  final double thickness;
  final int threshold;
  final bool alertEnabled;
  final ValueChanged<int> onThresholdChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // As tall as a touch target, the bar centred in it.
        SizedBox(
          height: AppSpacing.minTarget,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ValueListenableBuilder<double>(
                valueListenable: level,
                builder: (context, level, _) {
                  final value = NoiseMeter.valueOf(status, level);
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ThresholdSlider.inset,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: MeterBar(
                        value: value,
                        thickness: thickness,
                        over: NoiseMeter.isOver(
                          value,
                          threshold: threshold,
                          alertEnabled: alertEnabled,
                        ),
                      ),
                    ),
                  );
                },
              ),
              ThresholdSlider(
                threshold: threshold,
                alertEnabled: alertEnabled,
                barThickness: thickness,
                onChanged: onThresholdChanged,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ThresholdSlider.inset,
          ),
          child: ThresholdLabel(
            threshold: threshold,
            alertEnabled: alertEnabled,
          ),
        ),
      ],
    );
  }
}
