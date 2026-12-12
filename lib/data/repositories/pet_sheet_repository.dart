import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';

/// A pet sheet ready to draw: its manifest and its decoded image.
typedef PetSheet = ({PetSheetManifest manifest, ui.Image image});

/// The source of truth of one pet sheet bundled with the app (plan 010,
/// HU-03): reads its `pet.json` and its image from the app's assets (never
/// the disk nor the network) and decodes the image once per session. The
/// format keeps every sheet within 4096 px a side
/// (`PetSheetFormat.maxImageSide`), so it is decoded at its own size.
///
/// The image's size is checked against the manifest. If
/// anything is wrong, [failed] is set, the error is reported (seen while
/// debugging) and the app goes on without the pet. Listeners are told once,
/// when it is loaded or has failed.
class PetSheetRepository extends ChangeNotifier {
  new({required this.folder, AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  /// The sheet's asset folder, with its final slash:
  /// `assets/pets/<id>/`.
  final String folder;
  final AssetBundle _bundle;

  PetSheet? _sheet;
  bool _failed = false;
  Future<void>? _loading;

  /// The sheet; null while it loads or if it failed.
  PetSheet? get sheet => _sheet;

  /// Whether it could not be loaded.
  bool get failed => _failed;

  /// Loads it, once: later calls get the same future.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final parsed = PetSheetManifest.parse(
        await _bundle.loadString('${folder}pet.json', cache: false),
      );
      final manifest = parsed.manifest;
      if (manifest == null) {
        throw FormatException(parsed.issues.join('; '));
      }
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
      _sheet = (manifest: manifest, image: frame.image);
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
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sheet?.image.dispose();
    super.dispose();
  }
}
