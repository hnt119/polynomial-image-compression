import SplitRigidity.UROP
import Mathlib.NumberTheory.NumberField.Discriminant.Basic

/-! The lower input count for UROP Theorem 1 (U04). -/
open scoped ENNReal NNReal BigOperators Pointwise
open MeasureTheory Finset

namespace SplitRigidity.UROP

/-- Averaging on a fundamental domain. If the lattice differences between
points of the same translate of a body lie in B, its volume is at most
the cardinality of B times the covolume. -/
theorem lattice_average {G E : Type*} [AddGroup G] [Countable G] [MeasurableSpace G]
    [MeasurableSpace E] [AddAction G E] [MeasurableVAdd G E] {μ : Measure E}
    [VAddInvariantMeasure G E μ] {F S : Set E}
    (fund : IsAddFundamentalDomain G F μ) (hS : MeasurableSet S) (B : Finset G)
    (diff : ∀ (g h : G) (x : E), g+ᵥx∈S → h+ᵥx∈S → g-h∈B) :
    μ S ≤ B.card * μ F := by
  classical
  let f := S.indicator (fun _ => (1:ℝ≥0∞))
  have hf : Measurable f := measurable_const.indicator hS
  have bound (x : E) : ∑' g : G, f (g+ᵥx) ≤ B.card := by
    rw [ENNReal.tsum_eq_iSup_sum]
    apply iSup_le
    intro T
    let U := T.filter fun g => g+ᵥx∈S
    have size : U.card ≤ B.card := by
      rcases U.eq_empty_or_nonempty with he | ⟨h,hh⟩
      · simp [he]
      · exact Finset.card_le_card_of_injOn (fun g => g-h)
          (fun g hg => diff g h x (mem_filter.mp hg).2 (mem_filter.mp hh).2)
          (fun _ _ _ _ eq => sub_left_inj.mp eq)
    have count : (∑ g ∈ T, f (g+ᵥx)) = U.card := by
      simp [f,Set.indicator,U,Finset.sum_boole]
    rw [count]
    exact_mod_cast size
  calc
    μ S = ∫⁻ x, f x ∂μ := by simp [f,lintegral_indicator hS]
    _ = ∑' g : G, ∫⁻ x in F, f (g+ᵥx) ∂μ := fund.lintegral_eq_tsum'' f
    _ = ∫⁻ x in F, ∑' g : G, f (g+ᵥx) ∂μ :=
      (lintegral_tsum (fun g => (hf.comp (measurable_const_vadd g)).aemeasurable)).symm
    _ ≤ ∫⁻ _x in F, (B.card:ℝ≥0∞) ∂μ := lintegral_mono bound
    _ = _ := setLIntegral_const ..

open NumberField NumberField.InfinitePlace

/-- The report's closed input box contains finitely many algebraic integers. -/
theorem inputBox_finite (K : Type*) [Field K] [NumberField K] (X : ℝ) :
    {x : 𝓞 K | ∀ w : InfinitePlace K, w (x:K) ≤ X}.Finite := by
  apply Set.Finite.of_injOn (f:=fun x : 𝓞 K => (x:K)) _ Subtype.val_injective.injOn
    (Embeddings.finite_of_norm_le K ℂ X)
  intro x hx
  exact ⟨x.property,fun φ => hx (InfinitePlace.mk φ)⟩

noncomputable def inputBox (K : Type*) [Field K] [NumberField K] (X : ℝ) : Finset (𝓞 K) :=
  (inputBox_finite K X).toFinset

@[simp] theorem mem_inputBox {K : Type*} [Field K] [NumberField K] {X : ℝ} {x : 𝓞 K} :
    x ∈ inputBox K X ↔ ∀ w : InfinitePlace K, w (x:K) ≤ X := Set.Finite.mem_toFinset _

open NumberField.mixedEmbedding

