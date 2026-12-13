import '../../pet_sheet/rig/rig_point.dart';

/// One hind leg of the Little bunny: a teardrop thigh (its centre and
/// radius) on the rump, down to the heel, and the long foot from the heel
/// to the toe.
typedef BunnySheetHindLeg = ({
  RigPoint thigh,
  double thighR,
  RigPoint heel,
  RigPoint toe,
});

/// Blending [BunnySheetHindLeg]s.
extension BunnySheetHindLegMath on BunnySheetHindLeg {
  BunnySheetHindLeg lerpTo(BunnySheetHindLeg o, double t) => (
    thigh: thigh.lerpTo(o.thigh, t),
    thighR: thighR + (o.thighR - thighR) * t,
    heel: heel.lerpTo(o.heel, t),
    toe: toe.lerpTo(o.toe, t),
  );
}
