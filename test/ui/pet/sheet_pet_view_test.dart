import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noisyclass/data/repositories/pet_sheet_repository.dart';
import 'package:noisyclass/data/repositories/settings_repository.dart';
import 'package:noisyclass/ui/alert/view_models/alert_view_model.dart';
import 'package:noisyclass/ui/fox/widgets/mountain_scenery.dart';
import 'package:noisyclass/ui/listening/view_models/listening_view_model.dart';
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_painter.dart';
import 'package:noisyclass/ui/pet/widgets/sheet_pet_preview_painter.dart';
import 'package:noisyclass/ui/playground/view_models/playground_view_model.dart';

import '../../fakes/fake_microphone_service.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_pet_sheet.dart';

/// Drawing a pet from its sheet (plan 010, HU-03): its painter and its
/// preview, on the synthetic sheet of the tests.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeMicrophoneService microphone;
  late SettingsRepository settings;
  late ListeningViewModel listening;
  late PlaygroundViewModel playground;
  late AlertViewModel alert;
  late PetSheetRepository sheet;
  late SheetPetViewModel pet;

  setUp(() async {
    microphone = FakeMicrophoneService();
    settings = SettingsRepository();
    listening = listeningViewModel(microphone, settings: settings);
    playground = playgroundViewModel(listening, settings: settings);
    alert = alertViewModel(listening, playground, settings);
    sheet = await SamplePetSheet.repository();
    pet = SheetPetViewModel(
      listening: listening,
      alert: alert,
      settings: settings,
      random: math.Random(1),
      sheet: sheet,
    )..resize(800, 600);
    await listening.start();
  });

  tearDown(() {
    pet.dispose();
    alert.dispose();
    playground.dispose();
    listening.dispose();
  });

  /// What [painter] draws on a canvas of [size] (a recorded picture can't
  /// be read back, so a canvas that counts the calls stands in).
  _Calls paint(CustomPainter painter, {Size size = const Size(800, 600)}) {
    final canvas = _Calls();
    painter.paint(canvas, size);
    return canvas;
  }

  test('while its sheet loads, the painter draws nothing', () {
    expect(paint(SheetPetPainter(viewModel: pet)).images, isEmpty);
  });

  test('with its sheet: one cell into its box, smoothly filtered', () async {
    await sheet.load();
    pet.advance(0.05);

    final calls = paint(SheetPetPainter(viewModel: pet));
    expect(calls.images, hasLength(1));
    final (source, target, quality) = calls.images.single;
    expect(source, pet.pose!.source);
    expect(target, pet.pose!.target);
    expect(quality, FilterQuality.medium);
    expect(calls.mirrored, isFalse);
    expect(calls.paths, 0);
  });

  test('facing left it is mirrored', () async {
    await sheet.load();
    for (var i = 0; i < 400 && !(pet.pose?.mirrored ?? false); i++) {
      pet.advance(0.05);
    }

    expect(paint(SheetPetPainter(viewModel: pet)).mirrored, isTrue);
  });

  test('asleep: the "z" is drawn too', () async {
    await sheet.load();
    await listening.toggleMicrophone();
    pet.advance(1);

    final calls = paint(SheetPetPainter(viewModel: pet));
    expect(calls.images, hasLength(1));
    expect(calls.paths, 2);
  });

  test('the preview: the landscape while its still image loads, then that '
      'image (the first frame of idle, never the whole sheet); it repaints '
      'when it arrives', () async {
    final preview = SheetPetPreviewPainter(
      sheet: sheet,
      landscape: MountainScenery.landscape,
    );
    var repainted = 0;
    preview.addListener(() => repainted++);

    expect(paint(preview, size: const Size(160, 72)).images, isEmpty);
    await sheet.loadPreview();
    expect(repainted, 1);

    final calls = paint(preview, size: const Size(160, 72));
    expect(calls.images, hasLength(1));
    final (source, _, _) = calls.images.single;
    // The whole still image, one cell of the sample sheet.
    expect(source, const Rect.fromLTWH(0, 0, 64, 64));
    expect(sheet.sheet, isNull);
  });

  test('the preview repaints for another night, landscape or sheet', () {
    SheetPetPreviewPainter preview({double night = 0}) =>
        SheetPetPreviewPainter(
          sheet: sheet,
          landscape: MountainScenery.landscape,
          night: night,
        );

    expect(preview().shouldRepaint(preview()), isFalse);
    expect(preview().shouldRepaint(preview(night: 1)), isTrue);
  });
}

/// A canvas that records the image cells drawn, whether a mirror was set
/// and how many paths were drawn; everything else goes nowhere.
class _Calls implements ui.Canvas {
  final List<(Rect, Rect, FilterQuality)> images = [];
  bool mirrored = false;
  int paths = 0;

  @override
  void drawImageRect(ui.Image image, Rect src, Rect dst, Paint paint) =>
      images.add((src, dst, paint.filterQuality));

  @override
  void scale(double sx, [double? sy]) => mirrored = mirrored || sx < 0;

  @override
  void drawPath(Path path, Paint paint) => paths++;

  @override
  void noSuchMethod(Invocation invocation) {}
}
