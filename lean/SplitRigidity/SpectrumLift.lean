import SplitRigidity.Spectrum
import Mathlib.Algebra.Order.Chebyshev

namespace SplitRigidity.Spectrum
open Finset IsLocalRing
open scoped BigOperators Classical

noncomputable section
variable {S : Type*} [CommRing S] [Fintype S] [IsLocalRing S]
variable [Fintype (ResidueField S)]
local notation "φ" => residue S

def resFiber (u : ResidueField S) : Finset S := univ.filter (fun x => φ x = u)

omit [Fintype (ResidueField S)] in
theorem resFiber_card (u : ResidueField S) : (resFiber u).card = (resFiber (0:ResidueField S)).card :=
  AddMonoidHom.card_fiber_eq_of_mem_range φ (Ideal.Quotient.mk_surjective u)
    (Ideal.Quotient.mk_surjective 0)

omit [Fintype (ResidueField S)] in
/-- On a nonzero residue class, a unit multiple of the square map followed by a translation
bijectionally exhausts the corresponding target residue class. -/
theorem resFiber_square_sum (h2 : (2:ResidueField S) ≠ 0) (a b : S) (ha : IsUnit a)
    (u : ResidueField S) (hu : u ≠ 0) (f : S → ℝ) :
    ∑ y ∈ resFiber u, f (a*y^2+b) = ∑ t ∈ resFiber (φ a*u^2+φ b), f t := by
  classical
  let g (y:S) := a*y^2+b
  have hinj : Set.InjOn g (resFiber u) := by
    intro y hy z hz he
    have hy' := (mem_filter.mp (show y ∈ resFiber u from hy)).2
    have hz' := (mem_filter.mp (show z ∈ resFiber u from hz)).2
    have hunit : IsUnit (y+z) := (residue_ne_zero_iff_isUnit _).mp (by
      rw [map_add,hy',hz',←two_mul]; exact mul_ne_zero h2 hu)
    have hyz : y^2=z^2 := ha.mul_left_cancel (add_right_cancel he)
    have hzero : (y+z)*(y-z)=0 := by linear_combination hyz
    exact sub_eq_zero.mp (hunit.mul_right_eq_zero.mp hzero)
  have hsub : (resFiber u).image g ⊆ resFiber (φ a*u^2+φ b) := by
    intro z hz
    obtain ⟨y,hy,rfl⟩ := mem_image.mp hz
    exact mem_filter.mpr ⟨mem_univ _,by simp [g,(mem_filter.mp hy).2]⟩
  have heq := eq_of_subset_of_card_le hsub (by
    rw [card_image_of_injOn hinj,resFiber_card u,resFiber_card (φ a*u^2+φ b)])
  rw [←heq, Finset.sum_image hinj]

/-- The actual (unnormalized) transition, using y=x+w and retaining unit w. -/
def ringOp (f : S → ℝ) (x : S) : ℝ :=
  ∑ y : S, if φ y=φ x then 0 else f (y^2-x^2)

def fiberCentered (f : S → ℝ) : Prop :=
  ∀ u : ResidueField S, ∑ t ∈ resFiber u, f t = 0

/-- On data of mean zero on every target residue, only the critical column residue contributes. -/
theorem ringOp_on_fiberCentered (h2 : (2:ResidueField S) ≠ 0) {f : S → ℝ}
    (hf : fiberCentered f) (x : S) :
    ringOp f x = if φ x = 0 then 0 else ∑ y ∈ resFiber (0:ResidueField S), f (y^2-x^2) := by
  classical
  have part : ringOp f x = ∑ v : ResidueField S,
      if v=φ x then 0 else ∑ y ∈ resFiber v, f (y^2-x^2) := by
    unfold ringOp resFiber
    simp_rw [sum_filter]
    calc
      _ = ∑ y : S, ∑ v : ResidueField S,
          if φ y=v then (if v=φ x then 0 else f (y^2-x^2)) else 0 := by simp
      _ = _ := by
        rw [sum_comm]
        apply sum_congr rfl
        intro v _
        by_cases hv : v=φ x <;> simp [hv]
  rw [part, Finset.sum_eq_single (0:ResidueField S)]
  · by_cases hx : φ x=0
    · simp [hx]
    · rw [if_neg (Ne.symm hx),if_neg hx]
  · intro v _ hv
    by_cases hx : v=φ x
    · simp [hx]
    · rw [if_neg hx]
      simpa [sub_eq_add_neg] using (resFiber_square_sum h2 1 (-x^2) isUnit_one v hv f).trans (hf _)
  · simp

