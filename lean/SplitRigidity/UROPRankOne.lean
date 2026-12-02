import SplitRigidity.UROPTheorem

open Finset

noncomputable section
namespace SplitRigidity.UROP

/-- The same input set is used in both variables, and every ordered pair is counted. -/
def HasPowerSaving (f : ℝ → ℝ → ℝ) : Prop :=
  ∃ ε : ℝ, 0 < ε ∧ ∀ N : ℕ, ∃ A : Finset ℝ, N ≤ A.card ∧
    ((image₂ f A A).card : ℝ) ≤ (A.card : ℝ) ^ (2-ε)

private theorem postcompose {f g : ℝ → ℝ → ℝ} (hf : HasPowerSaving f)
    (h : ℝ → ℝ) (factor : ∀ x y, g x y = h (f x y)) : HasPowerSaving g := by
  classical
  obtain ⟨ε, pos, sets⟩ := hf
  refine ⟨ε, pos, fun N => ?_⟩
  obtain ⟨A, size, bound⟩ := sets N
  refine ⟨A, size, le_trans ?_ bound⟩
  have image : image₂ g A A = (image₂ f A A).image h := by
    rw [image_image₂, show g = (fun x y => h (f x y)) from funext fun x => funext (factor x)]
  rw [image]
  exact_mod_cast card_image_le

private theorem common_denominator {n : ℕ} (f : Fin n → ℚ) :
    ∃ D : ℕ, 0 < D ∧ ∃ z : Fin n → ℤ, ∀ i, (z i : ℝ) = (D : ℝ) * (f i : ℝ) := by
  classical
  let D := ∏ i, (f i).den
  have divides (i : Fin n) : (f i).den ∣ D := dvd_prod_of_mem _ (mem_univ i)
  choose m hm using divides
  refine ⟨D, prod_pos (fun i _ => (f i).den_pos), fun i => (m i : ℤ) * (f i).num, fun i => ?_⟩
  have num : (f i : ℝ) * ((f i).den : ℝ) = ((f i).num : ℝ) := by
    exact_mod_cast Rat.mul_den_eq_num (f i)
  rw [hm i]
  push_cast
  rw [← num]
  ring

private theorem rational_square (supply : SplitTowerSupply) (a b c e : ℚ) :
    HasPowerSaving (fun x y : ℝ => ((a : ℝ)*x+(b : ℝ)*y)^2+(c : ℝ)*x+(e : ℝ)*y) := by
  obtain ⟨D, pos, z, eqs⟩ := common_denominator ![a,b,c,e]
  have ea : (z 0 : ℝ) = D*(a : ℝ) := eqs 0
  have eb : (z 1 : ℝ) = D*(b : ℝ) := eqs 1
  have ec : (z 2 : ℝ) = D*(c : ℝ) := eqs 2
  have ee : (z 3 : ℝ) = D*(e : ℝ) := eqs 3
  have nz : (D : ℝ) ≠ 0 := by exact_mod_cast pos.ne'
  apply postcompose (square_plus_linear_compression supply (z 0) (z 1) (D*z 2) (D*z 3))
    (fun t => t / (D : ℝ)^2)
  intro x y
  dsimp only
  push_cast
  rw [ea, eb, ec, ee]
  field_simp

private theorem rank_one_leading (supply : SplitTowerSupply) (a b c d e k : ℚ)
    (ha : a ≠ 0) (rank : b^2 = 4*a*c) :
    HasPowerSaving (fun x y : ℝ => (a:ℝ)*x^2+(b:ℝ)*x*y+(c:ℝ)*y^2+(d:ℝ)*x+(e:ℝ)*y+(k:ℝ)) := by
  apply postcompose (rational_square supply (2*a) b (4*a*d) (4*a*e))
    (fun t => t/(4*(a:ℝ))+(k:ℝ))
  intro x y
  dsimp only
  push_cast
  have nz : (a : ℝ) ≠ 0 := by exact_mod_cast ha
  have hh : (b:ℝ)^2 = 4*(a:ℝ)*(c:ℝ) := by exact_mod_cast rank
  field_simp
  linear_combination -y^2 * hh

/-- UROP rational rank-one corollary, with the original constant term and the full real image. -/
theorem rational_rank_one_compression (supply : SplitTowerSupply) (a b c d e k : ℚ)
    (rank : b^2 = 4*a*c) (nonzero : a ≠ 0 ∨ b ≠ 0 ∨ c ≠ 0) :
    HasPowerSaving (fun x y : ℝ => (a:ℝ)*x^2+(b:ℝ)*x*y+(c:ℝ)*y^2+(d:ℝ)*x+(e:ℝ)*y+(k:ℝ)) := by
  classical
  by_cases ha : a = 0
  · have hb : b = 0 := by simpa [ha] using rank
    have hc : c ≠ 0 := nonzero.resolve_left (not_not.mpr ha) |>.resolve_left (not_not.mpr hb)
    obtain ⟨ε,pos,sets⟩ := rank_one_leading supply c b a e d k hc (by rw [rank]; ring)
    refine ⟨ε,pos,fun N => ?_⟩
    obtain ⟨A,size,bound⟩ := sets N
    refine ⟨A,size,?_⟩
    rw [image₂_swap] at bound
    convert bound using 4
    funext x y
    ring
  · exact rank_one_leading supply a b c d e k ha rank

end SplitRigidity.UROP
