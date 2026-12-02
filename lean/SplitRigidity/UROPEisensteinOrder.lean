import SplitRigidity.UROPOrbit
import Mathlib.Algebra.QuadraticAlgebra
import Mathlib.Tactic

open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits
variable {R : Type*} [CommRing R]

/-- The order R[ω] in its basis 1,ω, with ω²+ω+1=0. -/
abbrev EisOrder (R : Type*) [CommRing R] := QuadraticAlgebra R (-1) (-1)

local instance : DecidableEq (EisOrder R) := Classical.decEq _

/-- The two univariate coordinates give an equivalence before window restriction. -/
def encode (x y : R) : EisOrder R := ⟨x,-y⟩

def conjugate : EisOrder R ≃+* EisOrder R where
  toFun z := ⟨z.re-z.im,-z.im⟩
  invFun z := ⟨z.re-z.im,-z.im⟩
  left_inv z := by ext <;> simp
  right_inv z := by ext <;> simp
  map_add' x y := by ext <;> simp <;> ring
  map_mul' x y := by ext <;> simp <;> ring

private theorem coe_norm (x y : R) : relNorm conjugate (encode x y) = ((algebraMap R (EisOrder R)) (x^2+x*y+y^2)) := by
  ext <;> simp [relNorm,encode,conjugate,QuadraticAlgebra.algebraMap_eq] <;> ring

/-- Multiplication in the order reproduces the report's determinant-one action
on the two original input coordinates. -/
theorem multiplication_action (a b x y : R) :
    (⟨a,b⟩ : EisOrder R)*encode x y=encode (a*x+b*y) (-b*x+(a-b)*y) := by
  ext <;> simp [encode]
  ring

theorem norm_one_action (a b x y : R) (unitNorm : a^2-a*b+b^2=1) :
    let u := a*x+b*y
    let v := -b*x+(a-b)*y
    (a-b)*u-b*v=x ∧ b*u+a*v=y ∧ u^2+u*v+v^2=x^2+x*y+y^2 := by
  dsimp only
  refine ⟨?_,?_,?_⟩
  · linear_combination x*unitNorm
  · linear_combination y*unitNorm
  · linear_combination (x^2+x*y+y^2)*unitNorm

/-- For the actual Cartesian square the representation map is injective,
including on the zero pair, and its norm image is the original quadratic image. -/
theorem square_encoding (C : Finset R) :
    let S := image₂ encode C C
    S.card=C.card^2 ∧ (S.image (relNorm conjugate)).card=(image₂ (fun x y => x^2+x*y+y^2) C C).card := by
  classical
  have inj : Function.Injective2 (encode (R:=R)) := by
    intro x y u v he
    exact ⟨congrArg QuadraticAlgebra.re he,by simpa [encode] using congrArg QuadraticAlgebra.im he⟩
  dsimp only
  constructor
  · rw [card_image₂ inj,pow_two]
  · rw [image_image₂]
    have same : (fun a b : R => relNorm conjugate (encode a b))=
        fun a b => algebraMap R (EisOrder R) (a^2+a*b+b^2) := by funext a b;exact coe_norm ..
    rw [same,←image_image₂]
    exact card_image_of_injective _ QuadraticAlgebra.algebraMap_injective

/-- A real ordered coefficient ring makes R[ω] a domain: the scalar norm
vanishes precisely at zero. This supplies the domain condition for real subrings. -/
theorem domain_of_ordered [LinearOrder R] [IsStrictOrderedRing R] [Nontrivial R] : IsDomain (EisOrder R) := by
  let n (u : EisOrder R) := u.re^2-u.re*u.im+u.im^2
  have zero (z : EisOrder R) (hz : n z=0) : z=0 := by
    change z.re^2-z.re*z.im+z.im^2=0 at hz
    have hi : z.im = 0 := by nlinarith [sq_nonneg (2*z.re-z.im),sq_nonneg z.im]
    have hr : z.re = 0 := by simpa [hi] using hz
    ext <;> simp [hr,hi]
  have nprod (x y : EisOrder R) : n (x*y)=n x*n y := by simp [n];ring
  letI : NoZeroDivisors (EisOrder R) := ⟨by
    intro x y h
    have hh : n x*n y=0 := by rw [←nprod,h];simp [n]
    exact (mul_eq_zero.mp hh).imp (zero x) (zero y)⟩
  exact NoZeroDivisors.to_isDomain _

/-- Report §4.2, equation (orbit count): the source count is over the actual
encoded same-set square, and the output bound is in its original scalar ring. -/
theorem quadratic_orbit_count [IsDomain (EisOrder R)] (C : Finset R) (U : Finset (EisOrder R)ˣ)
    (normOne : ∀ u∈U,relNorm conjugate u.val=1)
    (exhausts : let S := image₂ encode C C
      ∀ x∈S, x≠0 → ∀ u : (EisOrder R)ˣ, relNorm conjugate u.val=1 → x*u.val∈S → u∈U) :
    let S := image₂ encode C C
    let o := ((S.erase 0).image (label conjugate)).card
    (∑ x∈S.erase 0,(1:ℝ)/(targets S U x).card)=(o:ℝ) ∧ (image₂ (fun x y => x^2+x*y+y^2) C C).card≤1+o := by
  dsimp only
  have count := reciprocal_returns conjugate (image₂ encode C C) U normOne exhausts
  refine ⟨count.1, (square_encoding C).2.symm.trans_le ?_⟩
  exact count.2

end SplitRigidity.UROP.UnitOrbits
