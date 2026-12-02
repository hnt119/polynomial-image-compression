import SplitRigidity.UROP
import Mathlib.FieldTheory.Finite.Basic

open Finset
open scoped Classical
noncomputable section
namespace SplitRigidity.UROP
variable {K : Type*} [Field K] [Fintype K]

private theorem sum_scaled_squares (h2 : (2:K)≠0) {a c : K} (ha : a≠0) (hc : c≠0) (t : K) :
    ∃ x y : K, a*x^2+c*y^2=t := by
  let S := (squares K).image (fun x => a*x)
  let T := (squares K).image (fun y => t-c*y)
  have cs : S.card=(Fintype.card K+1)/2 := (card_image_of_injective _ (mul_right_injective₀ ha)).trans (card_squares _ h2)
  have ct : T.card=(Fintype.card K+1)/2 := (card_image_of_injective _ (fun x y he => (mul_right_injective₀ hc) (sub_right_inj.mp he))).trans (card_squares _ h2)
  have odd := FiniteField.odd_card_of_char_ne_two (F:=K) (by intro he;apply h2;simpa [he] using (ringChar.Nat.cast_ringChar (R:=K)))
  obtain ⟨s,hs⟩ := inter_nonempty_of_card_lt_card_add_card (subset_univ S) (subset_univ T) (by rw [card_univ,cs,ct];omega)
  obtain ⟨u,hu,hit⟩ := mem_image.mp (mem_inter.mp hs).1
  obtain ⟨v,hv,hit'⟩ := mem_image.mp (mem_inter.mp hs).2
  obtain ⟨x,_,rfl⟩ := mem_image.mp hu
  obtain ⟨y,_,rfl⟩ := mem_image.mp hv
  exact ⟨x,y,by linear_combination hit-hit'⟩

/-- Every nondegenerate homogeneous binary form represents the entire odd finite field. -/
theorem full_rank_residues (h2 : (2:K)≠0) (a b c : K) (disc : b^2-4*a*c ≠ 0) (t : K) :
    ∃ x y : K,a*x^2+b*x*y+c*y^2=t := by
  by_cases ha : a=0
  · subst a
    have hb : b≠0 := fun he => disc (by simp [he])
    refine ⟨(t-c)/b,1,?_⟩
    field_simp
    ring
  · let k := (4*a*c-b^2)/(4*a)
    have h4 : (4:K)≠0 := by rw [show (4:K)=(2:K)*2 by ring];exact mul_ne_zero h2 h2
    have hk : k≠0 := div_ne_zero (by intro he;apply disc;linear_combination -he)
      (mul_ne_zero h4 ha)
    obtain ⟨u,v,hu⟩ := sum_scaled_squares h2 ha hk t
    refine ⟨u-b*v/(2*a),v,?_⟩
    rw [←hu]
    dsimp [k]
    field_simp
    ring

/-- A nonzero rank-one form has exactly the cardinality of the square image. -/
theorem rank_one_residues (h2 : (2:K)≠0) (a b c : K) (disc : b^2=4*a*c)
    (nonzero : a≠0 ∨ b≠0 ∨ c≠0) :
    (image₂ (fun x y : K => a*x^2+b*x*y+c*y^2) univ univ).card = (Fintype.card K+1)/2 := by
  suffices ∃ u : K, u≠0 ∧ image₂ (fun x y : K => a*x^2+b*x*y+c*y^2) univ univ=(squares K).image (fun z => u*z) by
    obtain ⟨u,hu,eq⟩ := this
    rw [eq,card_image_of_injective _ (mul_right_injective₀ hu),card_squares K h2]
  by_cases ha : a=0
  · subst a
    have hb : b=0 := by simpa using disc
    subst b
    have hc : c≠0 := by simpa using nonzero
    refine ⟨c,hc,?_⟩
    ext t
    simp [squares,mem_image₂,mem_image]
  · refine ⟨a,ha,?_⟩
    ext t
    simp only [squares,mem_image₂,mem_univ,true_and,mem_image]
    constructor
    · rintro ⟨x,y,rfl⟩
      refine ⟨(x+b*y/(2*a))^2,⟨_,rfl⟩,?_⟩
      field_simp
      linear_combination y^2*disc
    · rintro ⟨_,⟨z,rfl⟩,rfl⟩
      exact ⟨z,0,by ring⟩

end SplitRigidity.UROP
