import 'dart:io';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';

/// Every frame of a sheet, row by row at half size, to check it at a
/// glance: a light checkerboard shows what is transparent, a grey line each
/// cell's edge, a red one the ground line, and on the left each row's
/// state, mode and whether it is the gentle trick.
abstract final class PetSheetContactSheet {
  static const double _label = 200;
  static const double _gap = 12;
  static const double _header = 40;
  static const double _square = 8;

  static const Color _paper = Color(0xFFFFFFFF);
  static const Color _check = Color(0xFFE9E9EF);
  static const Color _edge = Color(0xFF9A9AA6);
  static const Color _ground = Color(0xFFE0453A);
  static const Color _ink = Color(0xFF1D1D24);

  static Future<void>? _font;

  /// Renders the contact sheet of [sheet] (drawn from [manifest]) as a PNG.
  static Future<Uint8List> render(
    PetSheetManifest manifest,
    Image sheet,
  ) async {
    await (_font ??= _loadFont());
    final cellW = manifest.cellWidth / 2;
    final cellH = manifest.cellHeight / 2;
    final width = _label + manifest.columns * (cellW + _gap) + _gap;
    final height = _header + manifest.rows.length * (cellH + _gap) + _gap;
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawRect(Rect.fromLTWH(0, 0, width, height), Paint()..color = _paper);
    _text(
      canvas,
      '${manifest.id} — ${manifest.name.en} / ${manifest.name.es} · '
      'cell ${manifest.cellWidth} × ${manifest.cellHeight}, '
      'ground ${manifest.groundLine}',
      const Offset(_gap, _gap),
      16,
    );
    final groundY = manifest.groundLine / 2;
    for (var row = 0; row < manifest.rows.length; row++) {
      final sheetRow = manifest.rows[row];
      final top = _header + row * (cellH + _gap);
      _text(canvas, sheetRow.state, Offset(_gap, top + 8), 15);
      _text(
        canvas,
        '${sheetRow.mode.name} · ${sheetRow.frames} frames'
        '${sheetRow.gentle ? ' · gentle' : ''}',
        Offset(_gap, top + 30),
        12,
      );
      for (var frame = 0; frame < sheetRow.frames; frame++) {
        final cell = Rect.fromLTWH(
          _label + frame * (cellW + _gap),
          top,
          cellW,
          cellH,
        );
        _checkerboard(canvas, cell);
        canvas
          ..drawImageRect(
            sheet,
            Rect.fromLTWH(
              frame * manifest.cellWidth.toDouble(),
              row * manifest.cellHeight.toDouble(),
              manifest.cellWidth.toDouble(),
              manifest.cellHeight.toDouble(),
            ),
            cell,
            Paint()..filterQuality = FilterQuality.medium,
          )
          ..drawLine(
            Offset(cell.left, cell.top + groundY),
            Offset(cell.right, cell.top + groundY),
            Paint()
              ..color = _ground
              ..strokeWidth = 1,
          )
          ..drawRect(
            cell,
            Paint()
              ..color = _edge
              ..style = PaintingStyle.stroke,
          );
      }
    }
    final image = await recorder.endRecording().toImage(
      width.ceil(),
      height.ceil(),
    );
    try {
      final png = await image.toByteData(format: ImageByteFormat.png);
      return Uint8List.sublistView(png!);
    } finally {
      image.dispose();
    }
  }

  static void _checkerboard(Canvas canvas, Rect cell) {
    canvas
      ..save()
      ..clipRect(cell);
    final paint = Paint()..color = _check;
    for (var y = 0; y * _square < cell.height; y++) {
      for (var x = (y.isEven ? 0 : 1); x * _square < cell.width; x += 2) {
        canvas.drawRect(
          Rect.fromLTWH(
            cell.left + x * _square,
            cell.top + y * _square,
            _square,
            _square,
          ),
          paint,
        );
      }
    }
    canvas.restore();
  }

  static void _text(Canvas canvas, String text, Offset at, double size) {
    final builder =
        ParagraphBuilder(
            ParagraphStyle(
              fontFamily: 'Roboto',
              fontSize: size,
              fontWeight: FontWeight.w500,
            ),
          )
          ..pushStyle(TextStyle(color: _ink))
          ..addText(text);
    final paragraph = builder.build()
      ..layout(const ParagraphConstraints(width: 4000));
    canvas.drawParagraph(paragraph, at);
  }

  /// The test font draws every glyph as a box: load the bundled Roboto.
  static Future<void> _loadFont() async {
    final bytes = File('assets/fonts/Roboto-Medium.ttf').readAsBytesSync();
    await (FontLoader(
      'Roboto',
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}
