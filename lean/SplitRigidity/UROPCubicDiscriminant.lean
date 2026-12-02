import SplitRigidity.UROPCubicField
import SplitRigidity.UROPDiscriminantIndex
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.NumberTheory.NumberField.Norm

/-! The cubic order with relative basis 1, s, s² has trace determinant −31. -/
open NumberField Module Matrix Polynomial
open scoped Classical BigOperators Kronecker
noncomputable section
namespace SplitRigidity.UROP.CubicField
variable {K : Type*} [Field K] [Fact (Irreducible (poly K))]
private abbrev E := AdjoinRoot (poly K)
private abbrev rootK := AdjoinRoot.root (poly K)

private def relativeBasis (K : Type*) [Field K] [Fact (Irreducible (poly K))] : Basis (Fin 3) K (AdjoinRoot (poly K)) :=
  ((AdjoinRoot.powerBasis (Fact.out (p:=Irreducible (poly K))).ne_zero).basis).reindex (finCongr (deg K))

private theorem relativeBasis_apply (i : Fin 3) : relativeBasis K i=(rootK (K:=K))^i.val := by
  rw [relativeBasis,Basis.coe_reindex,Function.comp_apply,PowerBasis.basis_eq_pow,AdjoinRoot.powerBasis_gen]
  rfl

private def gram : Matrix (Fin 3) (Fin 3) ℤ := !![3,0,-2;0,-2,-3;-2,-3,2]

