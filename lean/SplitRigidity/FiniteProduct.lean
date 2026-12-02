import SplitRigidity.Product
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Ring.Finset

open scoped BigOperators

namespace SplitRigidity

/-- Transport of weighted mass under a pointwise weight-preserving bijection. -/
theorem mass_preimage_equiv {A A' : Type*} [Fintype A] [Fintype A']
    (e : A ≃ A') (μ : Law A) (μ' : Law A')
    (hw : ∀ a, μ.weight a = μ'.weight (e a)) (s : Set A') :
    mass μ (e ⁻¹' s) = mass μ' s := by
  classical
  unfold mass
  rw [← e.sum_comp (fun a => if a ∈ s then μ'.weight a else 0)]
  simp only [Set.mem_preimage, hw]

theorem invBound_transport
    {X T X' T' : Type*} [Fintype X] [Fintype T] [Fintype X'] [Fintype T']
    {r : X → T → Prop} {r' : X' → T' → Prop}
    {μ : Law X} {ν : Law T} {μ' : Law X'} {ν' : Law T'}
    (ex : X ≃ X') (et : T ≃ T') (hx : ∀ x, μ.weight x = μ'.weight (ex x))
    (ht : ∀ t, ν.weight t = ν'.weight (et t))
    (hr : ∀ x t, r x t ↔ r' (ex x) (et t)) (h : InvBound r μ ν) : InvBound r' μ' ν' := by
  intro B
  have key : inv r (et ⁻¹' B) = ex ⁻¹' inv r' B := by
    ext x
    constructor
    · rintro ⟨t, hb, hxt⟩
      exact ⟨et t, hb, (hr x t).mp hxt⟩
    · rintro ⟨t', hb, hxt⟩
      obtain ⟨t, rfl⟩ := et.surjective t'
      exact ⟨t, hb, (hr x t).mpr hxt⟩
  have hB := h (et ⁻¹' B)
  rwa [mass_preimage_equiv et ν ν' ht, key, mass_preimage_equiv ex μ μ' hx] at hB

noncomputable def piLaw {n : ℕ} {X : Fin n → Type*} [∀ i, Fintype (X i)]
    (μ : ∀ i, Law (X i)) : Law ((i : Fin n) → X i) where
  weight x := ∏ i, (μ i).weight (x i)
  nonneg x := Finset.prod_nonneg (fun i _ => (μ i).nonneg (x i))
  total := by
    rw [← Fintype.prod_sum (fun i a => (μ i).weight a)]
    simp only [Law.total, Finset.prod_const_one]

def piRel {n : ℕ} {X T : Fin n → Type*} (r : ∀ i, X i → T i → Prop)
    (x : ∀ i, X i) (t : ∀ i, T i) : Prop := ∀ i, r i (x i) (t i)

/-- Lemma 16 for a finite list of possibly different finite probability spaces.
The zero-fold product has its unique tuple and weight one. -/
theorem invBound_finProduct : ∀ {n : ℕ} {X T : Fin n → Type*}
    [∀ i, Fintype (X i)] [∀ i, Fintype (T i)]
    (r : ∀ i, X i → T i → Prop) (μ : ∀ i, Law (X i)) (ν : ∀ i, Law (T i)),
    (∀ i, InvBound (r i) (μ i) (ν i)) → InvBound (piRel r) (piLaw μ) (piLaw ν) := by
  intro n
  induction n with
  | zero =>
    intro X T _ _ r μ ν _ B
    classical
    by_cases hb : B.Nonempty
    · have hall : inv (piRel r) B = Set.univ := by
        ext x
        simp only [Set.mem_univ, iff_true]
        obtain ⟨t, hBt⟩ := hb
        exact ⟨t, hBt, fun i => Fin.elim0 i⟩
      rw [hall, mass_univ]
      exact Real.sqrt_le_one.mpr (mass_le_one _ _)
    · rw [Set.not_nonempty_iff_eq_empty.mp hb, mass_empty, Real.sqrt_zero]
      exact mass_nonneg _ _
  | succ n ih =>
    intro X T _ _ r μ ν h
    let ex := Fin.consEquiv X
    let et := Fin.consEquiv T
    have tail := ih (fun i => r i.succ) (fun i => μ i.succ) (fun i => ν i.succ) (fun i => h i.succ)
    have both := invBound_prod (h 0) tail
    apply invBound_transport ex et (μ := prodLaw (μ 0) (piLaw (fun i => μ i.succ)))
      (ν := prodLaw (ν 0) (piLaw (fun i => ν i.succ))) _ _ _ both
    · intro x
      simp [prodLaw, piLaw, ex, Fin.prod_univ_succ, Fin.consEquiv]
    · intro t
      simp [prodLaw, piLaw, et, Fin.prod_univ_succ, Fin.consEquiv]
    · intro x t
      change (r 0 x.1 t.1 ∧ (∀ i : Fin n, r i.succ (x.2 i) (t.2 i))) ↔ _
      constructor
      · rintro ⟨h0, hs⟩ i
        cases i using Fin.cases with
        | zero => exact h0
        | succ j => exact hs j
      · intro h'
        exact ⟨h' 0, fun j => h' j.succ⟩

end SplitRigidity
