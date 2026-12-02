import SplitRigidity.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

open scoped BigOperators
namespace SplitRigidity

/-- Nonnegative fiber maximum. The empty fiber contributes zero by definition. -/
noncomputable def fiberMax {R : Type*} [Fintype R] (F : R → R → R)
    (a b : R → ℝ) (t : R) : ℝ := by
  classical
  exact (((Finset.univ.filter (fun p : R × R => F p.1 p.2 = t)).sup
    (fun p => Real.toNNReal (a p.1 * b p.2)) : NNReal) : ℝ)

noncomputable def phi {R : Type*} [Fintype R] (F : R → R → R) (a b : R → ℝ) : ℝ :=
  (Fintype.card R : ℝ) * ∑ t, fiberMax F a b t

noncomputable def deficit {R : Type*} [Fintype R] (F : R → R → R) (a b : R → ℝ) : ℝ :=
  phi F a b - 1

noncomputable def l1 {R : Type*} [Fintype R] (a b : R → ℝ) : ℝ := ∑ x, |a x - b x|

noncomputable def uniformOn {R : Type*} [Fintype R] (I : Set R) (x : R) : ℝ := by
  classical
  exact if x ∈ I then ((I.toFinset.card : ℝ)⁻¹) else 0

/-- The infimum over a nonempty finite family equals the manuscript minimum. -/
noncomputable def jointDistance {R : Type*} [Fintype R] (allowed : Set (Set R))
    (a b : R → ℝ) : ℝ :=
  sInf ((fun I => l1 a (uniformOn I) + l1 b (uniformOn I)) '' allowed)

theorem l1_triangle {R : Type*} [Fintype R] (a b c : R → ℝ) :
    l1 a c ≤ l1 a b + l1 b c := by
  unfold l1
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_le_sum fun x _ => abs_sub_le _ _ _

theorem l1_comm {R : Type*} [Fintype R] (a b : R → ℝ) : l1 a b = l1 b a := by
  simp only [l1, abs_sub_comm (a _) (b _)]

theorem jointDistance_uniform_right {R : Type*} [Fintype R]
    (allowed : Set (Set R)) {I : Set R} (hI : I ∈ allowed) (a : R → ℝ) :
    jointDistance allowed a (uniformOn I) = l1 a (uniformOn I) := by
  let f := fun J : Set R => l1 a (uniformOn J) + l1 (uniformOn I) (uniformOn J)
  have lower (J : Set R) : l1 a (uniformOn I) ≤ f J := by
    simpa only [f, l1_comm (uniformOn I) (uniformOn J)] using
      (l1_triangle a (uniformOn J) (uniformOn I))
  have attained : f I = l1 a (uniformOn I) := by simp [f, l1]
  change sInf (f '' allowed) = _
  apply le_antisymm
  · rw [← attained]
    apply csInf_le (show BddBelow (f '' allowed) from ⟨0, by
      rintro _ ⟨J, _, rfl⟩
      exact add_nonneg (Finset.sum_nonneg fun x _ => abs_nonneg _) (Finset.sum_nonneg fun x _ => abs_nonneg _)⟩)
    exact ⟨I, hI, rfl⟩
  · apply le_csInf (show (f '' allowed).Nonempty from ⟨f I, I, hI, rfl⟩)
    rintro _ ⟨J, _, rfl⟩
    exact lower J

theorem l1_le_two {R : Type*} [Fintype R] (μ ν : Law R) : l1 μ.weight ν.weight ≤ 2 := by
  calc
    _ ≤ ∑ x, (μ.weight x + ν.weight x) := Finset.sum_le_sum fun x _ => by
      simpa [abs_of_nonneg (μ.nonneg x), abs_of_nonneg (ν.nonneg x)] using
        (abs_sub (μ.weight x) (ν.weight x))
    _ = 2 := by rw [Finset.sum_add_distrib, μ.total, ν.total]; norm_num

theorem selected_le_fiberMax {R : Type*} [Fintype R] (F : R → R → R)
    (a b : R → ℝ) (x y : R) : a x * b y ≤ fiberMax F a b (F x y) := by
  classical
  let s := Finset.univ.filter (fun p : R × R => F p.1 p.2 = F x y)
  have mem : (x,y) ∈ s := by simp [s]
  have h := Finset.le_sup (f := fun p : R × R => Real.toNNReal (a p.1 * b p.2)) mem
  exact le_trans (Real.le_coe_toNNReal _) (NNReal.coe_le_coe.mpr h)

end SplitRigidity
