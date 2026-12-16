/// 4-pt spacing scale and fixed sizes of design.md §2.4.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 44;

  static const double screenCompact = md;
  static const double screenExpanded = xl;

  /// Minimum touch target on every platform (44 pt iOS and 48 dp Android).
  static const double minTarget = 48;

  /// Icon inside a control button.
  static const double controlIcon = 22;

  /// The stars' badge (plan 005): the ring's outer size, its stroke and the
  /// star inside.
  static const double starBadge = 32;
  static const double starRing = 3;
  static const double starIcon = 20;

  /// The countdown ribbon (plan 012, design.md §1): segment height and the
  /// gap between segments, expanded and compact (radius: half the height)…
  static const double countdownSegmentExpanded = 12;
  static const double countdownSegmentCompact = 8;
  static const double countdownSegmentGapExpanded = 6;
  static const double countdownSegmentGapCompact = 3;

  /// …the time's capsule: its contour and its shortest height…
  static const double countdownPillBorder = 2;
  static const double countdownPillMinHeight = 32;

  /// …and the width of the control's popover (expanded).
  static const double countdownControlWidth = 320;

  /// Height of the primary capsule button.
  static const double capsuleButtonHeight = 56;

  /// Widest the start screen content gets in the expanded layout.
  static const double startMaxWidth = 480;

  /// Reading column of the teacher guide: about 70 characters of body
  /// text (plan 020, design.md §2).
  static const double manualMaxWidth = 680;

  /// Meter bar thickness.
  static const double meterBarCompact = 14;
  static const double meterBarExpanded = 24;

  /// Shortest the play area gets; below it the main screen scrolls
  /// (large text in a short window).
  static const double playAreaMinHeight = 160;

  /// The divider between the counters and the buttons of the expanded
  /// meter strip (plan 007 HU-02).
  static const double stripDividerWidth = 1;
  static const double stripDividerHeight = 32;

  /// Widest the alert capsule gets, as a share of the play area (HU-03).
  static const double alertWidthShare = 0.9;

  /// Threshold pill over the meter (plan 007 HU-01): a capsule at least
  /// this tall (it grows with the text), with this contour outside it…
  static const double thresholdPillHeight = 32;
  static const double thresholdMarkerOutline = 1.5;

  /// …and a vertical mark inside it, at the exact value.
  static const double thresholdMarkWidth = 3;
  static const double thresholdMarkHeight = 16;

  /// Focus ring: 2 px wide, 2 px away from the control.
  static const double focusRingWidth = 2;
  static const double focusRingGap = 2;

  /// Settings: side panel width (expanded) and share of the screen height
  /// the bottom sheet takes (compact).
  static const double settingsPanelWidth = 400;
  static const double settingsSheetHeightFactor = 0.92;

  /// Shortest the side panel gets; in a short window it rises over the
  /// meter strip rather than shrink below this.
  static const double settingsPanelMinHeight = 360;

  /// The handle on top of the settings sheet.
  static const double sheetHandleWidth = 36;
  static const double sheetHandleHeight = 5;

  /// Height of a theme preview in the theme picker.
  static const double themePreviewHeight = 64;

  // HU-13: the fox of the "Little fox" theme.

  /// The fox is never shorter than this (a phone). Its height is a share
  /// of the play area's height, the "Pet size" setting (plan 002, HU-02).
  static const double petMinHeight = 80;
}
