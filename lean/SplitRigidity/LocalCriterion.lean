import SplitRigidity.Basic
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

open scoped BigOperators

namespace SplitRigidity
namespace LocalCriterion

variable {X T : Type*} [Fintype X] [Fintype T]

/-- A conditional probability kernel, including the two required marginals and edge support.
The joint mass at (x,t) is μ.weight x * transition x t. -/
structure Kernel (r : X → T → Prop) (μ : Law X) (ν : Law T) where
  transition : X → T → ℝ
  nonneg : ∀ x t, 0 ≤ transition x t
  stochastic : ∀ x, ∑ t, transition x t = 1
  marginal : ∀ t, ∑ x, μ.weight x * transition x t = ν.weight t
  supported : ∀ x t, μ.weight x ≠ 0 → ¬ r x t → transition x t = 0

/-- A probability coupling specified by its joint masses and their two marginals. -/
structure Coupling (r : X → T → Prop) (μ : Law X) (ν : Law T) where
  joint : X → T → ℝ
  nonneg : ∀ x t, 0 ≤ joint x t
  row : ∀ x, ∑ t, joint x t = μ.weight x
  column : ∀ t, ∑ x, joint x t = ν.weight t
  supported : ∀ x t, ¬ r x t → joint x t = 0

private theorem joint_eq_zero_of_null {r : X → T → Prop} {μ : Law X} {ν : Law T}
    (C : Coupling r μ ν) (x : X) (hx : μ.weight x = 0) (t : T) : C.joint x t = 0 := by
  have htotal : ∑ u, C.joint x u = 0 := (C.row x).trans hx
  exact (Finset.sum_eq_zero_iff_of_nonneg (fun u _ => C.nonneg x u)).mp htotal t (Finset.mem_univ _)

/-- On a null row use the target law as an arbitrary conditional version. -/
noncomputable def conditional {r : X → T → Prop} {μ : Law X} {ν : Law T}
    (C : Coupling r μ ν) : Kernel r μ ν where
  transition x t := if μ.weight x = 0 then ν.weight t else C.joint x t / μ.weight x
  nonneg x t := by
    split_ifs
    · exact ν.nonneg _
    · exact div_nonneg (C.nonneg _ _) (μ.nonneg _)
  stochastic x := by
    by_cases hx : μ.weight x = 0
    · simpa [hx] using ν.total
    · simp only [hx, if_false, div_eq_mul_inv, ← Finset.sum_mul, C.row, mul_inv_cancel₀ hx]
  marginal t := by
    rw [← C.column t]
    apply Finset.sum_congr rfl
    intro x _
    by_cases hx : μ.weight x = 0
    · simp [hx, joint_eq_zero_of_null C x hx t]
    · simp [hx, mul_div_cancel₀]
  supported x t hx hr := by simp [hx, C.supported _ _ hr]

def mean (μ : Law X) (f : X → ℝ) : ℝ := ∑ x, μ.weight x * f x

def applyKernel {r : X → T → Prop} {μ : Law X} {ν : Law T}
    (K : Kernel r μ ν) (f : T → ℝ) (x : X) : ℝ := ∑ t, K.transition x t * f t

noncomputable def flag (s : Set X) (x : X) : ℝ := by
  classical
  exact if x ∈ s then 1 else 0

theorem mean_flag (μ : Law X) (b : Set X) : mean μ (flag b) = mass μ b := by
  classical
  unfold mean flag mass
  apply Finset.sum_congr rfl
  intro x _
  by_cases hx : x ∈ b <;> simp [hx]

omit [Fintype X] in
theorem flag_sq (b : Set X) (x : X) : (flag b x)^2 = flag b x := by
  classical
  by_cases hx : x ∈ b <;> simp [flag, hx]

theorem mean_shift (μ : Law X) (f : X → ℝ) (c : ℝ) :
    mean μ (fun x => f x - c) = mean μ f - c := by
  simp [mean, mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul, μ.total]

theorem mean_center_sq (μ : Law X) (f : X → ℝ) (c : ℝ) :
    mean μ (fun x => (f x - c)^2)
      = mean μ (fun x => (f x)^2) - mean μ f * (2*c) + c^2 := by
  unfold mean
  calc
    ∑ x, μ.weight x * (f x - c)^2 =
        ∑ x, ((μ.weight x * (f x)^2 - (μ.weight x * f x) * (2*c)) +
          μ.weight x * c^2) := by
          apply Finset.sum_congr rfl
          intro x _
          ring
    _ = _ := by
      rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.sum_mul,
        ← Finset.sum_mul, μ.total, one_mul]

variable {r : X → T → Prop} {μ : Law X} {ν : Law T}

theorem kernel_shift (K : Kernel r μ ν) (f : T → ℝ) (c : ℝ) (x : X) :
    applyKernel K (fun t => f t - c) x = applyKernel K f x - c := by
  simp [applyKernel, mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul, K.stochastic]

theorem mean_kernel (K : Kernel r μ ν) (f : T → ℝ) :
    mean μ (applyKernel K f) = mean ν f := by
  unfold mean applyKernel
  simp_rw [Finset.mul_sum, ← mul_assoc]
  rw [Finset.sum_comm]
  simp_rw [← Finset.sum_mul, K.marginal]

theorem kernel_flag_off (K : Kernel r μ ν) (b : Set T) (x : X) (hx : x ∉ inv r b)
    (hpos : μ.weight x ≠ 0) :
    applyKernel K (flag b) x = 0 := by
  classical
  unfold applyKernel
  apply Finset.sum_eq_zero
  intro t _
  by_cases ht : t ∈ b
  · rw [K.supported x t hpos (fun h => hx ⟨t, ht, h⟩), zero_mul]
  · simp [flag, ht]

