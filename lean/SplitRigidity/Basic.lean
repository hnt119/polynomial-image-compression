import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.Linarith

open scoped BigOperators

namespace SplitRigidity

/-- A probability law on a finite space. Points of weight zero are allowed. -/
structure Law (X : Type*) [Fintype X] where
  weight : X → ℝ
  nonneg : ∀ x, 0 ≤ weight x
  total : ∑ x, weight x = 1

variable {X T : Type*} [Fintype X] [Fintype T]

noncomputable def mass (μ : Law X) (s : Set X) : ℝ := by
  classical
  exact ∑ x, if x ∈ s then μ.weight x else 0

theorem mass_nonneg (μ : Law X) (s : Set X) : 0 ≤ mass μ s := by
  classical
  unfold mass
  apply Finset.sum_nonneg
  intro x _
  by_cases hx : x ∈ s <;> simp [hx, μ.nonneg]

theorem mass_mono (μ : Law X) {s t : Set X} (hst : s ⊆ t) :
    mass μ s ≤ mass μ t := by
  classical
  unfold mass
  apply Finset.sum_le_sum
  intro x _
  by_cases hs : x ∈ s
  · simp [hs, hst hs]
  · by_cases ht : x ∈ t <;> simp [hs, ht, μ.nonneg]

@[simp] theorem mass_univ (μ : Law X) : mass μ Set.univ = 1 := by
  classical
  simpa [mass] using μ.total

@[simp] theorem mass_empty (μ : Law X) : mass μ ∅ = 0 := by
  classical
  simp [mass]

theorem mass_le_one (μ : Law X) (s : Set X) : mass μ s ≤ 1 := by
  exact (mass_mono μ (Set.subset_univ s)).trans_eq (mass_univ μ)

theorem mass_compl (μ : Law X) (s : Set X) : mass μ sᶜ = 1 - mass μ s := by
  classical
  have hsplit : mass μ sᶜ + mass μ s = ∑ x, μ.weight x := by
    unfold mass
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro x _
    by_cases hx : x ∈ s <;> simp [hx]
  linarith [μ.total]

def inv (r : X → T → Prop) (b : Set T) : Set X := {x | ∃ t ∈ b, r x t}

def fwd (r : X → T → Prop) (s : Set X) : Set T := {t | ∃ x ∈ s, r x t}

def InvBound (r : X → T → Prop) (μ : Law X) (ν : Law T) : Prop :=
  ∀ b : Set T, Real.sqrt (mass ν b) ≤ mass μ (inv r b)

def FwdBound (r : X → T → Prop) (μ : Law X) (ν : Law T) : Prop :=
  ∀ s : Set X, 1 - (1 - mass μ s) ^ 2 ≤ mass ν (fwd r s)

omit [Fintype X] [Fintype T] in
theorem inv_compl_fwd_subset (r : X → T → Prop) (s : Set X) :
    inv r (fwd r s)ᶜ ⊆ sᶜ := by
  intro x h hx
  obtain ⟨t, ht, hxt⟩ := h
  exact ht ⟨x, hx, hxt⟩

omit [Fintype X] [Fintype T] in
theorem fwd_compl_inv_subset (r : X → T → Prop) (b : Set T) :
    fwd r (inv r b)ᶜ ⊆ bᶜ := by
  intro t h ht
  obtain ⟨x, hx, hxt⟩ := h
  exact hx ⟨t, ht, hxt⟩

/-- Lemma 16, complement duality, for arbitrary finite probability spaces
and an arbitrary relation between them. -/
theorem invBound_iff_fwdBound (r : X → T → Prop) (μ : Law X) (ν : Law T) :
    InvBound r μ ν ↔ FwdBound r μ ν := by
  constructor
  · intro h s
    have hroot := (h (fwd r s)ᶜ).trans (mass_mono μ (inv_compl_fwd_subset r s))
    rw [mass_compl μ s] at hroot
    have hsquare := (Real.sqrt_le_left (sub_nonneg.mpr (mass_le_one μ s))).mp hroot
    rw [mass_compl ν (fwd r s)] at hsquare
    linarith only [hsquare]
  · intro h b
    have hholes := (h (inv r b)ᶜ).trans (mass_mono ν (fwd_compl_inv_subset r b))
    rw [mass_compl μ (inv r b), mass_compl ν b, sub_sub_cancel] at hholes
    apply (Real.sqrt_le_left (mass_nonneg μ (inv r b))).mpr
    linarith only [hholes]

end SplitRigidity
