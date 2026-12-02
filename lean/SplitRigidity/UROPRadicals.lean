import SplitRigidity.Transfer
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Tactic

open Finset Polynomial
open scoped Classical Polynomial
noncomputable section
namespace SplitRigidity.UROP
namespace Radical

def positiveRoot (M C a : ℝ) := Real.sqrt ((C+a)/(C-M))
def inputs (A : Finset ℝ) (M C : ℝ) :=
  A.image (positiveRoot M C) ∪ A.image (fun a => -positiveRoot M C a)

private theorem root_pos {C M a : ℝ} (legal : M<C) (bound : |a|≤M) :
    0<positiveRoot M C a := Real.sqrt_pos.mpr (div_pos (by linarith [(abs_le.mp bound).1]) (sub_pos.mpr legal))

/-- The two signs double any input satisfying the height bound. -/
theorem inputs_card (A : Finset ℝ) (M C : ℝ) (legal : M<C) (height : ∀ a∈A,|a|≤M) :
    (inputs A M C).card=2*A.card := by
  have inj : Set.InjOn (positiveRoot M C) A := by
    intro x hx y hy eqn
    have xx := Real.sq_sqrt (show 0≤(C+x)/(C-M) from div_nonneg (by linarith [(abs_le.mp (height x hx)).1]) (sub_nonneg.mpr legal.le))
    have yy := Real.sq_sqrt (show 0≤(C+y)/(C-M) from div_nonneg (by linarith [(abs_le.mp (height y hy)).1]) (sub_nonneg.mpr legal.le))
    dsimp [positiveRoot] at eqn
    rw [eqn,yy] at xx
    exact add_left_cancel ((div_left_inj' (sub_ne_zero.mpr legal.ne')).mp xx.symm)
  have negInj : Set.InjOn (fun a => -positiveRoot M C a) A := fun _ ha _ hb h => inj ha hb (neg_injective h)
  have sep : Disjoint (A.image (positiveRoot M C)) (A.image (fun a => -positiveRoot M C a)) := by
    apply disjoint_left.mpr
    rintro _ h k
    obtain ⟨a,ha,rfl⟩ := mem_image.mp h
    obtain ⟨b,hb,eq⟩ := mem_image.mp k
    linarith only [root_pos legal (height a ha),root_pos legal (height b hb),eq]
  rw [inputs,card_union_of_disjoint sep,card_image_of_injOn inj,card_image_of_injOn negInj,two_mul]

def branch (C a b : ℝ) (plus : Bool) :=
  2*C+a+b+(if plus then 1 else -1)*Real.sqrt ((C+a)*(C+b))

def branches (A : Finset ℝ) (C : ℝ) : Finset ℝ :=
  (A ×ˢ A).biUnion fun p => {branch C p.1 p.2 true, branch C p.1 p.2 false}

