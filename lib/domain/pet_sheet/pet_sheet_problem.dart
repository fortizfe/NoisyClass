/// What is wrong with a pet sheet or its manifest.
enum PetSheetProblem {
  /// The manifest is not a JSON object.
  notJson,
  missingField,

  /// A field with the wrong type or out of range.
  badValue,
  missingState,
  unknownState,
  duplicateState,
  wrongMode,

  /// Fewer than 2 or more than 4 tricks.
  trickCount,

  /// Not exactly one gentle trick.
  gentleCount,

  /// The image is not columns × cell by rows × cell.
  imageSize,

  /// A declared frame with no figure pixel.
  emptyFrame,

  /// A cell after a row's last frame that is not fully transparent.
  strayPixels,

  /// A transparent pixel that still has a colour.
  hiddenColour,

  /// Part of the figure under the ground line.
  belowGround,

  /// A figure that floats above the ground line where it must stand on it.
  offGround,

  /// Something within the safety margin of the cell's edge.
  touchesEdge,
}
