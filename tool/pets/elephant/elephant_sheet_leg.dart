import '../../pet_sheet/rig/rig_point.dart';

/// One leg of the Little elephant: a thick pillar from its hip, inside the
/// body, down to its foot, its knee pushed `bend` pixels forward.
typedef ElephantSheetLeg = ({RigPoint hip, RigPoint foot, double bend});

/// Blending [ElephantSheetLeg]s.
extension ElephantSheetLegMath on ElephantSheetLeg {
  ElephantSheetLeg lerpTo(ElephantSheetLeg o, double t) => (
    hip: hip.lerpTo(o.hip, t),
    foot: foot.lerpTo(o.foot, t),
    bend: bend + (o.bend - bend) * t,
  );
}
