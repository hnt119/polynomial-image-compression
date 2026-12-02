import SplitRigidity.FieldWeightResidue
import SplitRigidity.IdealExpansion
import SplitRigidity.FiberBounds
import SplitRigidity.UROP

open Finset
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity
namespace FieldPerturbation

/-- Mix the uniform distribution with mass h at the distinguished point. -/
def spike {X : Type*} [Fintype X] [Zero X] (h : ℝ) (h0 : 0<h) (h1 : h<1) : Law X where
  weight x := (1-h)/(Fintype.card X : ℝ) + (if x=0 then h else 0)
  nonneg x := add_nonneg (div_nonneg (sub_nonneg.mpr h1.le) (Nat.cast_nonneg _))
    (by split_ifs <;> positivity)
  total := by
    have card : (Fintype.card X : ℝ) ≠ 0 := by exact_mod_cast Fintype.card_pos.ne'
    simp [sum_add_distrib]
    field_simp
    ring

private lemma uniform_weight (X : Type*) [Fintype X] [Nonempty X] (x : X) :
    (countingLaw X).weight x = (Fintype.card X : ℝ)⁻¹ := by
  rw [countingLaw_weight,Nat.card_eq_fintype_card]

variable {K : Type*} [Field K] [Fintype K]

/-- Exact one-field values of the perturbation. -/
theorem field_exact (h2 : (2:K)≠0) (hq : 19≤Fintype.card K)
    (a b c d : K) (hc : c≠0) (hd : d≠0) (disc : d^2=b^2-4*a*c)
    (h : ℝ) (h0 : 0<h) (h1 : h<1) :
    let α := spike (X:=K) h h0 h1
    let β := countingLaw K
    let q : ℝ := Fintype.card K
    deficit (Row.form a b c) α.weight β.weight=h*(q-1)/2 ∧ l1 α.weight β.weight=2*h*(1-1/q) := by
  let q : ℝ := Fintype.card K
  let l := (1-h)/q
  let S := (UROP.squares K).image (fun z => c*z)
  let f := Row.form a b c
  let α := spike (X:=K) h h0 h1
  let β := countingLaw K
  have qpos : 0<q := by dsimp [q];exact_mod_cast Fintype.card_pos
  have lpos : 0≤l := div_nonneg (sub_nonneg.mpr h1.le) qpos.le
  have oneq : 1≤q := by dsimp [q]; exact_mod_cast (show 1≤Fintype.card K by omega)
  have ax (x : K) : α.weight x = l+(if x=0 then h else 0) := rfl
  have byy (y : K) : β.weight y = q⁻¹ := uniform_weight K y
  have zeroRow (t : K) : t∈S ↔ ∃ y, f 0 y=t := by
    simp [S,UROP.squares,f,Row.form,mem_image]
  have sc : (S.card:ℝ)=(q+1)/2 := by
    have odd := FiniteField.odd_card_of_char_ne_two (F:=K) (by
      intro he; apply h2; simpa [he] using (ringChar.Nat.cast_ringChar (R:=K)))
    rw [show S.card=(UROP.squares K).card from card_image_of_injective _ (mul_right_injective₀ hc),UROP.card_squares _ h2]
    have hh : 2*((Fintype.card K+1)/2)=Fintype.card K+1 := by omega
    have real : 2*(((Fintype.card K+1)/2:ℕ):ℝ)=q+1 := by dsimp [q];exact_mod_cast hh
    linarith
  have maxval (t : K) : fiberMax f α.weight β.weight t=(l+(if t∈S then h else 0))*q⁻¹ := by
    have nn : 0≤(if t∈S then h else 0) := by split_ifs <;> positivity
    apply le_antisymm (fiberMax_le_of_forall _ _ _ _ (mul_nonneg (add_nonneg lpos nn) (inv_nonneg.mpr qpos.le)) ?_) ?_
    · intro x y hxy
      rw [ax,byy]
      apply mul_le_mul_of_nonneg_right _ (inv_nonneg.mpr qpos.le)
      by_cases hx : x=0
      · subst x; simp [(zeroRow t).mpr ⟨y,hxy⟩]
      · simpa [hx] using add_le_add_left nn l
    · by_cases ht : t∈S
      · obtain ⟨y,hy⟩ := (zeroRow t).mp ht
        simpa [hy,ax,byy,ht] using selected_le_fiberMax f α.weight β.weight 0 y
      · obtain ⟨⟨x,y⟩,_,hf⟩ := FieldWeights.field_fiber_punctured h2 hq a b c d hc hd disc t
        change f x y=t at hf
        have hx : x≠0 := fun he => ht ((zeroRow t).mpr ⟨y,he ▸ hf⟩)
        simpa [hf,ax,byy,ht,hx] using selected_le_fiberMax f α.weight β.weight x y
  change deficit f α.weight β.weight=h*(q-1)/2 ∧ l1 α.weight β.weight=2*h*(1-1/q)
  constructor
  · unfold deficit phi
    simp_rw [maxval]
    rw [←sum_mul, sum_add_distrib]
    have ss : (∑ t : K, if t∈S then h else 0)=(S.card:ℝ)*h := by simp
    simp only [sum_const,card_univ,nsmul_eq_mul,ss,sc]
    change q*( (q*l + (q+1)/2*h)*q⁻¹)-1=_
    dsimp [l]
    field_simp
    ring
  · rw [l1,←sum_erase_add _ _ (mem_univ (0:K))]
    have negval : l-q⁻¹ = -(h/q) := by dsimp [l];field_simp;ring
    have posval : l+h-q⁻¹ = h*(1-1/q) := by dsimp [l];field_simp;ring
    have pos : 0≤h*(1-1/q) := mul_nonneg h0.le (sub_nonneg.mpr ((div_le_one qpos).mpr oneq))
    have rem : (∑ i∈univ.erase (0:K), |α.weight i-β.weight i|)=((univ.erase (0:K)).card:ℝ)*(h/q) := by
      rw [←nsmul_eq_mul,←sum_const]
      apply sum_congr rfl
      intro i hi
      simp [ax,byy,(mem_erase.mp hi).1,negval,abs_of_nonneg (div_nonneg h0.le qpos.le)]
    rw [rem,ax,byy,if_pos rfl,posval,abs_of_nonneg pos,card_erase_of_mem (mem_univ _),card_univ,
      Nat.cast_sub (show 1≤Fintype.card K by omega),Nat.cast_one]
    change (q-1)*(h/q)+h*(1-1/q)=_
    field_simp
    ring

end FieldPerturbation
end SplitRigidity
