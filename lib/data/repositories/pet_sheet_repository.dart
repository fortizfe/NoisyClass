import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';

/// A pet sheet ready to draw: its manifest and its decoded image.
typedef PetSheet = ({PetSheetManifest manifest, ui.Image image});

/// The source of truth of one pet sheet bundled with the app (plan 010,
/// HU-03): reads its `pet.json` and its image from the app's assets (never
/// the disk nor the network). The format keeps every sheet within 4096 px a
/// side (`PetSheetFormat.maxImageSide`), so it is decoded at its own size.
///
/// A whole sheet decoded is about 50 MB (plan 011, HU-04), so:
/// - [load] keeps the whole [sheet] for the pet on screen, and [release]
///   frees it when the pet leaves the screen; it loads again when asked.
///   [release] frees the image only: the manifest is read once and kept,
///   so a sheet loaded again has the same manifest (plan 013).
/// - [loadPreview] keeps only [preview], the first cell of `idle`, for the
///   theme picker: cut from the sheet if it is loaded, else from a whole
///   sheet decoded for it and freed at once.
/// - The previews' whole sheets are decoded one at a time across every
///   sheet, so the pet on screen and one being cut for a preview are the
///   most there are.
///
/// The image's size is checked against the manifest. If anything is wrong,
/// [failed] is set, the error is reported (seen while debugging) and the
/// app goes on without the pet. Listeners are told when the sheet or the
/// preview arrives, or when it has failed.
class PetSheetRepository extends ChangeNotifier {
  new({required this.folder, AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  /// The sheet's asset folder, with its final slash:
  /// `assets/pets/<id>/`.
  final String folder;
  final AssetBundle _bundle;

  PetSheet? _sheet;
  PetSheet? _preview;
  bool _failed = false;
  Future<void>? _loading;
  Future<void>? _previewLoading;

  /// Set by [release] while the sheet is still loading: it is freed when it
  /// arrives, unless [load] asks for it again first (then the decode under
  /// way is kept, never started twice).
  bool _dropWhenLoaded = false;

  /// Set by [dispose]: whatever arrives later is freed, and nobody is told.
  bool _disposed = false;

  /// The whole sheets decoded right now, across every sheet, and the most
  /// there have been at once: the memory the sheets take.
  static int get liveSheets => _live;
  static int get mostLiveSheets => _most;
  static int _live = 0;
  static int _most = 0;

  /// The whole sheets decoded to cut a preview wait here, one at a time.
  /// The pet on screen never waits: a preview whose decode hangs (an asset
  /// fetch, on the web) holds up only the other previews.
  static Future<void> _previews = Future.value();

  /// Starts counting again (for tests).
  @visibleForTesting
  static void resetCounts() => _most = _live;

  /// The whole sheet; null while it loads, after [release] or if it failed.
  PetSheet? get sheet => _sheet;

  /// The first cell of `idle`, for the theme picker; null until
  /// [loadPreview] is done or if it failed.
  PetSheet? get preview => _preview;

  /// Whether it could not be loaded.
  bool get failed => _failed;

  /// Loads the whole sheet, once until it is released: later calls get the
  /// same future.
  Future<void> load() {
    _dropWhenLoaded = false;
    return _loading ??= _load();
  }

  /// Loads [preview], once.
  Future<void> loadPreview() => _previewLoading ??= _loadPreview();

  /// Frees the whole sheet (the pet left the screen). The preview stays.
  void release() {
    final sheet = _sheet;
    if (sheet == null) {
      // Still loading (or failed): drop it when it arrives.
      _dropWhenLoaded = _loading != null;
      return;
    }
    _sheet = null;
    _loading = null;
    _dispose(sheet.image);
  }

  Future<void> _load() async {
    final loaded = await _guarded(_decodeNow);
    if (loaded == null) return;
    if (_dropWhenLoaded || _disposed) {
      _dropWhenLoaded = false;
      _loading = null;
      _dispose(loaded.image);
      return;
    }
    _sheet = loaded;
    notifyListeners();
  }

  Future<void> _loadPreview() async {
    if (_sheet case final sheet?) {
      _preview = await _guarded(() => _cut(sheet));
    } else {
      _preview = await _guarded(
        () => _inTurn(() async {
          final whole = await _decodeNow();
          try {
            return await _cut(whole);
          } finally {
            _dispose(whole.image);
          }
        }),
      );
    }
    if (_preview == null) return;
    if (_disposed) {
      _preview!.image.dispose();
      _preview = null;
      return;
    }
    notifyListeners();
  }

  /// Runs [work]; if it throws, marks the sheet failed, reports it, tells
  /// the listeners and gives null.
  Future<PetSheet?> _guarded(Future<PetSheet> Function() work) async {
    try {
      return await work();
    } on Object catch (error, stack) {
      _failed = true;
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'pet sheets',
          context: ErrorDescription('while loading $folder'),
        ),
      );
      if (!_disposed) notifyListeners();
      return null;
    }
  }

  /// Runs [work] (decode a whole sheet, cut its preview and free it) once
  /// the previews before it are done: their turn lasts until the whole
  /// sheet is freed, not just until it is decoded.
  static Future<PetSheet> _inTurn(Future<PetSheet> Function() work) {
    final done = Completer<PetSheet>();
    _previews = _previews.then((_) async {
      try {
        done.complete(await work());
      } on Object catch (error, stack) {
        done.completeError(error, stack);
      }
    });
    return done.future;
  }

  /// Its manifest, read and checked once in its life, by whichever comes
  /// first, [load] or [loadPreview]: a sheet loaded again after [release]
  /// brings a new image and the same manifest, so whoever keeps its rows
  /// (the pet's player) still finds them (plan 013).
  late final Future<PetSheetManifest> _manifest = _readManifest();

  Future<PetSheetManifest> _readManifest() async {
    final parsed = PetSheetManifest.parse(
      await _bundle.loadString('${folder}pet.json', cache: false),
    );
    return parsed.manifest ?? (throw FormatException(parsed.issues.join('; ')));
  }

  Future<PetSheet> _decodeNow() async {
    final manifest = await _manifest;
    final data = await _bundle.load('$folder${manifest.image}');
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) {
        if (width != manifest.imageWidth || height != manifest.imageHeight) {
          throw FormatException(
            'the image is $width × $height px, the manifest says '
            '${manifest.imageWidth} × ${manifest.imageHeight}',
          );
        }
        return ui.TargetImageSize(width: width, height: height);
      },
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    _live++;
    if (_live > _most) _most = _live;
    return (manifest: manifest, image: frame.image);
  }

  /// The first cell of `idle` of [sheet], as an image of its own.
  static Future<PetSheet> _cut(PetSheet sheet) async {
    final manifest = sheet.manifest;
    final idle = manifest.rows.indexWhere((row) => row.state == 'idle');
    final width = manifest.cellWidth;
    final height = manifest.cellHeight;
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawImageRect(
      sheet.image,
      ui.Rect.fromLTWH(
        0,
        idle * height.toDouble(),
        width.toDouble(),
        height.toDouble(),
      ),
      ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      ui.Paint(),
    );
    final picture = recorder.endRecording();
    try {
      return (manifest: manifest, image: await picture.toImage(width, height));
    } finally {
      picture.dispose();
    }
  }

  static void _dispose(ui.Image image) {
    image.dispose();
    _live--;
  }

  @override
  void dispose() {
    _disposed = true;
    release();
    _preview?.image.dispose();
    super.dispose();
  }
}
