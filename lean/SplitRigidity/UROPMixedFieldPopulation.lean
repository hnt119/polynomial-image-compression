import SplitRigidity.UROPEisensteinInventory
import SplitRigidity.UROPRelativeIndex
import SplitRigidity.UROPTorsionPopulation

open Finset NumberField NumberField.InfinitePlace
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits.EisensteinField
open scoped EisensteinField
variable {K : Type*} [Field K] [NumberField K] [Fact (Nonempty (K→+*ℝ))] {d : ℕ}

local instance : DecidableEq (EisOrder (𝓞 K)) := Classical.decEq _

/-- Fixed constants from the relative-unit population companion, in the order of selection. -/
def boxRadius (D : ℝ) := 2*Real.sqrt D
def labelBudget (D : ℝ) := 64*(boxRadius D)^12*(2*(boxRadius D)^2+1)^3
def maximalRegulatorBound (D : ℝ) := labelBudget D*6*Real.exp 1*Real.log (boxRadius D)
def orderRegulatorBound (D : ℝ) := (27*labelBudget D)*6*Real.exp 1*Real.log (boxRadius D)
def fixedRadius (Dbase D : ℝ) := max (2*Real.sqrt Dbase) (Real.exp (2*orderRegulatorBound D/3))

set_option maxHeartbeats 800000 in
/-- At every actual level, there are exponentially many candidate order
units at one fixed radius. The same finite inventory exhausts nonzero
returns and its reciprocal-target sum counts the actual occupied orbits. -/
theorem mixed_field_population (hd : 0<d)
    (r : Fin d≃{w : InfinitePlace K // IsReal w}) (c : Fin d≃{w : InfinitePlace K // IsComplex w})
    (Dbase D : ℝ) (hD : 1≤D) (disc : Real.sqrt |(discr (Ext K):ℝ)|≤D^(3*d)) :
    let P := pairing r c
    let A := eisenstein r c
    let T := fixedRadius Dbase D
    let H := (d:ℝ)*cutoff T
    let C := inputBox K T
    let S := image₂ encode C C
    let U := (inventory_finite c H).toFinset
    let o : ℕ := ((S.erase 0).image (label conjugate)).card
    A.order.toAddSubgroup.FiniteIndex ∧
    A.group.relIndex (normOneGroup P.conjugation)≤3^(3*d) ∧
    ZLattice.covolume (maximalLogs P.places P.conjugation).toIntSubmodule≤(maximalRegulatorBound D)^d ∧
    ZLattice.covolume (logsOfGroup P.places A.group).toIntSubmodule≤(orderRegulatorBound D)^d ∧
    2^d≤U.card ∧
    (∑ z∈S.erase 0,(1:ℝ)/(targets S U z).card)=(o:ℝ) ∧ (image₂ (fun x y => x^2+x*y+y^2) C C).card≤(1+o:ℕ) := by
  obtain ⟨hB,vol⟩ := radius_from_discriminant hd D hD disc
  let A := eisenstein r c
  let T := fixedRadius Dbase D
  have hT : 0<T := (Real.exp_pos _).trans_le (le_max_right ..)
  have large : Real.exp (2*orderRegulatorBound D/3)≤T := le_max_right ..
  have regs := relative_covolumes hd A (boxRadius D) hB vol
  have pop := relative_order_cutoff_chain hd A (boxRadius D) hB vol T large
  dsimp only at pop
  have p := (pop.2.2.trans pop.2.1).trans pop.1
  change (2:ℝ)^d≤((order_inventory_finite (eisenstein r c) (d*cutoff T)).toFinset.card:ℝ) at p
  rw [inventory_card r c] at p
  have pop' : 2^d ≤ (inventory_finite c (d*cutoff T)).toFinset.card := by exact_mod_cast p
  exact ⟨(additive_order_index A).2,order_unit_index A,regs.1,regs.2,pop',
    mixed_signature_return_identity hd r c hT⟩

/-- All three inequalities in the source's centered count for the literal
coefficient-pair order. The same torsion cardinal and cutoff are retained. -/
theorem mixed_field_torsion_chain (hd : 0<d)
    (r : Fin d≃{w : InfinitePlace K // IsReal w}) (c : Fin d≃{w : InfinitePlace K // IsComplex w})
    (Dbase D : ℝ) (hD : 1≤D) (disc : Real.sqrt |(discr (Ext K):ℝ)|≤D^(3*d)) :
    let A := eisenstein r c
    let H := cutoff (fixedRadius Dbase D)
    let w : ℝ := A.torsionUnits.card
    let k := orderRegulatorBound D
    let N : ℝ := (inventory_finite c (d*H)).toFinset.card
    w*((d:ℝ)*H)^d/((d.factorial:ℝ)*k^d)≤N ∧ w*(H/k)^d≤w*((d:ℝ)*H)^d/((d.factorial:ℝ)*k^d) ∧
      (2:ℝ)^d≤w*(H/k)^d := by
  obtain ⟨hB,vol⟩ := radius_from_discriminant hd D hD disc
  have chain := relative_order_cutoff_chain hd (eisenstein r c) (boxRadius D) hB vol (fixedRadius Dbase D)
    (show Real.exp (2*orderRegulatorBound D/3)≤fixedRadius Dbase D from le_max_right ..)
  dsimp only at chain ⊢
  rwa [inventory_card r c] at chain

/-- The elementary discriminant calculation transfers the base-layer bound
to D_E=√3D_base with the degree normalization used in the report. -/
theorem discriminant_transfer
    (r : Fin d≃{w : InfinitePlace K // IsReal w}) (c : Fin d≃{w : InfinitePlace K // IsComplex w})
    (Dbase : ℝ) (hD : 1≤Dbase) (disc : |(discr K:ℝ)|≤Dbase^(3*d)) :
    1≤Real.sqrt 3*Dbase ∧ Real.sqrt |(discr (Ext K):ℝ)|≤(Real.sqrt 3*Dbase)^(3*d) := by
  have root := Real.sq_sqrt (by norm_num : (0:ℝ)≤3)
  have rp : 0≤Real.sqrt 3 := Real.sqrt_nonneg _
  have nr : nrRealPlaces K=d := by simpa using (Fintype.card_congr r).symm
  have nc : nrComplexPlaces K=d := by simpa using (Fintype.card_congr c).symm
  have dim : Module.finrank ℚ K=3*d := by have h := card_add_two_mul_card_eq_rank (K:=K);omega
  have raw := discriminant_bound (K:=K)
  rw [dim] at raw
  have bound : |(discr (Ext K):ℝ)|≤|(discr K:ℝ)|^2*(3:ℝ)^(3*d) := by
    simpa only [←Int.cast_abs,←Int.natCast_natAbs,Int.cast_natCast,Nat.cast_mul,Nat.cast_pow,Nat.cast_ofNat] using
      (Nat.cast_le (α:=ℝ)).mpr raw
  have base : 0≤Dbase := zero_le_one.trans hD
  refine ⟨one_le_mul_of_one_le_of_one_le (Real.one_le_sqrt.mpr (by norm_num)) hD,?_⟩
  apply (Real.sqrt_le_iff).mpr
  refine ⟨by positivity,?_⟩
  apply bound.trans
  calc
    _ ≤ (Dbase^(3*d))^2*3^(3*d) :=
      mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (abs_nonneg _) disc 2) (by positivity)
    _ = _ := by
      have power : ((Real.sqrt 3)^(3*d))^2=(3:ℝ)^(3*d) := (pow_right_comm _ _ _).trans (by rw [root])
      rw [mul_pow,mul_pow,power,mul_comm]

end SplitRigidity.UROP.UnitOrbits.EisensteinField
