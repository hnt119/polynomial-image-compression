import Mathlib.RingTheory.AlgebraicIndependent.TranscendenceBasis
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Tactic
open Finset Polynomial MvPolynomial
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.Balanced

/-- A projected target of full transcendence degree gives an actual polynomial
equation for every parameter coordinate, with polynomial output coefficients.
The nonzero leading coefficient will be one of the excluded output factors. -/
theorem coordinate_equations {K : Type*} [CommRing K] [IsDomain K] {m d : ℕ} (dim : m≤d)
    (f : Fin d→MvPolynomial (Fin m) K) (indep : AlgebraicIndependent K f)
    (i : Fin m) :
    ∃ P : Polynomial (MvPolynomial (Fin d) K), P≠0 ∧
      P.eval₂ (MvPolynomial.aeval f).toRingHom (MvPolynomial.X i)=0 := by
  have basis := indep.isTranscendenceBasis_of_lift_trdeg_le_of_finite (by
    rw [MvPolynomial.trdeg_of_isDomain]
    simpa using dim)
  letI := basis.isAlgebraic
  obtain ⟨Q,hQ,zero⟩ := Algebra.IsAlgebraic.isAlgebraic (R:=Algebra.adjoin K (Set.range f)) (MvPolynomial.X i : MvPolynomial (Fin m) K)
  refine ⟨Q.map indep.repr.toRingHom,?_,?_⟩
  · exact fun h => hQ ((Polynomial.map_injective _ indep.aevalEquiv.symm.injective) (h.trans (Polynomial.map_zero _).symm))
  · rw [Polynomial.eval₂_map]
    have comp : (MvPolynomial.aeval f).toRingHom.comp indep.repr.toRingHom=
        algebraMap (Algebra.adjoin K (Set.range f)) (MvPolynomial (Fin m) K) := by
      exact RingHom.ext (fun q => indep.aeval_repr q)
    rw [comp]
    exact zero

/-- After specialization of the output, the coordinate equations bound
every parameter tuple in a full fiber by the product of their degrees. -/
theorem bounded_parameter_fiber {L : Type*} [Field L] {m : ℕ}
    (T : Finset (Fin m→L)) (P : Fin m→Polynomial L)
    (nonzero : ∀ i,P i≠0)
    (roots : ∀ x∈T,∀ i,(P i).eval (x i)=0) :
    T.card≤∏ i,(P i).natDegree := by
  let inject (x:T) (i : Fin m) : (P i).roots.toFinset :=
    ⟨x.val i,Multiset.mem_toFinset.mpr ((Polynomial.mem_roots (nonzero i)).mpr (roots _ x.property i))⟩
  have inj : Function.Injective inject := by
    intro x y e
    exact Subtype.ext (funext fun i => congrArg Subtype.val (congrFun e i))
  have k := Fintype.card_le_of_injective inject inj
  rw [Fintype.card_pi] at k
  exact (show T.card≤_ by simpa using k).trans (prod_le_prod (fun i _ => Nat.zero_le _)
    (fun i _ => by simpa using (Multiset.toFinset_card_le _).trans (Polynomial.card_roots' (P i))))

/-- A single map after a fixed projection. A dependent projection has empty
fibers off its annihilator. Independent coordinates satisfy elimination equations
whose leading coefficients exclude precisely the bad specializations needed here. -/
theorem projected_target {K : Type*} [Field K] {m d : ℕ} (dim : m≤d)
    (f : Fin d→MvPolynomial (Fin m) K) :
    ∃ H : MvPolynomial (Fin d) K, H≠0 ∧ ∃ M : ℕ,
      ∀ {L : Type} [Field L] [Algebra K L] (t : Fin d→L),
        MvPolynomial.aeval t H≠0 → ∀ T : Finset (Fin m→L),
        (∀ x∈T,∀ i,MvPolynomial.aeval x (f i)=t i) → T.card≤M := by
  by_cases indep : AlgebraicIndependent K f
  · choose P non relations using coordinate_equations dim f indep
    let H := ∏ i,(P i).leadingCoeff
    refine ⟨H,prod_ne_zero_iff.mpr (fun i _ => Polynomial.leadingCoeff_ne_zero.mpr (non i)),∏ i,(P i).natDegree,?_⟩
    intro L _ _ t good T hT
    let ev : MvPolynomial (Fin d) K →+* L := (MvPolynomial.aeval t).toRingHom
    let polys := fun i => (P i).map ev
    have coeff (i) : ev (P i).leadingCoeff≠0 := by
      dsimp only [H] at good
      rw [map_prod,prod_ne_zero_iff] at good
      exact good i (mem_univ _)
    have nz (i) : polys i≠0 := by
      intro h
      apply coeff i
      have he := congrArg (fun p : Polynomial L => p.coeff (P i).natDegree) h
      change ((P i).map ev).coeff (P i).natDegree=(0 : Polynomial L).coeff _ at he
      rw [Polynomial.coeff_map,Polynomial.coeff_zero] at he
      exact he
    apply (bounded_parameter_fiber T polys nz ?_).trans (prod_le_prod (fun _ _ => Nat.zero_le _) (fun _ _ => Polynomial.natDegree_map_le))
    intro x hx i
    have dest : (MvPolynomial.aeval x).toRingHom.comp (MvPolynomial.aeval f).toRingHom=ev := by
      change ((MvPolynomial.aeval x).comp (MvPolynomial.aeval f)).toRingHom=_
      rw [MvPolynomial.comp_aeval]
      congr 2
      exact funext (hT x hx)
    have root := congrArg ((MvPolynomial.aeval x).toRingHom : MvPolynomial (Fin m) K→+*L) (relations i)
    rw [map_zero,Polynomial.hom_eval₂,dest] at root
    simpa [polys,Polynomial.eval₂_eq_eval_map] using root
  · rw [algebraicIndependent_iff] at indep
    push_neg at indep
    obtain ⟨H,rel,nz⟩ := indep
    refine ⟨H,nz,0,?_⟩
    intro L _ _ t good T hT
    have empty : T=∅ := eq_empty_iff_forall_notMem.mpr (by
      intro x hx
      have rr := congrArg (MvPolynomial.aeval x) rel
      rw [map_zero] at rr
      apply good
      rw [MvPolynomial.comp_aeval_apply] at rr
      rw [show (fun i => MvPolynomial.aeval x (f i))=t from funext (hT x hx)] at rr
      exact rr)
    simp [empty]

end SplitRigidity.UROP.Balanced
