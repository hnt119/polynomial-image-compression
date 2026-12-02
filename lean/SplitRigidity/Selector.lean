import SplitRigidity.Image
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Ring.Units
import Mathlib.Tactic

open scoped BigOperators
namespace SplitRigidity

/-- Arithmetic of the reduced selector. The two split slopes and their difference
are units, as is the leading coefficient. This is applied *after* ideal reduction. -/
theorem affine_selector {A : Type*} [CommRing A] (a u v : Aˣ)
    (huv : IsUnit ((u : A) - (v : A))) :
    let A₀ : A := a * (1 - (v : A) * ↑u⁻¹)
    let B₀ : A := a * (v : A) * ↑u⁻¹
    IsUnit A₀ ∧ IsUnit B₀ ∧ Function.Bijective (fun x : A => A₀ * x + B₀) ∧
      ∀ x : A, ∃ y : A, x - (u : A) * y = 1 ∧
        (a : A) * (x - u * y) * (x - v * y) = A₀ * x + B₀ := by
  dsimp only
  have hf : 1 - (v : A) * ↑u⁻¹ = ((u : A) - (v : A)) * ↑u⁻¹ := by
    rw [sub_mul, Units.mul_inv]
  have ha : IsUnit ((a : A) * (1 - (v : A) * ↑u⁻¹)) := by
    rw [hf]
    exact a.isUnit.mul (huv.mul (u⁻¹).isUnit)
  refine ⟨ha, (a.isUnit.mul v.isUnit).mul (u⁻¹).isUnit, ?_, ?_⟩
  · exact (Equiv.addRight ((a : A) * v * ↑u⁻¹)).bijective.comp (IsUnit.isUnit_iff_mulLeft_bijective.mp ha)
  · intro x
    refine ⟨(↑u⁻¹ : A) * (x - 1), ?_, ?_⟩
    · rw [← mul_assoc, Units.mul_inv, one_mul]; ring
    · rw [← mul_assoc (u : A), Units.mul_inv, one_mul]; ring

/-- If each target has m selected rows, any nonnegative row weights may be
charged to the selected target bound m times. There is no factorization of f. -/
theorem balanced_sum {X T : Type*} [Fintype X] [Fintype T]
    (sel : X → T) (m : ℕ) (fibers : ∀ t, Nat.card {x // sel x = t} = m)
    (f : X → ℝ) (g : T → ℝ) (row : ∀ x, f x ≤ g (sel x)) :
    ∑ x, f x ≤ (m : ℝ) * ∑ t, g t := by
  classical
  calc
    ∑ x, f x ≤ ∑ x, g (sel x) := Finset.sum_le_sum fun x _ => row x
    _ = ∑ t, ∑ x, if sel x = t then g t else 0 := by
      rw [Finset.sum_comm]
      simp
    _ = ∑ t, (m : ℝ) * g t := by
      apply Finset.sum_congr rfl
      intro t _
      rw [← fibers t, Nat.card_eq_fintype_card, Fintype.card_subtype]
      rw [← Finset.sum_filter]
      simp
    _ = _ := (Finset.mul_sum ..).symm

/-- Cartesian product of selectors has product fiber sizes; also applies when
either side is a singleton (in particular the zero-fold product). -/
theorem product_selector_fibers {X Y T U : Type*} [Finite X] [Finite Y]
    (s : X → T) (t : Y → U) (m n : ℕ)
    (hm : ∀ a, Nat.card {x // s x = a} = m)
    (hn : ∀ b, Nat.card {y // t y = b} = n) (p : T × U) :
    Nat.card {xy : X × Y // (s xy.1, t xy.2) = p} = m * n := by
  let e : {xy : X × Y // (s xy.1, t xy.2) = p} ≃
      {x // s x = p.1} × {y // t y = p.2} :=
    { toFun := fun z => (⟨z.1.1, congrArg Prod.fst z.2⟩, ⟨z.1.2, congrArg Prod.snd z.2⟩)
      invFun := fun z => ⟨(z.1.1,z.2.1), Prod.ext z.1.2 z.2.2⟩
      left_inv := fun _ => rfl
      right_inv := fun _ => rfl }
  rw [Nat.card_congr e, Nat.card_prod, hm, hn]

end SplitRigidity
