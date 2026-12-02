import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.RingTheory.AlgebraicIndependent.TranscendenceBasis
import Mathlib.Tactic
open Finset MvPolynomial
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.Balanced

private theorem euler_coeff {K : Type*} [CommRing K] [IsDomain K] {ι : Type*}
    (i : ι) (a : ι→₀ℕ) (P : MvPolynomial ι K) :
    coeff a (X i*pderiv i P)=(a i:K)*coeff a P := by
  classical
  induction P using MvPolynomial.induction_on' with
  | monomial m c =>
    rw [X_mul_pderiv_monomial]
    rw [←Nat.cast_smul_eq_nsmul K,coeff_smul]
    simp only [smul_eq_mul,coeff_monomial]
    split_ifs with h
    · subst a;rfl
    · simp
  | add p q hp hq => simp only [map_add,mul_add,coeff_add,hp,hq]

private theorem partial_drop {K : Type*} [CommRing K] [IsDomain K] {ι : Type*}
    (i : ι) {P : MvPolynomial ι K} (pos : 0<P.totalDegree) :
    (pderiv i P).totalDegree<P.totalDegree := by
  classical
  apply Nat.lt_of_le_pred pos
  apply Finset.sup_le
  intro b hb
  have eq := euler_coeff i (Finsupp.single i 1+b) P
  rw [coeff_X_mul] at eq
  have ins : Finsupp.single i 1+b ∈ P.support := by
    apply mem_support_iff.mpr
    intro zero
    exact (mem_support_iff.mp hb) (by rw [eq,zero,mul_zero])
  have degree := le_totalDegree ins
  rw [Finsupp.sum_add_index' (fun _ => rfl) (fun _ _ _ => rfl),Finsupp.sum_single_index (by simp)] at degree
  exact Nat.le_pred_of_lt (by omega)

/-- If every formal partial derivative vanishes in characteristic zero,
then the polynomial is constant. -/
private theorem partials_zero {K : Type*} [CommRing K] [IsDomain K] [CharZero K] {ι : Type*}
    {P : MvPolynomial ι K} (all : ∀ i,pderiv i P=0) : P=C (coeff 0 P) := by
  classical
  ext a
  by_cases az : a=0
  · subst a;simp
  · obtain ⟨i,hi⟩ : ∃ i,a i≠0 := by contrapose! az;ext i; exact az i
    have he := euler_coeff i a P
    rw [all i,mul_zero,coeff_zero] at he
    have z := (mul_eq_zero.mp he.symm).resolve_left (by exact_mod_cast hi)
    simpa [coeff_C,Ne.symm az] using z

private theorem chain_partial {K : Type*} [CommRing K] [IsDomain K] {m d : ℕ}
    (f : Fin d→MvPolynomial (Fin m) K) (P : MvPolynomial (Fin d) K) (j : Fin m) :
    pderiv j (aeval f P)=∑ i, aeval f (pderiv i P)*pderiv j (f i) := by
  classical
  induction P using MvPolynomial.induction_on with
  | C c => simp
  | add p q hp hq => simp only [map_add,hp,hq,add_mul,sum_add_distrib]
  | mul_X p i hp =>
    simp only [map_mul,aeval_X,pderiv_mul,map_add,hp, pderiv_X,add_mul,sum_add_distrib]
    simp [Pi.single_apply, mul_comm,mul_left_comm, Finset.mul_sum, apply_ite]

/-- The full row-rank condition means that the coefficient rows have no
polynomial linear relation. Differentiating a least-degree dependency proves
algebraic independence in characteristic zero. -/
theorem independent_of_jacobian {K : Type*} [CommRing K] [IsDomain K] [CharZero K] {d m : ℕ}
    (f : Fin d→MvPolynomial (Fin m) K)
    (rank : ∀ a : Fin d→MvPolynomial (Fin m) K,
      (∀ j,∑ i,a i*pderiv j (f i)=0) → ∀ i,a i=0) : AlgebraicIndependent K f := by
  apply algebraicIndependent_iff.mpr
  intro P
  induction h : P.totalDegree using Nat.strong_induction_on generalizing P with
  | h n ih =>
    intro zero
    have v := rank (fun i => aeval f (pderiv i P)) (fun j => by rw [←chain_partial,zero,map_zero])
    by_cases np : 0<P.totalDegree
    · have der : ∀ i,pderiv i P=0 := fun i => ih _ (h ▸ partial_drop i np) _ rfl (v i)
      have c := partials_zero der
      rw [c,aeval_C] at zero
      rw [c]
      simpa using zero
    · have c := totalDegree_eq_zero_iff_eq_C.mp (Nat.eq_zero_of_not_pos np)
      rw [c,aeval_C] at zero
      rw [c]
      simpa using zero

end SplitRigidity.UROP.Balanced
