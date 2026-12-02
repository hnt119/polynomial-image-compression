import SplitRigidity.UROPBalancedTypes
import Mathlib.FieldTheory.KummerPolynomial
import Mathlib.FieldTheory.RatFunc.Degree
import Mathlib.RingTheory.AdjoinRoot

/-! Actual last-layer monomial coefficients, retaining every carry, followed
by a rank certificate for the four differential columns of Q. -/
open Finset Matrix Polynomial
open scoped BigOperators Polynomial
noncomputable section
namespace SplitRigidity.UROP.Balanced.Rank

/-- Exponents before reduction, in the positive monomial pair. -/
private def exponents (l : Label) : ℤ×ℤ :=
  let a : ℤ := l.1.val
  let i : ℤ := ((l.2-l.1+3:Fin 7).val:ℤ)-3
  (a,a+i)

private def negExp (e : ℤ×ℤ) : ℤ×ℤ := (-e.1,-e.2)

private def powers (a b : Label) : Fin 4 → ℤ×ℤ :=
  ![exponents a,negExp (exponents a),exponents b,negExp (exponents b)]

/-- A common τ² clears negative powers for both signs and all 49 types. -/
private def carry (e : ℤ) : ℕ := (e/7+2).toNat

private def term (e : ℤ) (r i : Fin 7) : ℤ[X] := if r=i then X^(carry e) else 0

def coeffs (a b : Label) : Matrix (Fin 7) (Fin 4) ℤ[X] := fun i j =>
  2*term (powers a b j).1 (colLabel a b j).1 i-term (powers a b j).2 (colLabel a b j).2 i

private def delta (r i : Fin 7) : ℤ := if r=i then 1 else 0

private theorem dot_delta (r s : Fin 7) : (∑ i,delta r i*delta s i)=delta r s := by
  simp [delta]

private theorem gram_formula (a b : Label) :
    (∑ i,(2*delta a.1 i-delta a.2 i)*(2*delta b.1 i-delta b.2 i))=gramEntry a b := by
  calc
    _ = ∑ i,(4*(delta a.1 i*delta b.1 i)-2*(delta a.1 i*delta b.2 i)-
        2*(delta a.2 i*delta b.1 i)+delta a.2 i*delta b.2 i) := by
          apply sum_congr rfl;intro i _;ring
    _ = _ := by simp only [sum_sub_distrib,sum_add_distrib,←mul_sum,dot_delta];rfl

private theorem at_one (a b : Label) :
    ((coeffs a b)ᵀ*(coeffs a b)).map (Polynomial.evalRingHom (1:ℤ))=gram a b := by
  ext i j
  change Polynomial.eval 1 (∑ k,(coeffs a b k i)*(coeffs a b k j))=_
  rw [Polynomial.eval_finset_sum]
  calc
    _ = ∑ k,(2*delta (colLabel a b i).1 k-delta (colLabel a b i).2 k)*
      (2*delta (colLabel a b j).1 k-delta (colLabel a b j).2 k) := by
        apply sum_congr rfl
        intro k _
        simp only [coeffs,term,delta,Polynomial.eval_mul,Polynomial.eval_sub,Polynomial.eval_ofNat]
        split_ifs <;> simp
    _ = _ := gram_formula _ _

/-- Nonvanishing over the polynomial ring proves generic rank, without
regarding τ=1 as a specialization of the degree-seven field extension. -/
theorem gram_polynomial_ne {a b : Label} (ok : admissible a b) :
    ((coeffs a b)ᵀ*(coeffs a b)).det≠0 := by
  intro z
  apply gram_det_ne ok
  rw [←at_one]
  exact ((Polynomial.evalRingHom (1:ℤ)).map_det _).symm.trans (by rw [z,map_zero])

