import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/ui/core/theme/landscape_details.dart';

/// The colours only the fawn's snowy Christmas forest has (plan 019,
/// HU-02), by day or by night, or a blend of both ([lerpTo]): the edge of
/// the snowy ground, the Christmas tree with its baubles, lights and star,
/// the gifts and the log cabin. The rest (sky, firs, the snow on them and
/// on the roof, the falling snow, the ground) is in the `LandscapePalette`
/// that holds it.
class SnowyForestPalette extends LandscapeDetails {
  const new({
    required this.snowShade,
    required this.trunk,
    required this.christmasTree,
    required this.ornament,
    required this.star,
    required this.lights,
    required this.glow,
    required this.giftA,
    required this.giftB,
    required this.ribbon,
    required this.wood,
    required this.woodDark,
    required this.window,
  });

  /// This at 0, [other] (of the same landscape) at 1, every colour in
  /// between.
  @override
  SnowyForestPalette lerpTo(LandscapeDetails other, double t) {
    final b = other as SnowyForestPalette;
    if (t <= 0) return this;
    if (t >= 1) return b;
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;
    return SnowyForestPalette(
      snowShade: mix(snowShade, b.snowShade),
      trunk: mix(trunk, b.trunk),
      christmasTree: mix(christmasTree, b.christmasTree),
      ornament: mix(ornament, b.ornament),
      star: mix(star, b.star),
      lights: mix(lights, b.lights),
      glow: mix(glow, b.glow),
      giftA: mix(giftA, b.giftA),
      giftB: mix(giftB, b.giftB),
      ribbon: mix(ribbon, b.ribbon),
      wood: mix(wood, b.wood),
      woodDark: mix(woodDark, b.woodDark),
      window: mix(window, b.window),
    );
  }

  /// The far edge of the snowy ground, a shade darker than the snow.
  final Color snowShade;

  /// The trunks of the near firs and of the Christmas tree.
  final Color trunk;

  /// The Christmas tree.
  final Color christmasTree;

  /// The baubles on the Christmas tree, matte.
  final Color ornament;

  /// The star on top of the Christmas tree.
  final Color star;

  /// The Christmas tree's lights: off and pale by day, warm by night.
  final Color lights;

  /// The still halo round the lights, the star and the window: none by
  /// day, warm by night. Nothing blinks.
  final Color glow;

  /// One wrapping paper of the gifts under the tree.
  final Color giftA;

  /// The other wrapping paper.
  final Color giftB;

  /// The gifts' ribbons and bows.
  final Color ribbon;

  /// The cabin's log walls.
  final Color wood;

  /// The cabin's planks, door, chimney and the edge of its roof.
  final Color woodDark;

  /// The cabin's window: pale glass by day, a warm light by night.
  final Color window;
}
