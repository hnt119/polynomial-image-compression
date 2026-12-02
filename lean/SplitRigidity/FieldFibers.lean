import SplitRigidity.SeparateDegrees

open Finset
open scoped BigOperators Classical
namespace SplitRigidity.FieldFibers

variable {K : Type*} [Field K] [Fintype K]

/-- The signed row count of Lemma 3 is the exact size of a union of nonzero fibers. -/
theorem cells_card (h2 : (2:K) ≠ 0) (a b c d : K) (ha : a ≠ 0) (hc : c ≠ 0)
    (hd : d ≠ 0) (disc : d^2 = b^2-4*a*c) (T : Finset K) (hT : 0∉T) :
    (Ferrers.cells (fun x y => Row.form a b c x y ∈ T)).card = T.card*(Fintype.card K-1) := by
  classical
  let H := fun x y : K => Row.form a b c x y ∈ T
  have sumdeg := (separate_degree_estimates h2 a b c d ha hc hd disc T hT).1
  have card_cells : Ferrers.cells H = univ.filter (fun z : K×K => H z.1 z.2) := by ext; simp [Ferrers.cells]
  have card_rows (x : K) : Ferrers.rowDegree H x = (univ.filter (H x)).card := by
    apply congrArg Finset.card; ext; simp
  have count : ((Ferrers.cells H).card:ℝ) = ∑ x, (Ferrers.rowDegree H x:ℝ) := by
    calc
      _ = ∑ z : K × K, if H z.1 z.2 then (1:ℝ) else 0 := by
        rw [card_cells]
        exact (Finset.sum_boole (R:=ℝ) (fun z : K×K => H z.1 z.2) univ).symm
      _ = _ := by
        rw [Fintype.sum_prod_type]
        apply sum_congr rfl
        intro x _
        rw [card_rows x]
        exact Finset.sum_boole (R:=ℝ) (H x) univ
  change ∑ x, ((Ferrers.rowDegree H x:ℝ)-T.card) = -(T.card:ℝ) at sumdeg
  rw [sum_sub_distrib,←count] at sumdeg
  simp only [sum_const,card_univ,nsmul_eq_mul] at sumdeg
  change (Ferrers.cells H).card=_
  have e : ((Ferrers.cells H).card:ℝ) = T.card*((Fintype.card K:ℝ)-1) := by linarith
  exact_mod_cast (show ((Ferrers.cells H).card:ℝ) = ((T.card*(Fintype.card K-1):ℕ):ℝ) by
    simpa [Nat.cast_sub Fintype.card_pos] using e)

/-- Over a fixed row a quadratic has at most two preimages of each target. -/
theorem row_cap (_h2 : (2:K) ≠ 0) (a b c : K) (hc : c ≠ 0) (T : Finset K) (x : K) :
    Ferrers.rowDegree (fun x y => Row.form a b c x y ∈ T) x ≤ 2*T.card := by
  classical
  let A := univ.filter (fun y => Row.form a b c x y∈T)
  have deg : Ferrers.rowDegree (fun x y => Row.form a b c x y ∈ T) x = A.card := by
    apply congrArg Finset.card
    ext
    simp [A]
  rw [deg]
  apply card_le_mul_card_image_of_maps_to (s:=A) (t:=T) (f := Row.form a b c x) (fun _ hy => (mem_filter.mp hy).2) 2
  intro t _
  let S := (univ.filter (fun y => Row.form a b c x y∈T)).filter (fun y => Row.form a b c x y=t)
  change S.card ≤ 2
  rcases S.eq_empty_or_nonempty with empty | ⟨v,hv⟩
  · simp [empty]
  · apply (card_le_card (t := {v,-b*x/c-v}) ?_).trans card_le_two
    intro y hy
    have eqn : Row.form a b c x y=Row.form a b c x v := (mem_filter.mp hy).2.trans (mem_filter.mp hv).2.symm
    unfold Row.form at eqn
    have prod : (y-v)*(c*(y+v)+b*x)=0 := by linear_combination eqn
    rcases mul_eq_zero.mp prod with h|h
    · exact mem_insert.mpr (Or.inl (sub_eq_zero.mp h))
    · apply mem_insert_of_mem
      apply mem_singleton.mpr
      field_simp
      linear_combination h

theorem col_cap (h2 : (2:K) ≠ 0) (a b c : K) (ha : a ≠ 0) (T : Finset K) (y : K) :
    Ferrers.rowDegree (Function.swap fun x z => Row.form a b c x z ∈ T) y ≤ 2*T.card := by
  have flip : (Function.swap fun x z : K => Row.form a b c x z ∈ T) =
        (fun z x => Row.form c b a z x ∈ T) := by
    funext z x
    change (Row.form a b c x z∈T) = (Row.form c b a z x∈T)
    rw [show Row.form a b c x z=Row.form c b a z x by unfold Row.form; ring]
  rw [flip]
  exact row_cap h2 c b a ha T y

end SplitRigidity.FieldFibers