/-- Generic rank survives any injective map on the coefficient polynomials.
In particular this applies in every characteristic-zero rational function field. -/
theorem linearIndependent_coeffs_at {K : Type*} [Field K] (f : ℤ[X] →+* K)
    {a b : Label} (nonzero : f ((coeffs a b)ᵀ*(coeffs a b)).det≠0) :
    LinearIndependent K (((coeffs a b).map f).col) := by
  let M := (coeffs a b).map f
  have nz : (Mᵀ*M).det≠0 := by
    change (((coeffs a b)ᵀ).map f*((coeffs a b).map f)).det≠0
    rw [←Matrix.map_mul]
    change (f.mapMatrix ((coeffs a b)ᵀ*(coeffs a b))).det≠0
    rw [←RingHom.map_det]
    exact nonzero
  have full := Matrix.mulVec_injective_iff.mpr (Matrix.linearIndependent_cols_of_det_ne_zero nz)
  apply Matrix.mulVec_injective_iff.mp
  intro x y eq
  apply full
  simp only [←Matrix.mulVec_mulVec]
  exact congrArg _ eq

private theorem signed_carries (a b : Label) (j : Fin 4) :
    7*(carry (powers a b j).1:ℤ)+(colLabel a b j).1.val=14+(powers a b j).1 ∧
    7*(carry (powers a b j).2:ℤ)+(colLabel a b j).2.val=14+(powers a b j).2 := by
  have local_check : ∀ l : Label,
      (7*(carry (exponents l).1:ℤ)+l.1.val=14+(exponents l).1 ∧
       7*(carry (exponents l).2:ℤ)+l.2.val=14+(exponents l).2) ∧
      (7*(carry (negExp (exponents l)).1:ℤ)+(flip l).1.val=14+(negExp (exponents l)).1 ∧
       7*(carry (negExp (exponents l)).2:ℤ)+(flip l).2.val=14+(negExp (exponents l)).2) := by decide
  fin_cases j
  · exact (local_check a).1
  · exact (local_check a).2
  · exact (local_check b).1
  · exact (local_check b).2

/-- The four tower generators g, ḡ, h, h̄, before clearing the powers of τ. -/
def generators {E : Type*} [Field E] (α : E) (a b : Label) (j : Fin 4) :=
  2*α^(powers a b j).1-α^(powers a b j).2

def word {E : Type*} [Field E] (α : E) (l : Label) :=
  α^l.1.val*(2-α^((l.2.val:ℤ)-3))

/-- Returning to the source's phase and centered digit recovers
the multiplier and its inverse-phase conjugate. -/
theorem generator_values {E : Type*} [Field E] (α : E) (nz : α≠0) (a b : Label) :
    generators α (label a.1 a.2) (label b.1 b.2)=![word α a,word α⁻¹ a,word α b,word α⁻¹ b] := by
  have raw (l : Label) : exponents (label l.1 l.2)=((l.1.val:ℤ),(l.1.val:ℤ)+(l.2.val-3:ℤ)) := by
    simp only [exponents,label,show l.1+l.2-3-l.1+3=l.2 by abel]
  have formulas (l : Label) :
      2*α^(exponents (label l.1 l.2)).1-α^(exponents (label l.1 l.2)).2=word α l ∧
      2*α^(-(exponents (label l.1 l.2)).1)-α^(-(exponents (label l.1 l.2)).2)=word α⁻¹ l := by
    rw [raw]
    simp only [word,neg_add_rev,zpow_add₀ nz,zpow_natCast,zpow_neg,inv_pow,inv_zpow]
    constructor <;> ring
  funext j;fin_cases j
  · exact (formulas a).1
  · exact (formulas a).2
  · exact (formulas b).1
  · exact (formulas b).2

