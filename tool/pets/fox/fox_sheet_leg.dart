import 'fox_sheet_point.dart';

/// One leg of the Little fox: its hip, where its paw is, the lengths of
/// its upper and lower part (the knee bends backwards between them), and
/// whether it is a hind leg (it grows from a teardrop thigh).
typedef FoxSheetLeg = ({
  FoxPoint hip,
  FoxPoint paw,
  double l1,
  double l2,
  bool hind,
});

/// Moving and blending [FoxSheetLeg]s.
extension FoxSheetLegMath on FoxSheetLeg {
  FoxSheetLeg moved({FoxPoint hip = (0, 0, 0), FoxPoint paw = (0, 0, 0)}) =>
      (hip: this.hip + hip, paw: this.paw + paw, l1: l1, l2: l2, hind: hind);

  FoxSheetLeg withPaw(FoxPoint paw) =>
      (hip: hip, paw: paw, l1: l1, l2: l2, hind: hind);

  FoxSheetLeg lerpTo(FoxSheetLeg o, double t) => (
    hip: hip.lerpTo(o.hip, t),
    paw: paw.lerpTo(o.paw, t),
    l1: l1 + (o.l1 - l1) * t,
    l2: l2 + (o.l2 - l2) * t,
    hind: t < 0.5 ? hind : o.hind,
  );
}
