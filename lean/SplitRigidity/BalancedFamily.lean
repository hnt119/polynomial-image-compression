import SplitRigidity.BalancedElimination
open Finset MvPolynomial
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.Balanced

/-- One exceptional output polynomial controls a finite family. Points of
a fiber are tagged by their parameter map, so repeated parameterizations
only increase the count on the right. -/
theorem projected_family {K : Type*} [Field K] {ι : Type*} [Fintype ι]
    (d : ℕ) (m : ι→ℕ) (dim : ∀ i,m i≤d)
    (f : (i : ι)→ Fin d→MvPolynomial (Fin (m i)) K) :
    ∃ H : MvPolynomial (Fin d) K, H≠0 ∧ ∃ M : ℕ,
      (∀ j,AlgebraicIndependent K (f j) → MvPolynomial.aeval (f j) H≠0) ∧
      ∀ {L : Type} [Field L] [Algebra K L] (t : Fin d→L), MvPolynomial.aeval t H≠0 →
        ∀ U : (i:ι)→Finset (Fin (m i)→L),
          (∀ i,∀ x∈U i,∀ j,MvPolynomial.aeval x (f i j)=t j) → (∑ i,(U i).card)≤M := by
  classical
  choose H hn M bounds using fun i => projected_target (dim i) (f i)
  have prodnz : (∏ i,H i)≠0 := prod_ne_zero_iff.mpr fun i _ => hn i
  refine ⟨∏ i,H i,prodnz,∑ i,M i,?_,?_⟩
  · exact fun _ h e => prodnz (h.eq_zero_of_aeval_eq_zero _ e)
  · intro L _ _ t good U all
    rw [map_prod,prod_ne_zero_iff] at good
    exact sum_le_sum fun i hi => bounds i t (good i hi) (U i) (all i)

/-- Specializing a polynomial identity over the coefficient ring preserves
the finite fiber bound if the requisite leading coefficients survive.
This works for a map on the polynomial coefficient ring itself; specializing
a rational function field at an algebraic parameter would be invalid. -/
theorem specialize_coordinate_relations {A L : Type*} [CommRing A] [Field L] {m d : ℕ}
    (σ : A→+*L) (f : Fin d→MvPolynomial (Fin m) A)
    (P : Fin m→Polynomial (MvPolynomial (Fin d) A))
    (idn : ∀ i,(P i).eval₂ (MvPolynomial.aeval f).toRingHom (MvPolynomial.X i)=0)
    (t : Fin d→L) (keep : ∀ i,MvPolynomial.eval₂ σ t (P i).leadingCoeff≠0)
    (T : Finset (Fin m→L))
    (points : ∀ x∈T,∀ i,MvPolynomial.eval₂ σ x (f i)=t i) :
    T.card≤∏ i,(P i).natDegree := by
  let e := MvPolynomial.eval₂Hom σ t
  let B := fun i => (P i).map e
  have nz (i) : B i≠0 := by
    intro z
    apply keep i
    have eq := congrArg (fun q : Polynomial L => q.coeff (P i).natDegree) z
    change ((P i).map e).coeff _=(0 : Polynomial L).coeff _ at eq
    rw [Polynomial.coeff_map,Polynomial.coeff_zero] at eq
    exact eq
  apply (bounded_parameter_fiber T B nz ?_).trans (prod_le_prod (fun _ _ => Nat.zero_le _) (fun _ _ => Polynomial.natDegree_map_le))
  intro x hx i
  let u := MvPolynomial.eval₂Hom σ x
  have comp : u.comp (MvPolynomial.aeval f).toRingHom=e := by
    apply MvPolynomial.ringHom_ext
    · intro c
      simp [u,e]
    · intro j
      simpa [u,e] using points x hx j
  have eq := congrArg u (idn i)
  rw [map_zero,Polynomial.hom_eval₂,comp] at eq
  simpa only [B,u,MvPolynomial.eval₂Hom_X',Polynomial.eval₂_eq_eval_map] using eq

end SplitRigidity.UROP.Balanced
