import Mathlib.RingTheory.DiscreteValuationRing.Basic
import Mathlib.RingTheory.Ideal.Norm.AbsNorm
import Mathlib.RingTheory.Ideal.Quotient.PowTransition
import Mathlib.Tactic

open IsLocalRing
namespace SplitRigidity

abbrev DVRQuot (O : Type*) [CommRing O] [IsDomain O] [IsDiscreteValuationRing O] (k : ℕ) :=
  O ⧸ (maximalIdeal O) ^ k

variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
local notation "P" => maximalIdeal O
noncomputable abbrev residueOrder (O : Type*) [CommRing O] [IsDomain O] [IsDiscreteValuationRing O] :=
  Nat.card (O ⧸ maximalIdeal O)

theorem dvrQuot_card (k : ℕ) : Nat.card (DVRQuot O k) = residueOrder O ^ k :=
  cardQuot_pow_of_prime (IsDiscreteValuationRing.not_a_field O)

theorem finite_dvrQuot (hq : 0 < residueOrder O) (k : ℕ) : Finite (DVRQuot O k) := by
  apply Nat.finite_of_card_ne_zero
  rw [dvrQuot_card]
  positivity

/-- Image of the indicated power of the maximal ideal inside the quotient. -/
abbrev dvrIdeal (O : Type*) [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
    (k s : ℕ) : Ideal (DVRQuot O k) :=
  ((maximalIdeal O) ^ s).map (Ideal.Quotient.mk ((maximalIdeal O)^k))

/-- Multiplication by πˢ raises the quotient depth by s. -/
def scaleDVR (π : O) (hπ : Irreducible π) (s n : ℕ) : DVRQuot O n →ₗ[O] DVRQuot O (s+n) :=
  Submodule.mapQ (P ^ n) (P ^ (s+n)) (π^s • LinearMap.id) (by
    intro x hx
    change π^s * x ∈ P ^ (s+n)
    rw [hπ.maximalIdeal_eq, Ideal.span_singleton_pow] at hx ⊢
    rw [Ideal.mem_span_singleton] at hx ⊢
    rcases hx with ⟨b, rfl⟩
    exact ⟨b, by rw [pow_add, mul_assoc]⟩)

@[simp] theorem scaleDVR_mk (π : O) (hπ : Irreducible π) (s n : ℕ) (x : O) :
    scaleDVR π hπ s n (Ideal.Quotient.mk _ x) = Ideal.Quotient.mk _ (π^s * x) := rfl

theorem scaleDVR_injective (π : O) (hπ : Irreducible π) (s n : ℕ) :
    Function.Injective (scaleDVR π hπ s n) := by
  intro x y
  obtain ⟨x,rfl⟩ := Ideal.Quotient.mk_surjective x
  obtain ⟨y,rfl⟩ := Ideal.Quotient.mk_surjective y
  intro h
  rw [scaleDVR_mk, scaleDVR_mk, Ideal.Quotient.eq, ← mul_sub] at h
  rw [Ideal.Quotient.eq]
  have mem_pow (j : ℕ) (b : O) : b ∈ P^j ↔ π^j ∣ b := by
    rw [hπ.maximalIdeal_eq, Ideal.span_singleton_pow, Ideal.mem_span_singleton]
  obtain ⟨z,hz⟩ := (mem_pow _ _).mp h
  rw [pow_add, mul_assoc] at hz
  exact (mem_pow _ _).mpr ⟨z, mul_left_cancel₀ (pow_ne_zero _ hπ.ne_zero) hz⟩

theorem scaleDVR_range (π : O) (hπ : Irreducible π) (s n : ℕ) :
    Set.range (scaleDVR π hπ s n) = (dvrIdeal O (s+n) s : Set _) := by
  ext x
  constructor
  · rintro ⟨z,rfl⟩
    obtain ⟨z,rfl⟩ := Ideal.Quotient.mk_surjective z
    apply Ideal.mem_map_of_mem
    rw [hπ.maximalIdeal_eq, Ideal.span_singleton_pow, Ideal.mem_span_singleton]
    exact dvd_mul_right _ _
  · intro hx
    obtain ⟨z,hz,rfl⟩ := (Ideal.mem_map_iff_of_surjective _ Ideal.Quotient.mk_surjective).mp hx
    rw [hπ.maximalIdeal_eq, Ideal.span_singleton_pow, Ideal.mem_span_singleton] at hz
    obtain ⟨w,rfl⟩ := hz
    exact ⟨Ideal.Quotient.mk _ w,rfl⟩

noncomputable def scaleIdealEquiv (π : O) (hπ : Irreducible π) (s n : ℕ) :
    DVRQuot O n ≃ dvrIdeal O (s+n) s :=
  (Equiv.ofInjective _ (scaleDVR_injective π hπ s n)).trans
    (Equiv.setCongr (scaleDVR_range π hπ s n))

theorem dvrIdeal_card (s n : ℕ) : Nat.card (dvrIdeal O (s+n) s) = residueOrder O ^ n := by
  obtain ⟨π,hπ⟩ := IsDiscreteValuationRing.exists_irreducible O
  rw [← Nat.card_congr (scaleIdealEquiv π hπ s n), dvrQuot_card]

theorem reduction_fibers (n d : ℕ) (t : DVRQuot O n) :
    Nat.card {x : DVRQuot O (n+d) // Ideal.Quotient.factorPow P (Nat.le_add_right n d) x = t}
      = residueOrder O^d := by
  let f := Ideal.Quotient.factorPow P (Nat.le_add_right n d)
  let e := AddMonoidHom.fiberEquivKerOfSurjective (f := f.toAddMonoidHom)
    (Ideal.Quotient.factor_surjective (Ideal.pow_le_pow_right (I := P) (Nat.le_add_right n d))) t
  have he : Nat.card {x // f x = t} = Nat.card (RingHom.ker f) := Nat.card_congr e
  change Nat.card {x // f x = t} = _
  rw [he]
  dsimp [f]
  rw [Ideal.Quotient.factor_ker]
  exact dvrIdeal_card n d

theorem ideal_normalization (s n : ℕ) :
    Nat.card (DVRQuot O (s+(s+n))) * Nat.card (dvrIdeal O (s+(s+n)) (s+s))
      = Nat.card (dvrIdeal O (s+(s+n)) s)^2 := by
  rw [dvrQuot_card, dvrIdeal_card, ← Nat.add_assoc, dvrIdeal_card]
  simp only [pow_add, pow_two]
  ring

end SplitRigidity
