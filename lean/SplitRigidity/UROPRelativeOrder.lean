import SplitRigidity.UROPRelativeClasses

open Finset NumberField
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits
variable {K E : Type*} [Field K] [NumberField K] [Field E] [NumberField E] {d : ℕ}

/-- A primitive Eisenstein root and the two algebraic identities for the
quadratic involution. Integral elements fixed by the involution descend. -/
structure RelativeEisenstein (P : RelativePairing K E d) where
  root : 𝓞 E
  root_eq : root^2+root+1=0
  conjugate_root : P.conjugation root= -1-root
  involution : Function.Involutive P.conjugation
  fixed_descends : ∀a : 𝓞 E,P.conjugation a=a → ∃b : 𝓞 K,P.inclusion b=a

def RelativeEisenstein.order {P : RelativePairing K E d} (A : RelativeEisenstein P) :
    Subring (𝓞 E) := Subring.closure (Set.range P.inclusion ∪ {A.root})

def RelativeEisenstein.different {P : RelativePairing K E d} (A : RelativeEisenstein P) := 1+2*A.root

private theorem delta_sq {P : RelativePairing K E d} (A : RelativeEisenstein P) :
    A.different^2 = -3 := by
  unfold RelativeEisenstein.different
  linear_combination 4*A.root_eq

