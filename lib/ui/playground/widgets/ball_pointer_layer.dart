import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/playground/view_models/ball_grab_controller.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

/// Hands on the balls over [child] (the play area): raw pointer events,
/// one per finger, to a [BallGrabController]. A [Listener] does not enter
/// the gesture arena, and the controls are never under it, so they always
/// get their taps. Decorative: nothing essential depends on it.
class BallPointerLayer extends StatefulWidget {
  const new({required this.viewModel, required this.child, super.key});

  final PlaygroundViewModel viewModel;
  final Widget child;

  @override
  State<BallPointerLayer> createState() => _BallPointerLayerState();
}

class _BallPointerLayerState extends State<BallPointerLayer> {
  late BallGrabController _hands = BallGrabController(
    playground: widget.viewModel,
  );

  @override
  void didUpdateWidget(BallPointerLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      _hands = BallGrabController(playground: widget.viewModel);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) => _hands.down(event),
      onPointerMove: (event) => _hands.move(event),
      onPointerUp: (event) => _hands.up(event),
      onPointerCancel: (event) => _hands.cancel(event),
      child: widget.child,
    );
  }
}
