import '../../pet_sheet/rig/rig_point.dart';

/// One leg of the Little panda: a thick black leg from its hip, inside the
/// body, down to its paw, its knee pushed `bend` pixels forward.
typedef PandaSheetLeg = ({RigPoint hip, RigPoint foot, double bend});

/// Blending [PandaSheetLeg]s.
extension PandaSheetLegMath on PandaSheetLeg {
  PandaSheetLeg lerpTo(PandaSheetLeg o, double t) => (
    hip: hip.lerpTo(o.hip, t),
    foot: foot.lerpTo(o.foot, t),
    bend: bend + (o.bend - bend) * t,
  );
}
