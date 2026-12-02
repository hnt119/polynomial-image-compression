import SplitRigidity.UROPTheorem
import SplitRigidity.UROPMixedThresholds
import SplitRigidity.UROPCubicDiscriminant
import SplitRigidity.UROPMixedFieldPopulation

open Finset NumberField NumberField.InfinitePlace
open scoped Classical BigOperators NNReal
noncomputable section
namespace SplitRigidity.UROP.MixedField
open UnitOrbits UnitOrbits.EisensteinField
open scoped CubicField UnitOrbits.EisensteinField
variable (F : Type*) [Field F] [NumberField F] [IsTotallyReal F]

local notation "L" => CubicField.Extension F
local notation "E" => Ext (CubicField.Extension F)

scoped instance cubic_embedding : Fact (Nonempty (CubicField.Extension F→+*ℝ)) := ⟨CubicField.real_embedding F⟩

private theorem cast_abs (z : ℤ) : (z.natAbs:ℝ)=|(z:ℝ)| := by
  calc
    _ = ((z.natAbs:ℤ):ℝ) := (Int.cast_natCast _).symm
    _ = _ := by rw [Int.natCast_natAbs,Int.cast_abs]

/-- Both auxiliary discriminants are controlled by the one bound on the
original totally real field. -/
theorem level_radii (D : ℝ) (one : 1≤D) (base : |(discr F:ℝ)|≤D^Module.finrank ℚ F) :
    Real.sqrt |(discr L:ℝ)|≤(Real.sqrt ((cubicBound D)^3))^(Module.finrank ℚ F) ∧
    Real.sqrt |(discr E:ℝ)|≤(quadraticBound D)^(3*Module.finrank ℚ F) := by
  let d := Module.finrank ℚ F
  have dim : Module.finrank ℚ L=3*d := by rw [←Module.finrank_mul_finrank ℚ F L,CubicField.degree_three,mul_comm]
  have c0 := CubicField.discriminant_bound F
  have e0 := EisensteinField.discriminant_bound (K:=L)
  have lc : |(discr L:ℝ)|≤|(discr F:ℝ)|^3*31^d := by
    simp only [←cast_abs];exact_mod_cast c0
  have le' : |(discr E:ℝ)|≤|(discr L:ℝ)|^2*3^(3*d) := by
    rw [←dim];simp only [←cast_abs];exact_mod_cast e0
  exact discriminant_estimates one (abs_nonneg _) (abs_nonneg _) base lc le'

noncomputable def realPlaces : Fin (Module.finrank ℚ F)≃{w : InfinitePlace L // IsReal w} :=
  Fintype.equivOfCardEq (by rw [Fintype.card_fin];exact (CubicField.signature F).1.symm)
noncomputable def complexPlaces : Fin (Module.finrank ℚ F)≃{w : InfinitePlace L // IsComplex w} :=
  Fintype.equivOfCardEq (by rw [Fintype.card_fin];exact (CubicField.signature F).2.symm)

/-- The candidate theorem for the actual cubic and Eisenstein extensions
of an arbitrary totally real layer, with the same radius at every layer of
a bounded-root-discriminant tower. -/
theorem layer_population (D : ℝ) (one : 1≤D) (base : |(discr F:ℝ)|≤D^Module.finrank ℚ F) :
    let d := Module.finrank ℚ F
    let T := fixedRadius (cubicBound D) (quadraticBound D)
    let C := inputBox L T
    let H := (d:ℝ)*cutoff T
    let U := (inventory_finite (complexPlaces F) H).toFinset
    (((Real.pi/2)*T^3/(cubicBound D)^(3/2:ℝ))^d≤(C.card:ℝ)) ∧
      ((C.card:ℝ)≤(2*T+1)^(3*d)) ∧ 2^d≤U.card := by
  dsimp only
  let T := fixedRadius (cubicBound D) (quadraticBound D)
  have pos : 0<T := (Real.exp_pos _).trans_le (le_max_right ..)
  obtain ⟨cube,extn⟩ := level_radii F D one base
  have hstar := (threshold_ge_one one).1
  have hp : 0<Real.sqrt ((cubicBound D)^3) := Real.sqrt_pos.mpr (pow_pos (zero_lt_one.trans_le hstar) _)
  have boxes := mixed_signature_population L _ (CubicField.signature F).1 (CubicField.signature F).2
    (⟨T,pos.le⟩:ℝ≥0) hp cube
  rw [box_denominator one] at boxes
  have pop := mixed_field_population (Module.finrank_pos (R:=ℚ) (M:=F)) (realPlaces F) (complexPlaces F)
    (cubicBound D) (quadraticBound D) (threshold_ge_one one).2 extn
  exact ⟨boxes.1,boxes.2,pop.2.2.2.2.1⟩

/-- Select the three radius constants before asking for a layer.
The sole supply assumption is the same external theorem used in report Theorem 1. -/
theorem growing_candidate_population (supply : SplitTowerSupply) :
    ∃ D : ℝ,1≤D ∧ ∀ n : ℕ,∃ K : TotallyRealLayer,
      let F := K.carrier
      let d := Module.finrank ℚ F
      let T := fixedRadius (cubicBound D) (quadraticBound D)
      let C := inputBox (CubicField.Extension F) T
      let U := (inventory_finite (complexPlaces F) ((d:ℝ)*cutoff T)).toFinset
      n≤d ∧ (((Real.pi/2)*T^3/(cubicBound D)^(3/2:ℝ))^d≤(C.card:ℝ)) ∧
        ((C.card:ℝ)≤(2*T+1)^(3*d)) ∧ 2^d≤U.card := by
  obtain ⟨_,_,ℓ₀,h⟩ := supply
  obtain ⟨_,_,_,D,pos,_,layers⟩ := h ℓ₀ le_rfl
  refine ⟨max 1 D,le_max_left ..,?_⟩
  intro n
  obtain ⟨K,hk,disc,_⟩ := layers n
  exact ⟨K,hk,layer_population K.carrier _ (le_max_left ..) (disc.le.trans
    (pow_le_pow_left₀ pos.le (le_max_right 1 D) _))⟩

end SplitRigidity.UROP.MixedField
