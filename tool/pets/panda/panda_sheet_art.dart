import 'dart:math' as math;
import 'dart:ui';

import 'package:noisyclass/domain/pet_sheet/pet_sheet_format.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_manifest.dart';
import 'package:noisyclass/domain/pet_sheet/pet_sheet_row.dart';

import '../../pet_sheet/pet_sheet_art.dart';
import '../../pet_sheet/rig/rig_head.dart';
import '../../pet_sheet/rig/rig_leg.dart';
import '../../pet_sheet/rig/rig_painter.dart';
import '../../pet_sheet/rig/rig_point.dart';
import '../../pet_sheet/rig/rig_view.dart';
import 'panda_sheet_colors.dart';
import 'panda_sheet_eyes.dart';
import 'panda_sheet_mouth.dart';
import 'panda_sheet_pose.dart';

/// The Little panda, redone from scratch in pure profile with the
/// crear-mascota skill (redo mode), from the sketch the user approved on
/// 2026-12-14: a kawaii white-and-black panda built, like the Little fox,
/// the Little bunny and the Little elephant, as a small 3D rig of balls and
/// tapered capsules (a barrel body with a round belly and the black
/// shoulder band, a big head whose short soft muzzle is in one outline
/// with it, round black ears, thick black legs, a little white tail),
/// turned round its axis and projected. In profile it shows one eye on its
/// black patch, a small button nose and a short mouth under the muzzle;
/// the far ear peeks out behind, and the legs go by pairs, each far one
/// beside its near one and a shade darker. It waddles; its tricks are
/// sitting to wave (the gentle one), eating a bamboo cane, scratching its
/// back standing up, and yawning with a stretch. None turns it.
///
/// The sheet lives in `assets/pets/panda/`; the panda test checks that it
/// is the one this code draws.
class PandaSheetArt implements PetSheetArt {
  new();

  static const int _ground = 318;

  /// The outline round every part: drawn outside its fill.
  static const double _line = 5;
  static const double _foot = 13;
  static const double _legR = 16;

  /// The frames of each row (milliseconds each), as in the sketch.
  static final Map<String, List<int>> _rows = {
    'walk': List.filled(8, 130),
    'idle': [3850, 150],
    'sad-enter': List.filled(4, 120),
    'sad': List.filled(8, 200),
    'sleep-enter': List.filled(6, 120),
    'sleep': List.filled(8, 400),
    'trick-sit-wave': List.filled(12, 167),
    'trick-eat-bamboo': List.filled(12, 150),
    'trick-back-scratch': List.filled(12, 140),
    'trick-yawn-stretch': List.filled(12, 170),
  };

  /// The ears in the head's frame: the near one on top, the far one
  /// further back, peeking out behind it.
  static const RigPoint _nearEar = (-0.2, -0.86, 0.42);
  static const RigPoint _farEar = (-0.44, -0.8, -0.42);

  @override
  final PetSheetManifest manifest = PetSheetManifest(
    id: 'panda',
    name: (es: 'Pandita', en: 'Little panda'),
    semantics: (
      es:
          'Animación decorativa: un pandita que pasea feliz y llora '
          'cuando hay demasiado ruido. El nivel se lee en el medidor.',
      en:
          'Decorative animation: a little panda that walks happily and '
          'cries when it is too noisy. The level is on the meter.',
    ),
    image: 'sheet.png',
    cellWidth: PetSheetFormat.defaultCellWidth,
    cellHeight: PetSheetFormat.defaultCellHeight,
    groundLine: _ground,
    author: 'NoisyClass contributors',
    license: 'Own art, drawn in code (see ASSETS_LICENSES.md)',
    rows: [
      for (final MapEntry(key: state, value: durations) in _rows.entries)
        PetSheetRow(
          state: state,
          durations: durations,
          mode: PetSheetFormat.modeOf(state)!,
          gentle: state == 'trick-sit-wave',
        ),
    ],
  );

