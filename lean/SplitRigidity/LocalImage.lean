import SplitRigidity.CentralBlock
import SplitRigidity.FieldWeightResidue
import SplitRigidity.ResidueMass

open Finset IsLocalRing
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity
open FieldWeights

variable {R : Type*} [CommRing R] [Fintype R] [IsLocalRing R] [Fintype (ResidueField R)]
local notation "ρ" => residue R

/-- Smooth lifts dominate every punctured residue maximum. -/
theorem punctured_capacity (a b c : R) (disc : (ρ b)^2-4*ρ a*ρ c ≠ 0)
    (α β : R → ℝ) (t : ResidueField R) :
    let f := fun p : ResidueField R × ResidueField R => Row.form (ρ a) (ρ b) (ρ c) p.1 p.2
    Fintype.card (ResidueField R)*punctured f (pairWeight (residueMass α) (residueMass β)) t ≤
      residueCapacity (Row.form a b c) α β t := by
  classical
  dsimp only
  let q : ℝ := Fintype.card (ResidueField R)
  let n : ℝ := (Spectrum.resFiber (0:ResidueField R)).card
  have sz : (Fintype.card R:ℝ)=n*q := by
    simpa [q,n] using Spectrum.sum_residue_pullback (S:=R) (fun _ => (1:ℝ))
  unfold residueCapacity
  rw [sz,mul_comm n q,mul_assoc]
  apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
  apply maxOn_le (mul_nonneg (Nat.cast_nonneg _) (sum_nonneg fun _ _ => NNReal.coe_nonneg _))
  rintro ⟨u,v⟩ hp
  obtain ⟨cell,eqn⟩ := mem_filter.mp hp
  have off : u≠0 ∨ v≠0 := by
    by_contra! z
    exact (mem_erase.mp cell).1 (Prod.ext z.1 z.2)
  rw [←eqn]
  exact smooth_block_bound a b c u v disc off α β

/-- Combining the disjoint output residue classes charges the origin once. -/
theorem residueScore_le_phi (a b c : R) (disc : (ρ b)^2-4*ρ a*ρ c ≠ 0)
    (α β : R → ℝ)
    (central : residueMass α 0*residueMass β 0 ≤ residueCapacity (Row.form a b c) α β 0) :
    let f := fun p : ResidueField R × ResidueField R => Row.form (ρ a) (ρ b) (ρ c) p.1 p.2
    score f (pairWeight (residueMass α) (residueMass β)) ≤ phi (Row.form a b c) α β := by
  dsimp only
  rw [←sum_residueCapacity,←sum_erase_add _ _ (mem_univ (0:ResidueField R)),add_comm]
  unfold score
  apply add_le_add (max_le central (punctured_capacity a b c disc α β 0))
  rw [mul_sum]
  exact sum_le_sum fun t _ => punctured_capacity a b c disc α β t

variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]

/-- Transport the specified discriminant root to the intrinsic residue field
of the quotient, for the same coefficients that enter the smooth-block bound. -/
theorem factor_residue_discriminant (f : Factor O) [IsLocalRing (DVRQuot O f.depth)] :
    let r := residue (DVRQuot O f.depth)
    ∃ d : ResidueField (DVRQuot O f.depth), d≠0 ∧ d^2=(r f.b)^2-4*r f.a*r f.c := by
  let S := DVRQuot O f.depth
  let hle := Ideal.pow_le_self (I:=maximalIdeal O) f.positive.ne'
  let m : S →+* ResidueField O := Ideal.Quotient.factor hle
  have h : Function.Surjective m := Ideal.Quotient.factor_surjective hle
  let e : ResidueField S ≃+* ResidueField O :=
    (Ideal.quotEquivOfEq (ker_eq_maximalIdeal m h).symm).trans (m.quotientKerEquivOfSurjective h)
  obtain ⟨d,hd,disc⟩ := f.split
  dsimp only
  refine ⟨e.symm d,?_,e.injective ?_⟩
  · intro hz
    exact hd ((e.apply_symm_apply d).symm.trans ((congrArg e hz).trans (map_zero e)))
  simp only [map_pow,e.apply_symm_apply,map_sub,map_mul,map_ofNat]
  simpa [m] using disc

end SplitRigidity
