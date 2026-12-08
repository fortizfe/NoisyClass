import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/playground/view_models/ball_grab_controller.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/held_ball_gesture_recognizer.dart';

/// Hands on the balls over [child] (the play area): raw pointer events,
/// one per finger, to a [BallGrabController]. A [Listener] does not enter
/// the gesture arena, and the controls are never under it, so they always
/// get their taps; only a finger that holds a ball claims its drag
/// ([HeldBallGestureRecognizer]), so a scrolling page stays still under
/// it. Decorative: nothing essential depends on it.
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
    // The inner Listener sees each down first; then a pointer that took a
    // ball claims its drag before the page can scroll with it.
    return RawGestureDetector(
      gestures: {
        HeldBallGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<HeldBallGestureRecognizer>(
              () => HeldBallGestureRecognizer(
                holds: (pointer) => _hands.holds(pointer),
                debugOwner: this,
              ),
              (_) {},
            ),
      },
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) => _hands.down(event),
        onPointerMove: (event) => _hands.move(event),
        onPointerUp: (event) => _hands.up(event),
        onPointerCancel: (event) => _hands.cancel(event),
        child: widget.child,
      ),
    );
  }
}
