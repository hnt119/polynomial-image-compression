import SplitRigidity.IdealExpansion
import SplitRigidity.Assembly

namespace SplitRigidity

/-- Swapping the input laws and the arguments of the form gives the identical
finite fiber maximum, including when the fiber is empty. -/
theorem fiberMax_swap {R : Type*} [Fintype R] (F : R → R → R)
    (a b : R → ℝ) (t : R) : fiberMax (Function.swap F) a b t = fiberMax F b a t := by
  classical
  have le (G : R → R → R) (p q : R → ℝ) :
      fiberMax (Function.swap G) p q t ≤ fiberMax G q p t := by
    apply NNReal.coe_le_coe.mpr
    apply Finset.sup_le
    intro z hz
    rw [mul_comm (p z.1) (q z.2)]
    exact Finset.le_sup (f:=fun z : R × R => Real.toNNReal (q z.1*p z.2))
      (b:=(z.2,z.1)) (Finset.mem_filter.mpr ⟨Finset.mem_univ _,(Finset.mem_filter.mp hz).2⟩)
  exact le_antisymm (le F a b) (le (Function.swap F) b a)

theorem deficit_swap {R : Type*} [Fintype R] (F : R → R → R) (a b : R → ℝ) :
    deficit (Function.swap F) a b = deficit F b a := by simp only [deficit,phi,fiberMax_swap]

theorem jointDistance_comm {R : Type*} [Fintype R] (allowed : Set (Set R)) (a b : R → ℝ) :
    jointDistance allowed a b = jointDistance allowed b a := by simp only [jointDistance,add_comm]

/-- Swapping the quadratic coefficients preserves the hypotheses and the original
residual discriminant root. -/
def Factor.swap {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
    (f : Factor O) : Factor O :=
  {f with a := f.c, c := f.a, unitA := f.unitC, unitC := f.unitA
          split := by
            obtain ⟨d,hd,he⟩ := f.split
            exact ⟨d,hd,by rw [show 4*f.c*f.a=4*f.a*f.c by ring]; exact he⟩}

variable {r : ℕ} {O : Fin r → Type*} [∀ i, CommRing (O i)] [∀ i, IsDomain (O i)]
    [∀ i, IsDiscreteValuationRing (O i)] (F : ∀ i, Factor (O i))

/-- The precise manuscript target, in both input orders and for arbitrary
correlated subsets, follows from the one-factor positive-depth expansion. -/
theorem anchoredTarget_of_positive_depth (h : ∀ i, PositiveDepthExpansion (O i)) :
    AnchoredTarget F := by
  intro _ s hs
  let I := idealSet F s
  let L := idealSet F (fun i => 2*s i)
  have interior := interior_of_positive_depth F s hs h
  constructor
  · intro α
    obtain ⟨hd,hb⟩ := anchored_of_interior F s hs interior α
    let G (i : Fin r) := (F i).swap
    have hs' (i) : 2*s i ≤ (G i).depth := hs i
    have swapped : fullForm G = Function.swap (fullForm F) := by
      funext x y i
      dsimp only [G,Factor.swap,fullForm,Function.swap,quadratic]
      ring
    have rev := (anchored_of_interior G s hs' (interior_of_positive_depth G s hs' h) α).2
    change l1 α.weight (uniformOn I) ≤ min 2 (2*deficit (fullForm G) α.weight (uniformOn I)) at rev
    rw [swapped, deficit_swap] at rev
    refine ⟨hd,hb,?_,?_⟩
    · rw [jointDistance_comm,l1_comm (uniformOn I)]
      exact hd
    · rw [l1_comm (uniformOn I)]
      exact rev
  · exact (fwdBound_idealRows_iff_counts (fullForm F) I L
      (idealSet_nonempty F _) (idealSet_nonempty F _) (idealSet_image_subset F s)).mp interior

end SplitRigidity
