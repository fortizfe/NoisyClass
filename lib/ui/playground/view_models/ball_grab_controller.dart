import 'package:flutter/gestures.dart';
import 'package:noisyclass/ui/core/theme/gesture_tokens.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

/// Hands on the balls (plan.md, HU-07): turns raw pointer events, in play
/// area coordinates, into grabs, drags, throws and taps. One entry per
/// pointer, so several fingers hold several balls at once.
///
/// - Down on a ball holds it where it was grabbed (no jump to the centre).
/// - Move drags it; it pushes the others.
/// - Up throws it with the pointer's velocity, limited to
///   [GestureTokens.throwSpeed] ([GestureTokens.reducedThrowSpeed] with
///   reduced motion): the drag hands its momentum over to the flight.
/// - A tap on empty space makes the balls on the floor jump.
class BallGrabController {
  new({required this._playground});

  final PlaygroundViewModel _playground;

  final Map<int, ({int ball, Offset offset, VelocityTracker tracker})> _grabs =
      {};
  final Map<int, ({Offset start, Duration time})> _taps = {};

  /// Whether [pointer] is holding a ball (the drag is the ball's, not the
  /// page's).
  bool holds(int pointer) => _grabs.containsKey(pointer);

  void down(PointerDownEvent event) {
    if (event.kind == PointerDeviceKind.mouse &&
        event.buttons != kPrimaryMouseButton) {
      return;
    }
    final world = _playground.world;
    final at = event.localPosition;
    final ball = world.hitTest(
      at.dx,
      at.dy,
      minRadius: event.kind == PointerDeviceKind.mouse
          ? 0
          : GestureTokens.touchTargetRadius,
    );
    if (ball < 0) {
      _taps[event.pointer] = (start: at, time: event.timeStamp);
      return;
    }
    world.pin(ball);
    _grabs[event.pointer] = (
      ball: ball,
      offset: at - Offset(world.x[ball], world.y[ball]),
      tracker: VelocityTracker.withKind(event.kind)
        ..addPosition(event.timeStamp, at),
    );
    _playground.wake();
  }

  void move(PointerMoveEvent event) {
    final tap = _taps[event.pointer];
    if (tap != null &&
        (event.localPosition - tap.start).distance >= GestureTokens.tapSlop) {
      _taps.remove(event.pointer);
    }
    final grab = _heldBy(event.pointer);
    if (grab == null) return;
    final at = event.localPosition;
    grab.tracker.addPosition(event.timeStamp, at);
    final target = at - grab.offset;
    _playground.world.dragTo(grab.ball, target.dx, target.dy);
    _playground.wake();
  }

  void up(PointerUpEvent event) {
    final tap = _taps.remove(event.pointer);
    if (tap != null &&
        event.timeStamp - tap.time < GestureTokens.tapTimeout &&
        (event.localPosition - tap.start).distance < GestureTokens.tapSlop) {
      final world = _playground.world;
      world.kickGrounded(GestureTokens.tapJumpShare * world.jumpSpeed);
      _playground.wake();
    }
    final grab = _heldBy(event.pointer);
    _grabs.remove(event.pointer);
    if (grab == null) return;
    grab.tracker.addPosition(event.timeStamp, event.localPosition);
    final limit = _playground.reducedMotion
        ? GestureTokens.reducedThrowSpeed
        : GestureTokens.throwSpeed;
    final velocity = grab.tracker
        .getVelocity()
        .clampMagnitude(0, limit)
        .pixelsPerSecond;
    _playground.world.release(grab.ball, velocity.dx, velocity.dy);
    _playground.wake();
  }

  void cancel(PointerCancelEvent event) {
    _taps.remove(event.pointer);
    final grab = _heldBy(event.pointer);
    _grabs.remove(event.pointer);
    if (grab == null) return;
    _playground.world.release(grab.ball, 0, 0);
    _playground.wake();
  }

  /// The grab of [pointer], unless its ball went away (the area shrank).
  ({int ball, Offset offset, VelocityTracker tracker})? _heldBy(int pointer) {
    final grab = _grabs[pointer];
    if (grab == null) return null;
    if (grab.ball < _playground.world.count) return grab;
    _grabs.remove(pointer);
    return null;
  }
}