private theorem relative_trace (i j : Fin 3) :
    Algebra.trace K (E (K:=K)) (rootK^i.val*rootK^j.val) = (gram i j:K) := by
  let b := relativeBasis K
  let s := rootK (K:=K)
  have r := root_rel (K:=K)
  change s^3+s+1=0 at r
  have b0 : b 0=1 := by simpa only [Fin.val_zero,pow_zero] using relativeBasis_apply (K:=K) 0
  have b1 : b 1=s := by simpa only [Fin.val_one,pow_one] using relativeBasis_apply (K:=K) 1
  have b2 : b 2=s^2 := relativeBasis_apply _
  have s3 : s^3= -b 1-b 0 := by rw [b1,b0];linear_combination r
  have s4 : s^4= -b 2-b 1 := by rw [b2,b1];linear_combination s*r
  let tr := Algebra.trace K (E (K:=K))
  have t0 : tr 1=3 := by
    have h := Algebra.trace_algebraMap (R:=K) (S:=E (K:=K)) (1:K)
    simpa only [map_one,degree_three,nsmul_eq_mul,mul_one,Nat.cast_ofNat] using h
  have diagonal (z : E (K:=K)) : tr z=
      b.repr (z*b 0) 0+b.repr (z*b 1) 1+b.repr (z*b 2) 2 := by
    rw [Algebra.trace_eq_matrix_trace b,Matrix.trace,Fin.sum_univ_three]
    simp only [Matrix.diag,Algebra.leftMulMatrix_apply,LinearMap.toMatrix_apply,Algebra.coe_lmul_eq_mul,LinearMap.mul_apply']
  have t1 : tr s=0 := by
    rw [diagonal,b0,b1,b2,mul_one,←pow_two,show s*s^2=s^3 by ring,s3,←b2,←b1]
    simp
  have t2 : tr (s^2)= -2 := by
    rw [diagonal,b0,b1,b2,mul_one,show s^2*s=s^3 by ring,show s^2*s^2=s^4 by ring,s3,s4,←b2]
    norm_num [Finsupp.single_apply,show (2:Fin 3)≠0 by decide,show (1:Fin 3)≠2 by decide]
  have t3 : tr (s^3)= -3 := by rw [s3,b0,b1,map_sub,map_neg,t1,t0];ring
  have t4 : tr (s^4)=2 := by rw [s4,b2,b1,map_sub,map_neg,t2,t1];ring
  change tr (s^i.val*s^j.val) = _
  rw [←pow_add]
  fin_cases i <;> fin_cases j <;> norm_num [gram,t0,t1,t2,t3,t4]

private def intRoot [NumberField K] [NumberField (E (K:=K))] : 𝓞 (E (K:=K)) := ⟨rootK,by
  refine ⟨poly ℤ,by unfold poly;monicity!,?_⟩
  simpa [poly] using root_rel (K:=K)⟩

private def towerFamily [NumberField K] [NumberField (E (K:=K))] {ι : Type*} (b : ι→𝓞 K)
    (i : ι × Fin 3) : 𝓞 (E (K:=K)) :=
  RingOfIntegers.mapRingHom (algebraMap K (E (K:=K))) (b i.1)*intRoot^i.2.val

private theorem tower_gram [NumberField K] [NumberField (E (K:=K))] {ι : Type*} (b : ι→𝓞 K) :
    Algebra.traceMatrix ℤ (towerFamily b)=(Algebra.traceMatrix ℤ b) ⊗ₖ gram := by
  ext ⟨i,m⟩ ⟨j,n⟩
  rw [Matrix.kronecker_apply,Algebra.traceMatrix_apply,Algebra.traceMatrix_apply,
    Algebra.traceForm_apply,Algebra.traceForm_apply]
  apply Rat.intCast_injective
  rw [Int.cast_mul,Algebra.coe_trace_int,Algebra.coe_trace_int]
  have comp (x : E (K:=K)) : Algebra.trace ℚ _ x=Algebra.trace ℚ K (Algebra.trace K _ x) :=
    (Algebra.trace_trace (R:=ℚ) (S:=K) (T:=E (K:=K)) x).symm
  rw [comp]
  let v : K := (b i:K)*(b j:K)
  have split : ((towerFamily b (i,m)*towerFamily b (j,n):𝓞 (E (K:=K))):E) =
      v • ((rootK (K:=K))^m.val*(rootK (K:=K))^n.val) := by
    change (algebraMap K (E (K:=K)) (b i:K)*(rootK (K:=K))^m.val)*(algebraMap K (E (K:=K)) (b j:K)*(rootK (K:=K))^n.val)=_
    rw [Algebra.smul_def,show algebraMap K E v=algebraMap K E (b i:K)*algebraMap K E (b j:K) from map_mul ..]
    ring
  rw [split,LinearMap.map_smul,relative_trace,smul_eq_mul]
  have scalar : v*(gram m n:K)=(gram m n:ℚ) • v := by simp [Algebra.smul_def,mul_comm]
  rw [scalar,LinearMap.map_smul,smul_eq_mul,mul_comm]
  rfl

/-- The absolute discriminant of K(s) for s³+s+1=0. Irreducibility over
K gives the relative degree; no maximal-order assumption on the power basis enters. -/
theorem discriminant_bound (K : Type*) [Field K] [NumberField K] [Fact (Irreducible (poly K))]
    [NumberField (AdjoinRoot (poly K))] :
    (NumberField.discr (AdjoinRoot (poly K))).natAbs≤(NumberField.discr K).natAbs^3*31^(Module.finrank ℚ K) := by
  let b := RingOfIntegers.basis K
  let n := Module.finrank ℚ K
  have ct : Fintype.card (Free.ChooseBasisIndex ℤ (𝓞 K))=n := by
    rw [←Module.finrank_eq_card_basis b,RingOfIntegers.rank]
  have card : Fintype.card ((Free.ChooseBasisIndex ℤ (𝓞 K)) × Fin 3)=Module.finrank ℚ (E (K:=K)) := by
    rw [Fintype.card_prod,Fintype.card_fin,ct,←Module.finrank_mul_finrank ℚ K (E (K:=K)),degree_three]
  have det : Algebra.discr ℤ (towerFamily b)=(NumberField.discr K)^3*(-31)^n := by
    rw [Algebra.discr_def,tower_gram,Matrix.det_kronecker,←Algebra.discr_def,Fintype.card_fin,
      NumberField.discr_eq_discr K b,ct]
    have g : gram.det= -31 := by rw [Matrix.det_fin_three];decide
    rw [g]
  have ne : Algebra.discr ℤ (towerFamily b)≠0 := by
    rw [det];exact mul_ne_zero (pow_ne_zero _ (discr_ne_zero K)) (pow_ne_zero _ (by decide))
  have h := field_discriminant_le (towerFamily b) card ne
  simpa only [det,Int.natAbs_mul,Int.natAbs_pow,Int.natAbs_neg,Int.natAbs_natCast,n] using h

end SplitRigidity.UROP.CubicField
