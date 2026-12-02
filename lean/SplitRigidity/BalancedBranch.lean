import SplitRigidity.BalancedParameters
import SplitRigidity.BalancedSlotMinor
import SplitRigidity.BalancedSpecialization
import SplitRigidity.BalancedRescale

open Finset Complex MvPolynomial
open scoped BigOperators Polynomial Classical ComplexConjugate
noncomputable section
namespace SplitRigidity.UROP.Balanced

abbrev BranchPair := Rank.Label × Rank.Label
def normalizeLabel (l : Rank.Label) := Rank.label l.1 l.2

/-- On each good source branch choose four of the seven coefficients. These four
coordinates suffice even when a target branch has smaller dimension. -/
theorem branch_bound (s : BranchPair) (hs : Rank.admissible (normalizeLabel s.1) (normalizeLabel s.2)) :
    ∃ D M j₀ : ℕ,∀ j≥j₀, ∃ Q : MvPolynomial (Fin 4) ℂ,Q≠0 ∧ Q.totalDegree≤D ∧
      ∀ b c : ℂ, MvPolynomial.eval ![b,conj b,c,conj c] Q≠0 →
      ∀ x : Fin 4→Seven.composite j,(∀ i,(x i:ℂ)=sourceParams b c i) →
      ∀ U : BranchPair→Finset (Fin 4→Seven.composite j),
       (∀ tag,∀ y∈U tag,∀ r:Fin 7,
         MvPolynomial.eval y (Rank.slots (Rank.towerEval j) (normalizeLabel tag.1) (normalizeLabel tag.2) r)=
         MvPolynomial.eval x (Rank.slots (Rank.towerEval j) (normalizeLabel s.1) (normalizeLabel s.2) r)) →
        (∑ i,(U i).card)≤M := by
  classical
  let idhom := RingHom.id ℤ[X]
  obtain ⟨pick,indep⟩ := Rank.projected_slots_independent idhom Function.injective_id hs
  let f (tag : BranchPair) (i : Fin 4) :=
    Rank.slots idhom (normalizeLabel tag.1) (normalizeLabel tag.2) (pick i)
  obtain ⟨H,e,en,M,D,work⟩ := finite_family_specialization (fun _:BranchPair=>4) 4 (fun _=>le_rfl) f {s}
    (by intro t ht; obtain rfl := mem_singleton.mp ht;exact indep)
  obtain ⟨j₀,he⟩ := Rank.eventually_nonvanishing e en
  refine ⟨D,M,j₀,?_⟩
  intro j hj
  let K := Seven.composite j
  let σ := Rank.towerEval j
  have heq : (σ e:ℂ)=e.eval₂ (Int.castRingHom ℂ) (phase j) := by
    change algebraMap K ℂ (e.eval₂ (Int.castRingHom _) _)=_
    rw [Polynomial.hom_eval₂];rfl
  have keep : σ e≠0 := fun eqn => he j hj (heq.symm.trans (by rw [eqn];rfl))
  obtain ⟨source,target⟩ := work σ keep
  let P := MvPolynomial.map σ (aeval (f s) H)
  have props := source s (mem_singleton_self _)
  let ι : K→+*ℂ := K.val.toRingHom
  let P' := MvPolynomial.map ι P
  have pn : P'≠0 := fun hz => props.1 (MvPolynomial.map_injective ι Subtype.val_injective (hz.trans (map_zero _).symm))
  let scale : Fin 4→ℂ := ![firstScalar,secondScalar,firstScalar,secondScalar]
  have sp : ∀ i,scale i≠0 := by intro i;fin_cases i <;> first | exact const_nonzero.1 | exact const_nonzero.2
  obtain ⟨Q,qn,qd,qe⟩ := rescale_exception scale sp P' pn
  refine ⟨Q,qn,qd.trans ((show P'.totalDegree≤P.totalDegree from Finset.sup_mono (MvPolynomial.support_map_subset _ _)).trans props.2),?_⟩
  intro b c good x hx U hU
  let t (i : Fin 4) := MvPolynomial.eval₂ σ x (f s i)
  have eqt (tag : BranchPair) (y : Fin 4→K) (i : Fin 4) :
      MvPolynomial.eval₂ σ y (f tag i)=MvPolynomial.eval y (Rank.slots σ (normalizeLabel tag.1) (normalizeLabel tag.2) (pick i)) := by
    rw [MvPolynomial.eval₂_eq_eval_map,Rank.slots_map]
    rfl
  apply target t _ U (fun tag y hy i => (eqt tag y i).trans ((hU tag y hy (pick i)).trans (eqt s x i).symm))
  intro zero
  apply good
  rw [qe]
  have arg : (fun i=>scale i*(![b,conj b,c,conj c]:Fin 4→ℂ) i) = ι ∘ x := by
    funext i
    change _ = (x i:ℂ)
    rw [hx i]
    fin_cases i <;> rfl
  rw [arg,show MvPolynomial.eval (ι ∘ x) P'=ι (MvPolynomial.eval x P) from by
    rw [MvPolynomial.eval₂_comp];exact MvPolynomial.eval_map _ _ _]
  suffices MvPolynomial.eval x P=0 by rw [this,map_zero]
  change MvPolynomial.eval x (MvPolynomial.map σ (aeval (f s) H))=0
  rw [MvPolynomial.eval_map]
  change MvPolynomial.eval₂Hom σ x (aeval (f s) H)=0
  rw [MvPolynomial.map_aeval]
  have heval : (MvPolynomial.eval₂Hom σ x).comp (algebraMap ℤ[X] (MvPolynomial (Fin 4) ℤ[X]))=σ :=
    RingHom.ext (fun a => by simp)
  rw [heval]
  exact zero

end SplitRigidity.UROP.Balanced
