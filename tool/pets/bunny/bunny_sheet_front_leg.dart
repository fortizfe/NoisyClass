import '../../pet_sheet/rig/rig_point.dart';

/// One front leg of the Little bunny: a short capsule from its shoulder,
/// inside the chest, down to its paw.
typedef BunnySheetFrontLeg = ({RigPoint shoulder, RigPoint paw});

/// Blending [BunnySheetFrontLeg]s.
extension BunnySheetFrontLegMath on BunnySheetFrontLeg {
  BunnySheetFrontLeg lerpTo(BunnySheetFrontLeg o, double t) =>
      (shoulder: shoulder.lerpTo(o.shoulder, t), paw: paw.lerpTo(o.paw, t));
}
