import 'package:material_ui/material_ui.dart';

/// Colour roles of design.md §2.1 (light / dark). The only place with colour
/// values; read them with `context.appColors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const new({
    required this.canvas,
    required this.glass,
    required this.glassSolid,
    required this.glassEdge,
    required this.highContrastEdge,
    required this.labelPrimary,
    required this.labelSecondary,
    required this.accent,
    required this.onAccent,
    required this.over,
    required this.onOver,
    required this.destructiveOnGlass,
    required this.meterTrack,
    required this.meterTrackHighContrast,
    required this.shadow,
    required this.shadowLarge,
    required this.glassHighlight,
    required this.thresholdMarkerOutline,
    required this.groupFill,
    required this.scrim,
    required this.star,
    required this.countdownGreen,
    required this.countdownAmber,
    required this.countdownSpent,
  });

  static const AppColors light = AppColors(
    canvas: Color(0xFFF2F2F7),
    glass: Color(0xCCFFFFFF),
    glassSolid: Color(0xFFFFFFFF),
    glassEdge: Color(0x0F000000),
    highContrastEdge: Color(0x80000000),
    labelPrimary: Color(0xFF000000),
    labelSecondary: Color(0xC73C3C43),
    accent: Color(0xFF0066D6),
    onAccent: Color(0xFFFFFFFF),
    over: Color(0xFFD70015),
    onOver: Color(0xFFFFFFFF),
    destructiveOnGlass: Color(0xFFAD000E),
    meterTrack: Color(0x33787880),
    meterTrackHighContrast: Color(0x73787880),
    shadow: Color(0x14000000),
    shadowLarge: Color(0x1F000000),
    glassHighlight: Color(0x99FFFFFF),
    thresholdMarkerOutline: Color(0xFFFFFFFF),
    groupFill: Color(0x1F767680),
    scrim: Color(0x33000000),
    star: Color(0xFF9A5F00),
    countdownGreen: Color(0xFF1E7B34),
    countdownAmber: Color(0xFFA84B00),
    countdownSpent: Color(0xFF8E8E93),
  );

  static const AppColors dark = AppColors(
    canvas: Color(0xFF000000),
    glass: Color(0xCC1C1C1E),
    glassSolid: Color(0xFF1C1C1E),
    glassEdge: Color(0x1AFFFFFF),
    highContrastEdge: Color(0x80FFFFFF),
    labelPrimary: Color(0xFFFFFFFF),
    labelSecondary: Color(0xB3EBEBF5),
    accent: Color(0xFF409CFF),
    onAccent: Color(0xFF000000),
    over: Color(0xFFFF6961),
    onOver: Color(0xFF000000),
    destructiveOnGlass: Color(0xFFFFA8A1),
    meterTrack: Color(0x5C787880),
    meterTrackHighContrast: Color(0x73787880),
    shadow: Color(0x66000000),
    shadowLarge: Color(0x66000000),
    glassHighlight: Color(0x00FFFFFF),
    thresholdMarkerOutline: Color(0xFF000000),
    groupFill: Color(0x3D767680),
    scrim: Color(0x33000000),
    star: Color(0xFFFFD60A),
    countdownGreen: Color(0xFF30D158),
    countdownAmber: Color(0xFFFF9F0A),
    countdownSpent: Color(0xFF6C6C70),
  );

  /// A disabled control (busy while asking for the permission).
  static const double disabledOpacity = 0.4;

  /// The threshold pill's fill with the alert off (D7, plan 007 HU-01);
  /// its text, mark and contour stay opaque (≥ 4.5:1).
  static const double thresholdDimmedOpacity = 0.6;

  /// The countdown's time (plan 012): its capsule is filled with the
  /// phase colour at this opacity, under a 2 px contour of it.
  static const double countdownPillFillOpacity = 0.08;

  /// Ball tones of design.md §2.2 (decorative; same in both modes).
  static const List<Color> ballPalette = [
    Color(0xFFFF3B30),
    Color(0xFFFF9500),
    Color(0xFFFFCC00),
    Color(0xFF34C759),
    Color(0xFF00C7BE),
    Color(0xFF32ADE6),
    Color(0xFF0062CC),
    Color(0xFF5856D6),
    Color(0xFF8944AB),
    Color(0xFFFF2D55),
  ];

  /// Coloured balls art (design.md §5): the tone darkens towards the bottom
  /// right by [ballShadeAmount] of [ballShade]…
  static const Color ballShade = Color(0xFF000000);
  static const double ballShadeAmount = 0.12;

  /// …with a white specular highlight at 55 % top left…
  static const Color ballHighlight = Color(0x8CFFFFFF);

  /// …and a subtle inner rim.
  static const Color ballRim = Color(0x1A000000);

  /// Ink of the faces drawn on balls: the frowning brows of every theme's
  /// angry look (HU-03, design.md §5), eyes and mouths.
  static const Color ballInk = Color(0xFF1C1C1E);

  final Color canvas;

  /// Translucent glass fill (80 %).
  final Color glass;

  /// Glass with high contrast on.
  final Color glassSolid;

  /// 0.5 px glass border.
  final Color glassEdge;

  /// 1 px border of solid glass with high contrast on.
  final Color highContrastEdge;
  final Color labelPrimary;
  final Color labelSecondary;

  /// Interactive elements, meter fill and focus ring.
  final Color accent;
  final Color onAccent;

  /// Over the threshold (HU-03) and destructive actions.
  final Color over;
  final Color onOver;

  /// Destructive text over glass ("Reset settings"): 4.5:1 over the glass
  /// whatever is behind it, black or white (the balls pile up there).
  final Color destructiveOnGlass;
  final Color meterTrack;
  final Color meterTrackHighContrast;
  final Color shadow;

  /// Shadow of big floating glass (the alert capsule).
  final Color shadowLarge;

  /// Light catching the top edge of floating glass (light mode only).
  final Color glassHighlight;

  /// The threshold pill's text, mark and contour: white in light mode,
  /// black in dark, so the pill stands out against the bar's fill and its
  /// text stays readable even dimmed (design.md §2.1, plan 007 HU-01).
  final Color thresholdMarkerOutline;

  /// Fill of the threshold pill on the meter (HU-03, plan 007 HU-01).
  Color get thresholdMarker => labelPrimary;

  /// Decorative divider (plan 007 HU-02): between the counters and the
  /// buttons of the expanded strip. No contrast requirement.
  Color get separator => meterTrack;

  /// Grouped rows over glass (settings sections).
  final Color groupFill;

  /// Dims the screen behind the compact settings sheet (α 0.2).
  final Color scrim;

  /// The stars (plan 005): the star and its progress ring, 3:1 over the
  /// glass.
  final Color star;

  /// The countdown (plan 012, design.md §2): what is left while more than
  /// half is left, and from half on (the last fifth is [over]); text 4.5:1
  /// over its capsule, segments 3:1 over the glass.
  final Color countdownGreen;
  final Color countdownAmber;

  /// The time already gone, and the whole ribbon once finished: 3:1 over
  /// the glass.
  final Color countdownSpent;

  Color get focusRing => accent;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      canvas: mix(canvas, other.canvas),
      glass: mix(glass, other.glass),
      glassSolid: mix(glassSolid, other.glassSolid),
      glassEdge: mix(glassEdge, other.glassEdge),
      highContrastEdge: mix(highContrastEdge, other.highContrastEdge),
      labelPrimary: mix(labelPrimary, other.labelPrimary),
      labelSecondary: mix(labelSecondary, other.labelSecondary),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      over: mix(over, other.over),
      onOver: mix(onOver, other.onOver),
      destructiveOnGlass: mix(destructiveOnGlass, other.destructiveOnGlass),
      meterTrack: mix(meterTrack, other.meterTrack),
      meterTrackHighContrast: mix(
        meterTrackHighContrast,
        other.meterTrackHighContrast,
      ),
      shadow: mix(shadow, other.shadow),
      shadowLarge: mix(shadowLarge, other.shadowLarge),
      glassHighlight: mix(glassHighlight, other.glassHighlight),
      thresholdMarkerOutline: mix(
        thresholdMarkerOutline,
        other.thresholdMarkerOutline,
      ),
      groupFill: mix(groupFill, other.groupFill),
      scrim: mix(scrim, other.scrim),
      star: mix(star, other.star),
      countdownGreen: mix(countdownGreen, other.countdownGreen),
      countdownAmber: mix(countdownAmber, other.countdownAmber),
      countdownSpent: mix(countdownSpent, other.countdownSpent),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
