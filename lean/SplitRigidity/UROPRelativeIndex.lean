import SplitRigidity.UROPRelativeOrder
import Mathlib.GroupTheory.Index

open NumberField
open scoped Classical
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits
variable {K E : Type*} [Field K] [NumberField K] [Field E] [NumberField E] {d : ℕ}

/-- The bound on the actual group index, before passing to logarithms. -/
theorem order_unit_index {P : RelativePairing K E d} (A : RelativeEisenstein P) :
    A.group.relIndex (normOneGroup P.conjugation) ≤ 3^(3*d) := by
  let I : Ideal (𝓞 E) := Ideal.span {A.different}
  let Q := 𝓞 E ⧸ I
  let G := normOneGroup P.conjugation
  let H := A.group.subgroupOf G
  have cq : Nat.card Q=3^(3*d) := conductor_card A
  letI : Finite Q := Nat.finite_of_card_ne_zero (by rw [cq];positivity)
  let red : G→*Qˣ := (Units.map (Ideal.Quotient.mk I).toMonoidHom).comp G.subtype
  have inner (u : (𝓞 E)ˣ) (h : Ideal.Quotient.mk I u.val=1) : u.val∈A.order := by
    have ms : Ideal.Quotient.mk I (u.val-1)=0 := by
      change Ideal.Quotient.mk I u.val-1=0
      rw [h,sub_self]
    simpa using A.order.add_mem (order_conductor A (Ideal.Quotient.eq_zero_iff_mem.mp ms)) A.order.one_mem
  have sub : red.ker≤H := by
    intro u hu
    have ok : red u=1 := hu
    refine ⟨u.property,inner _ (congrArg Units.val ok),inner _ ?_⟩
    have inv : red u⁻¹=1 := by rw [map_inv,ok,inv_one]
    exact congrArg Units.val inv
  have eq : red.ker.index=Nat.card red.range := Subgroup.index_ker red
  letI : red.ker.FiniteIndex := ⟨by rw [eq];exact Nat.card_pos.ne'⟩
  calc
    _ = H.index := rfl
    _ ≤ red.ker.index := Subgroup.index_antitone sub
    _ = Nat.card red.range := eq
    _ ≤ Nat.card Q := Nat.card_le_card_of_injective (fun x : red.range => x.val.val)
      (Units.val_injective.comp Subtype.val_injective)
    _ = _ := cq

/-- The additive order also has finite index, since it contains the conductor
ideal as an additive subgroup. -/
theorem additive_order_index {P : RelativePairing K E d} (A : RelativeEisenstein P) :
    A.order.toAddSubgroup.index ≤ 3^(3*d) ∧ A.order.toAddSubgroup.FiniteIndex := by
  let I : Ideal (𝓞 E) := Ideal.span {A.different}
  have cq : I.toAddSubgroup.index=3^(3*d) := conductor_card A
  have sub : I.toAddSubgroup≤A.order.toAddSubgroup := fun _ h => order_conductor A h
  letI : I.toAddSubgroup.FiniteIndex := ⟨by rw [cq];positivity⟩
  exact ⟨(AddSubgroup.index_antitone sub).trans_eq cq,AddSubgroup.finiteIndex_of_le sub⟩

end SplitRigidity.UROP.UnitOrbits
