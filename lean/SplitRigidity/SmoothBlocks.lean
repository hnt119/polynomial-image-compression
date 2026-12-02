import SplitRigidity.SpectrumLift
import SplitRigidity.Conclusion

open Finset IsLocalRing
open scoped BigOperators Classical
namespace SplitRigidity

noncomputable section
variable {R : Type*} [CommRing R] [Fintype R] [IsLocalRing R]
local notation "φ" => residue R
open Spectrum (resFiber)

/-- A unit derivative gives a bijection between the indicated residue classes
in the actual finite ring. No choice of a coefficient field is needed. -/
theorem smooth_row_image (a b c x : R) (v : ResidueField R)
    (good : 2*φ c*v+φ b*φ x ≠ 0) :
    Set.InjOn (Row.form a b c x) (resFiber v) ∧
    (resFiber v).image (Row.form a b c x) =
      resFiber (Row.form (φ a) (φ b) (φ c) (φ x) v) := by
  classical
  have inj : Set.InjOn (Row.form a b c x) (resFiber v) := by
    intro y hy z hz eqn
    have ry := (mem_filter.mp (show y∈resFiber v from hy)).2
    have rz := (mem_filter.mp (show z∈resFiber v from hz)).2
    have unit : IsUnit (c*(y+z)+b*x) := (residue_ne_zero_iff_isUnit _).mp (by
      simpa only [map_add,map_mul,ry,rz,←two_mul,mul_left_comm (φ c) 2, mul_assoc] using
        (show 2*φ c*v+φ b*φ x ≠ 0 from good))
    apply sub_eq_zero.mp
    apply unit.mul_right_eq_zero.mp
    unfold Row.form at eqn
    linear_combination eqn
  refine ⟨inj,eq_of_subset_of_card_le ?_ ?_⟩
  · rintro t ht
    obtain ⟨y,hy,rfl⟩ := mem_image.mp ht
    exact mem_filter.mpr ⟨mem_univ _,by simp [Row.form,(mem_filter.mp hy).2]⟩
  · rw [card_image_of_injOn inj,Spectrum.resFiber_card v,Spectrum.resFiber_card (Row.form ..)]

/-- Sum of the actual fiber maxima over a smooth row dominates the input
weight on that row against the opposite residue mass. -/
theorem smooth_row_bound (a b c x : R) (v : ResidueField R)
    (good : 2*φ c*v+φ b*φ x ≠ 0) (α β : R → ℝ) :
    α x*(∑ y ∈ resFiber v, β y) ≤
      ∑ t ∈ resFiber (Row.form (φ a) (φ b) (φ c) (φ x) v), fiberMax (Row.form a b c) α β t := by
  obtain ⟨inj,image⟩ := smooth_row_image a b c x v good
  rw [←image,sum_image inj,mul_sum]
  exact sum_le_sum fun y _ => selected_le_fiberMax _ _ _ x y

/-- Each noncentral residue block has a smooth direction because the
gradient matrix has nonzero determinant. -/
theorem gradient_nonzero {K : Type*} [Field K] (a b c u v : K)
    (disc : b^2-4*a*c ≠ 0) (h : u ≠ 0 ∨ v ≠ 0) :
    2*c*v+b*u ≠ 0 ∨ 2*a*u+b*v ≠ 0 := by
  by_contra! eqn
  obtain ⟨hy,hx⟩ := eqn
  have hu : (b^2-4*a*c)*u=0 := by linear_combination b*hy-2*c*hx
  have hv : (b^2-4*a*c)*v=0 := by linear_combination b*hx-2*a*hy
  exact h.elim (fun hn => hn ((mul_eq_zero.mp hu).resolve_left disc))
    (fun hn => hn ((mul_eq_zero.mp hv).resolve_left disc))

theorem smooth_block_bound (a b c : R) (u v : ResidueField R)
    (disc : (φ b)^2-4*φ a*φ c ≠ 0) (off : u≠0 ∨ v≠0) (α β : R → ℝ) :
    (∑ x ∈ resFiber u, α x)*(∑ y ∈ resFiber v, β y) ≤ (resFiber (0:ResidueField R)).card *
      ∑ t ∈ resFiber (Row.form (φ a) (φ b) (φ c) u v), fiberMax (Row.form a b c) α β t := by
  classical
  have rows (a b c : R) (A B : R → ℝ) (u v : ResidueField R) (h : 2*φ c*v+φ b*u≠0) :
      (∑ x∈resFiber u,A x)*(∑ y∈resFiber v,B y) ≤ (resFiber (0:ResidueField R)).card *
        ∑ t∈resFiber (Row.form (φ a) (φ b) (φ c) u v),fiberMax (Row.form a b c) A B t := by
    rw [sum_mul, ←Spectrum.resFiber_card u]
    calc
      _ ≤ ∑ _x ∈ resFiber u, ∑ t∈resFiber (Row.form (φ a) (φ b) (φ c) u v),
            fiberMax (Row.form a b c) A B t := by
        apply sum_le_sum
        intro x hx
        have eq := (mem_filter.mp hx).2
        simpa only [eq] using smooth_row_bound a b c x v (eq ▸ h) A B
      _ = _ := by simp
  rcases gradient_nonzero _ _ _ u v disc off with h|h
  · exact rows a b c α β u v h
  · have map : Row.form c b a = Function.swap (Row.form a b c) := by
      funext x y
      unfold Function.swap Row.form
      ring
    have target : Row.form (φ c) (φ b) (φ a) v u = Row.form (φ a) (φ b) (φ c) u v := by
      unfold Row.form; ring
    simpa only [map,target,fiberMax_swap,mul_comm (∑ y∈resFiber v,β y)] using rows c b a β α v u h

end
end SplitRigidity