  @override
  void paint(Canvas canvas, String state, int frame) {
    final p = PandaSheetPose.of(state, frame, _rows[state]!.length);
    // Always in profile, facing right: the far side is z < 0. No row
    // turns it, so it never needs another view.
    final view = RigView(0);
    final body = _body(canvas, view, p);
    // Far to near: each part with its depth; ties keep this order. The
    // head goes after the body, so that the neck never crosses it.
    RigPainter.farToNear([
      body,
      (
        body.$1 - 1,
        () => _rig(
          canvas,
          view,
        ).group([(p.tail, 10, p.tail, 10)], PandaSheetColors.body),
      ),
      for (final leg in p.legs) _leg(canvas, view, leg, far: leg.hip.$3 < 0),
      if (p.bamboo > 0.01) _bamboo(canvas, view, p),
      _head(canvas, view, p, after: body.$1),
    ]);
  }

  /// The barrel, its round belly and the neck in one outline, with the
  /// black shoulder band inside it.
  (double, void Function()) _body(
    Canvas canvas,
    RigView view,
    PandaSheetPose p,
  ) {
    // Breathing, it grows upwards: its belly stays on the ground.
    final grow = 1 + 0.03 * p.breathe;
    final rumpR = p.rumpR * grow;
    final chestR = p.chestR * grow;
    final rump = p.rump + (0, -(rumpR - p.rumpR), 0);
    final chest = p.chest + (0, -(chestR - p.chestR), 0);
    final neck = p.head.point((-0.3, 0.45, 0));
    final body = <RigShape>[
      (rump, rumpR, chest, chestR),
      (p.belly, p.bellyR * grow, p.belly, p.bellyR * grow),
      (chest, chestR * 0.8, neck, 30),
    ];
    final bandTop = chest.lerpTo(neck, 0.35);
    final bandLow = chest + (4, chestR, 0);
    return (
      (view.depth(rump) + view.depth(chest)) / 2,
      () {
        _rig(canvas, view)
          ..group(body, PandaSheetColors.body)
          ..fillInside(body, [
            (bandTop + (-6, -40, 0), 24, bandLow, 26),
          ], PandaSheetColors.patch);
      },
    );
  }

  /// A thick black leg from the hip through the knee to the paw; the far
  /// ones a shade darker.
  (double, void Function()) _leg(
    Canvas canvas,
    RigView view,
    RigLeg leg, {
    required bool far,
  }) => (
    (view.depth(leg.hip) + view.depth(leg.foot)) / 2,
    () {
      final knee = leg.hip.lerpTo(leg.foot, 0.5) + (leg.bend, 0, 0);
      _rig(canvas, view).group([
        (leg.hip + (0, -10, 0), _legR + 2, knee, _legR),
        (knee, _legR, leg.foot, _foot),
      ], far ? PandaSheetColors.patchFar : PandaSheetColors.patch);
    },
  );

  /// The bamboo cane held in the front paws, in front of the muzzle, with
  /// two nodes and two leaves at its top; the near paw goes over it.
  (double, void Function()) _bamboo(
    Canvas canvas,
    RigView view,
    PandaSheetPose p,
  ) {
    final paw = p.legs[2].foot;
    final length = 120 * p.bamboo;
    final top = paw + (16, -length * 0.6 + 14 * p.bambooBite, 8);
    final bottom = paw + (-8, length * 0.4, 8);
    return (
      60,
      () {
        final rig = _rig(canvas, view)
          ..group([(bottom, 7, top, 7)], PandaSheetColors.bamboo);
        final node = _stroke(PandaSheetColors.bambooNode, 2.5);
        for (final t in [0.3, 0.62]) {
          final a = view.project(bottom.lerpTo(top, t));
          canvas.drawLine(
            a + const Offset(-7, 1),
            a + const Offset(7, -1),
            node,
          );
        }
        final tip = view.project(top);
        for (final (dx, dy, angle) in [
          (10.0, -6.0, -0.5),
          (-8.0, -10.0, -2.2),
        ]) {
          final leaf = Rect.fromCenter(
            center: const Offset(10, 0),
            width: 24,
            height: 9,
          );
          canvas
            ..save()
            ..translate(tip.dx + dx * 0.4, tip.dy + dy * 0.4)
            ..rotate(angle)
            ..drawOval(leaf, Paint()..color = PandaSheetColors.bambooLeaf)
            ..drawOval(leaf, _stroke(PandaSheetColors.outline, 2.5))
            ..restore();
        }
        final at = view.project(paw);
        rig.outlined(
          Path()..addOval(Rect.fromCircle(center: at, radius: _foot)),
          PandaSheetColors.patch,
        );
      },
    );
  }

