import SplitRigidity.SingularDescent
import SplitRigidity.RigidityLower
import SplitRigidity.ResidueDichotomy
import SplitRigidity.UniformTerminal
import SplitRigidity.Corollaries

/-! Proposition 9: each singular lift is charged to the decrease in deficit. -/
open Finset IsLocalRing
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity

variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]

private theorem ideal_zero_full (k : ℕ) : (dvrIdeal O k 0 : Set (DVRQuot O k)) = Set.univ := by
  simp [dvrIdeal,Ideal.map_top]

/-- The two terminal cases use the whole ring. The remaining case is exactly
the small-deficit, two-central-masses hypothesis of singular descent. -/
private theorem terminal_or_central (f : Factor O) [Fintype (DVRQuot O f.depth)]
    [IsLocalRing (DVRQuot O f.depth)] [Fintype (ResidueField (DVRQuot O f.depth))]
    (α β : Law (DVRQuot O f.depth)) :
    let e := deficit (quadratic f.a f.b f.c) α.weight β.weight
    let q : ℝ := residueOrder O
    l1 α.weight (uniformOn Set.univ)+l1 β.weight (uniformOn Set.univ) ≤ 16*q^2*e ∨
    e≤1/(4*q^2) ∧ 7/8≤residueMass α.weight 0 ∧ 7/8≤residueMass β.weight 0 := by
  let R := DVRQuot O f.depth
  let ρ := residue R
  let K := ResidueField R
  let e := deficit (quadratic f.a f.b f.c) α.weight β.weight
  let q : ℝ := residueOrder O
  obtain ⟨order,h2,hq⟩ := factor_residue_facts f
  obtain ⟨d,hd,disc⟩ := factor_residue_discriminant f
  have ha := (residue_ne_zero_iff_isUnit _).mpr f.unitA
  have hc := (residue_ne_zero_iff_isUnit _).mpr f.unitC
  by_cases small : e≤1/(4*q^2)
  · have small' : e≤1/(4*(Fintype.card K:ℝ)^2) := by rw [order];exact small
    have sb := factor_score_bound f α.weight β.weight α.nonneg β.nonneg
    have decision := ResidueStability.residue_dichotomy h2 hq (ρ f.a) (ρ f.b) (ρ f.c) d
      ha hc hd disc (residueLaw α) (residueLaw β) e (sub_le_sub_right sb 1) small'
    rcases decision with spread|central
    · left
      have hi := ResidueStability.uniform_terminal h2 hq f.a f.b f.c d ha hc hd disc α β small' spread
      simpa only [order] using hi
    · exact Or.inr ⟨small,central⟩
  · left
    have qp : 0<q := by dsimp [q];exact_mod_cast (lt_of_lt_of_le (by decide : 0<19) f.largeOrder)
    have big := (div_lt_iff₀ (show 0<4*q^2 by positivity)).mp (lt_of_not_ge small)
    let U := uniformLawOn (Set.univ : Set R) Set.univ_nonempty
    have A := l1_le_two α U
    have B := l1_le_two β U
    change l1 α.weight (uniformOn Set.univ)≤2 at A
    change l1 β.weight (uniformOn Set.univ)≤2 at B
    change _ ≤ 16*q^2*e
    nlinarith only [A,B,big]

private theorem distance_singleton {X : Type*} [Fintype X] [Unique X] (α : Law X) :
    l1 α.weight (uniformOn Set.univ)=0 := by
  classical
  have total : α.weight default=1 := by simpa only [Fintype.sum_unique] using α.total
  simp [l1,uniformOn,total]

