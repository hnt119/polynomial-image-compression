import Mathlib.Algebra.Order.Chebyshev
import Mathlib.Combinatorics.Pigeonhole
import Mathlib.Tactic

/-! Fiber counts for the UROP report §2.3 and the paper's real-construction certificate. -/
open Finset
open scoped BigOperators Classical
namespace SplitRigidity.UROP

/-- Each attained value contributes one, even if its fiber is a singleton. -/
theorem reciprocal_fibers {X T : Type*} [DecidableEq T] (S : Finset X) (f : X → T) :
    ∑ x ∈ S, (1:ℝ) / (S.filter (fun y => f y = f x)).card = (S.image f).card := by
  classical
  let weight (x : X) := (1:ℝ) / (S.filter (fun y => f y = f x)).card
  change ∑ x ∈ S, weight x = _
  rw [← sum_fiberwise_of_maps_to (fun x hx => mem_image_of_mem f hx) weight]
  calc
    _ = ∑ _t ∈ S.image f, (1:ℝ) := by
      apply sum_congr rfl
      intro t ht
      let F := S.filter (fun y => f y=t)
      have pos : F.Nonempty := by
        obtain ⟨x,hx,rfl⟩ := mem_image.mp ht
        exact ⟨x,mem_filter.mpr ⟨hx,rfl⟩⟩
      change ∑ x ∈ F, weight x = _
      calc
        _ = ∑ _x ∈ F, (1:ℝ)/F.card := sum_congr rfl fun x hx => by
          dsimp [weight,F]
          rw [(show f x=t from (mem_filter.mp hx).2)]
        _ = 1 := by simp [pos.card_pos.ne']
    _ = _ := by simp

/-- The Cauchy–Schwarz bound in Appendix B.4, also valid on the empty input. -/
theorem fiber_energy {X T : Type*} [DecidableEq T] (S : Finset X) (f : X → T) :
    S.card^2 ≤ (S.image f).card * ∑ t ∈ S.image f, (S.filter (fun x => f x=t)).card^2 := by
  calc
    S.card^2 = (∑ t ∈ S.image f,(S.filter (fun x => f x=t)).card)^2 := by
      congr 1
      exact card_eq_sum_card_image f S
    _ ≤ _ := sq_sum_le_card_mul_sum_sq

end SplitRigidity.UROP

namespace SplitRigidity

private theorem occupied_mass {A R : Type*} [DecidableEq R] (X : Finset A) (label : A → R)
    (L : ℝ) (pop : ∀ b ∈ X.image label, L ≤ (X.filter (fun x => label x=b)).card) :
    L*(X.image label).card ≤ X.card := by
  calc
    _ = ∑ _b ∈ X.image label, L := by simp [mul_comm]
    _ ≤ ∑ b ∈ X.image label, ((X.filter (fun x => label x=b)).card:ℝ) :=
      sum_le_sum pop
    _ = _ := by exact_mod_cast (card_eq_sum_card_image label X).symm

/-- At fixed per-class lower populations and upper output capacity, the residue
ratio multiplies the normalized upper certificate for the full real image. -/
theorem real_image_certificate {R : Type*} [Fintype R] [DecidableEq R]
    (X Y : Finset ℝ) (hx : X.Nonempty) (hy : Y.Nonempty)
    (ρ σ : ℝ → R) (F : R → R → R) (P : ℝ → ℝ → ℝ) (D : R → Finset ℝ)
    (L M U : ℝ) (hL : 0<L) (hM : 0<M)
    (px : ∀ b ∈ X.image ρ, L ≤ (X.filter (fun x => ρ x=b)).card)
    (py : ∀ c ∈ Y.image σ, M ≤ (Y.filter (fun y => σ y=c)).card)
    (cap : ∀ t ∈ image₂ F (X.image ρ) (Y.image σ), (D t).card ≤ U)
    (cover : ∀ x ∈ X, ∀ y ∈ Y, P x y ∈ D (F (ρ x) (σ y))) :
    let B := X.image ρ
    let C := Y.image σ
    let Λ := (Fintype.card R:ℝ)*(image₂ F B C).card/(B.card*C.card)
    ((image₂ P X Y).card:ℝ)/(X.card*Y.card) ≤ U/(Fintype.card R*L*M)*Λ := by
  classical
  let T := image₂ F (X.image ρ) (Y.image σ)
  have subset : image₂ P X Y ⊆ T.biUnion D := by
    rintro z hz
    obtain ⟨x,hx',y,hy',rfl⟩ := mem_image₂.mp hz
    exact mem_biUnion.mpr ⟨_,mem_image₂.mpr ⟨_,mem_image_of_mem _ hx',_,mem_image_of_mem _ hy',rfl⟩,
      cover x hx' y hy'⟩
  have out : ((image₂ P X Y).card:ℝ) ≤ T.card*U := by
    calc
      _ ≤ ((∑ t ∈ T,(D t).card : ℕ):ℝ) := by
        exact_mod_cast (card_le_card subset).trans card_biUnion_le
      _ = ∑ t ∈ T, ((D t).card:ℝ) := by push_cast; rfl
      _ ≤ ∑ _t ∈ T,U := sum_le_sum cap
      _ = _ := by simp
  have bx : (0:ℝ) < (X.image ρ).card := by exact_mod_cast (hx.image ρ).card_pos
  have cy : (0:ℝ) < (Y.image σ).card := by exact_mod_cast (hy.image σ).card_pos
  have x0 : (0:ℝ)<X.card := by exact_mod_cast hx.card_pos
  have y0 : (0:ℝ)<Y.card := by exact_mod_cast hy.card_pos
  have u0 : 0 ≤ U := by
    obtain ⟨x,hx'⟩ := hx
    obtain ⟨y,hy'⟩ := hy
    exact (Nat.cast_nonneg _).trans (cap _ (mem_image₂.mpr
      ⟨_,mem_image_of_mem _ hx',_,mem_image_of_mem _ hy',rfl⟩))
  letI : Nonempty R := ⟨ρ 0⟩
  have r0 : (0:ℝ)<Fintype.card R := by exact_mod_cast Fintype.card_pos
  have inputs := mul_le_mul (occupied_mass X ρ L px) (occupied_mass Y σ M py)
    (mul_nonneg hM.le cy.le) x0.le
  dsimp only
  calc
    _ ≤ (T.card*U)/(X.card*Y.card:ℝ) := div_le_div_of_nonneg_right out (by positivity)
    _ ≤ (T.card*U)/((L*(X.image ρ).card)*(M*(Y.image σ).card)) :=
      div_le_div_of_nonneg_left (by positivity) (by positivity) inputs
    _ = _ := by dsimp [T]; field_simp

end SplitRigidity
