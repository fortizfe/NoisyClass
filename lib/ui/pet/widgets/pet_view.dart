import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_breakpoints.dart';
import 'package:noisyclass/ui/core/theme/app_radii.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';
import 'package:noisyclass/ui/core/theme/motion_tokens.dart';
import 'package:noisyclass/ui/core/widgets/reduced_motion.dart';
import 'package:noisyclass/ui/pet/view_models/pet_view_model.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_layer.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';

/// The play area of a pet theme (the fox, HU-13; the bunny, plan 003): the
/// pet on its floor, drawn by [painter]. Owns the ticker, which runs while
/// it is shown (the pet is always alive: walking, crying or breathing
/// asleep); frames repaint the painter without rebuilding widgets. A tap on
/// the pet makes it do a trick. For screen readers it is one decorative
/// node, read as [label] (the meter gives the level).
///
/// Plan 002, HU-03: the pet walks in a rounded window with the margin of
/// the meter strip, over its landscape (day in the light theme, night in
/// the dark one, with a short fade between them). The landscape has layers
/// of its own: the pet's frames do not repaint them, and the hills only
/// repaint while the night moves (HU-04).
class PetView extends StatefulWidget {
  const new({
    required this.viewModel,
    required this.painter,
    required this.landscape,
    required this.label,
    super.key,
  });

  final PetViewModel<Object> viewModel;

  /// Paints the pet on each of [viewModel]'s frames.
  final CustomPainter painter;

  /// The pet's own hills and palettes (plan 003, HU-02); the sky is shared.
  final PetLandscape landscape;

  final String label;

  @override
  State<PetView> createState() => _PetViewState();
}

class _PetViewState extends State<PetView> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  /// The view model this view was shown on: the one [dispose] hides, even
  /// if the widget is ever given another one.
  PetViewModel<Object>? _shownOn;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion first: coming on screen, the sky settles where the
    // pet and the current settings lead (plan 002, HU-04). Once per view;
    // the view model only resets the pet for the first view it has, not
    // for the one of the other layout (plan 006, HU-02).
    widget.viewModel.reducedMotion = isReducedMotion(context);
    _shownOn ??= widget.viewModel..show();
  }

  void _onTick(Duration elapsed) {
    final dt =
        (elapsed - _lastTick).inMicroseconds / Duration.microsecondsPerSecond;
    _lastTick = elapsed;
    widget.viewModel.advance(dt);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _shownOn?.hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel
      ..reducedMotion = isReducedMotion(context);
    final margin = AppBreakpoints.isExpanded(context)
        ? AppSpacing.screenExpanded
        : AppSpacing.screenCompact;
    final night = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      container: true,
      label: widget.label,
      child: ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.all(margin),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.panel),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // The landscape's layers, each repainting on its own
                // (plan 002, HU-04): the sky and the sun with the sky's
                // frames, the hills only while the night moves.
                TweenAnimationBuilder<double>(
                  tween: Tween(end: night ? 1 : 0),
                  duration: MotionTokens.landscapeFade,
                  curve: MotionTokens.themeSwapCurve,
                  builder: (context, t, _) {
                    Widget layer(LandscapeLayer layer, Listenable repaint) =>
                        RepaintBoundary(
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: LandscapePainter(
                              landscape: widget.landscape,
                              night: t,
                              sky: viewModel.sky,
                              layers: {layer},
                              repaint: repaint,
                            ),
                          ),
                        );
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        layer(LandscapeLayer.sky, viewModel.skyFrame),
                        layer(LandscapeLayer.hills, viewModel.nightFrame),
                        // Plan 019, HU-02: only where it snows, falling
                        // with the sky's frames.
                        if (widget.landscape.snowfall != null)
                          layer(LandscapeLayer.snow, viewModel.skyFrame),
                        layer(LandscapeLayer.orb, viewModel.skyFrame),
                      ],
                    );
                  },
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    viewModel.resize(
                      constraints.maxWidth,
                      constraints.maxHeight,
                    );
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (details) =>
                          viewModel.tap(details.localPosition),
                      child: RepaintBoundary(
                        child: CustomPaint(
                          size: constraints.biggest,
                          painter: widget.painter,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
