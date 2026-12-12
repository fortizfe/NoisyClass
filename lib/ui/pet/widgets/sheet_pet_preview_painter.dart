import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';
import 'package:noisyclass/ui/core/theme/landscape_palette.dart';
import 'package:noisyclass/ui/pet/widgets/landscape_painter.dart';
import 'package:noisyclass/ui/pet/widgets/pet_landscape.dart';

/// The still preview of a pet drawn from its sheet in the theme picker
/// (plan 010, HU-03): the first frame of `idle`, standing in the middle,
/// on a small copy of its [landscape] ([night]: day or night). It draws
/// the sheet's [PetSheetRepository.preview], never the whole sheet (plan
/// 011, HU-04). While it loads, only the landscape; it repaints when the
/// preview arrives.
class SheetPetPreviewPainter extends CustomPainter {
  new({required this.sheet, required this.landscape, this.night = 0})
    : super(repaint: sheet);

  final PetSheetRepository sheet;
  final PetLandscape landscape;

  /// 0: by day (light theme); 1: by night (dark theme).
  final double night;

  /// The landscape's palette at [night].
  LandscapePalette get palette => landscape.palette(night);

  @override
  void paint(Canvas canvas, Size size) {
    LandscapePainter(landscape: landscape, night: night).paint(canvas, size);
    final loaded = sheet.preview;
    if (loaded == null) return;
    final manifest = loaded.manifest;
    final cellWidth = manifest.cellWidth.toDouble();
    final cellHeight = manifest.cellHeight.toDouble();
    // The box goes from the top of the cell to the ground line, as in the
    // play area.
    final height = size.height * 0.8;
    final width = height * manifest.cellWidth / manifest.groundLine;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawImageRect(
        loaded.image,
        Rect.fromLTWH(0, 0, cellWidth, cellHeight),
        Rect.fromLTWH(
          (size.width - width) / 2,
          size.height - height,
          width,
          height * manifest.cellHeight / manifest.groundLine,
        ),
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(SheetPetPreviewPainter oldDelegate) =>
      oldDelegate.night != night ||
      !identical(oldDelegate.sheet, sheet) ||
      !identical(oldDelegate.landscape, landscape);
}
