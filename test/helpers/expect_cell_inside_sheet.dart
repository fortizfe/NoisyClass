import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Offset, Size;
import 'package:noisyclass/ui/pet/view_models/sheet_pet_view_model.dart';

/// There is a [pose], and the cell it cuts is inside its sheet's image
/// (plan 013: not a row −1).
void expectCellInsideSheet(SheetPetPose? pose) {
  expect(pose, isNotNull, reason: 'a pose to draw');
  final image = pose!.image;
  final bounds =
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble());
  expect(pose.source.top, greaterThanOrEqualTo(0));
  expect(bounds.intersect(pose.source), pose.source);
}