/-- The centered-within-residue output is also centered within every input residue. -/
theorem ringOp_preserves_fiberCentered (h2 : (2:ResidueField S) ≠ 0) {f : S → ℝ}
    (hf : fiberCentered f) : fiberCentered (ringOp f) := by
  classical
  intro z
  by_cases hz : z=0
  · apply sum_eq_zero
    intro x hx
    rw [ringOp_on_fiberCentered h2 hf, (mem_filter.mp hx).2, hz,if_pos rfl]
  · calc
      ∑ x ∈ resFiber z, ringOp f x =
          ∑ x ∈ resFiber z, ∑ y ∈ resFiber (0:ResidueField S), f (y^2-x^2) := by
        apply sum_congr rfl
        intro x hx
        rw [ringOp_on_fiberCentered h2 hf, (mem_filter.mp hx).2,if_neg hz]
      _ = 0 := by
        rw [sum_comm]
        apply sum_eq_zero
        intro y _
        simpa [sub_eq_add_neg,add_comm] using
          (resFiber_square_sum h2 (-1) (y^2) isUnit_one.neg z hz f).trans (hf _)

omit [CommRing S] [Fintype S] [IsLocalRing S] [Fintype (ResidueField S)] in
theorem sum_le_twice_of_fibers {T : Type*} [Fintype T] (U : Finset S)
    (k : S → T) (g : T → ℝ) (hg : ∀ t, 0 ≤ g t)
    (hmax : ∀ t, (U.filter fun x => k x=t).card ≤ 2) :
    ∑ x ∈ U, g (k x) ≤ 2 * ∑ t, g t := by
  classical
  calc
    ∑ x ∈ U, g (k x) = ∑ t, ∑ x ∈ U, if k x=t then g t else 0 := by
      rw [sum_comm]; simp
    _ ≤ ∑ t, 2 * g t := by
      apply sum_le_sum; intro t _
      rw [←sum_filter, sum_const,nsmul_eq_mul]
      exact mul_le_mul_of_nonneg_right (by exact_mod_cast hmax t) (hg t)
    _ = _ := (mul_sum ..).symm

omit [Fintype S] [Fintype (ResidueField S)] in
private theorem same_square {x z : S} (h2 : (2:ResidueField S) ≠ 0)
    (hx : φ x ≠ 0) (he : x^2=z^2) : x=z ∨ x= -z := by
  have hzero : (x+z)*(x-z)=0 := by linear_combination he
  by_cases h : φ x=φ z
  · have hu : IsUnit (x+z) := (residue_ne_zero_iff_isUnit _).mp (by
      rw [map_add,←h,←two_mul]; exact mul_ne_zero h2 hx)
    exact Or.inl (sub_eq_zero.mp (hu.mul_right_eq_zero.mp hzero))
  · have hu : IsUnit (x-z) := (residue_ne_zero_iff_isUnit _).mp (by
      rw [map_sub]; exact sub_ne_zero.mpr h)
    exact Or.inr (eq_neg_of_add_eq_zero_left (hu.mul_left_eq_zero.mp hzero))

