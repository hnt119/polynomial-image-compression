import SplitRigidity.LocalImage
import SplitRigidity.FieldWeights

open Finset IsLocalRing
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity
open FieldWeights
variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]

theorem imageInequality_subsingleton {X : Type*} [Fintype X] [Unique X] (F : X→X→X) :
    ImageInequality F := by
  intro a b _ _
  simpa only [Fintype.sum_unique,Fintype.card_unique,phi,Nat.cast_one,one_mul,
    show F default default=default from Subsingleton.elim ..] using selected_le_fiberMax F a b default default

private theorem from_residue (f : Factor O) [Fintype (DVRQuot O f.depth)] [IsLocalRing (DVRQuot O f.depth)]
    [Fintype (ResidueField (DVRQuot O f.depth))]
    (α β : DVRQuot O f.depth → ℝ) (hα : ∀ x,0≤α x) (hβ : ∀ y,0≤β y)
    (central : residueMass α 0*residueMass β 0 ≤ residueCapacity (Row.form f.a f.b f.c) α β 0) :
    (∑ x,α x)*(∑ y,β y) ≤ phi (quadratic f.a f.b f.c) α β := by
  let ρ := residue (DVRQuot O f.depth)
  obtain ⟨_,h2,hq⟩ := factor_residue_facts f
  obtain ⟨d,hd,disc⟩ := factor_residue_discriminant f
  have nonzero : (ρ f.b)^2-4*ρ f.a*ρ f.c≠0 := disc ▸ pow_ne_zero _ hd
  have lo := (proposition5 h2 hq (ρ f.a) (ρ f.b) (ρ f.c) d
    ((residue_ne_zero_iff_isUnit _).mpr f.unitA) ((residue_ne_zero_iff_isUnit _).mpr f.unitC) hd disc
    (residueMass α) (residueMass β) (fun _ => sum_nonneg fun _ _ => hα _) (fun _ => sum_nonneg fun _ _ => hβ _)).1
  rw [Spectrum.sum_residue_classes α,Spectrum.sum_residue_classes β]
  exact lo.trans (residueScore_le_phi f.a f.b f.c nonzero α β central)

private theorem central_of_smaller (f : Factor O)
    [Fintype (DVRQuot O f.depth)] [IsLocalRing (DVRQuot O f.depth)] [Fintype (ResidueField (DVRQuot O f.depth))]
    (prior : ∀ g : Factor O, g.depth<f.depth → ∀ [Fintype (DVRQuot O g.depth)], ImageInequality (quadratic g.a g.b g.c))
    (α β : DVRQuot O f.depth → ℝ) (hα : ∀ x,0≤α x) (hβ : ∀ y,0≤β y) :
    residueMass α 0*residueMass β 0 ≤ residueCapacity (Row.form f.a f.b f.c) α β 0 := by
  cases f with
  | mk k hj odd large a b c ha hc split =>
    let f : Factor O := ⟨k,hj,odd,large,a,b,c,ha,hc,split⟩
    let R := DVRQuot O k
    by_cases depthOne : k=1
    · have sz : Fintype.card R=Fintype.card (ResidueField R) := by
        rw [(factor_residue_facts f).1,←Nat.card_eq_fintype_card]
        change Nat.card (DVRQuot O k)=_
        rw [dvrQuot_card,depthOne,pow_one]
      have inj := ((Fintype.bijective_iff_surjective_and_card (residue R)).mpr
        ⟨Ideal.Quotient.mk_surjective,sz⟩).injective
      have zeroFiber : Spectrum.resFiber (0:ResidueField R)={0} := by
        ext x
        simp only [Spectrum.resFiber,mem_filter,mem_univ,true_and,mem_singleton]
        exact ⟨fun e => inj (e.trans (map_zero _).symm),fun e => e ▸ map_zero _⟩
      change residueMass α (0:ResidueField R)*residueMass β 0 ≤ residueCapacity (Row.form a b c) α β 0
      simp only [residueCapacity,residueMass,zeroFiber,sum_singleton]
      have atZero : α 0*β 0≤fiberMax (Row.form a b c) α β 0 := by
        simpa [Row.form] using (selected_le_fiberMax (Row.form a b c) α β 0 0)
      exact atZero.trans (le_mul_of_one_le_left (NNReal.coe_nonneg _) (by exact_mod_cast Fintype.card_pos (α:=R)))
    · obtain ⟨n,eqn⟩ : ∃ n,k=1+(1+n) := ⟨k-2,by omega⟩
      subst k
      obtain ⟨π,hπ⟩ := IsDiscreteValuationRing.exists_irreducible O
      have pos : 0<residueOrder O := lt_of_lt_of_le (by decide : 0<19) large
      letI : Finite (DVRQuot O n) := finite_dvrQuot pos n
      letI : Fintype (DVRQuot O n) := Fintype.ofFinite _
      apply central_product_bound π hπ n a b c α β hα hβ
      by_cases hn : 0<n
      · let g := f.reduce n hn (show n≤1+(1+n) by omega)
        exact @prior g (by change n<1+(1+n);omega) (inferInstance : Fintype (DVRQuot O n))
      · have card : Fintype.card (DVRQuot O n)=1 := by
          rw [←Nat.card_eq_fintype_card,dvrQuot_card,show n=0 by omega,pow_zero]
        letI : Unique (DVRQuot O n) := Fintype.card_eq_one_iff_nonempty_unique.mp card |>.some
        exact imageInequality_subsingleton _

