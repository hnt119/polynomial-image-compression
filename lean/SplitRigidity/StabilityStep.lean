import SplitRigidity.ProductStability
import SplitRigidity.LocalStability
import SplitRigidity.IdealEdges

open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity

/-- Proposition 10. The exact constant is charged once for the two-factor
split; the inner laws may vary with every outer row. -/
theorem factor_stability_step {O Z : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
    (f : Factor O) [Fintype (DVRQuot O f.depth)] [Fintype Z] [Nonempty Z]
    (g : Z→Z→Z) (lower : ImageInequality g) (ideals : Set (Set Z))
    (hasIdeal : ∃ J∈ideals,J.Nonempty) (C : ℝ) (C0 : 0≤C)
    (inner : ∀ p r : Law Z, jointDistance ideals p.weight r.weight ≤ C*deficit g p.weight r.weight)
    (α β : Law ((DVRQuot O f.depth)×Z)) :
    let F := fun (p q : (DVRQuot O f.depth)×Z) => (quadratic f.a f.b f.c p.1 q.1,g p.2 q.2)
    let CX := 16*(residueOrder O:ℝ)^2
    ∃ j,2*j≤f.depth ∧ ∃ J ∈ ideals,
      let IJ := (dvrIdeal O f.depth j : Set _) ×ˢ J
      l1 α.weight (uniformOn IJ)+l1 β.weight (uniformOn IJ) ≤
        (17*CX+8*C+4*CX*C)*deficit F α.weight β.weight := by
  classical
  dsimp only
  let fx := quadratic f.a f.b f.c
  let F := fun (p q : (DVRQuot O f.depth)×Z) => (fx p.1 q.1,g p.2 q.2)
  let E := deficit F α.weight β.weight
  let CX := 16*(residueOrder O:ℝ)^2
  have cx0 : 0≤CX := by dsimp [CX];positivity
  let a := rowMarginal α
  let b := rowMarginal β
  obtain ⟨j,hj,h⟩ := factor_stability_witness f a b
  let I : Set (DVRQuot O f.depth) := dvrIdeal O f.depth j
  let η := l1 a.weight (uniformOn I)+l1 b.weight (uniformOn I)
  have outer : deficit fx a.weight b.weight ≤ E := sub_le_sub_right (outer_phi_le fx g lower α β) _
  have eta : η ≤ CX*E := h.trans (mul_le_mul_of_nonneg_left outer cx0)
  obtain ⟨G,d,row,col,density,cap⟩ := factor_regular_edges f j hj
  obtain ⟨J,mem,bound⟩ := align_product fx g α β I ⟨0,Ideal.zero_mem _⟩ ideals hasIdeal C C0 inner G d row col density cap
  refine ⟨j,hj,J,mem,bound.trans ?_⟩
  change η+8*(C*E+(C/2+2)*η) ≤ (17*CX+8*C+4*CX*C)*E
  nlinarith only [eta,mul_le_mul_of_nonneg_left eta C0]

end SplitRigidity