/-- Squared norm bound on the critical part, before division by the unit count.
There are m columns in the critical residue; each critical column and target have
at most two unit rows. -/
theorem ringOp_fiberCentered_sq (h2 : (2:ResidueField S) ≠ 0) {f : S → ℝ}
    (hf : fiberCentered f) :
    ∑ x, (ringOp f x)^2 ≤ 2 * ((resFiber (0:ResidueField S)).card : ℝ)^2 *
      ∑ t, (f t)^2 := by
  classical
  let E := resFiber (0:ResidueField S)
  let U := univ.filter (fun x : S => φ x ≠ 0)
  let m : ℝ := E.card
  have mpos : 0 ≤ m := Nat.cast_nonneg _
  have col (y:S) : ∑ x ∈ U, (f (y^2-x^2))^2 ≤ 2*∑ t, (f t)^2 := by
    apply sum_le_twice_of_fibers U (fun x => y^2-x^2) (fun t => (f t)^2)
      (fun _ => sq_nonneg _)
    intro t
    let V := U.filter (fun x => y^2-x^2=t)
    change V.card ≤ 2
    by_cases he : V.Nonempty
    · obtain ⟨z,hz⟩ := he
      refine (card_le_card (t := {z,-z}) ?_).trans card_le_two
      intro x hx
      obtain ⟨hxU,hxt⟩ := mem_filter.mp hx
      have hzEq := (mem_filter.mp hz).2
      have heq : x^2=z^2 := by linear_combination hzEq - hxt
      simpa using same_square h2 (mem_filter.mp hxU).2 heq
    · simp [not_nonempty_iff_eq_empty.mp he]
  calc
    ∑ x, (ringOp f x)^2 = ∑ x ∈ U, (∑ y ∈ E, f (y^2-x^2))^2 := by
      rw [show U = univ.filter (fun x:S => φ x ≠ 0) from rfl, sum_filter]
      apply sum_congr rfl
      intro x _
      rw [ringOp_on_fiberCentered h2 hf]
      by_cases hx : φ x=0 <;> simp [hx,E]
    _ ≤ ∑ x ∈ U, m * ∑ y ∈ E, (f (y^2-x^2))^2 := by
      apply sum_le_sum; intro x _
      exact sq_sum_le_card_mul_sum_sq
    _ = m * ∑ y ∈ E, ∑ x ∈ U, (f (y^2-x^2))^2 := by rw [←mul_sum,sum_comm]
    _ ≤ m * ∑ _y ∈ E, (2*∑ t, (f t)^2) :=
      mul_le_mul_of_nonneg_left (sum_le_sum fun y _ => col y) mpos
    _ = _ := by simp [m,E]; ring

theorem sum_residue_classes (f : S → ℝ) :
    ∑ x, f x = ∑ v : ResidueField S, ∑ x ∈ resFiber v, f x := by
  classical
  simp only [resFiber, sum_filter]
  rw [sum_comm]
  simp

theorem sum_residue_pullback (g : ResidueField S → ℝ) :
    ∑ x, g (φ x) = ((resFiber (0:ResidueField S)).card:ℝ) * ∑ v, g v := by
  classical
  rw [sum_residue_classes, mul_sum]
  apply sum_congr rfl
  intro v _
  calc
    ∑ x ∈ resFiber v, g (φ x) = ∑ _x ∈ resFiber v, g v := by
      apply sum_congr rfl
      intro x hx
      rw [(mem_filter.mp hx).2]
    _ = _ := by rw [sum_const,nsmul_eq_mul,resFiber_card v]

theorem ringOp_pullback (g : ResidueField S → ℝ) (x : S) :
    ringOp (fun t => g (φ t)) x =
      ((resFiber (0:ResidueField S)).card:ℝ) * fieldOp g (φ x) := by
  rw [fieldOp_rows]
  simpa only [ringOp,map_sub,map_pow] using
    (sum_residue_pullback (S:=S) (fun z => if z=φ x then 0 else g (z^2-(φ x)^2)))

/-- The extremizing field function lifted to every positive-depth quotient. -/
theorem ringOp_attains (h2 : (2:ResidueField S) ≠ 0) (hq : 3 < Fintype.card (ResidueField S)) :
    ∃ f : S → ℝ, (∑ t,f t=0) ∧ (0 < ∑ t,(f t)^2) ∧
      (∑ x,(ringOp f x)^2) = 2*(Fintype.card (ResidueField S):ℝ)*
        ((resFiber (0:ResidueField S)).card:ℝ)^2*(∑ t,(f t)^2) := by
  obtain ⟨g,hg,hpos,heq⟩ := fieldOp_attains h2 hq
  let m : ℝ := (resFiber (0:ResidueField S)).card
  have hm : 0 < m := by
    have h : 0 < (resFiber (0:ResidueField S)).card :=
      Finset.card_pos.mpr ⟨0, Finset.mem_filter.mpr ⟨mem_univ _,map_zero _⟩⟩
    dsimp [m]; exact_mod_cast h
  refine ⟨fun t => g (φ t),?_,?_,?_⟩
  · rw [sum_residue_pullback,hg,mul_zero]
  · exact (sum_residue_pullback (S:=S) (fun z => (g z)^2)).symm ▸ mul_pos hm hpos
  · calc
      (∑ x, (ringOp (fun t => g (φ t)) x)^2) =
          m^2 * ∑ x:S,(fieldOp g (φ x))^2 := by
        simp_rw [ringOp_pullback,mul_pow]
        exact (mul_sum ..).symm
      _ = _ := by
        rw [sum_residue_pullback (S:=S) (fun z => (fieldOp g z)^2),heq,
          sum_residue_pullback (S:=S) (fun z => (g z)^2)]
        dsimp [m]; ring

end
end SplitRigidity.Spectrum
