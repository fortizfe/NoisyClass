import 'rig_point.dart';

/// One leg of a pet's rig: a thick leg from its hip, inside the body, down
/// to its foot, its knee pushed `bend` pixels forward (the Little elephant
/// of plan 016 and the Little panda of plan 017).
typedef RigLeg = ({RigPoint hip, RigPoint foot, double bend});

/// Blending [RigLeg]s.
extension RigLegMath on RigLeg {
  RigLeg lerpTo(RigLeg o, double t) => (
    hip: hip.lerpTo(o.hip, t),
    foot: foot.lerpTo(o.foot, t),
    bend: bend + (o.bend - bend) * t,
  );
}