theorem column_value {K E : Type*} [Field K] [Field E] [Algebra K E]
    (f : ℤ[X] →+* K) (α : E) (nz : α≠0) (tower : α^7=algebraMap K E (f X))
    (a b : Label) (j : Fin 4) :
    (∑ i, f (coeffs a b i j) • α^(i.val))=α^14*generators α a b j := by
  have term_eq (e : ℤ) (r : Fin 7) (he : 7*(carry e:ℤ)+r.val=14+e) :
      (∑ i : Fin 7,f (term e r i) • α^i.val)=α^14*α^e := by
    rw [sum_eq_single r (fun i _ ne => by simp [term,Ne.symm ne]) (by simp)]
    simp only [term,ite_true,map_pow,Algebra.smul_def,←tower,←pow_mul,←pow_add]
    calc
      _ = α^((7*carry e+r.val:ℕ):ℤ) := (zpow_natCast ..).symm
      _ = α^(14+e) := by congr 1
      _ = _ := by rw [zpow_add₀ nz];exact congrArg (·*α^e) (zpow_natCast α 14)
  obtain ⟨left,right⟩ := signed_carries a b j
  have l := term_eq _ _ left
  have r := term_eq _ _ right
  simp only [coeffs,map_sub,map_mul,map_ofNat,sub_smul,MulAction.mul_smul,Finset.sum_sub_distrib,
    ←Finset.smul_sum,l,r,generators]
  rw [show (2:K)=(1:K)+1 by norm_num,add_smul,one_smul];ring

/-- The seven power coordinates are independent in the last field extension.
The 1,344 types give four independent actual generators over the base field. -/
theorem independent_generators_at {K E : Type*} [Field K] [Field E] [Algebra K E]
    (f : ℤ[X] →+* K) (α : E) (nz : α≠0)
    (tower : α^7=algebraMap K E (f X))
    (basis : LinearIndependent K (fun i : Fin 7 => α^i.val))
    {a b : Label} (nonzero : f ((coeffs a b)ᵀ*(coeffs a b)).det≠0) :
    LinearIndependent K (generators α a b) := by
  let lift := Fintype.linearCombination K (fun i : Fin 7 => α^i.val)
  have li := (linearIndependent_coeffs_at f nonzero).map' lift (LinearMap.ker_eq_bot.mpr basis.fintypeLinearCombination_injective)
  have equal : lift ∘ ((coeffs a b).map f).col = (fun j => α^14*generators α a b j) := by
    funext j;exact column_value f α nz tower a b j
  rw [equal] at li
  exact LinearIndependent.of_comp (Algebra.lmul K E (α^14)) li

/-- At (1,0,0,0), Q has columns 2g², 2g ḡ, gh, g h̄. -/
theorem independent_jacobian {K E : Type*} [Field K] [Field E] [Algebra K E] [CharZero K]
    (v : Fin 4 → E) (hv : LinearIndependent K v) :
    LinearIndependent K ![2*(v 0)^2,2*(v 0)*(v 1),(v 0)*(v 2),(v 0)*(v 3)] := by
  let scale : Fin 4 → Kˣ := ![Units.mk0 2 (by norm_num),Units.mk0 2 (by norm_num),1,1]
  have h := (hv.units_smul scale).map' (Algebra.lmul K E (v 0)) (LinearMap.ker_eq_bot.mpr (mul_right_injective₀ (hv.ne_zero 0)))
  convert h using 1
  funext j;fin_cases j <;> simp [scale,Algebra.smul_def,map_ofNat] <;> ring

/-- Expanding along an arbitrary parameter direction identifies the four
displayed columns with the actual first-order coefficient. -/
theorem jacobian_expansion {E : Type*} [CommRing E] (v : Fin 4 → E) (z : Fin 4 → E) (t : E) :
    let S := v 0*z 0+v 1*z 1
    let T := v 2*z 2+v 3*z 3
    (v 0+t*S)^2+(v 0+t*S)*(t*T)+(t*T)^2 =
      (v 0)^2+t*(2*(v 0)^2*z 0+2*v 0*v 1*z 1+v 0*v 2*z 2+v 0*v 3*z 3)+
        t^2*(S^2+S*T+T^2) := by dsimp;ring

