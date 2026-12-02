import Mathlib.NumberTheory.NumberField.Discriminant.Defs
import Mathlib.Tactic

open NumberField Module
open scoped Classical
noncomputable section
namespace SplitRigidity.UROP

/-- Every integral family of full size has discriminant divisible by the
field discriminant, by the square of its integer change-of-basis determinant. -/
theorem field_discriminant_dvd {K : Type*} [Field K] [NumberField K] {ι : Type*}
    [Fintype ι] [DecidableEq ι] (x : ι→𝓞 K) (card : Fintype.card ι=Module.finrank ℚ K) :
    NumberField.discr K ∣ Algebra.discr ℤ x := by
  let b₀ := RingOfIntegers.basis K
  let b := b₀.reindex (Fintype.equivOfCardEq (by
    rw [card,←RingOfIntegers.rank,Module.finrank_eq_card_basis b₀]))
  rw [←NumberField.discr_eq_discr K b,←b.toMatrix_map_vecMul x,Algebra.discr_of_matrix_vecMul]
  exact dvd_mul_left _ _

theorem field_discriminant_le {K : Type*} [Field K] [NumberField K] {ι : Type*}
    [Fintype ι] [DecidableEq ι] (x : ι→𝓞 K) (card : Fintype.card ι=Module.finrank ℚ K)
    (nonzero : Algebra.discr ℤ x≠0) :
    (NumberField.discr K).natAbs≤(Algebra.discr ℤ x).natAbs :=
  Nat.le_of_dvd (Int.natAbs_pos.mpr nonzero) (Int.natAbs_dvd_natAbs.mpr (field_discriminant_dvd x card))

end SplitRigidity.UROP
