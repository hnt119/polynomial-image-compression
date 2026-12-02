import SplitRigidity.Channel
import SplitRigidity.Conclusion
import SplitRigidity.Sharpness

namespace SplitRigidity

/-- Theorem 14, upper and arbitrary-set assertions, both orders of the inputs. -/
theorem theorem14 {r : ℕ} {O : Fin r → Type*} [∀ i, CommRing (O i)]
    [∀ i, IsDomain (O i)] [∀ i, IsDiscreteValuationRing (O i)] (F : ∀ i, Factor (O i)) :
    AnchoredTarget F := by
  apply anchoredTarget_of_positive_depth F
  intro i f inst
  exact factor_of_normalized f (Spectrum.factor_diff_invBound f)

end SplitRigidity
