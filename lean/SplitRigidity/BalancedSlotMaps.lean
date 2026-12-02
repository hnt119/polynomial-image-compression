import SplitRigidity.UROPBalancedRank
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.LinearAlgebra.Matrix.Rank

open Finset Matrix
open scoped BigOperators Polynomial
noncomputable section
namespace SplitRigidity.UROP.Balanced.Rank

/-- Product in the seven power coordinates, including the carry from α⁷=τ. -/
def slotProduct (a b : Label) (i j : Fin 4) (r : Fin 7) : ℤ[X] :=
  ∑ u : Fin 7,∑ v : Fin 7,if u+v=r then
    Polynomial.X^((u.val+v.val)/7)*coeffs a b u i*coeffs a b v j else 0

/-- The seven fixed polynomial coordinates of the common multiple τ⁴Q. -/
def slots {R : Type*} [CommRing R] (f : ℤ[X] →+* R) (a b : Label) (r : Fin 7) :
    MvPolynomial (Fin 4) R :=
  let c (i j : Fin 4) := MvPolynomial.C (f (slotProduct a b i j r))
  let x (i : Fin 4) := MvPolynomial.X (R:=R) i
  c 0 0*x 0^2+2*c 0 1*x 0*x 1+c 1 1*x 1^2+
    c 0 2*x 0*x 2+c 0 3*x 0*x 3+c 1 2*x 1*x 2+c 1 3*x 1*x 3+
    c 2 2*x 2^2+2*c 2 3*x 2*x 3+c 3 3*x 3^2

/-- The same integral formulas commute with both the generic coefficient
embedding and the cyclotomic specialization. -/
theorem slots_map {A B : Type*} [CommRing A] [CommRing B] (f : ℤ[X] →+* A) (g : A →+* B)
    (a b : Label) (r : Fin 7) : MvPolynomial.map g (slots f a b r)=slots (g.comp f) a b r := by
  simp [slots,map_ofNat]

def differentialSlots (a b : Label) : Matrix (Fin 7) (Fin 4) ℤ[X] := fun r j =>
  (![2,2,1,1]:Fin 4→ℤ[X]) j * slotProduct a b 0 j r

theorem eval_partial {R : Type*} [CommRing R] (f : ℤ[X] →+* R) (a b : Label) (r : Fin 7) (j : Fin 4) :
    MvPolynomial.eval (![1,0,0,0]:Fin 4→R) (MvPolynomial.pderiv j (slots f a b r)) =
      f (differentialSlots a b r j) := by
  classical
  fin_cases j <;>
    (simp [slots,differentialSlots,MvPolynomial.pderiv_X,map_ofNat] <;> ring)

theorem slotProduct_value {K E : Type*} [Field K] [Field E] [Algebra K E]
    (f : ℤ[X] →+* K) (α : E) (nz : α≠0) (tower : α^7=algebraMap K E (f Polynomial.X))
    (a b : Label) (i j : Fin 4) :
    (∑ r, f (slotProduct a b i j r) • α^(r.val))=
      (α^14*generators α a b i)*(α^14*generators α a b j) := by
  rw [←column_value f α nz tower a b i,←column_value f α nz tower a b j,Finset.sum_mul]
  simp_rw [Finset.mul_sum]
  let term (u v r : Fin 7) := if u+v=r then
    Polynomial.X^((u.val+v.val)/7)*coeffs a b u i*coeffs a b v j else 0
  change (∑ r,f (∑ u, ∑ v,term u v r) • α^r.val)=_
  simp only [map_sum,Finset.sum_smul]
  rw [Finset.sum_comm]
  apply sum_congr rfl;intro u _
  rw [Finset.sum_comm]
  apply sum_congr rfl;intro v _
  rw [sum_eq_single (u+v) (fun r _ ne => by simp [term,Ne.symm ne]) (by simp)]
  simp only [term,ite_true,map_mul,map_pow,Algebra.smul_def,←tower]
  have add : (α^7)^((u.val+v.val)/7)*α^(u+v).val=α^u.val*α^v.val := by
    rw [←pow_mul,←pow_add,←pow_add]
    congr 1
    exact (Nat.add_comm ..).trans (Nat.mod_add_div _ _)
  linear_combination (algebraMap K E (f (coeffs a b u i)))*(algebraMap K E (f (coeffs a b v j)))*add

/-- Full evaluation identity, valid for every target type and for arbitrary
four input parameters in the base field. -/
theorem slots_value {K E : Type*} [Field K] [Field E] [Algebra K E]
    (f : ℤ[X] →+* K) (α : E) (nz : α≠0) (tower : α^7=algebraMap K E (f Polynomial.X))
    (a b : Label) (x : Fin 4 → K) :
    let v := generators α a b
    let S := x 0 • v 0+x 1 • v 1
    let T := x 2 • v 2+x 3 • v 3
    (∑ r,MvPolynomial.eval x (slots f a b r) • α^r.val)=α^28*(S^2+S*T+T^2) := by
  classical
  let lift := Fintype.linearCombination K (fun i : Fin 7 => α^i.val)
  let c (i j : Fin 4) : Fin 7 → K := fun r => f (slotProduct a b i j r)
  have vals (i j : Fin 4) : lift (c i j)=(α^14*generators α a b i)*(α^14*generators α a b j) :=
    slotProduct_value f α nz tower a b i j
  have eq : (fun r => MvPolynomial.eval x (slots f a b r))=
      ((x 0)^2) • c 0 0+(2*x 0*x 1) • c 0 1+(x 1)^2 • c 1 1+
      (x 0*x 2) • c 0 2+(x 0*x 3) • c 0 3+(x 1*x 2) • c 1 2+(x 1*x 3) • c 1 3+
      (x 2)^2 • c 2 2+(2*x 2*x 3) • c 2 3+(x 3)^2 • c 3 3 := by
    funext r
    simp [slots,c,map_ofNat];ring
  change lift (fun r => MvPolynomial.eval x (slots f a b r))=_
  rw [eq];simp only [map_add,LinearMap.map_smul,vals]
  simp only [Algebra.smul_def,map_mul,map_pow,map_ofNat];ring

/-- A full-column-rank rectangular matrix has a nonsingular square minor
on a subset of its actual coordinate rows. -/
theorem four_rows {K : Type*} [Field K] (M : Matrix (Fin 7) (Fin 4) K)
    (full : LinearIndependent K M.col) :
    ∃ pick : Fin 4 ↪ Fin 7,(M.submatrix pick id).det≠0 := by
  classical
  obtain ⟨κ,ρ,inj,span,li⟩ := exists_linearIndependent' K M.row
  letI := Fintype.ofInjective ρ inj
  have nr : Fintype.card κ=4 := by
    have all := linearIndependent_iff_card_eq_finrank_span.mp li
    rw [Set.finrank,span,←Matrix.rank_eq_finrank_span_row,←Matrix.rank_transpose] at all
    exact all.trans (by simpa using (show LinearIndependent K Mᵀ.row from full).rank_matrix)
  let e := Fintype.equivFinOfCardEq nr
  let pick : Fin 4 ↪ Fin 7 := e.symm.toEmbedding.trans ⟨ρ,inj⟩
  have sq : LinearIndependent K (M.submatrix pick id).row := li.comp e.symm e.symm.injective
  refine ⟨pick,?_⟩
  exact ((Matrix.isUnit_iff_isUnit_det _).mp (Matrix.linearIndependent_rows_iff_isUnit.mp sq)).ne_zero

end SplitRigidity.UROP.Balanced.Rank
