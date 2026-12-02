import SplitRigidity.UROPCubicField
import SplitRigidity.UROPMixedBox
import SplitRigidity.UROPRelativePopulation

open Finset NumberField
open scoped Classical NNReal
noncomputable section
namespace SplitRigidity.UROP.MixedField

def cubicBound (D : ℝ) := (31:ℝ)^(1/3:ℝ)*D
def quadraticBound (D : ℝ) := Real.sqrt 3*cubicBound D

theorem cubic_cube (D : ℝ) : (cubicBound D)^3=31*D^3 := by
  unfold cubicBound
  rw [mul_pow,←Real.rpow_mul_natCast (by norm_num)]
  norm_num

theorem threshold_ge_one {D : ℝ} (one : 1≤D) :
    1≤cubicBound D ∧ 1≤quadraticBound D := by
  have hc : 1≤cubicBound D := one_le_mul_of_one_le_of_one_le (Real.one_le_rpow (by norm_num) (by norm_num)) one
  exact ⟨hc,one_le_mul_of_one_le_of_one_le (Real.one_le_sqrt.mpr (by norm_num)) hc⟩

private theorem sqrt_power {x : ℝ} (hx : 0≤x) (n : ℕ) : Real.sqrt (x^n)=(Real.sqrt x)^n := by
  induction n with
  | zero => simp
  | succ n ih => rw [pow_succ,pow_succ,Real.sqrt_mul (pow_nonneg hx n),ih]

/-- Translate the integral discriminants in the two successive extensions
to the precise radii used in the translated boxes. -/
theorem discriminant_estimates {d : ℕ} {D A L E : ℝ} (hD : 1≤D)
    (a : 0≤A) (l : 0≤L) (b₀ : A≤D^d)
    (bc : L≤A^3*31^d) (be : E≤L^2*3^(3*d)) :
    Real.sqrt L ≤ (Real.sqrt ((cubicBound D)^3))^d ∧
    Real.sqrt E ≤ (quadraticBound D)^(3*d) := by
  have hc := (threshold_ge_one hD).1
  have kl : L≤((cubicBound D)^3)^d := calc
    _ ≤ A^3*31^d := bc
    _ ≤ (D^d)^3*31^d := by gcongr
    _ = _ := by rw [cubic_cube,mul_pow,←pow_mul,←pow_mul,Nat.mul_comm d 3,mul_comm]
  have cube : (quadraticBound D)^(3*d)= (Real.sqrt 3)^(3*d)*((cubicBound D)^3)^d := by
    rw [quadraticBound,mul_pow,pow_mul (cubicBound D)]
  constructor
  · simpa only [sqrt_power (pow_nonneg (zero_le_one.trans hc) 3) d] using Real.sqrt_le_sqrt kl
  · rw [cube]
    calc
      _ ≤ Real.sqrt (L^2*3^(3*d)) := Real.sqrt_le_sqrt be
      _ = L*(Real.sqrt 3)^(3*d) := by rw [Real.sqrt_mul (sq_nonneg _),Real.sqrt_sq l,sqrt_power (by norm_num : (0:ℝ)≤3)]
      _ ≤ _ := by rw [mul_comm];gcongr

/-- The Appendix C.2 report writes the same positive denominator as D_*^(3/2). -/
theorem box_denominator {D : ℝ} (one : 1≤D) :
    Real.sqrt ((cubicBound D)^3)=(cubicBound D)^(3/2:ℝ) := by
  rw [Real.sqrt_eq_rpow,←Real.rpow_natCast (cubicBound D) 3,←Real.rpow_mul ((zero_le_one.trans (threshold_ge_one one).1))]
  norm_num

/-- At and above the lower input radius the exponential base is at least 4π. -/
theorem lower_population_base {D T : ℝ} (one : 1≤D) (window : 2*Real.sqrt (cubicBound D)≤T) :
    1<(Real.pi/2)*T^3/Real.sqrt ((cubicBound D)^3) := by
  let X := Real.sqrt (cubicBound D)
  have xp : 0<X := Real.sqrt_pos.mpr (zero_lt_one.trans_le (threshold_ge_one one).1)
  rw [sqrt_power (zero_le_one.trans (threshold_ge_one one).1),lt_div_iff₀ (pow_pos xp _),one_mul]
  have window3 := pow_le_pow_left₀ (mul_nonneg (by norm_num : (0:ℝ)≤2) xp.le) window 3
  change X^3<(Real.pi/2)*T^3
  nlinarith only [pow_pos xp 3, mul_pos (sub_pos.mpr Real.pi_gt_three) (pow_pos xp 3),
    mul_nonneg Real.pi_pos.le (sub_nonneg.mpr window3)]

end SplitRigidity.UROP.MixedField