/-- The lower-depth dichotomy includes the singleton residual ring when k=2. -/
private theorem reduced_witness (n : ℕ)
    (f : Factor O) (depth : f.depth=1+(1+n)) [Fintype (DVRQuot O n)]
    (A B : Law (DVRQuot O n))
    (ih : ∀ g : Factor O, g.depth<f.depth → ∀ [Fintype (DVRQuot O g.depth)] (a b : Law (DVRQuot O g.depth)),
      ∃ j,2*j≤g.depth ∧ l1 a.weight (uniformOn (dvrIdeal O g.depth j))+
        l1 b.weight (uniformOn (dvrIdeal O g.depth j)) ≤
        16*(residueOrder O:ℝ)^2*deficit (quadratic g.a g.b g.c) a.weight b.weight) :
    let red := Ideal.Quotient.factorPow (maximalIdeal O) (show n≤f.depth by omega)
    ∃ j,2*j≤n ∧ l1 A.weight (uniformOn (dvrIdeal O n j))+l1 B.weight (uniformOn (dvrIdeal O n j)) ≤
      16*(residueOrder O:ℝ)^2*deficit (quadratic (red f.a) (red f.b) (red f.c)) A.weight B.weight := by
  dsimp only
  let red := Ideal.Quotient.factorPow (maximalIdeal O) (show n≤f.depth by omega)
  by_cases hn : 0<n
  · let g := f.reduce n hn (show n≤f.depth by omega)
    exact @ih g (by change n<f.depth;omega) (inferInstance : Fintype (DVRQuot O n)) A B
  · have order : Fintype.card (DVRQuot O n)=1 := by
      rw [←Nat.card_eq_fintype_card,dvrQuot_card,show n=0 by omega,pow_zero]
    letI : Unique (DVRQuot O n) := (Fintype.card_eq_one_iff_nonempty_unique.mp order).some
    have h := imageInequality_subsingleton (quadratic (red f.a) (red f.b) (red f.c)) A.weight B.weight A.nonneg B.nonneg
    rw [A.total,B.total,one_mul] at h
    refine ⟨0,by omega,?_⟩
    rw [ideal_zero_full,distance_singleton,distance_singleton,zero_add]
    exact mul_nonneg (by positivity) (sub_nonneg.mpr h)

