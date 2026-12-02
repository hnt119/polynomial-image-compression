import SplitRigidity.BalancedFamily
import SplitRigidity.BalancedJacobian
open Finset MvPolynomial
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity.UROP.Balanced

/-- A nonzero polynomial cutting out the exceptional outputs can be chosen
over the coefficient ring itself. This makes specialization at an algebraic
value legitimate. -/
private theorem integral_target {A : Type*} [CommRing A] [IsDomain A] {d m : ℕ}
    (dim : m≤d) (f : Fin d→MvPolynomial (Fin m) A) :
    ∃ H : MvPolynomial (Fin d) A, H≠0 ∧ ∃ M : ℕ,
      ∀ {L : Type} [Field L] (σ : A→+*L) (t : Fin d→L),
        MvPolynomial.eval₂ σ t H≠0 → ∀ T : Finset (Fin m→L),
        (∀ x∈T,∀ i,MvPolynomial.eval₂ σ x (f i)=t i) → T.card≤M := by
  classical
  by_cases indep : AlgebraicIndependent A f
  · choose P non rel using coordinate_equations dim f indep
    refine ⟨∏ i,(P i).leadingCoeff,prod_ne_zero_iff.mpr (fun i _ => Polynomial.leadingCoeff_ne_zero.mpr (non i)),
      ∏ i,(P i).natDegree,?_⟩
    intro L _ σ t keep T all
    apply specialize_coordinate_relations σ f P rel t _ T all
    change (eval₂Hom σ t) (∏ i,(P i).leadingCoeff)≠0 at keep
    rw [map_prod,prod_ne_zero_iff] at keep
    exact fun i => keep i (mem_univ _)
  · rw [algebraicIndependent_iff] at indep
    push_neg at indep
    obtain ⟨H,rel,nz⟩ := indep
    refine ⟨H,nz,0,?_⟩
    intro L _ σ t keep T all
    have empty : T=∅ := eq_empty_iff_forall_notMem.mpr (by
      intro x hx
      have eqn := congrArg (eval₂Hom σ x) rel
      rw [map_zero,MvPolynomial.map_aeval] at eqn
      apply keep
      have simpMap : (eval₂Hom σ x).comp (algebraMap A (MvPolynomial (Fin m) A))=σ :=
        RingHom.ext (fun a => by simp)
      rw [simpMap,show (fun i => eval₂Hom σ x (f i))=t from funext (all x hx)] at eqn
      exact eqn)
    simp [empty]

/-- For a finite family of projected maps with coefficients polynomial
in a parameter z, remove only the roots of one nonzero polynomial in z.
Then every selected source has a genuine nonzero exceptional polynomial,
and its good points have uniformly bounded full parameter fibers. -/
theorem finite_family_specialization {k : Type*} [CommRing k] [IsDomain k] {ι : Type*} [Fintype ι]
    (m : ι→ℕ) (d : ℕ) (dim : ∀ i,m i≤d)
    (f : ∀ i,Fin d→MvPolynomial (Fin (m i)) (Polynomial k))
    (sources : Finset ι) (indep : ∀ j∈sources,AlgebraicIndependent (Polynomial k) (f j)) :
    ∃ H : MvPolynomial (Fin d) (Polynomial k), ∃ e : Polynomial k, e≠0 ∧ ∃ M D : ℕ,
    ∀ {L : Type} [Field L] (σ : Polynomial k→+*L), σ e≠0 →
      (∀ j∈sources,(MvPolynomial.map σ (aeval (f j) H))≠0 ∧
        (MvPolynomial.map σ (aeval (f j) H)).totalDegree≤D) ∧
      (∀ t : Fin d→L,MvPolynomial.eval₂ σ t H≠0 → ∀ U : (i:ι)→Finset (Fin (m i)→L),
        (∀ i,∀ x∈U i,∀ j,MvPolynomial.eval₂ σ x (f i j)=t j) → (∑ i,(U i).card)≤M) := by
  classical
  choose B nz M bound using fun i => integral_target (dim i) (f i)
  let H := ∏ i,B i
  have hn : H≠0 := prod_ne_zero_iff.mpr fun i _ => nz i
  let P := fun j => aeval (f j) H
  have pn (j:sources) : P j.val≠0 := fun z => hn ((indep j j.2).eq_zero_of_aeval_eq_zero _ z)
  have someCoeff (j:sources) : ∃ a,coeff a (P j.val)≠0 := by
    by_contra! bad
    apply pn j
    exact MvPolynomial.ext _ _ (fun a => by rw [bad,coeff_zero])
  choose a ha using someCoeff
  let e := ∏ j:sources,coeff (a j) (P j)
  let D := sources.sup fun j => (P j).totalDegree
  refine ⟨H,e,prod_ne_zero_iff.mpr (fun j _ => ha j),∑ i,M i,D,?_⟩
  intro L _ σ keep
  constructor
  · intro i hi
    have c : σ (coeff (a ⟨i,hi⟩) (P i))≠0 := by
      dsimp only [e] at keep
      rw [map_prod,prod_ne_zero_iff] at keep
      exact keep ⟨i,hi⟩ (mem_univ _)
    refine ⟨?_,(show (MvPolynomial.map σ (P i)).totalDegree≤(P i).totalDegree from Finset.sup_mono (MvPolynomial.support_map_subset _ _)).trans (Finset.le_sup (f:=fun j => (P j).totalDegree) hi)⟩
    intro z
    apply c
    change σ (coeff _ (aeval (f i) H))=0
    rw [←MvPolynomial.coeff_map,z,coeff_zero]
  · intro t good U all
    change (eval₂Hom σ t) (∏ i,B i)≠0 at good
    rw [map_prod,prod_ne_zero_iff] at good
    exact sum_le_sum fun i hi => bound i σ t (good i hi) (U i) (all i)

end SplitRigidity.UROP.Balanced
