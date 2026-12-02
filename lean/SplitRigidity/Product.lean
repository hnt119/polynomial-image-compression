import SplitRigidity.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Algebra.Order.BigOperators.Ring.Finset

open scoped BigOperators

namespace SplitRigidity

variable {X Y T U : Type*} [Fintype X] [Fintype Y] [Fintype T] [Fintype U]

/-- The independent product of two finite probability laws. -/
noncomputable def prodLaw (μ : Law X) (μ' : Law Y) : Law (X × Y) where
  weight p := μ.weight p.1 * μ'.weight p.2
  nonneg p := mul_nonneg (μ.nonneg _) (μ'.nonneg _)
  total := by
    classical
    rw [Fintype.sum_prod_type]
    simp only [← Finset.mul_sum, μ'.total, mul_one, μ.total]

/-- Both coordinates must be adjacent in the product relation. -/
def prodRel (r : X → T → Prop) (s : Y → U → Prop) (p : X × Y) (q : T × U) : Prop :=
  r p.1 q.1 ∧ s p.2 q.2

private theorem mass_prod (μ : Law X) (μ' : Law Y) (B : Set (X × Y)) :
    mass (prodLaw μ μ') B = ∑ x, μ.weight x * mass μ' {y | (x,y) ∈ B} := by
  classical
  unfold mass
  rw [Fintype.sum_prod_type]
  apply Finset.sum_congr rfl
  intro x _
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro y _
  by_cases h : (x,y) ∈ B <;> simp [h, prodLaw]

private theorem mass_prod_right (μ : Law X) (μ' : Law Y) (B : Set (X × Y)) :
    mass (prodLaw μ μ') B = ∑ y, μ'.weight y * mass μ {x | (x,y) ∈ B} := by
  classical
  unfold mass
  rw [Fintype.sum_prod_type_right]
  apply Finset.sum_congr rfl
  intro y _
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro x _
  by_cases h : (x,y) ∈ B <;> simp [h, prodLaw, mul_comm]

/-- The weighted finite Euclidean norm (a seminorm if the law has null points). -/
noncomputable def weightedL2 (ν : Law T) (f : T → ℝ) : ℝ :=
  Real.sqrt (∑ t, ν.weight t * f t ^ 2)

theorem weightedL2_mono (ν : Law T) {f g : T → ℝ} (hf : ∀ t, 0 ≤ f t)
    (hfg : ∀ t, f t ≤ g t) : weightedL2 ν f ≤ weightedL2 ν g := by
  unfold weightedL2
  apply Real.sqrt_le_sqrt
  apply Finset.sum_le_sum
  intro t _
  exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (hf t) (hfg t) 2) (ν.nonneg t)

private theorem weighted_inner_le (ν : Law T) (f g : T → ℝ) :
    (∑ t, ν.weight t * f t * g t) ≤ weightedL2 ν f * weightedL2 ν g := by
  have hn : 0 ≤ ∑ t, ν.weight t * f t ^ 2 :=
    Finset.sum_nonneg fun t _ => mul_nonneg (ν.nonneg _) (sq_nonneg _)
  unfold weightedL2
  rw [← Real.sqrt_mul hn]
  apply Real.le_sqrt_of_sq_le
  apply Finset.sum_sq_le_sum_mul_sum_of_sq_eq_mul
  · exact fun t _ => mul_nonneg (ν.nonneg t) (sq_nonneg _)
  · exact fun t _ => mul_nonneg (ν.nonneg t) (sq_nonneg _)
  · intro t _
    ring1

/-- Finite weighted Minkowski: the norm of a nonnegative linear combination of
arbitrary real vectors is at most the same combination of their norms. -/
theorem weightedL2_triangle_sum (ν : Law T) (w : Y → ℝ) (hw : ∀ y, 0 ≤ w y)
    (f : Y → T → ℝ) :
    weightedL2 ν (fun t => ∑ y, w y * f y t) ≤ ∑ y, w y * weightedL2 ν (f y) := by
  classical
  let g (t : T) := ∑ y, w y * f y t
  let D := weightedL2 ν g
  have hD : 0 ≤ D := Real.sqrt_nonneg _
  have hsq : D * D = ∑ t, ν.weight t * g t ^ 2 :=
    Real.mul_self_sqrt (Finset.sum_nonneg fun t _ => mul_nonneg (ν.nonneg _) (sq_nonneg _))
  have key : D * D ≤ D * (∑ y, w y * weightedL2 ν (f y)) := calc
    D * D = ∑ t, ν.weight t * g t * (∑ y, w y * f y t) := by
      rw [hsq]; exact Finset.sum_congr rfl fun _ _ => by rw [sq, ← mul_assoc]
    _ = ∑ y, w y * ∑ t, ν.weight t * g t * f y t := by
      simp_rw [Finset.mul_sum]
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun _ _ => Finset.sum_congr rfl fun _ _ => by ring1
    _ ≤ ∑ y, w y * (D * weightedL2 ν (f y)) :=
      Finset.sum_le_sum fun y _ => mul_le_mul_of_nonneg_left (weighted_inner_le ν g (f y)) (hw y)
    _ = D * (∑ y, w y * weightedL2 ν (f y)) := by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ => mul_left_comm ..
  change D ≤ _
  obtain hzero | hpos := hD.eq_or_lt
  · rw [← hzero]
    exact Finset.sum_nonneg fun y _ => mul_nonneg (hw y) (Real.sqrt_nonneg _)
  · exact le_of_mul_le_mul_left key hpos

/-- Lemma 16, the two-factor assertion, applied directly to output sets. Take
sections of the output set, apply norm monotonicity to their inverse-neighborhood
bounds, apply finite Minkowski, and then apply the first factor's bound. -/
theorem invBound_prod {r : X → T → Prop} {s : Y → U → Prop}
    {μ : Law X} {ν : Law T} {μ' : Law Y} {ν' : Law U}
    (hr : InvBound r μ ν) (hs : InvBound s μ' ν') :
    InvBound (prodRel r s) (prodLaw μ μ') (prodLaw ν ν') := by
  classical
  intro B
  let sectionB (t : T) : Set U := {u | (t,u) ∈ B}
  let g (t : T) := Real.sqrt (mass ν' (sectionB t))
  let A (y : Y) : Set T := {t | y ∈ inv s (sectionB t)}
  have hg (t : T) : 0 ≤ g t := Real.sqrt_nonneg _
  have hg_sq (t : T) : g t ^ 2 = mass ν' (sectionB t) := Real.sq_sqrt (mass_nonneg _ _)
  have hnorm : (∑ t, ν.weight t * g t ^ 2) = mass (prodLaw ν ν') B := by
    simp_rw [hg_sq]
    exact (mass_prod ν ν' B).symm
  have hslice (y : Y) : {x | (x,y) ∈ inv (prodRel r s) B} = inv r (A y) := by
    ext x
    constructor
    · rintro ⟨⟨t,u⟩, hB, hxt, hyu⟩
      exact ⟨t, ⟨u, hB, hyu⟩, hxt⟩
    · rintro ⟨t, ⟨u, hB, hyu⟩, hxt⟩
      exact ⟨(t,u), hB, hxt, hyu⟩
  let col (y : Y) (t : T) : ℝ := if t ∈ A y then 1 else 0
  have havg (t : T) : (∑ y, μ'.weight y * col y t) = mass μ' (inv s (sectionB t)) := by
    unfold mass
    apply Finset.sum_congr rfl
    intro y _
    by_cases hy : y ∈ inv s (sectionB t) <;> simp [col, A, hy]
  have hcol (y : Y) : weightedL2 ν (col y) = Real.sqrt (mass ν (A y)) := by
    unfold weightedL2 mass
    congr 1
    apply Finset.sum_congr rfl
    intro t _
    by_cases ht : t ∈ A y <;> simp [col, ht]
  calc
    Real.sqrt (mass (prodLaw ν ν') B) = weightedL2 ν g := congrArg Real.sqrt hnorm.symm
    _ ≤ weightedL2 ν (fun t => ∑ y, μ'.weight y * col y t) :=
      weightedL2_mono ν hg fun t => (hs (sectionB t)).trans_eq (havg t).symm
    _ ≤ ∑ y, μ'.weight y * weightedL2 ν (col y) :=
      weightedL2_triangle_sum ν μ'.weight μ'.nonneg col
    _ ≤ ∑ y, μ'.weight y * mass μ (inv r (A y)) := Finset.sum_le_sum fun y _ =>
      mul_le_mul_of_nonneg_left ((hcol y).le.trans (hr (A y))) (μ'.nonneg y)
    _ = mass (prodLaw μ μ') (inv (prodRel r s) B) := by
      rw [mass_prod_right]
      simp_rw [hslice]

end SplitRigidity