/-- The discriminant element sends every maximal-order integer into the
Eisenstein order, by the two integral traces of z and ωz. -/
theorem order_conductor {P : RelativePairing K E d} (A : RelativeEisenstein P)
    {u : 𝓞 E} (hu : u ∈ Ideal.span {A.different}) : u∈A.order := by
  obtain ⟨z,rfl⟩ := Ideal.mem_span_singleton.mp hu
  let t := z+P.conjugation z
  let t' := A.root*z+P.conjugation (A.root*z)
  have trace_in (v : 𝓞 E) : v+P.conjugation v∈A.order := by
    obtain ⟨b,hb⟩ := A.fixed_descends (v+P.conjugation v) (by rw [map_add,A.involution,add_comm])
    exact Subring.subset_closure (Set.mem_union_left _ ⟨b,hb⟩)
  have om : A.root∈A.order := Subring.subset_closure (Set.mem_union_right _ (Set.mem_singleton _))
  have id : A.different*z=(t+t')+t*A.root := by
    dsimp [RelativeEisenstein.different,t,t'];rw [map_mul,A.conjugate_root];ring
  rw [id]
  exact A.order.add_mem (A.order.add_mem (trace_in _) (trace_in _)) (A.order.mul_mem (trace_in _) om)

/-- The conductor quotient has exactly 3^(3d) elements, even when the
intermediate order has nontrivial index. -/
theorem conductor_card {P : RelativePairing K E d} (A : RelativeEisenstein P) :
    Nat.card (𝓞 E ⧸ Ideal.span {A.different})=3^(3*d) := by
  let I : Ideal (𝓞 E) := Ideal.span {A.different}
  have rk : Module.finrank ℤ (𝓞 E)=6*d := by
    rw [RingOfIntegers.rank]
    have rank := InfinitePlace.card_add_two_mul_card_eq_rank (K:=E)
    rw [P.realCount,P.complexCount] at rank
    omega
  have one : I^2=Ideal.span {(3:𝓞 E)} := by
    rw [show I^2=Ideal.span {A.different^2} by simp [I,Ideal.span_singleton_pow],delta_sq]
    simp
  have n : (Ideal.absNorm I)^2=(3^(3*d))^2 := by
    rw [←map_pow,one,Ideal.absNorm_span_singleton]
    have z : (3:𝓞 E)=algebraMap ℤ (𝓞 E) (3:ℤ) := by simp
    rw [z,Algebra.norm_algebraMap_of_basis (Module.finBasis ℤ (𝓞 E)),Fintype.card_fin,rk,Int.natAbs_pow]
    norm_num
    rw [←pow_mul,show 3*d*2=6*d by omega]
  change Nat.card (𝓞 E ⧸ I)=_
  rw [←Submodule.cardQuot_apply,←Ideal.absNorm_apply]
  exact (pow_left_inj₀ (Nat.zero_le _) (Nat.zero_le _) (by decide : (2:ℕ)≠0)).mp n

private def unitsIn {S : Type*} [CommRing S] (R : Subring S) : Subgroup Sˣ where
  carrier := {u | u.val∈R ∧ u⁻¹.val∈R}
  one_mem' := ⟨R.one_mem,R.one_mem⟩
  mul_mem' := by
    rintro a b ⟨ha,ia⟩ ⟨hb,ib⟩
    exact ⟨R.mul_mem ha hb,by simpa using R.mul_mem ib ia⟩
  inv_mem' := by rintro a ⟨ha,ia⟩;exact ⟨ia,by simpa using ha⟩

def RelativeEisenstein.group {P : RelativePairing K E d} (A : RelativeEisenstein P) :=
  normOneGroup P.conjugation ⊓ unitsIn A.order

/-- Maximal-order norm-one logarithms are covered by at most 27^d cosets
of logarithms of actual order units. -/
theorem order_cosets {P : RelativePairing K E d} (A : RelativeEisenstein P) :
    ∃ B : Finset (Fin d→ℝ),B.card≤27^d ∧
      ∀ l∈maximalLogs P.places P.conjugation,∃b∈B,l-b∈logsOfGroup P.places A.group := by
  let I : Ideal (𝓞 E) := Ideal.span {A.different}
  let G := normOneGroup P.conjugation
  let Q := 𝓞 E ⧸ I
  have cq : Nat.card Q=3^(3*d) := conductor_card A
  letI : Finite Q := Nat.finite_of_card_ne_zero (by rw [cq];positivity)
  letI := Fintype.ofFinite Q
  let red := Units.map (Ideal.Quotient.mk I).toMonoidHom
  let pick (q : Q) : (𝓞 E)ˣ := if h : ∃u∈G,(red u).val=q then h.choose else 1
  let rep (q : Q) := relativeProjection P.places (pick q).val
  refine ⟨univ.image rep,card_image_le.trans ?_,?_⟩
  · rw [card_univ,←Nat.card_eq_fintype_card,cq,show (27:ℕ)=3^3 by decide,pow_mul]
  · rintro l ⟨u,hu,rfl⟩
    let q : Q := (red u).val
    have ex : ∃v∈G,(red v).val=q := ⟨u,hu,rfl⟩
    have picked : pick q∈G ∧ (red (pick q)).val=q := by simpa [pick,ex] using ex.choose_spec
    let b := pick q
    have same : red b=red u := Units.ext picked.2
    have congruent : red (u/b)=1 := by rw [map_div,same,div_self']
    have entry (v : (𝓞 E)ˣ) (hv : red v=1) : v.val∈A.order := by
      have mod1 : Ideal.Quotient.mk I v.val=1 := congrArg Units.val hv
      have ms : Ideal.Quotient.mk I (v.val-1)=0 := by
        change Ideal.Quotient.mk I v.val-1=0
        rw [mod1,sub_self]
      have diff : v.val-1∈I := Ideal.Quotient.eq_zero_iff_mem.mp ms
      simpa using A.order.add_mem (order_conductor A diff) A.order.one_mem
    have inOrder : u/b∈A.group :=
      ⟨G.div_mem hu picked.1,entry _ congruent,entry _ (by rw [map_inv,congruent,inv_one])⟩
    refine ⟨rep q,mem_image_of_mem _ (mem_univ q),u/b,inOrder,?_⟩
    have law := projection_mul P.places (u/b).ne_zero b.ne_zero
    rw [show (u/b).val*b.val=u.val from congrArg Units.val (div_mul_cancel u b)] at law
    change relativeProjection P.places (u/b).val=relativeProjection P.places u.val-relativeProjection P.places b.val
    exact eq_sub_of_add_eq law.symm

end SplitRigidity.UROP.UnitOrbits
