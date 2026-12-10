import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/playground/skins/ball_skin.dart';
import 'package:noisyclass/ui/playground/skins/sprite_atlas.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/ball_pointer_layer.dart';
import 'package:noisyclass/ui/playground/widgets/playground_painter.dart';

/// The play area: fills the space it is given with bouncing balls. Owns
/// the ticker, which runs only while the view model is awake; frames (and
/// changes of mood) repaint the painter without rebuilding widgets. A new
/// theme fades the balls out and back in (HU-08). For screen readers it is
/// one decorative node (the meter gives the level).
class PlaygroundView extends StatefulWidget {
  const new({required this.viewModel, super.key});

  final PlaygroundViewModel viewModel;

  @override
  State<PlaygroundView> createState() => _PlaygroundViewState();
}

class _PlaygroundViewState extends State<PlaygroundView>
    with TickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  Duration _lastTick = Duration.zero;
  SpriteAtlas? _atlas;

  /// The theme on screen: it lags behind the view model's while the balls
  /// fade out.
  late BallSkin _shown;

  /// Opacity of the balls while the theme changes. Also with reduced
  /// motion (opacity only, design.md §7), so it ignores the system's
  /// "disable animations" speed-up.
  late final AnimationController _swap = AnimationController(
    vsync: this,
    value: 1,
    duration: MotionTokens.themeSwapIn,
    reverseDuration: MotionTokens.themeSwapOut,
    animationBehavior: AnimationBehavior.preserve,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _swap,
    curve: MotionTokens.themeSwapCurve,
  );

  @override
  void initState() {
    super.initState();
    _shown = widget.viewModel.skin;
    // Coming on screen (also after a pet): calm, whatever alerts the balls
    // never showed (plan 006).
    widget.viewModel.show();
    _listen(widget.viewModel);
    _syncTicker();
  }

  void _listen(PlaygroundViewModel viewModel) {
    viewModel.addListener(_onSkin);
    viewModel.awake.addListener(_syncTicker);
  }

  void _unlisten(PlaygroundViewModel viewModel) {
    viewModel.removeListener(_onSkin);
    viewModel.awake.removeListener(_syncTicker);
    viewModel.hideTilt();
  }

  @override
  void didUpdateWidget(PlaygroundView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.viewModel, widget.viewModel)) {
      _unlisten(oldWidget.viewModel);
      _listen(widget.viewModel);
      _shown = widget.viewModel.skin;
      _swap.value = 1;
      _syncTicker();
    }
  }

  /// A new theme: the balls fade out, the new theme (and its atlas) is put
  /// in while they are invisible, and they fade in. Back to the theme on
  /// screen half way: they just fade back in.
  void _onSkin() {
    if (identical(widget.viewModel.skin, _shown)) {
      if (_swap.status == AnimationStatus.reverse) _swap.forward();
      return;
    }
    unawaited(_swap.reverse().then((_) => _showNewSkin()));
  }

  void _showNewSkin() {
    if (!mounted) return;
    setState(() => _shown = widget.viewModel.skin);
    _swap.forward();
  }

  void _syncTicker() {
    if (widget.viewModel.isAwake && !_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    } else if (!widget.viewModel.isAwake && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final dt =
        (elapsed - _lastTick).inMicroseconds / Duration.microsecondsPerSecond;
    _lastTick = elapsed;
    widget.viewModel.advance(dt);
  }

  bool _atlasFits(SpriteAtlas atlas) => atlas.matches(
    _shown,
    MediaQuery.devicePixelRatioOf(context),
    Theme.of(context).brightness,
  );

  SpriteAtlas _currentAtlas() {
    final atlas = _atlas;
    if (atlas != null && _atlasFits(atlas)) return atlas;
    atlas?.dispose();
    return _atlas = SpriteAtlas.build(
      skin: _shown,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      brightness: Theme.of(context).brightness,
    );
  }

  @override
  void dispose() {
    _unlisten(widget.viewModel);
    _ticker.dispose();
    _swap.dispose();
    _atlas?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel
      ..reducedMotion = isReducedMotion(context)
      ..showTilt(
        landscape: MediaQuery.orientationOf(context) == Orientation.landscape,
      );
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).playgroundSemantics,
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            viewModel.resize(constraints.maxWidth, constraints.maxHeight);
            return BallPointerLayer(
              viewModel: viewModel,
              child: FadeTransition(
                opacity: _opacity,
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: constraints.biggest,
                    painter: PlaygroundPainter(
                      world: viewModel.world,
                      atlas: _currentAtlas(),
                      rolls: _shown.profile.rolls,
                      mood: viewModel.mood,
                      shake: viewModel.shake,
                      // A new mood paints without waking the ticker: the
                      // balls may calm down while asleep (plan 006).
                      repaint: Listenable.merge([
                        viewModel.frame,
                        viewModel.mood,
                      ]),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