/-- Substituting both signed square roots identifies the full image. -/
theorem image_branches (A : Finset ℝ) (M C : ℝ) (legal : M<C) (height : ∀ a∈A,|a|≤M) :
    image₂ eisenstein (inputs A M C) (inputs A M C) =
      (branches A C).image (fun z => z/(C-M)) := by
  have hden := sub_pos.mpr legal
  have pos (a) (ha:a∈A) : 0<C+a := by linarith [(abs_le.mp (height a ha)).1]
  have square (a) (ha:a∈A) : positiveRoot M C a^2=(C+a)/(C-M) :=
    Real.sq_sqrt (div_pos (pos a ha) hden).le
  have cross (a b) (ha:a∈A) (hb:b∈A) :
      positiveRoot M C a*positiveRoot M C b=Real.sqrt ((C+a)*(C+b))/(C-M) := by
    simp only [positiveRoot,Real.sqrt_div (pos _ ha).le,Real.sqrt_div (pos _ hb).le,Real.sqrt_mul (pos _ ha).le]
    rw [div_mul_div_comm,←sq,Real.sq_sqrt hden.le]
  have eqs (a b) (ha:a∈A) (hb:b∈A) :
      eisenstein (positiveRoot M C a) (positiveRoot M C b) = branch C a b true/(C-M) ∧
      eisenstein (positiveRoot M C a) (-positiveRoot M C b) = branch C a b false/(C-M) := by
    simp [eisenstein,branch,square a ha,square b hb,cross a b ha hb]
    constructor <;> field_simp <;> ring
  have swapSign (x y : ℝ) : eisenstein (-x) y = eisenstein x (-y) := by unfold eisenstein;ring
  have bothSign (x y : ℝ) : eisenstein (-x) (-y) = eisenstein x y := by unfold eisenstein;ring
  ext t
  constructor
  · intro ht
    obtain ⟨x,hx,y,hy,rfl⟩ := mem_image₂.mp ht
    have take (a b) (ha:a∈A) (hb:b∈A) (p:Bool) : branch C a b p/(C-M) ∈ (branches A C).image (fun z => z/(C-M)) := by
      apply mem_image_of_mem
      apply mem_biUnion.mpr
      exact ⟨(a,b),mem_product.mpr ⟨ha,hb⟩,by cases p <;> simp⟩
    rcases mem_union.mp hx with hx|hx <;> obtain ⟨a,ha,rfl⟩ := mem_image.mp hx <;>
      rcases mem_union.mp hy with hy|hy <;> obtain ⟨b,hb,rfl⟩ := mem_image.mp hy
    · rw [(eqs a b ha hb).1];exact take a b ha hb true
    · rw [(eqs a b ha hb).2];exact take a b ha hb false
    · rw [swapSign,(eqs a b ha hb).2];exact take a b ha hb false
    · rw [bothSign,(eqs a b ha hb).1];exact take a b ha hb true
  · rintro ht
    obtain ⟨z,hz,rfl⟩ := mem_image.mp ht
    obtain ⟨⟨a,b⟩,hab,hz⟩ := mem_biUnion.mp hz
    obtain ⟨ha,hb⟩ := mem_product.mp hab
    have ap : positiveRoot M C a ∈ inputs A M C := mem_union_left _ (mem_image_of_mem _ ha)
    simp only [mem_insert,mem_singleton] at hz
    rcases hz with rfl|rfl
    · rw [←(eqs a b ha hb).1]
      exact mem_image₂_of_mem ap (mem_union_left _ (mem_image_of_mem _ hb))
    · rw [←(eqs a b ha hb).2]
      exact mem_image₂_of_mem ap (mem_union_right _ (mem_image_of_mem _ hb))

def collisionPoly (s p t q : ℝ) : ℝ[X] :=
  let D := s-t
  let E := p-q
  Polynomial.C (-3*D^2)*X^2 + Polynomial.C (2*D*E-2*D^2*(s+t))*X +
    Polynomial.C (E^2-2*D^2*(p+q)+D^4)

/-- Squaring a collision gives this quadratic; a polynomial root still
has to satisfy the original signed equation. -/
theorem collision_root {C a b x y : ℝ} (ha : 0<C+a) (hb : 0<C+b) (hx : 0<C+x) (hy : 0<C+y)
    (i j : Bool) (h : branch C a b i=branch C x y j) :
    (collisionPoly (a+b) (a*b) (x+y) (x*y)).eval C=0 := by
  let u := (if i then (1:ℝ) else -1)*Real.sqrt ((C+a)*(C+b))
  let v := (if j then (1:ℝ) else -1)*Real.sqrt ((C+x)*(C+y))
  have uu : u^2=(C+a)*(C+b) := by dsimp [u];split <;> simp [Real.sq_sqrt (mul_pos ha hb).le]
  have vv : v^2=(C+x)*(C+y) := by dsimp [v];split <;> simp [Real.sq_sqrt (mul_pos hx hy).le]
  have diff : v=u+((a+b)-(x+y)) := by dsimp [u,v];unfold branch at h;linarith only [h]
  let D := (a+b)-(x+y)
  let E := a*b-x*y
  have mid : 2*D*u= -(C*D+E+D^2) := by
    rw [diff] at vv
    dsimp only [D,E];nlinarith only [vv,uu]
  have eq := congrArg (fun z : ℝ => z^2) mid
  simp only [collisionPoly,eval_add,eval_mul,eval_C,eval_pow,eval_X]
  change -3*D^2*C^2+(2*D*E-2*D^2*((a+b)+(x+y)))*C + (E^2-2*D^2*(a*b+x*y)+D^4)=0
  dsimp only at eq
  dsimp only [D,E] at *
  linear_combination -eq + 4*((a+b)-(x+y))^2*uu

theorem collisionPoly_ne_zero {s p t q : ℝ} (h : s≠t) : collisionPoly s p t q≠0 := by
  intro eq
  have ev (z : ℝ) : (collisionPoly s p t q).eval z=0 := by rw [eq];simp
  have p0 := ev 0
  have p1 := ev 1
  have pn := ev (-1)
  simp only [collisionPoly,eval_add,eval_mul,eval_C,eval_pow,eval_X] at p0 p1 pn
  nlinarith only [p0,p1,pn,sq_pos_of_ne_zero (sub_ne_zero.mpr h)]

end Radical
end SplitRigidity.UROP
