import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic

/-! The 49 local labels and the certified source sublist of BFF-O1, tower §3.
To check generic rank it suffices to evaluate the Laurent-coordinate vectors
at 1. This specialization takes place in the coefficients only. -/
open Finset Matrix Polynomial
open scoped BigOperators Polynomial
namespace SplitRigidity.UROP.Balanced.Rank

/-- Residues of the two monomials of α^a(2−α^i). -/
abbrev Label := Fin 7 × Fin 7

def label (a i : Fin 7) : Label := (a,a+i-3)

/-- The second digit runs in the order −3,…,3. -/
theorem label_bijective : Function.Bijective (fun p : Label => label p.1 p.2) := by
  refine ⟨?_,?_⟩
  · rintro ⟨a,i⟩ ⟨b,j⟩ eq
    have fst := congrArg Prod.fst eq
    obtain rfl : a=b := fst
    have snd := congrArg Prod.snd eq
    exact Prod.ext rfl (add_left_cancel (sub_left_inj.mp snd))
  · rintro ⟨a,s⟩
    exact ⟨(a,s-a+3),by simp only [label,Prod.mk.injEq,true_and];abel⟩

private def ac (x : Fin 7) : ℕ := min x.val (-x).val

/-- Z, W, C, O in the order of the source table. -/
private def kind (a : Label) : Fin 4 :=
  if a=(0,0) then 0 else if a.1=0 ∨ a.2=0 then 3 else if ac a.1=ac a.2 then 1 else 2

private def support (a : Label) := (min (ac a.1) (ac a.2),max (ac a.1) (ac a.2))

def admissible (a b : Label) : Bool :=
  (kind a=2 ∧ (kind b=1 ∨ kind b=3 ∨ (kind b=2 ∧ support a≠support b))) ∨
  (kind a=1 ∧ (kind b=2 ∨ (kind b=1 ∧ ac a.1≠ac b.1)))

set_option maxRecDepth 50000 in
set_option maxHeartbeats 0 in
theorem type_counts :
    (Fintype.card Label=49) ∧
    (univ.filter (fun p : Label×Label => admissible p.1 p.2)).card=1344 := by
  have row : ∀ a : Label, (∑ b : Label, if admissible a b then 1 else 0 : ℕ)=
      if kind a=2 then 40 else if kind a=1 then 32 else 0 := by decide
  constructor
  · decide
  · calc
      _ = ∑ p : Label×Label, if admissible p.1 p.2 then (1:ℕ) else 0 :=
        (Finset.sum_boole (R:=ℕ) _ _).symm
      _ = _ := by rw [Fintype.sum_prod_type];simp_rw [row];decide

def flip (a : Label) : Label := (-a.1,-a.2)

def colLabel (a b : Label) : Fin 4 → Label := ![a,flip a,b,flip b]

private def d (i j : Fin 7) : ℤ := if i=j then 1 else 0

/-- Inner product of 2e_p−e_s and 2e_q−e_t at the coefficient specialization 1. -/
def gramEntry (a b : Label) : ℤ :=
  4*d a.1 b.1-2*d a.1 b.2-2*d a.2 b.1+d a.2 b.2

def gram (a b : Label) : Matrix (Fin 4) (Fin 4) ℤ := fun i j =>
  gramEntry (colLabel a b i) (colLabel a b j)

/-- Laplace expansion with the explicitly evaluated three-by-three minors. -/
private def det3 (a b c d e f g h i : ℤ) := a*e*i+b*f*g+c*d*h-c*e*g-b*d*i-a*f*h

private def det4 (M : Matrix (Fin 4) (Fin 4) ℤ) :=
  M 0 0*det3 (M 1 1) (M 1 2) (M 1 3) (M 2 1) (M 2 2) (M 2 3) (M 3 1) (M 3 2) (M 3 3)-
  M 0 1*det3 (M 1 0) (M 1 2) (M 1 3) (M 2 0) (M 2 2) (M 2 3) (M 3 0) (M 3 2) (M 3 3)+
  M 0 2*det3 (M 1 0) (M 1 1) (M 1 3) (M 2 0) (M 2 1) (M 2 3) (M 3 0) (M 3 1) (M 3 3)-
  M 0 3*det3 (M 1 0) (M 1 1) (M 1 2) (M 2 0) (M 2 1) (M 2 2) (M 3 0) (M 3 1) (M 3 2)

private theorem det_eq (M : Matrix (Fin 4) (Fin 4) ℤ) : M.det=det4 M := by
  rw [Matrix.det_succ_row_zero]
  simp [Fin.sum_univ_four,Matrix.det_fin_three,Matrix.submatrix_apply,det4,det3,Fin.succAbove]
  ring

set_option maxRecDepth 20000 in
set_option maxHeartbeats 0 in
private theorem finite_check : ∀ (a b : Label), admissible a b → det4 (gram a b)≠0 := by decide

/-- The selected 1,344 types have invertible integer Gram matrices at
the coefficient specialization 1. The finite calculation is kernel-checked. -/
theorem gram_det_ne {a b : Label} (h : admissible a b) : (gram a b).det≠0 := by
  rw [det_eq]
  exact finite_check a b h

end SplitRigidity.UROP.Balanced.Rank
