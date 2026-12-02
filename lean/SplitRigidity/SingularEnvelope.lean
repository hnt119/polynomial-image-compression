import SplitRigidity.SingularIdeal
import SplitRigidity.CentralBlock
import SplitRigidity.ResidueMass

open Finset IsLocalRing
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity

/-- The normalized fiber envelopes in Lemma 8. -/
def normalizedWeights {X : Type*} [Fintype X] (f : X→ℝ) (nn : ∀ x, 0≤f x)
    (pos : 0<∑ x,f x) : Law X where
  weight x := f x / ∑ y,f y
  nonneg x := div_nonneg (nn x) pos.le
  total := by rw [←sum_div,div_self pos.ne']

/-- Positive scaling restores the raw capacity of the envelopes. -/
theorem normalized_phi_le {X : Type*} [Fintype X] (F : X→X→X) (f g : X→ℝ)
    (hf : ∀ x,0≤f x) (hg : ∀ x,0≤g x) (pf : 0<∑ x,f x) (pg : 0<∑ x,g x) :
    (∑ x,f x)*(∑ x,g x)*phi F (normalizedWeights f hf pf).weight (normalizedWeights g hg pg).weight ≤
      phi F f g := by
  let S := (∑ x,f x)*(∑ x,g x)
  have ps : 0<S := mul_pos pf pg
  have point (t) : fiberMax F (normalizedWeights f hf pf).weight (normalizedWeights g hg pg).weight t ≤ fiberMax F f g t / S := by
    apply fiberMax_le_of_forall _ _ _ _ (div_nonneg (NNReal.coe_nonneg _) ps.le)
    intro x y eq
    change (f x / _)*(g y / _)≤_
    rw [div_mul_div_comm]
    exact div_le_div_of_nonneg_right (eq ▸ selected_le_fiberMax F f g x y) ps.le
  have bound := sum_le_sum (s:=univ) (fun t _ => point t)
  rw [←sum_div] at bound
  have scaled := (le_div_iff₀ ps).mp bound
  unfold phi
  change S*(_*_)≤_
  rw [mul_left_comm, mul_comm S]
  exact mul_le_mul_of_nonneg_left scaled (Nat.cast_nonneg _)

private theorem comparison_cost {X : Type*} [Fintype X] (α μ : Law X) (C : Set X) (s : ℝ)
    (hs : mass α C≤s) (dom : ∀ x∈C, α.weight x≤s*μ.weight x) :
    l1 α.weight μ.weight ≤ 2*((1-mass α C)+(s-mass α C)) := by
  classical
  let A := mass α C
  have one : A≤1 := mass_le_one α C
  let off (x : X) := if x∈Cᶜ then α.weight x else 0
  have outside : ∑ x,off x=1-A := by
    rw [←mass_compl α C]
    unfold mass
    apply sum_congr rfl
    intro x _
    by_cases h : x∈C <;> simp [off,h]
  have point (x : X) : |α.weight x-μ.weight x| ≤
      (μ.weight x-α.weight x)+2*(s-A)*μ.weight x+2*off x := by
    apply abs_le.mpr
    have nn := mul_nonneg (show 0≤s-A from sub_nonneg.mpr hs) (μ.nonneg x)
    have nno : 0≤off x := by by_cases h : x∈C <;> simp [off,h,α.nonneg]
    constructor
    · linarith
    · by_cases h : x∈C
      · have ax := dom x h
        have := mul_nonneg (sub_nonneg.mpr one) (μ.nonneg x)
        simp [off,h] at *
        nlinarith
      · simp [off,h]
        linarith [μ.nonneg x]
  calc
    _ ≤ ∑ x,((μ.weight x-α.weight x)+2*(s-A)*μ.weight x+2*off x) := sum_le_sum fun x _ => point x
    _ = _ := by rw [sum_add_distrib,sum_add_distrib,sum_sub_distrib,←mul_sum,←mul_sum,α.total,μ.total,outside];ring

variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]

