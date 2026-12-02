import SplitRigidity.UROPBalancedRank
import SplitRigidity.BalancedTower

open Finset Matrix Complex Polynomial IntermediateField
open scoped BigOperators Classical ComplexConjugate Polynomial
noncomputable section
namespace SplitRigidity.UROP.Balanced.Rank

def towerEval (j : ℕ) : ℤ[X] →+* Seven.composite j :=
  Polynomial.eval₂RingHom (Int.castRingHom _) ⟨phase j,(show Seven.base j≤Seven.composite j from le_sup_right)
    (mem_adjoin_simple_self ℚ (phase j))⟩

theorem towerEval_eq (j : ℕ) :
    (phase (j+1))^7=algebraMap (Seven.composite j) ℂ (towerEval j Polynomial.X) := by
  simp [towerEval,Seven.phase_step]

theorem conjugate_word (j : ℕ) (l : Label) :
    word (phase (j+1))⁻¹ l=conj (localMultiplier j l) := by
  rw [Complex.inv_eq_conj ((Seven.primitive (j+1)).norm'_eq_one (by positivity))]
  simp only [word,localMultiplier,map_mul,map_sub,map_ofNat,map_pow,map_zpow₀]

/-- A single polynomial controls the rank certificates for all selected types. -/
@[irreducible] def exceptional : ℤ[X] :=
  ∏ t ∈ (univ.filter (fun t : Label×Label => admissible t.1 t.2)),
    ((coeffs t.1 t.2)ᵀ*(coeffs t.1 t.2)).det

theorem exceptional_ne_zero : exceptional≠0 := by
  unfold exceptional
  exact prod_ne_zero_iff.mpr (fun _ ht => gram_polynomial_ne (mem_filter.mp ht).2)

/-- Every nonzero integer polynomial survives at all sufficiently high
primitive roots in this tower, since those roots are pairwise distinct. -/
theorem eventually_nonvanishing (P : ℤ[X]) (nz : P≠0) :
    ∃ j₀ : ℕ,∀ j≥j₀,P.eval₂ (Int.castRingHom ℂ) (phase j)≠0 := by
  let f := P.map (Int.castRingHom ℂ)
  have fpos : f≠0 := fun e => nz ((Polynomial.map_injective _ Int.cast_injective) (e.trans (Polynomial.map_zero _).symm))
  have inj : Function.Injective phase := by
    intro i j eq
    have h := congrArg orderOf eq
    rw [←(Seven.primitive i).eq_orderOf,←(Seven.primitive j).eq_orderOf] at h
    exact (Nat.pow_right_injective (by decide : 2≤7)) h
  obtain ⟨N,upper⟩ := (Set.Finite.preimage inj.injOn (finite_setOf_isRoot fpos)).bddAbove
  refine ⟨N+1,fun j late zero => ?_⟩
  have mem : j∈phase ⁻¹' {z : ℂ|f.IsRoot z} := by
    change f.eval (phase j)=0
    simpa only [eval₂_eq_eval_map] using zero
  have := upper mem
  omega

private theorem gram_nonzero_of_exceptional {K : Type*} [Field K] (f : ℤ[X] →+* K)
    {a b : Label} (ok : admissible a b) (nz : f exceptional ≠ 0) :
    f ((coeffs a b)ᵀ*(coeffs a b)).det ≠ 0 := by
  unfold exceptional at nz
  rw [map_prod,prod_ne_zero_iff] at nz
  exact nz (a,b) (mem_filter.mpr ⟨mem_univ _,ok⟩)

private theorem tower_eval_coe (j : ℕ) (P : ℤ[X]) :
    ((towerEval j P : Seven.composite j):ℂ) = P.eval₂ (Int.castRingHom ℂ) (phase j) := by
  change algebraMap (Seven.composite j) ℂ (P.eval₂ (Int.castRingHom _) _)=_
  rw [Polynomial.hom_eval₂]
  rfl

/-- At every sufficiently large actual cyclotomic level all 1,344 selected
types have rank four over the preceding composite field in the report. -/
theorem tower_source_rank :
    ∃ j₀ : ℕ, ∀ j≥j₀,∀ a b : Label,admissible (label a.1 a.2) (label b.1 b.2) →
      let g := localMultiplier j a
      let h := localMultiplier j b
      LinearIndependent (Seven.composite j) ![2*g^2,2*g*conj g,g*h,g*conj h] := by
  obtain ⟨j₀,hj₀⟩ := eventually_nonvanishing exceptional exceptional_ne_zero
  refine ⟨max 1 j₀,?_⟩
  intro j late a b ok
  have np : towerEval j exceptional≠0 := by
    intro e
    apply hj₀ j ((le_max_right ..).trans late)
    rw [←tower_eval_coe, e]
    rfl
  let α := phase (j+1)
  have nz : α≠0 := Complex.exp_ne_zero _
  have data := independent_generators_at (towerEval j) α nz (towerEval_eq j)
    (Seven.linearIndependent_composite j ((le_max_left ..).trans late))
    (gram_nonzero_of_exceptional (towerEval j) ok np)
  rw [generator_values α nz a b] at data
  change LinearIndependent (Seven.composite j) ![2*(localMultiplier j a)^2,2*localMultiplier j a*conj (localMultiplier j a),
    localMultiplier j a*localMultiplier j b,localMultiplier j a*conj (localMultiplier j b)]
  change LinearIndependent (Seven.composite j) ![localMultiplier j a,word (phase (j+1))⁻¹ a,localMultiplier j b,
    word (phase (j+1))⁻¹ b] at data
  rw [conjugate_word,conjugate_word] at data
  exact independent_jacobian ![localMultiplier j a,conj (localMultiplier j a),localMultiplier j b,conj (localMultiplier j b)] data

end SplitRigidity.UROP.Balanced.Rank
