import SplitRigidity.BalancedBranch
import SplitRigidity.BalancedEncoding
import SplitRigidity.BalancedAggregation

open Finset Complex MvPolynomial
open scoped BigOperators Classical ComplexConjugate
noncomputable section
namespace SplitRigidity.UROP.Balanced

private theorem exceptions_on_branch (l k : Rank.Label)
    (good : Rank.admissible (normalizeLabel l) (normalizeLabel k)) :
    ∃ D M j₀ : ℕ,∀ j≥j₀, ∃ P : MvPolynomial (Fin 4) ℂ,P≠0 ∧ P.totalDegree≤D ∧
      ∀ b∈rotated j,∀ c∈rotated j,MvPolynomial.eval ![b,conj b,c,conj c] P≠0 →
        ((blocks (j+1) ×ˢ blocks (j+1)).filter
          (fun p=>key p=key (localMultiplier j l*b,localMultiplier j k*c))).card≤M := by
  obtain ⟨D,M,j₀,work⟩ := branch_bound (l,k) good
  refine ⟨D,M,j₀+1,?_⟩
  intro j hj
  obtain ⟨P,pn,pd,fiber⟩ := work j (by omega)
  refine ⟨P,pn,pd,?_⟩
  intro b hb c hc hp
  obtain ⟨u,v,hu,hv⟩ := witness_params j b hb
  obtain ⟨w,z,hw,hz⟩ := witness_params j c hc
  let x : Fin 4→Seven.composite j := ![u,v,w,z]
  have lift : ∀ i,(x i:ℂ)=sourceParams b c i := by
    intro i;fin_cases i
    exacts [hu,hv,hw,hz]
  have coord (b : ℂ) (l : Rank.Label) (u v : Seven.composite j)
      (hu : (u:ℂ)=firstScalar*b) (hv : (v:ℂ)=secondScalar*conj b) :
      (scalar (localMultiplier j l*b):ℂ)=u • localMultiplier j l+v • conj (localMultiplier j l) := by
    change _=(u:ℂ)*_+(v:ℂ)*_
    rw [scalar_coordinates,hu,hv,map_mul];ring
  obtain ⟨U,card,all⟩ := target_fiber_encoding j (by omega) l k x
    (localMultiplier j l*b,localMultiplier j k*c) (coord b l u v hu hv) (coord c k w z hw hz)
  exact card.trans (fiber b c hp x lift U all)

/-- The number of branch pairs is fixed. Taking three finite maxima makes
the exceptional degrees, fiber bounds and depth threshold simultaneous. -/
theorem uniform_source_exceptions :
    ∃ D M j₀ : ℕ,∀ j≥j₀,SourceExceptions j D M := by
  classical
  let S : Finset BranchPair := univ.filter fun s => Rank.admissible (normalizeLabel s.1) (normalizeLabel s.2)
  choose D M n bound using fun s:S => exceptions_on_branch s.val.1 s.val.2 (mem_filter.mp s.property).2
  refine ⟨univ.sup D,univ.sup M,univ.sup n,?_⟩
  intro j hj l k h
  let s : S := ⟨(l,k),mem_filter.mpr ⟨mem_univ _,h⟩⟩
  obtain ⟨P,hp,hd,work⟩ := bound s j ((le_sup (f:=n) (mem_univ s)).trans hj)
  exact ⟨P,hp,hd.trans (le_sup (f:=D) (mem_univ s)),fun b hb c hc good =>
    (work b hb c hc good).trans (le_sup (f:=M) (mem_univ s))⟩

/-- For the specified cyclotomic family, a fixed positive fraction of the
input pairs survives in the actual quadratic image at every sufficiently
large depth. All targets in the three blocks are counted. -/
theorem balanced_family_obstruction :
    ∃ M r₀ : ℕ,1≤M ∧ ∀ r≥r₀,
      (32*(7^r)^4 ≤ ((rotated r ×ˢ rotated r).filter
        (fun p=>((blocks r ×ˢ blocks r).filter (fun z=>key z=key p)).card≤M)).card) ∧
      (32*(7^r)^4≤M*(image₂ Q (input r) (input r)).card) ∧
      ((input r).card^2≤18*M*(image₂ Q (input r) (input r)).card) := by
  obtain ⟨D,M,j₀,h⟩ := uniform_source_exceptions
  obtain ⟨r₀,work⟩ := eventual_image_of_exceptions D M j₀ h
  have pos := (work r₀ le_rfl).2.1
  have nz : M≠0 := by
    rintro rfl
    simp at pos
  exact ⟨M,r₀,Nat.one_le_iff_ne_zero.mpr nz,work⟩

end SplitRigidity.UROP.Balanced
