import SplitRigidity.SmoothBlocks

open Finset IsLocalRing
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity
variable {R : Type*} [CommRing R] [Fintype R] [IsLocalRing R]

/-- Mass of the full residue class, also used for unnormalized weights. -/
def residueMass (f : R → ℝ) (u : ResidueField R) := ∑ x ∈ Spectrum.resFiber u, f x

/-- The pushforward of a probability law under the residue homomorphism. -/
def residueLaw [Fintype (ResidueField R)] (α : Law R) : Law (ResidueField R) where
  weight := residueMass α.weight
  nonneg _ := sum_nonneg (fun x _ => α.nonneg x)
  total := (Spectrum.sum_residue_classes α.weight).symm.trans α.total

/-- N times the sum of fiber maxima over an output residue class. -/
def residueCapacity (F : R → R → R) (α β : R → ℝ) (t : ResidueField R) :=
  (Fintype.card R:ℝ) * residueMass (fiberMax F α β) t

theorem sum_residueCapacity [Fintype (ResidueField R)] (F : R → R → R) (α β : R → ℝ) :
    ∑ t, residueCapacity F α β t = phi F α β := by
  simp only [residueCapacity,residueMass,←mul_sum,←Spectrum.sum_residue_classes,phi]

end SplitRigidity
