import SplitRigidity.UROPEisensteinDiscriminant

open Finset NumberField NumberField.InfinitePlace
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits.EisensteinField
open scoped EisensteinField
variable {K : Type*} [Field K] [NumberField K] [Fact (Nonempty (K→+*ℝ))] {d : ℕ}
variable (r : Fin d≃{w : InfinitePlace K // IsReal w}) (c : Fin d≃{w : InfinitePlace K // IsComplex w})

private def orderMap : EisOrder (𝓞 K)→+*𝓞 (Ext K) where
  toFun z := (pairing r c).inclusion z.re+(eisenstein r c).root*(pairing r c).inclusion z.im
  map_zero' := by simp
  map_one' := by simp [QuadraticAlgebra.re_one,QuadraticAlgebra.im_one]
  map_add' _ _ := by simp;ring
  map_mul' x y := by
    let f := (pairing r c).inclusion
    let w := (eisenstein r c).root
    change f ((x*y).re)+w*f ((x*y).im)=(f x.re+w*f x.im)*(f y.re+w*f y.im)
    simp only [QuadraticAlgebra.re_mul,QuadraticAlgebra.im_mul,map_add,map_mul,map_neg,map_one]
    linear_combination -(f x.im*f y.im)*(eisenstein r c).root_eq

private theorem orderMap_val (z : EisOrder (𝓞 K)) :
    ((orderMap r c z : 𝓞 (Ext K)):Ext K)=⟨(z.re:K),(z.im:K)⟩ := by
  change algebraMap K (Ext K) (z.re:K)+theta*algebraMap K (Ext K) (z.im:K)=_
  apply QuadraticAlgebra.ext <;> simp [theta,QuadraticAlgebra.algebraMap_eq]

private theorem orderMap_injective : Function.Injective (orderMap r c) := by
  intro x y h
  have eq := (orderMap_val r c x).symm.trans ((congrArg Subtype.val h).trans (orderMap_val r c y))
  exact QuadraticAlgebra.ext (Subtype.ext (congrArg QuadraticAlgebra.re eq)) (Subtype.ext (congrArg QuadraticAlgebra.im eq))

private theorem actual_order :
    (orderMap r c).range=(eisenstein r c).order := by
  apply le_antisymm
  · rintro z ⟨x,rfl⟩
    let R := (eisenstein r c).order
    have incl (x : 𝓞 K) : (pairing r c).inclusion x∈R := Subring.subset_closure (Set.mem_union_left _ ⟨x,rfl⟩)
    have om : (eisenstein r c).root∈R := Subring.subset_closure (Set.mem_union_right _ (Set.mem_singleton _))
    exact R.add_mem (incl _) (R.mul_mem om (incl _))
  · apply Subring.closure_le.mpr
    rintro z (⟨x,rfl⟩|eq)
    · exact ⟨⟨x,0⟩,by change _+_*((pairing r c).inclusion 0)=_;simp⟩
    · exact ⟨⟨0,1⟩,by rw [Set.mem_singleton_iff.mp eq];change (pairing r c).inclusion 0+_*((pairing r c).inclusion 1)=_;simp⟩

private theorem conjugation_agrees (z : EisOrder (𝓞 K)) :
    orderMap r c (conjugate z)=(pairing r c).conjugation (orderMap r c z) := by
  apply Subtype.ext
  change ((orderMap r c (conjugate z) : 𝓞 (Ext K)):Ext K)=conjugate ((orderMap r c z : 𝓞 (Ext K)):Ext K)
  rw [orderMap_val,orderMap_val]
  apply QuadraticAlgebra.ext <;> simp [conjugate]

private def sendUnit := Units.map (orderMap r c).toMonoidHom

private theorem send_inj : Function.Injective (sendUnit r c) :=
  fun _ _ eq => Units.ext (orderMap_injective r c (congrArg Units.val eq))

private theorem send_group (u : (EisOrder (𝓞 K))ˣ) :
    sendUnit r c u∈(eisenstein r c).group ↔ relNorm conjugate u.val=1 := by
  have norm : relNorm (pairing r c).conjugation (sendUnit r c u).val = orderMap r c (relNorm conjugate u.val) := by
    rw [relNorm,relNorm,map_mul,conjugation_agrees];rfl
  constructor
  · intro h
    exact orderMap_injective r c (norm.symm.trans (((mem_normOneGroup _ _).mp h.1).trans (map_one _).symm))
  · intro h
    refine ⟨(mem_normOneGroup _ _).mpr (by rw [norm,h,map_one]),?_,?_⟩
    · rw [←actual_order];exact ⟨u.val,rfl⟩
    · rw [←actual_order];exact ⟨u⁻¹.val,rfl⟩

private theorem lifts_order (v : (𝓞 (Ext K))ˣ) (hv : v∈(eisenstein r c).group) :
    ∃u : (EisOrder (𝓞 K))ˣ,sendUnit r c u=v := by
  have h : v.val∈(eisenstein r c).order ∧ v⁻¹.val∈(eisenstein r c).order := hv.2
  rw [←actual_order] at h
  obtain ⟨a,ha⟩ := h.1
  obtain ⟨b,hb⟩ := h.2
  have both : a*b=1 := orderMap_injective r c (by rw [map_mul,ha,hb,map_one,Units.mul_inv])
  exact ⟨⟨a,b,both,(mul_comm b a).trans both⟩,Units.ext ha⟩

private theorem same_log (u : (EisOrder (𝓞 K))ˣ) (hu : relNorm conjugate u.val=1) :
    relativeProjection (pairing r c).places (sendUnit r c u).val=unitLogs c u := by
  rw [projection_is_log _ _ ((send_group r c u).mpr hu).1]
  funext i
  change Real.log ‖plus (c i).val ((orderMap r c u.val:𝓞 (Ext K)):Ext K)‖=_
  rw [orderMap_val]
  rfl

/-- Norm-one units written as elements of the two-coordinate quadratic order. -/
def matrixUnits (K : Type*) [Field K] :=
  (MonoidHom.id (EisOrder (𝓞 K))ˣ * Units.map (conjugate (R:=𝓞 K)).toMonoidHom).ker

omit [NumberField K] [Fact (Nonempty (K→+*ℝ))] in
theorem mem_matrixUnits (u : (EisOrder (𝓞 K))ˣ) : u∈matrixUnits K ↔ relNorm conjugate u.val=1 := by
  change u*Units.map conjugate.toMonoidHom u=1 ↔ _
  exact ⟨fun h => congrArg Units.val h,fun h => Units.ext h⟩

private def toOrderGroup : matrixUnits K →* (eisenstein r c).group :=
  ((sendUnit r c).comp (matrixUnits K).subtype).codRestrict _ (fun u =>
    (send_group r c u.val).mpr ((mem_matrixUnits u.val).mp u.property))

/-- The full norm-one unit group of the concrete order, before taking
logarithms, is isomorphic to the pair-coordinate unit group. -/
def matrixUnitEquiv : matrixUnits K ≃* (eisenstein r c).group :=
  MulEquiv.ofBijective (toOrderGroup r c) ⟨fun _ _ h =>
    Subtype.ext (send_inj r c (congrArg Subtype.val h)),by
    rintro ⟨v,hv⟩
    obtain ⟨u,rfl⟩ := lifts_order r c v hv
    exact ⟨⟨u,(mem_matrixUnits u).mpr ((send_group r c u).mp hv)⟩,rfl⟩⟩

theorem matrixUnitEquiv_logs (u : matrixUnits K) :
    relativeProjection (pairing r c).places (matrixUnitEquiv r c u).val.val=unitLogs c u.val :=
  same_log r c u.val ((mem_matrixUnits u.val).mp u.property)

/-- The exact maximal-order description and the literal pair-coordinate return
inventory have the same cardinality at every H, by an explicit injective map. -/
theorem inventory_card (H : ℝ) :
    ((order_inventory_finite (eisenstein r c) H).toFinset).card=((inventory_finite c H).toFinset).card := by
  let S := (inventory_finite c H).toFinset
  let U := (order_inventory_finite (eisenstein r c) H).toFinset
  have eq : S.image (sendUnit r c)=U := by
    ext v
    constructor
    · intro h
      obtain ⟨u,hu,rfl⟩ := mem_image.mp h
      obtain ⟨norm,small⟩ := (inventory_finite c H).mem_toFinset.mp hu
      exact (order_inventory_finite _ H).mem_toFinset.mpr
        ⟨(send_group r c u).mpr norm,by rw [same_log r c u norm];exact small⟩
    · intro h
      obtain ⟨group,small⟩ := (order_inventory_finite _ H).mem_toFinset.mp h
      obtain ⟨u,rfl⟩ := lifts_order r c v group
      have norm := (send_group r c u).mp group
      rw [same_log r c u norm] at small
      exact mem_image.mpr ⟨u,(inventory_finite c H).mem_toFinset.mpr ⟨norm,small⟩,rfl⟩
  exact (congrArg Finset.card eq).symm.trans (card_image_of_injective _ (send_inj r c))

end SplitRigidity.UROP.UnitOrbits.EisensteinField
