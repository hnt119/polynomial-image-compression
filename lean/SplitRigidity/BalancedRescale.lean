import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Tactic
open Finset MvPolynomial
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity.UROP.Balanced

/-- Independent nonzero rescalings preserve the degree and nonvanishing of
an exceptional polynomial while putting it in the original parent coordinates. -/
theorem rescale_exception {K ι : Type*} [Field K] (c : ι→K) (cpos : ∀ i,c i≠0)
    (P : MvPolynomial ι K) (pn : P≠0) :
    ∃ Q : MvPolynomial ι K, Q≠0 ∧ Q.totalDegree≤P.totalDegree ∧
      ∀ x : ι→K, MvPolynomial.eval x Q=MvPolynomial.eval (fun i => c i*x i) P := by
  classical
  let weight (a : ι→₀ℕ) := a.prod (fun i n => c i^n)
  let Q := ∑ a∈P.support,monomial a (coeff a P*weight a)
  have coef (a) : coeff a Q = coeff a P*weight a := by
    simp only [Q,coeff_sum,coeff_monomial]
    by_cases ha : a∈P.support
    · simp [ha]
    · simp [ha,notMem_support_iff.mp ha]
  have support : Q.support=P.support := by
    ext a
    have non : weight a≠0 := prod_ne_zero_iff.mpr (fun i _ => pow_ne_zero _ (cpos i))
    simp [mem_support_iff,coef,non]
  have nz : Q≠0 := MvPolynomial.support_nonempty.mp (support ▸ MvPolynomial.support_nonempty.mpr pn)
  refine ⟨Q,nz,by simp only [totalDegree,support,le_refl],?_⟩
  intro x
  conv_rhs => rw [P.as_sum]
  simp only [Q,map_sum,eval_monomial]
  apply sum_congr rfl
  intro a _
  simp only [mul_pow,weight,Finsupp.prod,prod_mul_distrib]
  ring

end SplitRigidity.UROP.Balanced
