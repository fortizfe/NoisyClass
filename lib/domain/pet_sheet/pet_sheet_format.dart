import 'dart:math' as math;

import 'package:noisyclass/domain/pet_sheet/pet_sheet_mode.dart';

/// The fixed rules of the NoisyClass Pet Sheet v1 format
/// (`docs/pet-sheet-v1.md`, plan 010): its states, limits and the two
/// numbers measured on every frame, the ground tolerance and the safety
/// margin. They live here and nowhere else.
abstract final class PetSheetFormat {
  static const int version = 1;

  /// States every sheet has, with the mode each one plays in.
  static const Map<String, PetSheetMode> requiredStates = {
    'walk': PetSheetMode.loop,
    'idle': PetSheetMode.loop,
    'sad-enter': PetSheetMode.once,
    'sad': PetSheetMode.loop,
    'sleep-enter': PetSheetMode.once,
    'sleep': PetSheetMode.loop,
  };

  /// States a sheet may leave out: the app mirrors `walk` and plays
  /// `sad-enter` backwards instead.
  static const Map<String, PetSheetMode> optionalStates = {
    'walk-left': PetSheetMode.loop,
    'sad-exit': PetSheetMode.once,
  };

  static const String trickPrefix = 'trick-';
  static const int minTricks = 2;
  static const int maxTricks = 4;

  static const int minCell = 64;
  static const int maxCell = 512;

  /// 1.625 times Codex's cell (192 × 208): the biggest sheet (12 frames,
  /// 12 rows) of it fits in [maxImageSide].
  static const int defaultCellWidth = 312;
  static const int defaultCellHeight = 338;

  static const int maxFrames = 12;
  static const int minDuration = 1;
  static const int maxDuration = 10000;

  static const int maxIdLength = 32;
  static const int maxNameLength = 40;
  static const int maxTextLength = 200;

  /// A pixel is part of the figure from this alpha up: fainter anti-aliased
  /// edges do not count for the ground or for an empty frame.
  static const int figureAlpha = 128;

  static final RegExp idPattern = RegExp(r'^[a-z][a-z0-9-]{0,31}$');
  static final RegExp trickPattern = RegExp(r'^trick-[a-z0-9]+(-[a-z0-9]+)*$');
  static final RegExp imagePattern = RegExp(
    r'^[A-Za-z0-9_-]+(\.[A-Za-z0-9_-]+)*\.(png|webp)$',
  );

  /// The largest side a sheet can have, within the texture limit of
  /// modest GPUs and of WebGL on phones (Flutter web decodes the whole
  /// image, whatever size is asked for). A bigger image is refused before
  /// it is decoded.
  static const int maxImageSide = 4096;

  static bool isTrick(String state) => trickPattern.hasMatch(state);

  /// The mode [state] must play in, or null if v1 has no such state.
  static PetSheetMode? modeOf(String state) =>
      requiredStates[state] ??
      optionalStates[state] ??
      (isTrick(state) ? PetSheetMode.once : null);

  /// How far above the ground line a figure's lowest pixel may be and still
  /// stand on it: 1 % of the cell's height, at least 2 px (5 px at 416).
  static int groundTolerance(int cellHeight) =>
      math.max(2, _percentCeil(cellHeight, 1));

  /// The band along a cell's edges that must stay empty: 2 % of its shorter
  /// side, at least 2 px (8 px at 384 × 416).
  static int safetyMargin(int cellWidth, int cellHeight) =>
      math.max(2, _percentCeil(math.min(cellWidth, cellHeight), 2));

  static int _percentCeil(int value, int percent) =>
      (value * percent + 99) ~/ 100;
}