/-- The exact lower count in section 3.3, before introducing the root
discriminant. The numerator is the volume of a box of side X. -/
theorem inputBox_lower (K : Type*) [Field K] [NumberField K] [IsTotallyReal K] (X : ℝ≥0) :
    (X:ℝ)^(Module.finrank ℚ K) ≤
      ((inputBox K X).card:ℝ) * Real.sqrt |(discr K:ℝ)| := by
  classical
  let B := inputBox K X
  let L := mixedEmbedding.integerLattice K
  let m (a : 𝓞 K) : L := ⟨mixedEmbedding K (a:K),⟨a,rfl⟩⟩
  have hm : Function.Injective m := fun a b h => Subtype.ext
    ((mixedEmbedding K).injective (congrArg Subtype.val h))
  let V := convexBodyLT K (fun _ => X/2)
  have measurable : MeasurableSet V :=
    (MeasurableSet.pi (Set.to_countable _) (fun _ _ => Metric.isOpen_ball.measurableSet)).prod
      (MeasurableSet.pi (Set.to_countable _) (fun _ _ => Metric.isOpen_ball.measurableSet))
  letI : MeasurableVAdd L (mixedSpace K) :=
    { measurable_const_vadd := fun _ => measurable_const.add measurable_id
      measurable_vadd_const := fun _ => measurable_subtype_coe.add measurable_const }
  letI : VAddInvariantMeasure L (mixedSpace K) volume :=
    ⟨fun g _ hs => (measurePreserving_add_left volume g.val).measure_preimage hs.nullMeasurableSet⟩
  have count := lattice_average (fundamentalDomain_integerLattice K) measurable (B.image m)
  have diff (g h : L) (u : mixedSpace K) (hg : g+ᵥu∈V) (hh : h+ᵥu∈V) : g-h∈B.image m := by
    obtain ⟨a,ha⟩ := (g-h).property
    have eq : m a = g-h := Subtype.ext ha
    refine mem_image.mpr ⟨a,mem_inputBox.mpr (fun w => ?_),eq⟩
    let i : {w : InfinitePlace K // IsReal w} := ⟨w,IsTotallyReal.isReal w⟩
    have near {z : L} (hz : z+ᵥu∈V) : |z.val.1 i+u.1 i| < (X:ℝ)/2 := by
      have mem := hz.1 i (Set.mem_univ _)
      simpa only [Metric.mem_ball,dist_zero_right,Real.norm_eq_abs,NNReal.coe_div,
        NNReal.coe_ofNat] using mem
    have hg' := abs_lt.mp (near hg)
    have hh' := abs_lt.mp (near hh)
    rw [←norm_embedding_of_isReal (IsTotallyReal.isReal w),Real.norm_eq_abs]
    have hcoord : embedding_of_isReal (IsTotallyReal.isReal w) (a:K) = g.val.1 i-h.val.1 i :=
      congrArg (fun z : L => z.val.1 i) eq
    rw [hcoord,abs_le]
    constructor <;> linarith
  specialize count diff
  rw [card_image_of_injective _ hm] at count
  have size : Fintype.card (InfinitePlace K) = Module.finrank ℚ K := by
    rw [card_eq_nrRealPlaces_add_nrComplexPlaces,IsTotallyReal.nrComplexPlaces_eq_zero,
      add_zero,IsTotallyReal.finrank]
  have vol : volume V = (X:ℝ≥0∞)^Module.finrank ℚ K := by
    rw [show V = _ from rfl,convexBodyLT_volume]
    simp only [convexBodyLTFactor,IsTotallyReal.nrComplexPlaces_eq_zero,pow_zero,mul_one,
      ←IsTotallyReal.finrank,IsTotallyReal.mult_eq,pow_one,prod_const,card_univ,size,
      ENNReal.coe_pow,←mul_pow]
    congr 1
    norm_cast
    exact mul_div_cancel₀ _ (by norm_num : (2:ℝ≥0) ≠ 0)
  rw [vol,volume_fundamentalDomain_latticeBasis,IsTotallyReal.nrComplexPlaces_eq_zero,
    pow_zero,one_mul] at count
  have realbound := ENNReal.toReal_mono (show (B.card:ℝ≥0∞) *
      (NNReal.sqrt ‖discr K‖₊:ℝ≥0∞) ≠ ⊤ by finiteness) count
  simpa only [ENNReal.toReal_pow,ENNReal.coe_toReal,ENNReal.toReal_mul,ENNReal.toReal_natCast,
    Real.coe_sqrt,coe_nnnorm,Int.norm_eq_abs] using realbound

end SplitRigidity.UROP
