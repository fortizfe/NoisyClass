import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/l10n/app_localizations.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/playground/skins/sprite_atlas.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';
import 'package:noisyclass/ui/playground/widgets/ball_pointer_layer.dart';
import 'package:noisyclass/ui/playground/widgets/playground_painter.dart';

/// The play area: fills the space it is given with bouncing balls. Owns
/// the ticker, which runs only while the view model is awake; frames
/// repaint the painter without rebuilding widgets. For screen readers it is
/// one decorative node (the meter gives the level).
class PlaygroundView extends StatefulWidget {
  const new({required this.viewModel, super.key});

  final PlaygroundViewModel viewModel;

  @override
  State<PlaygroundView> createState() => _PlaygroundViewState();
}

class _PlaygroundViewState extends State<PlaygroundView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  Duration _lastTick = Duration.zero;
  SpriteAtlas? _atlas;

  @override
  void initState() {
    super.initState();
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
      _syncTicker();
    }
  }

  /// A new theme needs a new atlas.
  void _onSkin() {
    final atlas = _atlas;
    if (atlas != null && !identical(atlas.skin, widget.viewModel.skin)) {
      setState(() {});
    }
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
    widget.viewModel.skin,
    MediaQuery.devicePixelRatioOf(context),
    Theme.of(context).brightness,
  );

  SpriteAtlas _currentAtlas() {
    final atlas = _atlas;
    if (atlas != null && _atlasFits(atlas)) return atlas;
    atlas?.dispose();
    return _atlas = SpriteAtlas.build(
      skin: widget.viewModel.skin,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      brightness: Theme.of(context).brightness,
    );
  }

  @override
  void dispose() {
    _unlisten(widget.viewModel);
    _ticker.dispose();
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
              child: RepaintBoundary(
                child: CustomPaint(
                  size: constraints.biggest,
                  painter: PlaygroundPainter(
                    world: viewModel.world,
                    atlas: _currentAtlas(),
                    rolls: viewModel.skin.profile.rolls,
                    mood: viewModel.mood,
                    shake: viewModel.shake,
                    repaint: viewModel.frame,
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