def centralEnvelope (π : O) (hπ : Irreducible π) (n : ℕ)
    [Fintype (DVRQuot O (1+(1+n)))] (α : Law (DVRQuot O (1+(1+n)))) : DVRQuot O n→ℝ :=
  fiberWeight (rowReduction π hπ 1 n) (fun x => α.weight x.val)

variable (π : O) (hπ : Irreducible π) (n : ℕ)
  [Fintype (DVRQuot O (1+(1+n)))] [Fintype (DVRQuot O n)]
  [IsLocalRing (DVRQuot O (1+(1+n)))]

omit [Fintype (DVRQuot O n)] in
theorem mass_centralIdeal (α : Law (DVRQuot O (1+(1+n)))) :
    mass α (dvrIdeal O (1+(1+n)) 1 : Set _) = residueMass α.weight 0 := by
  unfold residueMass mass
  rw [central_residue_sum _ (by omega),←sum_filter]
  exact sum_subtype _ (by simp) _

theorem centralEnvelope_mass (α : Law (DVRQuot O (1+(1+n)))) :
    residueMass α.weight 0≤(residueOrder O:ℝ)*∑ u,centralEnvelope π hπ n α u := by
  unfold residueMass
  rw [central_residue_sum _ (by omega)]
  apply sum_le_fiberWeight
  intro u
  simpa using rowReduction_fibers π hπ 1 n u

/-- The normalized lift is within twice the mass outside plus twice the envelope excess. -/
theorem centralEnvelope_cost (hq : 0<residueOrder O) (α : Law (DVRQuot O (1+(1+n))))
    (pos : 0<∑ u,centralEnvelope π hπ n α u) :
    let f := centralEnvelope π hπ n α
    let P := normalizedWeights f (fun _ => NNReal.coe_nonneg _) pos
    let A := residueMass α.weight 0
    l1 α.weight (centralLift π hπ n P.weight) ≤ 2*((1-A)+((residueOrder O:ℝ)*(∑ u,f u)-A)) := by
  dsimp only
  let f := centralEnvelope π hπ n α
  let P := normalizedWeights f (fun _ => NNReal.coe_nonneg _) pos
  let T := centralLift π hπ n P.weight
  have qpos : 0<(residueOrder O:ℝ) := by exact_mod_cast hq
  have nn (x) : 0≤T x := by
    by_cases h : x∈dvrIdeal O (1+(1+n)) 1
    · change 0≤centralLift π hπ n P.weight x
      rw [centralLift_apply_mem π hπ n P.weight ⟨x,h⟩]
      exact div_nonneg (P.nonneg _) qpos.le
    · change 0≤centralLift π hπ n P.weight x
      rw [centralLift_apply_notMem π hπ n P.weight h]
  have zero : centralLift π hπ n (fun _ => 0)=fun _ => 0 := by
    funext x; simp [centralLift]
  have total : ∑ x,T x=1 := by
    have eq := centralLift_l1 π hπ n hq P.weight (fun _ => 0)
    rw [zero] at eq
    simpa only [l1,sub_zero,show centralLift π hπ n P.weight=T from rfl,
      abs_of_nonneg (nn _), abs_of_nonneg (P.nonneg _),P.total] using eq
  let μ : Law (DVRQuot O (1+(1+n))) := ⟨T,nn,total⟩
  rw [←mass_centralIdeal n α]
  apply comparison_cost α μ _
  · rw [mass_centralIdeal]; exact centralEnvelope_mass π hπ n α
  · intro x hx
    have bound := le_fiberWeight (rowReduction π hπ 1 n) (fun z => α.weight z.val) ⟨x,hx⟩
    change α.weight x≤ _*centralLift π hπ n P.weight x
    rw [centralLift_apply_mem π hπ n P.weight ⟨x,hx⟩]
    change α.weight x≤ _*(f _ / (∑ u,f u) / _)
    convert bound using 1
    change ((residueOrder O:ℝ)*(∑ u,f u))*(f _ / (∑ u,f u) / (residueOrder O:ℝ)) = f _
    field_simp [qpos.ne',show (∑ u,f u)≠0 from pos.ne']

end SplitRigidity
