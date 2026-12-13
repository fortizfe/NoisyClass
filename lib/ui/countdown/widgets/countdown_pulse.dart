import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';

/// The countdown's red pulse after 00:00 (plan 012, HU-03, design.md §14):
/// one opacity for the whole row, so the segments, the clock and the
/// time's capsule beat together. [builder] gets it.
///
/// [active] and motion allowed: from 1 to
/// [MotionTokens.countdownPulseMinOpacity] in [MotionTokens.countdownPulse]
/// and back as long ([MotionTokens.countdownPulseCurve]), over and over,
/// starting at 1. Otherwise, or as soon as reduced motion is asked for
/// (by the system or the app), it stays at 1: solid red.
class CountdownPulse extends StatefulWidget {
  const new({required this.active, required this.builder, super.key});

  /// The countdown is ending.
  final bool active;

  final Widget Function(BuildContext context, Animation<double> opacity)
  builder;

  @override
  State<CountdownPulse> createState() => _CountdownPulseState();
}

class _CountdownPulseState extends State<CountdownPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: MotionTokens.countdownPulse,
  );
  late final Animation<double> _opacity =
      Tween<double>(
        begin: 1,
        end: MotionTokens.countdownPulseMinOpacity,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: MotionTokens.countdownPulseCurve,
        ),
      );
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = isReducedMotion(context);
    _sync();
  }

  @override
  void didUpdateWidget(CountdownPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.active && !_reduced) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _opacity);
}