  /// The head: the far ear, the skull with its muzzle, the near ear, and
  /// the eye patch, cheek, nose, eye, mouth and tear. It goes after the
  /// part at depth [after].
  (double, void Function()) _head(
    Canvas canvas,
    RigView view,
    PandaSheetPose p, {
    required double after,
  }) {
    final h = p.head;
    final r = h.r;
    Offset at(RigPoint q) => view.project(h.point(q));
    return (
      math.max(view.depth(h.c), after) + 1,
      () {
        final rig = _rig(canvas, view);
        RigShape ear(RigPoint q) => (h.point(q), r * 0.3, h.point(q), r * 0.3);
        rig.group([ear(_farEar)], PandaSheetColors.patchFar);
        final skull = <RigShape>[
          (h.c, r, h.c, r),
          (
            h.point((0.6, 0.3, 0)),
            r * 0.36,
            h.point((0.76, 0.33, 0)),
            r * 0.31,
          ),
        ];
        rig
          ..group(skull, PandaSheetColors.body)
          ..group([ear(_nearEar)], PandaSheetColors.patch);
        final skullPath = view.path(skull);
        // The eye patch, a slanted oval, and the near cheek, a little
        // squashed as they curve away; both inside the head.
        const patch = (0.5, -0.02, 0.84);
        const cheek = (0.42, 0.42, 0.8);
        final patchAt = at(patch.scaled(0.95));
        canvas
          ..save()
          ..clipPath(skullPath)
          ..save()
          ..translate(patchAt.dx, patchAt.dy)
          ..rotate(0.55 + h.pitch)
          ..scale(math.sqrt(view.facing(h.direction(patch))), 1)
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 26, height: 38),
            Paint()..color = PandaSheetColors.patch,
          )
          ..restore()
          ..drawOval(
            Rect.fromCenter(
              center: at(cheek.scaled(0.97)),
              width: 18 * math.sqrt(view.facing(h.direction(cheek))),
              height: 12,
            ),
            Paint()..color = PandaSheetColors.blush,
          )
          ..restore();
        _nose(canvas, at((0.97, 0.2, 0)), h);
        const eye = (0.52, -0.04, 0.84);
        final eyeAt = at(eye.scaled(0.95));
        final squash = math.max(0.35, math.sqrt(view.facing(h.direction(eye))));
        _eye(canvas, p.eyes, eyeAt + const Offset(2, -2), squash, r / 50);
        canvas
          ..save()
          ..clipPath(skullPath);
        _mouth(canvas, p.mouth, at);
        canvas.restore();
        if (p.tears > 0.05) {
          final drop = 6 * math.sin(p.tearPhase * 2 * math.pi);
          _tear(
            canvas,
            eyeAt + const Offset(4, 12),
            math.max(0, drop).toDouble(),
            math.sqrt(view.facing(h.direction(eye))),
            p.tears,
          );
        }
      },
    );
  }

  /// A small rounded button nose on the top front of the muzzle.
  void _nose(Canvas canvas, Offset at, RigHead h) {
    final s = h.r / 50;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(h.pitch)
      ..scale(s, s)
      ..drawPath(
        Path()
          ..moveTo(-7, -4)
          ..quadraticBezierTo(0, -8, 7, -4)
          ..quadraticBezierTo(7, 3, 0, 5)
          ..quadraticBezierTo(-7, 3, -7, -4)
          ..close(),
        Paint()..color = PandaSheetColors.outline,
      )
      ..restore();
  }

  /// The eye over its black patch, at its centre, with its horizontal
  /// squash (it turns away) and its size: a white eye with a dark pupil
  /// and its shine, or a white line when closed.
  void _eye(
    Canvas canvas,
    PandaSheetEyes eyes,
    Offset at,
    double squash,
    double size,
  ) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(squash * size, size);
    final white = _stroke(PandaSheetColors.eyeWhite, 4);
    switch (eyes) {
      case PandaSheetEyes.closed:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, -2), radius: 8),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          white,
        );
      case PandaSheetEyes.happy:
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0, 5), radius: 8),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          white,
        );
      case PandaSheetEyes.blink:
        canvas.drawLine(const Offset(-8, 1), const Offset(8, 1), white);
      case PandaSheetEyes.open || PandaSheetEyes.sad:
        final shine = Paint()..color = PandaSheetColors.eyeWhite;
        canvas
          ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 19, height: 22),
            Paint()..color = PandaSheetColors.eyeWhite,
          )
          ..drawOval(
            Rect.fromCenter(
              center: const Offset(1.5, 1),
              width: 14,
              height: 17,
            ),
            Paint()..color = PandaSheetColors.eye,
          )
          ..drawCircle(const Offset(4, -3), 3, shine)
          ..drawCircle(const Offset(-1, 5), 1.5, shine);
        if (eyes == PandaSheetEyes.sad) {
          canvas.drawLine(
            const Offset(-10, -24),
            const Offset(8, -28),
            _stroke(PandaSheetColors.outline, 3.5),
          );
        }
    }
    canvas.restore();
  }

  /// The mouth under the muzzle ([at] takes points of the head's frame): a
  /// short line down from the nose and a small curve back, or a small open
  /// mouth with its tongue. The caller clips it to the head.
  void _mouth(
    Canvas canvas,
    PandaSheetMouth mouth,
    Offset Function(RigPoint) at,
  ) {
    final ink = _stroke(PandaSheetColors.outline, 2.6);
    final top = at((0.96, 0.29, 0));
    final corner = at((0.95, 0.39, 0));
    switch (mouth) {
      case PandaSheetMouth.none:
        return;
      case PandaSheetMouth.smile || PandaSheetMouth.sad || PandaSheetMouth.chew:
        canvas.drawLine(top, corner, ink);
        final sad = mouth == PandaSheetMouth.sad;
        final end = at(sad ? (0.8, 0.49, 0) : (0.8, 0.42, 0));
        final c = at(switch (mouth) {
          PandaSheetMouth.sad => (0.89, 0.38, 0),
          PandaSheetMouth.chew => (0.88, 0.47, 0),
          _ => (0.89, 0.52, 0),
        });
        canvas.drawPath(
          Path()
            ..moveTo(corner.dx, corner.dy)
            ..quadraticBezierTo(c.dx, c.dy, end.dx, end.dy),
          ink,
        );
      case PandaSheetMouth.open || PandaSheetMouth.yawn:
        canvas.drawLine(top, corner, ink);
        final yawn = mouth == PandaSheetMouth.yawn;
        final deep = yawn ? 0.17 : 0.1;
        final back = at(yawn ? (0.7, 0.4, 0) : (0.78, 0.41, 0));
        final low = at((0.84, 0.39 + deep, 0));
        final shape = Path()
          ..moveTo(corner.dx, corner.dy)
          ..quadraticBezierTo(low.dx + 6, low.dy, low.dx, low.dy)
          ..quadraticBezierTo(back.dx, low.dy, back.dx, back.dy)
          ..quadraticBezierTo(
            (back.dx + corner.dx) / 2,
            corner.dy + 2,
            corner.dx,
            corner.dy,
          )
          ..close();
        canvas
          ..drawPath(shape, Paint()..color = PandaSheetColors.outline)
          ..save()
          ..clipPath(shape)
          ..drawOval(
            Rect.fromCenter(center: low, width: 12, height: 2 * (3 + 8 * deep)),
            Paint()..color = PandaSheetColors.tongue,
          )
          ..restore()
          ..drawPath(shape, ink);
    }
  }

  /// A tear stuck under the eye, bobbing down by [drop].
  void _tear(
    Canvas canvas,
    Offset at,
    double drop,
    double width,
    double alpha,
  ) {
    final Offset(dx: x, dy: y) = at;
    final path = Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(x + 7 * width, y + 9 + drop, x, y + 14 + drop)
      ..quadraticBezierTo(x - 7 * width, y + 9 + drop, x, y)
      ..close();
    canvas
      ..drawPath(
        path,
        Paint()..color = PandaSheetColors.tear.withValues(alpha: alpha),
      )
      ..drawPath(path, _stroke(PandaSheetColors.outline, 2.5));
  }

  /// The rig's painter for this frame: every part outlined in
  /// [PandaSheetColors.outline], [_line] wide.
  static RigPainter _rig(Canvas canvas, RigView view) =>
      RigPainter(canvas, view, outline: PandaSheetColors.outline, line: _line);

  static Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
}
