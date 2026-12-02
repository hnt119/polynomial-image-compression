import SplitRigidity.BalancedSlotMaps
import SplitRigidity.UROPBalancedRankTower
import SplitRigidity.BalancedJacobian

open Finset Matrix Polynomial Complex
open scoped BigOperators ComplexConjugate Polynomial
noncomputable section
namespace SplitRigidity.UROP.Balanced.Rank

/-- Specializing the actual seven slots recovers the complete target quadratic
with the same multiplier τ⁴ for every source and target label. -/
theorem tower_slots_value (j : ℕ) (a b : Label) (x : Fin 4 → Seven.composite j) :
    let α := phase (j+1)
    let g := localMultiplier j a
    let h := localMultiplier j b
    let S := x 0 • g+x 1 • conj g
    let T := x 2 • h+x 3 • conj h
    (∑ r : Fin 7,MvPolynomial.eval x (slots (towerEval j) (label a.1 a.2) (label b.1 b.2) r) • α^r.val)=
      (phase j)^4*(S^2+S*T+T^2) := by
  have nz : phase (j+1)≠0 := Complex.exp_ne_zero _
  have h := slots_value (towerEval j) _ nz (towerEval_eq j) (label a.1 a.2) (label b.1 b.2) x
  dsimp only at h ⊢
  rw [generator_values _ nz] at h
  simp only [cons_val_zero,cons_val_one,cons_val_two,cons_val_three,conjugate_word] at h
  rwa [←Seven.phase_step j,←pow_mul] 

private theorem independent_slot_matrix {K E : Type*} [Field K] [Field E] [Algebra K E] [CharZero K]
    (f : ℤ[X] →+* K) (α : E) (nz : α≠0) (tower : α^7=algebraMap K E (f X)) (a b : Label)
    (rank : let v := generators α a b; LinearIndependent K ![2*(v 0)^2,2*v 0*v 1,v 0*v 2,v 0*v 3]) :
    LinearIndependent K ((differentialSlots a b).map f).col := by
  let lift := Fintype.linearCombination K (fun i : Fin 7 => α^i.val)
  let v := generators α a b
  let w : Fin 4 → E := ![2*(v 0)^2,2*v 0*v 1,v 0*v 2,v 0*v 3]
  have eq : lift ∘ ((differentialSlots a b).map f).col =
      (Algebra.lmul K E (α^28)) ∘ w := by
    funext j
    change (∑ r,f (differentialSlots a b r j) • α^r.val) = α^28 * w j
    simp only [differentialSlots,map_mul,MulAction.mul_smul,←Finset.smul_sum,slotProduct_value f α nz tower]
    fin_cases j <;> simp [w,v,Algebra.smul_def,map_ofNat] <;> ring
  apply LinearIndependent.of_comp lift
  rw [eq]
  exact rank.map' _ (LinearMap.ker_eq_bot.mpr (mul_right_injective₀ (pow_ne_zero 28 nz)))

/-- A possibly different selection of four ordinary output coordinates for
each good source. Its determinant is nonzero over the integral coefficient ring. -/
theorem source_minor {a b : Label} (ok : admissible a b) :
    ∃ pick : Fin 4 ↪ Fin 7,((differentialSlots a b).submatrix pick id).det≠0 := by
  obtain ⟨aa,ea⟩ := label_bijective.surjective a
  obtain ⟨bb,eb⟩ := label_bijective.surjective b
  change label aa.1 aa.2=a at ea
  change label bb.1 bb.2=b at eb
  obtain ⟨j,hj⟩ := tower_source_rank
  have hit := hj j le_rfl aa bb (by simpa only [ea,eb] using ok)
  let α := phase (j+1)
  have nz : α≠0 := Complex.exp_ne_zero _
  have rank : let v := generators α a b; LinearIndependent (Seven.composite j)
      ![2*(v 0)^2,2*v 0*v 1,v 0*v 2,v 0*v 3] := by
    dsimp only
    rw [←ea,←eb,generator_values _ nz]
    simp only [cons_val_zero,cons_val_one,cons_val_two,cons_val_three]
    change LinearIndependent (Seven.composite j) ![2*(localMultiplier j aa)^2,
      2*localMultiplier j aa*word (phase (j+1))⁻¹ aa,localMultiplier j aa*localMultiplier j bb,
      localMultiplier j aa*word (phase (j+1))⁻¹ bb]
    simpa only [conjugate_word] using hit
  obtain ⟨pick,det⟩ := four_rows _ (independent_slot_matrix (towerEval j) α nz (towerEval_eq j) a b rank)
  refine ⟨pick,fun h => det ?_⟩
  change ((towerEval j).mapMatrix ((differentialSlots a b).submatrix pick id)).det=0
  rw [←RingHom.map_det,h,map_zero]

/-- For an injective generic coefficient map the four selected slot
polynomials are algebraically independent. -/
theorem projected_slots_independent {K : Type*} [CommRing K] [IsDomain K] [CharZero K]
    (f : ℤ[X] →+* K) (inject : Function.Injective f) {a b : Label} (ok : admissible a b) :
    ∃ pick : Fin 4 ↪ Fin 7,AlgebraicIndependent K (fun i=>slots f a b (pick i)) := by
  obtain ⟨pick,hn⟩ := source_minor ok
  refine ⟨pick,independent_of_jacobian _ ?_⟩
  let J : Matrix (Fin 4) (Fin 4) (MvPolynomial (Fin 4) K) := fun i j =>
    MvPolynomial.pderiv j (slots f a b (pick i))
  let atBase := MvPolynomial.eval (![1,0,0,0]:Fin 4→K)
  have matrix_eq : atBase.mapMatrix J = f.mapMatrix ((differentialSlots a b).submatrix pick id) := by
    ext i j;exact eval_partial f a b (pick i) j
  have dn : J.det≠0 := by
    intro e
    have b0 : atBase J.det=0 := by rw [e,map_zero]
    rw [RingHom.map_det,matrix_eq,←RingHom.map_det] at b0
    exact hn (inject (b0.trans (map_zero f).symm))
  have li := Matrix.linearIndependent_rows_of_det_ne_zero dn
  intro u eq
  apply (Fintype.linearIndependent_iff.mp li) u
  funext j
  simpa [J,Finset.sum_apply,Pi.smul_apply,smul_eq_mul] using eq j

end SplitRigidity.UROP.Balanced.Rank
