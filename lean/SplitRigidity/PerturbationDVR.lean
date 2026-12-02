import SplitRigidity.PerturbationProduct

open IsLocalRing
open scoped Classical
noncomputable section
namespace SplitRigidity.FieldPerturbation

variable {r : ℕ} {O : Fin (r+1) → Type*} [∀i,CommRing (O i)] [∀i,IsDomain (O i)] [∀i,IsDiscreteValuationRing (O i)]

/-- The manuscript's exact depth-one factors, their original coefficient lifts and
its original allowed-ideal distance. The ring in every coordinate is the actual quotient. -/
theorem proposition11_depth_one (F : ∀ i, Factor (O i)) (depth : ∀ i,(F i).depth=1)
    (h : ℝ) (h0 : 0<h) (h1 : h<1) :
    let μ : ∀ i,Law (DVRQuot (O i) (F i).depth) :=
      Fin.cons (spike h h0 h1) (fun i => countingLaw (DVRQuot (O i.succ) (F i.succ).depth))
    let ν := fun i => countingLaw (DVRQuot (O i) (F i).depth)
    let E := deficit (fullForm F) (piLaw μ).weight (piLaw ν).weight
    let dR := jointDistance (allowedIdeals F) (piLaw μ).weight (piLaw ν).weight
    let q : ℝ := residueOrder (O 0)
    E=h*(q-1)/2 ∧ dR=2*h*(1-1/q) ∧ dR=4*E/q := by
  let K i := DVRQuot (O i) (F i).depth
  letI maxim (i) : ((maximalIdeal (O i))^(F i).depth).IsMaximal := by
    rw [depth i,pow_one];infer_instance
  letI field (i) : Field (K i) := Ideal.Quotient.field _
  let equiv (i) : K i ≃+* ResidueField (O i) := Ideal.quotEquivOfEq (by rw [depth i,pow_one])
  have cards (i) : Fintype.card (K i)=residueOrder (O i) := by
    rw [←Nat.card_eq_fintype_card,Nat.card_congr (equiv i).toEquiv]; rfl
  have hi (i) : 19≤Fintype.card (K i) := (cards i) ▸ (F i).largeOrder
  have odd (i) : (2:K i)≠0 := by
    apply Ring.two_ne_zero
    intro he
    have even := FiniteField.even_card_of_char_two he
    rw [cards i] at even
    obtain ⟨m,hm⟩ := (F i).oddOrder
    omega
  have existsRoot (i) : ∃ d : K i,d≠0 ∧ d^2=(F i).b^2-4*(F i).a*(F i).c := by
    obtain ⟨u,hu,rel⟩ := (F i).split
    let ρ : K i →+* ResidueField (O i) := Ideal.Quotient.factor (Ideal.pow_le_self (I:=maximalIdeal (O i)) (F i).positive.ne')
    have same (x : K i) : equiv i x=ρ x := by
      obtain ⟨z,rfl⟩ := Ideal.Quotient.mk_surjective x
      rfl
    refine ⟨(equiv i).symm u,fun he => hu (by simpa using congrArg (equiv i) he),?_⟩
    apply (equiv i).injective
    rw [map_pow,RingEquiv.apply_symm_apply,same]
    exact rel
  choose d hd dd using existsRoot
  have allowed : allowedIdeals F={Set.univ} := by
    ext I
    constructor
    · rintro ⟨s,hs,rfl⟩
      have sz (i) : s i=0 := by have := hs i;rw [depth i] at this;omega
      ext x
      simp [idealSet,sz,dvrIdeal,Ideal.map_top]
    · rintro rfl
      refine ⟨fun _ => 0,fun _ => by simp,?_⟩
      ext x; simp [idealSet,dvrIdeal,Ideal.map_top]
  rw [allowed,←cards 0]
  exact proposition11 K odd hi (fun i => (F i).a) (fun i => (F i).b) (fun i => (F i).c)
    d (fun i => (F i).unitC.ne_zero) hd dd h h0 h1

end SplitRigidity.FieldPerturbation