/-- The weighted lower bound at one factor, proved by descent of two digits.
At depth zero there is one element. At depth one each residue is a singleton. -/
theorem factor_imageInequality (f : Factor O) [Fintype (DVRQuot O f.depth)] :
    ImageInequality (quadratic f.a f.b f.c) := by
  suffices all : ∀ k, ∀ f : Factor O, f.depth=k → ∀ [Fintype (DVRQuot O f.depth)],
      ImageInequality (quadratic f.a f.b f.c) by exact all _ f rfl
  intro k
  induction k using Nat.strong_induction_on with
  | h k ih =>
    rintro ⟨j,hj,odd,large,a,b,c,ha,hc,split⟩ eq
    dsimp at eq
    subst j
    intro inst
    let f : Factor O := ⟨k,hj,odd,large,a,b,c,ha,hc,split⟩
    let R := DVRQuot O k
    letI : Nontrivial R := (Ideal.Quotient.factor_surjective (Ideal.pow_le_self (I:=maximalIdeal O) hj.ne')).nontrivial
    letI : IsLocalRing R := IsLocalRing.of_surjective' _ (Ideal.Quotient.mk_surjective (I:=(maximalIdeal O)^k))
    letI : Finite (ResidueField R) := Finite.of_surjective (residue R) Ideal.Quotient.mk_surjective
    letI : Fintype (ResidueField R) := Fintype.ofFinite _
    intro α β hα hβ
    apply from_residue f α β hα hβ
    apply central_of_smaller f _ α β hα hβ
    intro g smaller instG
    exact @ih g.depth smaller g rfl instG

/-- The actual field score of the residue masses never exceeds the lifted image functional. -/
theorem factor_score_bound (f : Factor O)
    [Fintype (DVRQuot O f.depth)] [IsLocalRing (DVRQuot O f.depth)] [Fintype (ResidueField (DVRQuot O f.depth))]
    (α β : DVRQuot O f.depth → ℝ) (hα : ∀ x,0≤α x) (hβ : ∀ y,0≤β y) :
    let r := residue (DVRQuot O f.depth)
    score (fun p => Row.form (r f.a) (r f.b) (r f.c) p.1 p.2)
      (pairWeight (residueMass α) (residueMass β)) ≤ phi (quadratic f.a f.b f.c) α β := by
  obtain ⟨d,hd,disc⟩ := factor_residue_discriminant f
  apply residueScore_le_phi f.a f.b f.c (disc ▸ pow_ne_zero _ hd)
  exact central_of_smaller f (fun g _ _ => factor_imageInequality g) α β hα hβ

/-- The direct inequality of Theorem 1 on every covered product. -/
theorem rigidity_image_bound {r : ℕ} {Os : Fin r → Type*} [∀ i,CommRing (Os i)]
    [∀ i,IsDomain (Os i)] [∀ i,IsDiscreteValuationRing (Os i)] (F : ∀ i, Factor (Os i)) :
    ImageInequality (fullForm F) :=
  imageInequality_pi _ (fun i => factor_imageInequality (F i))

end SplitRigidity
