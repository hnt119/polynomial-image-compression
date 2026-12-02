import SplitRigidity.SingularEnvelope
import SplitRigidity.SingularBudget

/-! Lemma 8, including the two-digit reduction, its cost and the ideal comparison. -/
open Finset IsLocalRing
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity
variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
variable (π : O) (hπ : Irreducible π) (n : ℕ)
  [Fintype (DVRQuot O (1+(1+n)))] [Fintype (DVRQuot O n)]
  [IsLocalRing (DVRQuot O (1+(1+n)))] [Fintype (ResidueField (DVRQuot O (1+(1+n))))]
/-- Reduction of a coefficient by two quotient levels. -/
abbrev centralReduction (O : Type*) [CommRing O] [IsDomain O] [IsDiscreteValuationRing O] (n : ℕ) :=
  Ideal.Quotient.factorPow (maximalIdeal O) (show n≤1+(1+n) by omega)

variable (a b c : DVRQuot O (1+(1+n)))
  (ha : residue _ a≠0) (hc : residue _ c≠0)
  (disc : (residue _ b)^2-4*residue _ a*residue _ c≠0)
  (hq : 19≤residueOrder O) (sz : Fintype.card (ResidueField (DVRQuot O (1+(1+n))))=residueOrder O)
  (smaller : ImageInequality (quadratic (centralReduction O n a) (centralReduction O n b) (centralReduction O n c)))
  (α β : Law (DVRQuot O (1+(1+n)))) (hA : 7/8≤residueMass α.weight 0) (hB : 7/8≤residueMass β.weight 0)
  (small : deficit (quadratic a b c) α.weight β.weight ≤ 1/(4*(residueOrder O:ℝ)^2))

include π hπ ha hc disc hq sz smaller hA hB small

