import SplitRigidity.FieldMoments
import SplitRigidity.Ferrers

open Finset
open scoped BigOperators Classical symmDiff

namespace SplitRigidity

/-- Paper Lemma 3. Row and column degrees refer to the original labels of the
quadratic fibers. The two inequalities retain the middle term in the paper. -/
theorem separate_degree_estimates {K : Type*} [Field K] [Fintype K]
    (h2 : (2:K) ≠ 0) (a b c d : K) (ha : a ≠ 0) (hc : c ≠ 0)
    (hd : d ≠ 0) (disc : d^2 = b^2-4*a*c) (T : Finset K) (hT : 0∉T) :
    let H := fun x y : K => Row.form a b c x y ∈ T
    let row := Ferrers.rowDegree H
    let col := Ferrers.rowDegree (Function.swap H)
    let m : ℝ := T.card
    let q : ℝ := Fintype.card K
    (∑ x, ((row x:ℝ)-m)) = -m ∧ (∑ y, ((col y:ℝ)-m)) = -m ∧
    (∑ x, ((row x:ℝ)-m)^2) ≤ 2*m*(q-m) ∧ (∑ y, ((col y:ℝ)-m)^2) ≤ 2*m*(q-m) ∧
    ∀ G : K → K → Prop, Ferrers.Nested G →
      let A := m*(q-m)-((∑ x, |(row x:ℝ)-m|)+(∑ y, |(col y:ℝ)-m|))/2
      A ≤ ((Ferrers.cells G ∆ Ferrers.cells H).card:ℝ) ∧
        m*(q-m)-Real.sqrt (2*q*m*(q-m)) ≤ A := by
  classical
  let H := fun x y : K => Row.form a b c x y ∈ T
  obtain ⟨rs,cs,rm,cm⟩ := FieldMoments.separate_degree_moments h2 a b c d ha hc hd disc T hT
  have roweq (x : K) : Ferrers.rowDegree H x = (univ.filter fun y => Row.form a b c x y ∈ T).card := by
    apply congrArg Finset.card
    ext y
    simp [H]
  have coleq (y : K) : Ferrers.rowDegree (Function.swap H) y =
      (univ.filter fun x => Row.form a b c x y ∈ T).card := by
    apply congrArg Finset.card
    ext x
    simp [H,Function.swap]
  dsimp only
  rw [show (fun x y : K => Row.form a b c x y ∈ T) = H from rfl]
  refine ⟨by simpa only [roweq] using rs, by simpa only [coleq] using cs, ?_, ?_, ?_⟩
  · simpa only [roweq] using rm
  · simpa only [coleq] using cm
  intro G hn
  refine ⟨Ferrers.ferrers_strip G H hn (card_le_univ T),?_⟩
  apply sub_le_sub_left
  apply Ferrers.degree_deviations_le H
  · simpa only [roweq] using rm
  · simpa only [coleq] using cm

end SplitRigidity
