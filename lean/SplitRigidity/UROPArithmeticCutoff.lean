import SplitRigidity.UROPUnitCutoff
import SplitRigidity.UROPMixedBox

open Finset NumberField NumberField.InfinitePlace
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits

/-- For a nonzero algebraic integer the absolute norm supplies the product
lower bound. Each nonreal place contributes twice, as in Appendix C.2. -/
theorem integer_return_cutoff {K : Type*} [Field K] [NumberField K] {d : ℕ}
    (realPlaces : Fin d ≃ {w : InfinitePlace K // IsReal w})
    (complexPlaces : Fin d ≃ {w : InfinitePlace K // IsComplex w})
    (z : 𝓞 K) (hz : z≠0) {T : ℝ} (hT : 0<T) (p m t : Fin d→ℝ)
    (pp : ∀ i,0<p i) (mp : ∀ i,0<m i)
    (represents : ∀ i,(complexPlaces i).val (z:K)=p i*m i)
    (windows : ∀ i, (realPlaces i).val (z:K)≤3*T^2 ∧ p i≤2*T ∧ m i≤2*T ∧
      p i*Real.exp (t i)≤2*T ∧ m i*Real.exp (-t i)≤2*T) :
    ∑ i,|t i| ≤ d*cutoff T := by
  let rwgt (i : Fin d) := (realPlaces i).val (z:K)
  have pos (w : InfinitePlace K) : 0<w (z:K) := w.pos_iff.mpr ((Subalgebra.coe_eq_zero _).not.mpr hz)
  apply return_cutoff hT rwgt p m t (fun i => pos _) pp mp (fun i => (windows i).1)
    (fun i => (windows i).2.1) (fun i => (windows i).2.2.1)
    (fun i => (windows i).2.2.2.1) (fun i => (windows i).2.2.2.2)
  have norm : (1:ℝ) ≤ |Algebra.norm ℚ (z:K)| := by
    rw [←Algebra.coe_norm_int,←Int.cast_one,←Int.cast_abs,Rat.cast_intCast,Int.cast_le]
    exact Int.one_le_abs (Algebra.norm_ne_zero_iff.mpr hz)
  rw [←prod_eq_abs_norm,prod_eq_prod_mul_prod] at norm
  have re (w : {w : InfinitePlace K // IsReal w}) : mult w.val=1 := by simp [mult,w.property]
  have im (w : {w : InfinitePlace K // IsComplex w}) : mult w.val=2 := by simp [mult,not_isReal_iff_isComplex.mpr w.property]
  simp only [re,im,pow_one] at norm
  rw [←realPlaces.prod_comp,←complexPlaces.prod_comp] at norm
  simpa only [rwgt,represents,prod_pow] using norm

end SplitRigidity.UROP.UnitOrbits