/-- The lower laws are exactly the normalized central fiber maxima. -/
theorem singular_envelopes :
    let f := centralEnvelope π hπ n α
    let g := centralEnvelope π hπ n β
    ∃ (pf : 0<∑ u,f u) (pg : 0<∑ u,g u),
      let P := normalizedWeights f (fun _ => NNReal.coe_nonneg _) pf
      let Q := normalizedWeights g (fun _ => NNReal.coe_nonneg _) pg
      let e' := deficit (quadratic (centralReduction O n a) (centralReduction O n b) (centralReduction O n c)) P.weight Q.weight
      let e := deficit (quadratic a b c) α.weight β.weight
      0≤e' ∧ e'≤e ∧ l1 α.weight (centralLift π hπ n P.weight) +
        l1 β.weight (centralLift π hπ n Q.weight) ≤ 8*(e-e') := by
  dsimp only
  let f := centralEnvelope π hπ n α
  let g := centralEnvelope π hπ n β
  let q : ℝ := residueOrder O
  let s := q*∑ u,f u
  let t := q*∑ u,g u
  let A := residueMass α.weight 0
  let B := residueMass β.weight 0
  have qr : 19≤q := by dsimp [q]; exact_mod_cast hq
  have qpos : 0<q := by linarith
  have hs : A≤s := centralEnvelope_mass π hπ n α
  have ht : B≤t := centralEnvelope_mass π hπ n β
  have pf : 0<∑ u,f u := pos_of_mul_pos_right (show 0<s by change 7/8≤A at hA; linarith) qpos.le
  have pg : 0<∑ u,g u := pos_of_mul_pos_right (show 0<t by change 7/8≤B at hB; linarith) qpos.le
  refine ⟨pf,pg,?_⟩
  let P := normalizedWeights f (fun _ => NNReal.coe_nonneg _) pf
  let Q := normalizedWeights g (fun _ => NNReal.coe_nonneg _) pg
  let F := quadratic a b c
  let G := quadratic (centralReduction O n a) (centralReduction O n b) (centralReduction O n c)
  let e' := deficit G P.weight Q.weight
  let e := deficit F α.weight β.weight
  have pos : 0≤e' := by
    have L := smaller P.weight Q.weight P.nonneg Q.nonneg
    rw [P.total,Q.total,one_mul] at L
    exact sub_nonneg.mpr L
  have center : s*t*(1+e')≤residueCapacity F α.weight β.weight 0 := by
    have scale := normalized_phi_le G f g (fun _ => NNReal.coe_nonneg _) (fun _ => NNReal.coe_nonneg _) pf pg
    have ccap := central_capacity π hπ n a b c α.weight β.weight α.nonneg β.nonneg
    calc
      _ = q^2*((∑ u,f u)*(∑ u,g u)*phi G P.weight Q.weight) := by dsimp only [s,t,e',deficit]; ring
      _ ≤ q^2*phi G f g := mul_le_mul_of_nonneg_left scale (sq_nonneg _)
      _ ≤ _ := ccap
  have axis := singular_axis_capacity a b c ha hc disc α β
  dsimp only at axis
  rw [sz] at axis
  have budget : s*t*(1+e')+q/4*(B*(1-A)+A*(1-B)) ≤ 1+e := by
    apply (add_le_add center axis).trans
    change residueCapacity F α.weight β.weight 0 + (∑ t∈univ.erase 0,residueCapacity F α.weight β.weight t) ≤ _
    rw [add_comm, sum_erase_add _ _ (mem_univ _),sum_residueCapacity]
    change phi F _ _≤1+(phi F _ _-1)
    linarith
  have one (γ : Law (DVRQuot O (1+(1+n)))) : residueMass γ.weight 0≤1 := by
    rw [←mass_centralIdeal n γ]; exact mass_le_one _ _
  obtain ⟨drop,cost⟩ := singular_budget qr hA hB (one α) (one β) hs ht small pos budget
  have natpos : 0<residueOrder O := by omega
  exact ⟨pos,drop,(add_le_add (centralEnvelope_cost π hπ n natpos α pf)
    (centralEnvelope_cost π hπ n natpos β pg)).trans cost⟩

/-- After one descent, every admissible lower ideal lifts at the same comparison cost. -/
theorem singular_descent :
    ∃ P Q : Law (DVRQuot O n),
      let e' := deficit (quadratic (centralReduction O n a) (centralReduction O n b) (centralReduction O n c)) P.weight Q.weight
      let e := deficit (quadratic a b c) α.weight β.weight
      0≤e' ∧ e'≤e ∧ ∀ j, 2*j≤n →
        l1 α.weight (uniformOn (dvrIdeal O (1+(1+n)) (j+1) : Set (DVRQuot O (1+(1+n))))) +
        l1 β.weight (uniformOn (dvrIdeal O (1+(1+n)) (j+1) : Set (DVRQuot O (1+(1+n))))) ≤ 8*(e-e') +
        (l1 P.weight (uniformOn (dvrIdeal O n j : Set (DVRQuot O n)))+l1 Q.weight (uniformOn (dvrIdeal O n j : Set (DVRQuot O n)))) := by
  obtain ⟨pf,pg,lo,drop,cost⟩ := singular_envelopes π hπ n a b c ha hc disc hq sz smaller α β hA hB small
  let P := normalizedWeights (centralEnvelope π hπ n α) (fun _ => NNReal.coe_nonneg _) pf
  let Q := normalizedWeights (centralEnvelope π hπ n β) (fun _ => NNReal.coe_nonneg _) pg
  refine ⟨P,Q,lo,drop,?_⟩
  dsimp only
  intro j hj
  let I := uniformOn (dvrIdeal O n j : Set (DVRQuot O n))
  let T := centralLift π hπ n
  have triangle (γ : Law (DVRQuot O (1+(1+n)))) (P' : Law (DVRQuot O n)) :
      l1 γ.weight (T I) ≤ l1 γ.weight (T P'.weight)+l1 P'.weight I := by
    rw [←centralLift_l1 π hπ n (by omega : 0<residueOrder O) P'.weight I]
    exact l1_triangle ..
  rw [←centralLift_uniformOn π hπ n j (by omega)]
  have pair := add_le_add (triangle α P) (triangle β Q)
  change l1 α.weight (T P.weight)+l1 β.weight (T Q.weight)≤_ at cost
  change l1 α.weight (T I)+l1 β.weight (T I)≤_ + (l1 P.weight I+l1 Q.weight I)
  linarith only [pair,cost]

end SplitRigidity