/-- Weighted Cauchy–Schwarz on the part of the row space where f can be nonzero. -/
theorem supported_mean_sq (μ : Law X) (s : Set X) (f : X → ℝ)
    (hs : ∀ x, x ∉ s → μ.weight x ≠ 0 → f x = 0) :
    (mean μ f)^2 ≤ mass μ s * mean μ (fun x => (f x)^2) := by
  classical
  unfold mean mass
  apply Finset.sum_sq_le_sum_mul_sum_of_sq_eq_mul
  · intro x _
    by_cases hx : x ∈ s <;> simp [hx, μ.nonneg]
  · intro x _
    exact mul_nonneg (μ.nonneg x) (sq_nonneg _)
  · intro x _
    by_cases hx : x ∈ s
    · simp only [if_pos hx]
      ring
    · by_cases hw : μ.weight x = 0
      · simp [hx, hw]
      · simp [hx, hs x hx hw]

/-- The squared centered operator-norm hypothesis ||K|| ≤ 1/2, on all real tests. -/
def CenteredContraction (K : Kernel r μ ν) : Prop :=
  ∀ f : T → ℝ, mean ν f = 0 →
    mean μ (fun x => (applyKernel K f x)^2) ≤ (1 / 4 : ℝ) * mean ν (fun t => (f t)^2)

theorem indicator_moment (K : Kernel r μ ν) (hK : CenteredContraction K) (b : Set T) :
    mean μ (fun x => (applyKernel K (flag b) x)^2) ≤
      (mass ν b)^2 + (1/4 : ℝ) * (mass ν b - (mass ν b)^2) := by
  have hz : mean ν (fun t => flag b t - mass ν b) = 0 := by
    rw [mean_shift, mean_flag, sub_self]
  have h := hK _ hz
  simp_rw [kernel_shift] at h
  rw [mean_center_sq, mean_center_sq, mean_kernel, mean_flag] at h
  simp_rw [flag_sq] at h
  rw [mean_flag] at h
  linarith only [h]

/-- The large-set scalar step, including b=1. -/
theorem sqrt_le_of_moments {a b : ℝ} (hb : 0 < b) (hb1 : b ≤ 1)
    (hlarge : 1/3 ≤ Real.sqrt b)
    (hm : b^2 ≤ a * (b^2 + (1/4 : ℝ) * (b - b^2))) :
    Real.sqrt b ≤ a := by
  have hscale : 4*b ≤ a*(1+3*b) := by
    apply (mul_le_mul_iff_left₀ hb).mp
    nlinarith only [hm]
  have hu := Real.sqrt_nonneg b
  have hu1 : Real.sqrt b ≤ 1 := (Real.sqrt_le_left zero_le_one).mpr (by simpa using hb1)
  have hfactor := mul_nonneg (mul_nonneg hu (sub_nonneg.mpr hu1))
    (show 0 ≤ 3 * Real.sqrt b - 1 by linarith)
  have hlow : Real.sqrt b * (1+3*b) ≤ 4*b := by
    calc
      Real.sqrt b * (1+3*b) = Real.sqrt b * (1+3*(Real.sqrt b)^2) := by
        rw [Real.sq_sqrt hb.le]
      _ ≤ 4*(Real.sqrt b)^2 := by nlinarith only [hfactor]
      _ = 4*b := by rw [Real.sq_sqrt hb.le]
  exact (mul_le_mul_iff_left₀ (show 0 < 1+3*b by linarith)).mp (hlow.trans hscale)

/-- Lemma 17: a finite supported coupling with sufficiently small centered operator norm,
and enough rows for every singleton target, yields the required square-root expansion. -/
theorem invBound_of_local_criterion (K : Kernel r μ ν) (hK : CenteredContraction K)
    (hsingle : ∀ t : T, (1/3 : ℝ) ≤ mass μ (inv r {t})) :
    InvBound r μ ν := by
  classical
  intro b
  by_cases hb : 0 < mass ν b
  · by_cases hlarge : (1/3 : ℝ) ≤ Real.sqrt (mass ν b)
    · have hcs := supported_mean_sq μ (inv r b) (applyKernel K (flag b)) (kernel_flag_off K b)
      rw [mean_kernel, mean_flag] at hcs
      apply sqrt_le_of_moments hb (mass_le_one ν b) hlarge
      exact hcs.trans (mul_le_mul_of_nonneg_left (indicator_moment K hK b) (mass_nonneg μ _))
    · obtain ⟨t, ht⟩ : b.Nonempty := by
        by_contra h
        have he := Set.not_nonempty_iff_eq_empty.mp h
        simp [he] at hb
      have hsub : inv r {t} ⊆ inv r b := by
        intro x hx
        obtain ⟨u, hu, hxu⟩ := hx
        have hut : u = t := hu
        exact ⟨u, hut ▸ ht, hxu⟩
      exact (le_of_not_ge hlarge).trans ((hsingle t).trans (mass_mono μ hsub))
  · have hz := le_antisymm (le_of_not_gt hb) (mass_nonneg ν b)
    rw [hz, Real.sqrt_zero]
    exact mass_nonneg μ _

theorem invBound_of_coupling (C : Coupling r μ ν) (hC : CenteredContraction (conditional C))
    (hsingle : ∀ t : T, (1/3 : ℝ) ≤ mass μ (inv r {t})) :
    InvBound r μ ν :=
  invBound_of_local_criterion (conditional C) hC hsingle

end LocalCriterion
end SplitRigidity
