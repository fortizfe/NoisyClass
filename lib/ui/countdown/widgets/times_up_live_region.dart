import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/widgets/live_region_overlay.dart';

/// "Time's up!" for Android and the web (plan 012, HU-03): [child] with a
/// [LiveRegionOverlay] that holds [message] while [over], but only for an
/// end this widget saw happen: once [timesUp] changes after it mounts.
///
/// Those readers speak a live region whose label differs from the last one
/// they spoke, and a new node has spoken none; so a ribbon mounted again
/// already over (the 840 breakpoint, the countdown turned off and on) keeps
/// its label empty and says nothing.
class TimesUpLiveRegion extends StatefulWidget {
  const new({
    required this.message,
    required this.timesUp,
    required this.over,
    required this.child,
    super.key,
  });

  final String message;

  /// The view model's count of ends.
  final int timesUp;

  /// Ending or finished.
  final bool over;
  final Widget child;

  @override
  State<TimesUpLiveRegion> createState() => _TimesUpLiveRegionState();
}

class _TimesUpLiveRegionState extends State<TimesUpLiveRegion> {
  /// Read here, not lazily: the label only reads it once over.
  late final int _mountedTimesUp;

  @override
  void initState() {
    super.initState();
    _mountedTimesUp = widget.timesUp;
  }

  @override
  Widget build(BuildContext context) => LiveRegionOverlay(
    label: widget.over && widget.timesUp != _mountedTimesUp
        ? widget.message
        : '',
    child: widget.child,
  );
}
