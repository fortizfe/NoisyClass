import 'package:material_ui/material_ui.dart';

/// [child] with a live region of its own: a 1×1 point in its top-left
/// corner whose [label] Android and the web speak when it changes (they
/// only announce a live region's label; `AnnounceOnChange` covers the other
/// platforms). Empty says nothing, so keep it empty until there is
/// something to say. A point in the corner, so touch exploration never
/// lands on it instead of [child].
class LiveRegionOverlay extends StatelessWidget {
  const new({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      Positioned(
        left: 0,
        top: 0,
        width: 1,
        height: 1,
        child: Semantics(
          liveRegion: true,
          label: label,
          child: const SizedBox.expand(),
        ),
      ),
    ],
  );
}
