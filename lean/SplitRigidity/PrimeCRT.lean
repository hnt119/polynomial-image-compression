import Mathlib.NumberTheory.NumberField.Basic
import Mathlib.RingTheory.Ideal.Norm.AbsNorm
import Mathlib.RingTheory.Ideal.Quotient.Operations
import Mathlib.Data.ZMod.Basic

open scoped BigOperators Function
open Finset NumberField
namespace SplitRigidity.UROP
noncomputable section

/-- Complete splitting over the rational prime p, stated in terms of the
factorization of (p) into distinct maximal ideals and their residue sizes. -/
def SplitsCompletelyAt (K : Type*) [Field K] [NumberField K] (p : ℕ) : Prop :=
  ∃ P : Fin (Module.finrank ℚ K) → Ideal (𝓞 K), Function.Injective P ∧
    (∀ j, (P j).IsMaximal) ∧ (∀ j, Ideal.absNorm (P j)=p) ∧
    Ideal.span ({(p : 𝓞 K)} : Set (𝓞 K)) = ∏ j,P j

private theorem inf_coprime {R ι : Type*} [CommRing R] [Fintype ι] (P : ι → Ideal R)
    (pair : Pairwise (IsCoprime on P)) : (⨅ i,P i) = ∏ i,P i := by
  classical
  have h (s : Finset ι) : s.inf P = ∏ i∈s,P i := by
    induction s using Finset.induction_on with
    | empty => simp [Ideal.one_eq_top]
    | insert j s hj ih =>
      rw [inf_insert,prod_insert hj,ih]
      exact Ideal.inf_eq_mul_of_isCoprime (IsCoprime.prod_right_iff.mpr fun i hi =>
        pair (fun e => hj (e ▸ hi)))
  rw [←inf_univ_eq_iInf]
  exact h _

private theorem primeLayerCRT {K : Type*} [Field K] [NumberField K] {p : ℕ}
    (hp : p.Prime) (split : SplitsCompletelyAt K p) :
    Nonempty ((𝓞 K ⧸ Ideal.span {(p:𝓞 K)}) ≃+* (Fin (Module.finrank ℚ K) → ZMod p)) := by
  classical
  obtain ⟨P,inj,mx,norm,factors⟩ := split
  have com : Pairwise (IsCoprime on P) := by
    intro i j ne
    haveI := mx i
    haveI := mx j
    exact Ideal.isCoprime_of_isMaximal (fun h => ne (inj h))
  have iso (i) : Nonempty ((𝓞 K ⧸ P i) ≃+* ZMod p) := by
    have order : Nat.card (𝓞 K ⧸ P i) = p := by
      simpa only [Ideal.absNorm_apply,Submodule.cardQuot_apply] using norm i
    haveI : Finite (𝓞 K ⧸ P i) := Nat.finite_of_card_ne_zero (order.trans_ne hp.ne_zero)
    letI := Fintype.ofFinite (𝓞 K ⧸ P i)
    exact ⟨(ZMod.ringEquivOfPrime _ hp (by simpa only [←Nat.card_eq_fintype_card] using order)).symm⟩
  exact ⟨((Ideal.quotEquivOfEq (factors.trans (inf_coprime P com).symm)).trans
    (Ideal.quotientInfRingEquivPiQuotient P com)).trans (RingEquiv.piCongrRight fun i => (iso i).some)⟩

/-- The CRT presentation used to count all residue outputs in the UROP report.
The residue maps are obtained from splitting and the prime residue degree. -/
theorem splitPrimesCRT (K : Type*) [Field K] [NumberField K] (p : Finset ℕ)
    (prime : ∀ i∈p,Nat.Prime i) (split : ∀ i∈p,SplitsCompletelyAt K i) :
    Nonempty ((𝓞 K ⧸ Ideal.span {((∏ i∈p,i : ℕ):𝓞 K)}) ≃+*
      (∀ i : p, Fin (Module.finrank ℚ K) → ZMod i.val)) := by
  classical
  let J (i : p) := Ideal.span ({(i.val : 𝓞 K)} : Set (𝓞 K))
  have cop : Pairwise (fun (i j : p) => i.val.Coprime j.val) := fun i j ne =>
    (Nat.coprime_primes (prime i i.property) (prime j j.property)).mpr (Subtype.coe_ne_coe.mpr ne)
  have cap : Pairwise (IsCoprime on J) := by
    intro i j ne
    apply Ideal.isCoprime_iff_codisjoint.mpr
    rw [codisjoint_iff]
    exact (Ideal.sup_eq_top_iff_isCoprime _ _).mpr (cop ne).cast
  have equal : (⨅ i,J i) = Ideal.span ({((∏ i∈p,i : ℕ):𝓞 K)} : Set (𝓞 K)) := by
    rw [←prod_coe_sort p (fun n : ℕ => n)]
    exact Ideal.iInf_span_singleton_natCast cop
  exact ⟨((Ideal.quotEquivOfEq equal.symm).trans (Ideal.quotientInfRingEquivPiQuotient J cap)).trans
    (RingEquiv.piCongrRight fun i => (primeLayerCRT (prime i i.property) (split i i.property)).some)⟩

end
end SplitRigidity.UROP
