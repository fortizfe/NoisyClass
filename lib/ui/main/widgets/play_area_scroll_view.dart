import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/app_spacing.dart';

/// [header] on top and [playArea] filling the rest of the screen. When the
/// header is too tall to leave [AppSpacing.playAreaMinHeight] (large text
/// in a short window), the play area keeps that height and the screen
/// scrolls. When everything fits there is nothing to scroll, so no drag
/// gesture is taken from the play area.
class PlayAreaScrollView extends StatelessWidget {
  const new({required this.header, required this.playArea, super.key});

  final Widget header;
  final Widget playArea;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: header),
        SliverLayoutBuilder(
          builder: (context, constraints) => SliverToBoxAdapter(
            child: SizedBox(
              height: math.max(
                AppSpacing.playAreaMinHeight,
                constraints.viewportMainAxisExtent -
                    constraints.precedingScrollExtent,
              ),
              child: playArea,
            ),
          ),
        ),
      ],
    );
  }
}
