import SplitRigidity.SingularAxis

open Finset IsLocalRing
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity

/-- The disjoint central and punctured-axis capacities pay for one lift. -/
theorem singular_budget {q A B s t e e' : ℝ} (hq : 19≤q)
    (hA : 7/8≤A) (hB : 7/8≤B) (A1 : A≤1) (B1 : B≤1)
    (hs : A≤s) (ht : B≤t) (small : e≤1/(4*q^2)) (pos : 0≤e')
    (budget : s*t*(1+e')+q/4*(B*(1-A)+A*(1-B))≤1+e) :
    e'≤e ∧ 2*((1-A)+(s-A))+2*((1-B)+(t-B))≤8*(e-e') := by
  let v := 2-A-B
  have vn : 0≤v := by dsimp [v]; linarith
  have vsmall : v≤1/4 := by dsimp [v]; linarith
  have ab : 1-v≤A*B := by dsimp [v]; nlinarith [mul_nonneg (sub_nonneg.mpr A1) (sub_nonneg.mpr B1)]
  have st : A*B≤s*t := mul_le_mul hs ht (by linarith) (by linarith)
  have axes : 7/8*v≤B*(1-A)+A*(1-B) := by
    dsimp [v]; nlinarith [mul_nonneg (sub_nonneg.mpr hB) (sub_nonneg.mpr A1),
      mul_nonneg (sub_nonneg.mpr hA) (sub_nonneg.mpr B1)]
  have grow : 7/8*((s-A)+(t-B))≤s*t-A*B := by
    nlinarith [mul_nonneg (sub_nonneg.mpr hs) (show 0≤t-7/8 by linarith),
      mul_nonneg (sub_nonneg.mpr ht) (sub_nonneg.mpr hA)]
  have axisCharge : 7/4*(7/8*v)≤q/4*(B*(1-A)+A*(1-B)) :=
    mul_le_mul (by linarith) axes (by positivity) (by linarith)
  have base : s*t*e'+7/8*((s-A)+(t-B))+17/32*v≤e := by nlinarith only [budget,grow,ab,axisCharge]
  have eps : e≤1/8 := small.trans ((div_le_iff₀ (by positivity : 0<4*q^2)).mpr (by nlinarith [sq_nonneg (q-1)]))
  have tiny : e'≤1/4 := by nlinarith [mul_nonneg (show 0≤s*t-3/4 by linarith) pos]
  have lose : e'-v/4 ≤ s*t*e' := by
    nlinarith only [mul_nonneg (show 0≤s*t-(1-v) by linarith) pos,
      mul_nonneg vn (sub_nonneg.mpr tiny)]
  dsimp only [v] at *
  constructor <;> linarith

/-- At depth one the origin alone exceeds the permitted near-equality deficit. -/
theorem singular_depth_one {R : Type*} [CommRing R] [Fintype R] [IsLocalRing R]
    [Fintype (ResidueField R)] (a b c : R) (α β : Law R)
    (sz : Fintype.card R=Fintype.card (ResidueField R)) (hq : 19≤Fintype.card R)
    (hA : 7/8≤residueMass α.weight 0) (hB : 7/8≤residueMass β.weight 0)
    (small : deficit (quadratic a b c) α.weight β.weight≤1/(4*(Fintype.card R:ℝ)^2)) : False := by
  have inj := ((Fintype.bijective_iff_surjective_and_card (residue R)).mpr
    ⟨Ideal.Quotient.mk_surjective,sz⟩).injective
  have zeroFiber : Spectrum.resFiber (0:ResidueField R)={0} := by
    ext x
    simp only [Spectrum.resFiber,mem_filter,mem_univ,true_and,mem_singleton]
    exact ⟨fun e => inj (e.trans (map_zero _).symm), fun e => e ▸ map_zero _⟩
  simp only [residueMass,zeroFiber,sum_singleton] at hA hB
  let F := quadratic a b c
  have main : α.weight 0*β.weight 0 ≤ ∑ t,fiberMax F α.weight β.weight t := by
    apply le_trans _ (single_le_sum (f:=fiberMax F α.weight β.weight) (fun _ _ => NNReal.coe_nonneg _) (mem_univ 0))
    simpa [F,quadratic] using selected_le_fiberMax F α.weight β.weight 0 0
  have qbound : (19:ℝ)≤Fintype.card R := by exact_mod_cast hq
  have e : 19*((7/8)*(7/8))≤phi F α.weight β.weight := by
    apply mul_le_mul qbound ((mul_le_mul hA hB (by norm_num) (α.nonneg _)).trans main) (by norm_num) (Nat.cast_nonneg _)
  have one : 1/(4*(Fintype.card R:ℝ)^2)≤1 := (div_le_iff₀ (by positivity)).mpr (by nlinarith [sq_nonneg ((Fintype.card R:ℝ)-1)])
  change phi F _ _ - 1 ≤ _ at small
  linarith

end SplitRigidity
