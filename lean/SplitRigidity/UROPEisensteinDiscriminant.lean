import SplitRigidity.UROPEisensteinField
import SplitRigidity.UROPDiscriminantIndex
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.NumberTheory.NumberField.Norm

open Finset NumberField Module Matrix Polynomial
open scoped Classical BigOperators Kronecker
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits.EisensteinField
open scoped EisensteinField
variable {K : Type*} [Field K] [Fact (Nonempty (K→+*ℝ))]

omit [Fact (Nonempty (K→+*ℝ))] in
private theorem basis_zero : QuadraticAlgebra.basis (-1:K) (-1) (0:Fin 2)=(1:Ext K) := by
  apply (QuadraticAlgebra.basis (-1:K) (-1)).repr.injective
  ext j
  fin_cases j <;> simp [QuadraticAlgebra.basis_repr_apply,QuadraticAlgebra.re_one,QuadraticAlgebra.im_one]

omit [Fact (Nonempty (K→+*ℝ))] in
private theorem basis_one : QuadraticAlgebra.basis (-1:K) (-1) (1:Fin 2)=(theta:Ext K) := by
  apply (QuadraticAlgebra.basis (-1:K) (-1)).repr.injective
  ext j
  fin_cases j <;> simp [QuadraticAlgebra.basis_repr_apply,theta]

omit [Fact (Nonempty (K→+*ℝ))] in
private theorem rel_trace (z : Ext K) : Algebra.trace K (Ext K) z=2*z.re-z.im := by
  rw [Algebra.trace_eq_matrix_trace (QuadraticAlgebra.basis (-1:K) (-1)),Matrix.trace,Fin.sum_univ_two]
  simp [Matrix.diag,Algebra.leftMulMatrix_apply,LinearMap.toMatrix_apply,basis_zero,basis_one,
    QuadraticAlgebra.basis_repr_apply,theta]
  ring

private theorem abs_trace [NumberField K] (z : Ext K) :
    Algebra.trace ℚ (Ext K) z=Algebra.trace ℚ K (2*z.re-z.im) := by
  rw [←rel_trace]
  exact (@Algebra.trace_trace ℚ K (Ext K) _ _ _ _ _ _
    (IsScalarTower.of_algebraMap_eq' (Subsingleton.elim (_ : ℚ →+* Ext K) _)) _ _ _ _ z).symm

private def gram : Matrix (Fin 2) (Fin 2) ℤ := !![2,-1;-1,-1]

private theorem gram_det : gram.det= -3 := by norm_num [gram,Matrix.det_fin_two]

private def integralRoot [NumberField K] : 𝓞 (Ext K) := ⟨theta,by
  refine ⟨X^2+X+1,?_,?_⟩
  · monicity!
  · simp;apply QuadraticAlgebra.ext <;> simp [theta,pow_two,QuadraticAlgebra.re_one,QuadraticAlgebra.im_one]⟩

private def integralTower [NumberField K] {ι : Type*} (b : ι→𝓞 K) (i : ι×Fin 2) : 𝓞 (Ext K) :=
  RingOfIntegers.mapRingHom (algebraMap K (Ext K)) (b i.1)*(if i.2=0 then 1 else integralRoot)

private theorem tower_trace [NumberField K] {ι : Type*} (b : ι→𝓞 K) :
    Algebra.traceMatrix ℤ (integralTower b)=(Algebra.traceMatrix ℤ b) ⊗ₖ gram := by
  ext ⟨i,m⟩ ⟨j,n⟩
  rw [Matrix.kronecker_apply,Algebra.traceMatrix_apply,Algebra.traceMatrix_apply,
    Algebra.traceForm_apply,Algebra.traceForm_apply]
  apply Rat.intCast_injective
  rw [Int.cast_mul,Algebra.coe_trace_int,Algebra.coe_trace_int,abs_trace]
  have k0 (i : ι) : (integralTower b (i,0):Ext K)=algebraMap K (Ext K) (b i:K) := by simp [integralTower]
  have k1 (i : ι) : (integralTower b (i,1):Ext K)=algebraMap K (Ext K) (b i:K)*theta := by
    simp [integralTower,integralRoot]
  push_cast
  fin_cases m <;> fin_cases n <;>
    simp [k0,k1,theta,QuadraticAlgebra.algebraMap_eq,gram] <;>
    ring_nf
  all_goals simp [mul_two,map_add]

/-- Discriminant bound for the actual Eisenstein extension. The basis of
the quadratic order has trace matrix [[2,-1],[-1,-1]] over the base. -/
theorem discriminant_bound [NumberField K] :
    (NumberField.discr (Ext K)).natAbs ≤ (NumberField.discr K).natAbs^2 * 3^(Module.finrank ℚ K) := by
  let b := RingOfIntegers.basis K
  let n := Module.finrank ℚ K
  have count : Fintype.card (Free.ChooseBasisIndex ℤ (𝓞 K))=n := by
    rw [←Module.finrank_eq_card_basis b,RingOfIntegers.rank]
  have card : Fintype.card ((Free.ChooseBasisIndex ℤ (𝓞 K))×Fin 2)=Module.finrank ℚ (Ext K) := by
    rw [Fintype.card_prod,Fintype.card_fin,count,←Module.finrank_mul_finrank ℚ K (Ext K),degree_two]
  have det : Algebra.discr ℤ (integralTower b)=(NumberField.discr K)^2*(-3)^n := by
    rw [Algebra.discr_def,tower_trace,Matrix.det_kronecker,←Algebra.discr_def,Fintype.card_fin,
      NumberField.discr_eq_discr K b,gram_det,count]
  have nonzero : Algebra.discr ℤ (integralTower b)≠0 := by rw [det];exact mul_ne_zero (pow_ne_zero 2 (discr_ne_zero K)) (pow_ne_zero _ (by decide))
  have le := field_discriminant_le (integralTower b) (by
    convert card using 1
    congr 1;exact Subsingleton.elim _ _) nonzero
  simpa only [det,Int.natAbs_mul,Int.natAbs_pow,Int.natAbs_neg,n] using le

end SplitRigidity.UROP.UnitOrbits.EisensteinField