/-- A single criterion for all selected ordered pairs in the source family. -/
theorem source_rank {K E : Type*} [Field K] [Field E] [Algebra K E] [CharZero K]
    (f : ℤ[X] →+* K) (inject : Function.Injective f) (α : E) (nz : α≠0)
    (tower : α^7=algebraMap K E (f X))
    (basis : LinearIndependent K (fun i : Fin 7 => α^i.val))
    {a b : Label} (ok : admissible a b) :
    let v := generators α a b
    LinearIndependent K ![2*(v 0)^2,2*v 0*v 1,v 0*v 2,v 0*v 3] :=
  independent_jacobian _ (independent_generators_at f α nz tower basis (fun h =>
    gram_polynomial_ne ok (inject (h.trans (map_zero f).symm))))

/-- The characteristic-zero rational function field and its degree-seven
extension appearing in the tower argument. -/
def towerPoly (k : Type*) [Field k] : (RatFunc k)[X] := X^7-C RatFunc.X

private theorem towerPoly_irreducible (k : Type*) [Field k] : Irreducible (towerPoly k) := by
  apply X_pow_sub_C_irreducible_of_prime (by decide : Nat.Prime 7)
  intro v eq
  have nz : v≠0 := by rintro rfl;exact RatFunc.X_ne_zero (by simpa using eq.symm)
  have deg (n : ℕ) : (v^n).intDegree=n*v.intDegree := by
    induction n with
    | zero => simp
    | succ n ih => rw [pow_succ,RatFunc.intDegree_mul (pow_ne_zero _ nz) nz,ih];push_cast;ring
  have h := congrArg RatFunc.intDegree eq
  rw [deg,RatFunc.intDegree_X] at h
  omega

local instance (k : Type*) [Field k] : Fact (Irreducible (towerPoly k)) := ⟨towerPoly_irreducible k⟩

/-- The actual generic rank-four certificate for the fixed family, over
the rational function field of any characteristic-zero coefficient field. -/
theorem generic_source_rank (k : Type*) [Field k] [CharZero k] {a b : Label} (ok : admissible a b) :
    let α := AdjoinRoot.root (towerPoly k)
    let v := generators α a b
    LinearIndependent (RatFunc k) ![2*(v 0)^2,2*v 0*v 1,v 0*v 2,v 0*v 3] := by
  let F := RatFunc k
  letI : CharZero F := charZero_of_injective_algebraMap (algebraMap k F).injective
  let P := towerPoly k
  let E := AdjoinRoot P
  let α := AdjoinRoot.root P
  let f := (algebraMap k[X] F).comp (Polynomial.mapRingHom (Int.castRingHom k))
  have fi : Function.Injective f := (IsFractionRing.injective k[X] F).comp
    (Polynomial.map_injective _ Int.cast_injective)
  have fx : f X=RatFunc.X := by simp [f,F,RatFunc.algebraMap_X]
  have rel := AdjoinRoot.eval₂_root P
  change (X^7-C (RatFunc.X:F)).eval₂ (AdjoinRoot.of P) α=0 at rel
  simp only [eval₂_sub,eval₂_pow,eval₂_X,eval₂_C,sub_eq_zero] at rel
  have nz : α≠0 := by
    intro zero
    have h := rel
    rw [zero,zero_pow (by decide : 7≠0)] at h
    exact RatFunc.X_ne_zero ((algebraMap F E).injective (h.symm.trans (map_zero _).symm))
  have ds : P.natDegree=7 := natDegree_X_pow_sub_C
  have pp : P≠0 := (towerPoly_irreducible k).ne_zero
  have basis : LinearIndependent F (fun i : Fin 7=>α^i.val) := by
    let B := AdjoinRoot.powerBasis pp
    have h := B.basis.linearIndependent
    change LinearIndependent F (fun i=>B.basis i) at h
    simp_rw [B.basis_eq_pow] at h
    change LinearIndependent F (fun i : Fin P.natDegree=>α^i.val) at h
    exact h.comp (Fin.cast ds.symm) (Fin.cast_injective _)
  exact source_rank f fi α nz (fx ▸ rel) basis ok

end SplitRigidity.UROP.Balanced.Rank
