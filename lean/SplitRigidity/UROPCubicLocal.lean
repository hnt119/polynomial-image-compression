import Mathlib.Algebra.Polynomial.Roots
import Mathlib.RingTheory.Ideal.Quotient.PowTransition
import Mathlib.RingTheory.Ideal.Quotient.Operations
import Mathlib.Tactic

/-! Four possible local types for congruent cubes modulo a split prime square. -/
open Finset Polynomial
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.CubicTransfer
abbrev CubeRoot (R : Type*) [CommRing R] := {z : R // z^3=1}
variable {R k : Type*} [CommRing R] [Field k]

private theorem root_inj (φ : R→+*k) (h3 : (3:k)≠0) (units : ∀ x,φ x≠0 → IsUnit x) :
    Function.Injective (fun z : CubeRoot R => φ z.val) := by
  intro a b eq
  change φ a.val=φ b.val at eq
  have nz : φ a.val≠0 := by
    intro zero
    have e := congrArg φ a.property
    simp only [map_pow,zero,map_one,zero_pow (by decide : 3≠0),zero_ne_one] at e
  have sumUnit : IsUnit (a.val^2+a.val*b.val+b.val^2) := by
    apply units
    rw [map_add,map_add,map_pow,map_pow,map_mul,←eq]
    convert mul_ne_zero h3 (pow_ne_zero 2 nz) using 1; ring
  apply Subtype.ext
  apply sub_eq_zero.mp
  apply sumUnit.mul_left_eq_zero.mp
  linear_combination a.property-b.property

/-- There are at most three actual roots in the prime-square quotient. -/
theorem local_type_card (φ : R→+*k) (h3 : (3:k)≠0) (units : ∀ x,φ x≠0 → IsUnit x) :
    Finite (Option (CubeRoot R)) ∧ Nat.card (Option (CubeRoot R))≤4 := by
  let into (w : CubeRoot R) : nthRootsFinset 3 (1:k) := ⟨φ w.val,
    (mem_nthRootsFinset (by decide) _).mpr (by rw [←map_pow,w.property,map_one])⟩
  have inj : Function.Injective into := fun a b h => root_inj φ h3 units (congrArg Subtype.val h)
  letI : Finite (CubeRoot R) := Finite.of_injective into inj
  letI : Fintype (CubeRoot R) := Fintype.ofFinite _
  have sz := Fintype.card_le_of_injective into inj
  have cap : (nthRootsFinset 3 (1:k)).card≤3 := (Multiset.toFinset_card_le _).trans (card_nthRoots _ _)
  refine ⟨inferInstance,?_⟩
  rw [Nat.card_eq_fintype_card,Fintype.card_option]
  rw [Fintype.card_coe] at sz
  omega

/-- A nonunit comparison contributes a single type. A unit comparison has an
actual root of unity as its slope in the quotient modulo the prime square. -/
theorem slope_exists (φ : R→+*k) (units : ∀ x,φ x≠0 → IsUnit x) (x y : R) (cubes : x^3=y^3) :
    ∃ s : Option (CubeRoot R), match s with
      | none => φ x=0 ∧ φ y=0
      | some w => y=w.val*x := by
  by_cases zero : φ x=0
  · refine ⟨none,zero,?_⟩
    by_contra ne
    exact pow_ne_zero 3 ne (by simpa [map_pow,zero] using (congrArg φ cubes.symm))
  let u := (units x zero).unit
  let ω := y*↑(u⁻¹)
  have ux : (u:R)=x := (units x zero).unit_spec
  have root : ω^3=1 := by
    rw [show ω^3=y^3*(↑(u⁻¹):R)^3 by simp [ω,mul_pow],←cubes,←ux,←mul_pow,Units.mul_inv,one_pow]
  refine ⟨some ⟨ω,root⟩,?_⟩
  change y=ω*x
  rw [←ux]; simp [ω,mul_assoc]

/-- In a nontrivial unit-slope class the quadratic factor of X³ − 1 vanishes. -/
theorem root_quadratic (φ : R→+*k) (h3 : (3:k)≠0) (units : ∀ x,φ x≠0 → IsUnit x)
    (w : CubeRoot R) (ne : w.val≠1) :
    IsUnit (1-w.val) ∧ w.val^2+w.val+1=0 := by
  have rne : φ w.val≠1 := by
    intro h
    have eq := root_inj φ h3 units (a₁:=w) (a₂:=⟨1,by simp⟩) (h.trans (map_one φ).symm)
    exact ne (congrArg Subtype.val eq)
  have unit : IsUnit (1-w.val) := units _ (by rw [map_sub,map_one];exact sub_ne_zero.mpr (Ne.symm rne))
  refine ⟨unit,unit.mul_right_eq_zero.mp ?_⟩
  linear_combination -w.property

variable {A : Type*} [CommRing A] (P : Ideal A)

/-- Reduction from A/P² to A/P detects units. -/
theorem prime_square_units (ρ : A ⧸ P^2→+*A ⧸ P)
    (comm : ∀ x,ρ (Ideal.Quotient.mk (P^2) x)=Ideal.Quotient.mk P x)
    (x : A ⧸ P^2) (unit : IsUnit (ρ x)) : IsUnit x := by
  apply factorPowSucc.isUnit_of_isUnit_image (n:=1) (by decide)
  obtain ⟨a,rfl⟩ := Ideal.Quotient.mk_surjective x
  rw [comm] at unit
  change IsUnit (Ideal.Quotient.mk (P^1) a)
  rw [←Ideal.quotEquivOfEq_mk (pow_one P).symm a]
  exact unit.map _

abbrev LocalType := Option (CubeRoot (A ⧸ P^2))

def compatible (t : LocalType P) (x : A×A) : Prop := match t with
  | none => x.1∈P ∧ x.2∈P
  | some ω => Ideal.Quotient.mk (P^2) x.2=ω.val*Ideal.Quotient.mk (P^2) x.1

def jExp (t : LocalType P) : ℕ := match t with
  | none => 1
  | some ω => if ω.val=1 then 2 else 0

def bExp (t : LocalType P) : ℕ := 2-jExp P t

def hExp (t : LocalType P) : ℕ := match t with
  | none => 2
  | some ω => if ω.val=1 then 0 else 2

private abbrev reduceSquare (P : Ideal A) := Ideal.Quotient.factor (Ideal.pow_le_self (I:=P) (by decide : 2≠0))

private theorem unit_lift (e : (A ⧸ P)≃+*k) (z : A ⧸ P^2) (h : e (reduceSquare P z)≠0) : IsUnit z := by
  apply prime_square_units P (reduceSquare P) (fun _ => rfl)
  rw [←e.symm_apply_apply (reduceSquare P z)]
  exact (isUnit_iff_ne_zero.mpr h).map e.symm.toMonoidHom

/-- Choose one of at most four local types for a concrete congruent cube pair. -/
theorem local_counts (e : A ⧸ P≃+*k) (h3 : (3:k)≠0) :
    Finite (LocalType P) ∧ Nat.card (LocalType P)≤4 :=
  local_type_card (e.toRingHom.comp (reduceSquare P)) h3 (unit_lift P e)

theorem local_choice (e : A ⧸ P≃+*k) (x : A×A) (c : x.1^3-x.2^3∈P^2) :
    ∃ t : LocalType P, compatible P t x := by
  let m := Ideal.Quotient.mk (P^2)
  have cube : (m x.1)^3=(m x.2)^3 := by
    rw [←map_pow,←map_pow];exact Ideal.Quotient.eq.mpr c
  obtain ⟨t,ht⟩ := slope_exists (e.toRingHom.comp (reduceSquare P)) (unit_lift P e) _ _ cube
  use t
  cases t with
  | none =>
    have test (a : A) : e (Ideal.Quotient.mk P a)=0 → a∈P := fun h =>
      Ideal.Quotient.eq_zero_iff_mem.mp (e.injective (h.trans (map_zero e).symm))
    exact ⟨test _ ht.1,test _ ht.2⟩
  | some w => exact ht

/-- These are the three local divisibilities used by both packing regimes. -/
theorem local_constraints (e : A ⧸ P≃+*k) (h3 : (3:k)≠0) (t : LocalType P) (x y : A×A)
    (hx : compatible P t x) (hy : compatible P t y) :
    x.1-x.2∈P^(jExp P t) ∧
    (x.1-x.2=y.1-y.2 → (x.1+x.2)-(y.1+y.2)∈P^(bExp P t)) ∧
    (x.1-y.1)^2+(x.1-y.1)*(x.2-y.2)+(x.2-y.2)^2∈P^(hExp P t) := by
  let m := Ideal.Quotient.mk (P^2)
  cases t with
  | none =>
    change x.1∈P ∧ x.2∈P at hx
    change y.1∈P ∧ y.2∈P at hy
    have dx := P.sub_mem hx.1 hy.1
    have dy := P.sub_mem hx.2 hy.2
    simp only [jExp,bExp,hExp,pow_one,Nat.reduceSub]
    refine ⟨P.sub_mem hx.1 hx.2,fun _ => P.sub_mem (P.add_mem hx.1 hx.2) (P.add_mem hy.1 hy.2),?_⟩
    rw [pow_two,pow_two,pow_two]
    exact (P*P).add_mem ((P*P).add_mem (Ideal.mul_mem_mul dx dx) (Ideal.mul_mem_mul dx dy)) (Ideal.mul_mem_mul dy dy)
  | some w =>
    change m x.2=w.val*m x.1 at hx
    change m y.2=w.val*m y.1 at hy
    by_cases one : w.val=1
    · simp only [jExp,bExp,hExp,one,if_pos,Nat.sub_self,pow_zero,Ideal.one_eq_top,Submodule.mem_top,imp_true_iff,and_true]
      exact Ideal.Quotient.eq.mp (by change m x.1=m x.2;simpa [one] using hx.symm)
    · obtain ⟨unit,poly⟩ := root_quadratic (e.toRingHom.comp (reduceSquare P)) h3 (unit_lift P e) w one
      simp only [jExp,bExp,hExp,one,if_false,Nat.sub_zero,pow_zero,Ideal.one_eq_top,Submodule.mem_top,true_and]
      constructor
      · intro same
        have eql := congrArg m same
        simp only [map_sub,hx,hy] at eql
        have eqx : m x.1=m y.1 := sub_eq_zero.mp (unit.mul_right_eq_zero.mp (by linear_combination eql))
        apply Ideal.Quotient.eq.mp
        change m (x.1+x.2)=m (y.1+y.2)
        simp only [map_add,hx,hy,eqx]
      · apply Ideal.Quotient.eq_zero_iff_mem.mp
        change m (_^2+_*_+_^2)=0
        simp only [map_add,map_pow,map_mul,map_sub,hx,hy]
        linear_combination (m x.1-m y.1)^2*poly

end SplitRigidity.UROP.CubicTransfer