/-- Proposition 9, with the exponent of an actual common comparison ideal.
Each induction step consumes 8 times the drop in deficit. -/
theorem factor_stability_witness (f : Factor O) [Fintype (DVRQuot O f.depth)] (α β : Law (DVRQuot O f.depth)) :
    ∃ j,2*j≤f.depth ∧ l1 α.weight (uniformOn (dvrIdeal O f.depth j))+
      l1 β.weight (uniformOn (dvrIdeal O f.depth j)) ≤
      16*(residueOrder O:ℝ)^2*deficit (quadratic f.a f.b f.c) α.weight β.weight := by
  suffices all : ∀ k, ∀ f : Factor O, f.depth=k → ∀ [Fintype (DVRQuot O f.depth)] (α β : Law (DVRQuot O f.depth)),
      ∃ j,2*j≤f.depth ∧ l1 α.weight (uniformOn (dvrIdeal O f.depth j))+
        l1 β.weight (uniformOn (dvrIdeal O f.depth j)) ≤
        16*(residueOrder O:ℝ)^2*deficit (quadratic f.a f.b f.c) α.weight β.weight by
    exact all _ f rfl α β
  intro k
  induction k using Nat.strong_induction_on with
  | h k ih =>
    rintro ⟨j,hj,odd,large,a,b,c,ha,hc,split⟩ eq
    dsimp at eq
    subst j
    intro inst α β
    let f : Factor O := ⟨k,hj,odd,large,a,b,c,ha,hc,split⟩
    let R := DVRQuot O k
    letI : Nontrivial R := (Ideal.Quotient.factor_surjective (Ideal.pow_le_self (I:=maximalIdeal O) hj.ne')).nontrivial
    letI : IsLocalRing R := IsLocalRing.of_surjective' _ (Ideal.Quotient.mk_surjective (I:=(maximalIdeal O)^k))
    letI : Finite (ResidueField R) := Finite.of_surjective (residue R) Ideal.Quotient.mk_surjective
    letI : Fintype (ResidueField R) := Fintype.ofFinite _
    rcases terminal_or_central f α β with terminal|⟨small,centralA,centralB⟩
    · refine ⟨0,by simp,?_⟩
      simpa only [ideal_zero_full] using terminal
    obtain ⟨order,_,hq⟩ := factor_residue_facts f
    by_cases first : k=1
    · have sz : Fintype.card R=Fintype.card (ResidueField R) := by
        rw [order,←Nat.card_eq_fintype_card]
        change Nat.card (DVRQuot O k)=_
        rw [dvrQuot_card,first,pow_one]
      exact False.elim (singular_depth_one a b c α β sz (by rw [sz];exact hq) centralA centralB (by rw [sz,order];exact small))
    obtain ⟨n,depth⟩ : ∃ n,k=1+(1+n) := ⟨k-2,by omega⟩
    subst k
    obtain ⟨π,hπ⟩ := IsDiscreteValuationRing.exists_irreducible O
    letI : Finite (DVRQuot O n) := finite_dvrQuot (lt_of_lt_of_le (by decide : 0<19) large) n
    letI : Fintype (DVRQuot O n) := Fintype.ofFinite _
    let red := Ideal.Quotient.factorPow (maximalIdeal O) (show n≤1+(1+n) by omega)
    have image : ImageInequality (quadratic (red a) (red b) (red c)) := by
      by_cases pos : 0<n
      · exact @factor_imageInequality O _ _ _ (f.reduce n pos (by dsimp [f];omega))
          (inferInstance : Fintype (DVRQuot O n))
      · have card : Fintype.card (DVRQuot O n)=1 := by
          rw [←Nat.card_eq_fintype_card,dvrQuot_card,show n=0 by omega,pow_zero]
        letI : Unique (DVRQuot O n) := (Fintype.card_eq_one_iff_nonempty_unique.mp card).some
        exact imageInequality_subsingleton _
    obtain ⟨d,hd,disc⟩ := factor_residue_discriminant f
    obtain ⟨A,B,nonneg,drop,cost⟩ := singular_descent π hπ n a b c
      ((residue_ne_zero_iff_isUnit _).mpr ha) ((residue_ne_zero_iff_isUnit _).mpr hc)
      (disc ▸ pow_ne_zero 2 hd) large order image α β centralA centralB small
    obtain ⟨j,admissible,closer⟩ := reduced_witness n f rfl A B (fun g smaller => ih _ smaller g rfl)
    refine ⟨j+1,by change 2*(j+1)≤1+(1+n);omega,?_⟩
    have step := cost j admissible
    let e := deficit (quadratic a b c) α.weight β.weight
    let e' := deficit (quadratic (red a) (red b) (red c)) A.weight B.weight
    let C := 16*(residueOrder O:ℝ)^2
    have C8 : 8≤C := by
      have Q : (19:ℝ)≤residueOrder O := by exact_mod_cast large
      dsimp [C];nlinarith [sq_nonneg ((residueOrder O:ℝ)-1)]
    change e'≤e at drop
    change _ ≤ C*e' at closer
    change _ ≤ 8*(e-e')+(_+_) at step
    change _ ≤ C*e
    linarith only [step,closer,mul_le_mul_of_nonneg_right C8 (sub_nonneg.mpr drop)]

/-- Proposition 9 in the manuscript's minimum-distance notation. -/
theorem factor_stability (f : Factor O) [Fintype (DVRQuot O f.depth)] (α β : Law (DVRQuot O f.depth)) :
    jointDistance (factorIdeals f) α.weight β.weight ≤
      16*(residueOrder O:ℝ)^2*deficit (quadratic f.a f.b f.c) α.weight β.weight := by
  obtain ⟨s,h,bound⟩ := factor_stability_witness f α β
  exact (jointDistance_le (factorIdeals f) ⟨s,h,rfl⟩ α.weight β.weight).trans bound

/-- Corollary 12, now with all one-factor estimates discharged. -/
theorem corollary12 {r : ℕ} {O : Fin r → Type*} [∀ i,CommRing (O i)]
    [∀ i,IsDomain (O i)] [∀ i,IsDiscreteValuationRing (O i)] (F : ∀ i, Factor (O i))
    (hr : 0<r) (μ ν : ∀ i,Law (DVRQuot (O i) (F i).depth)) :
    jointDistance (allowedIdeals F) (piLaw μ).weight (piLaw ν).weight ≤
      min 4 (16*(Finset.univ.sup' ⟨⟨0,hr⟩,Finset.mem_univ _⟩ (fun i => (residueOrder (O i):ℝ)^2))*
        deficit (fullForm F) (piLaw μ).weight (piLaw ν).weight) :=
  corollary12_of_one_factor F hr μ ν (fun i => factor_stability (F i) (μ i) (ν i))

end SplitRigidity
