import SplitRigidity.UROPLattice
import Mathlib.Tactic

open scoped Classical ENNReal NNReal BigOperators Pointwise
open MeasureTheory Finset NumberField NumberField.InfinitePlace NumberField.mixedEmbedding
noncomputable section
namespace SplitRigidity.UROP
variable {K : Type*} [Field K] [NumberField K]

private def ballAtPlaces (K : Type*) [Field K] [NumberField K] (B : ℝ≥0) := convexBodyLT K (fun _ => B)

private theorem ball_meas (B : ℝ≥0) : MeasurableSet (ballAtPlaces K B) :=
  (MeasurableSet.pi (Set.to_countable _) (fun _ _ => Metric.isOpen_ball.measurableSet)).prod
    (MeasurableSet.pi (Set.to_countable _) (fun _ _ => Metric.isOpen_ball.measurableSet))

private theorem mem_ballAtPlaces (B : ℝ≥0) (z : mixedSpace K) :
    z∈ballAtPlaces K B ↔ ∀ w : InfinitePlace K, normAtPlace w z<B := by
  constructor
  · intro hz w
    rcases isReal_or_isComplex w with hr|hc
    · rw [normAtPlace_apply_of_isReal hr];exact mem_ball_zero_iff.mp (hz.1 ⟨w,hr⟩ (Set.mem_univ _))
    · rw [normAtPlace_apply_of_isComplex hc];exact mem_ball_zero_iff.mp (hz.2 ⟨w,hc⟩ (Set.mem_univ _))
  · intro hz
    exact ⟨fun w _ => mem_ball_zero_iff.mpr ((normAtPlace_apply_of_isReal w.property z) ▸ hz w.val),
      fun w _ => mem_ball_zero_iff.mpr ((normAtPlace_apply_of_isComplex w.property z) ▸ hz w.val)⟩

private theorem ball_volume (B : ℝ≥0) :
    (volume (ballAtPlaces K B)).toReal = (convexBodyLTFactor K : ℝ)*(B:ℝ)^Module.finrank ℚ K := by
  rw [ballAtPlaces,convexBodyLT_volume,Finset.prod_pow_eq_pow_sum, sum_mult_eq]
  simp [ENNReal.toReal_mul,ENNReal.toReal_pow]

private theorem ball_finite (B : ℝ≥0) : volume (ballAtPlaces K B) ≠ ⊤ := by
  rw [ballAtPlaces,convexBodyLT_volume]
  finiteness

omit [NumberField K] in
private theorem norm_sub (w : InfinitePlace K) (x y : mixedSpace K) :
    normAtPlace w (x-y) ≤ normAtPlace w x + normAtPlace w y := by
  simpa only [sub_eq_add_neg,normAtPlace_neg] using normAtPlace_add_le w x (-y)

/-- Exact translated half-window estimate before imposing a signature or root-discriminant bound. -/
theorem mixed_box_lower (K : Type*) [Field K] [NumberField K] (X : ℝ≥0) :
    (convexBodyLTFactor K:ℝ)*((X:ℝ)/2)^Module.finrank ℚ K ≤
    ((inputBox K X).card:ℝ)*(2:ℝ)⁻¹^nrComplexPlaces K*Real.sqrt |(discr K:ℝ)| := by
  classical
  let B := inputBox K X
  let L := mixedEmbedding.integerLattice K
  let m (a : 𝓞 K) : L := ⟨mixedEmbedding K (a:K),⟨a,rfl⟩⟩
  have hm : Function.Injective m := fun a b h => Subtype.ext ((mixedEmbedding K).injective (congrArg Subtype.val h))
  letI : MeasurableVAdd L (mixedSpace K) :=
    { measurable_const_vadd := fun _ => measurable_const.add measurable_id
      measurable_vadd_const := fun _ => measurable_subtype_coe.add measurable_const }
  letI : VAddInvariantMeasure L (mixedSpace K) volume :=
    ⟨fun g _ hs => (measurePreserving_add_left volume g.val).measure_preimage hs.nullMeasurableSet⟩
  have estimate := lattice_average (fundamentalDomain_integerLattice K) (ball_meas (K:=K) (X/2)) (B.image m)
  have diff (g h : L) (u : mixedSpace K)
      (hg : g+ᵥu∈ballAtPlaces K (X/2)) (hh : h+ᵥu∈ballAtPlaces K (X/2)) : g-h∈B.image m := by
    obtain ⟨a,ha⟩ := (g-h).property
    have eq : m a=g-h := Subtype.ext ha
    refine mem_image.mpr ⟨a,mem_inputBox.mpr (fun w => ?_),eq⟩
    have bound := norm_sub w (g.val+u) (h.val+u)
    have gc := (mem_ballAtPlaces _ _).mp hg w
    have hc := (mem_ballAtPlaces _ _).mp hh w
    change normAtPlace w (g.val+u) < ((X/2:ℝ≥0):ℝ) at gc
    change normAtPlace w (h.val+u) < ((X/2:ℝ≥0):ℝ) at hc
    have coord : mixedEmbedding K (a:K)=g.val-h.val := congrArg Subtype.val eq
    rw [show g.val+u-(h.val+u)=g.val-h.val by abel,←coord,normAtPlace_apply] at bound
    push_cast at gc hc
    linarith
  specialize estimate diff
  rw [card_image_of_injective _ hm,volume_fundamentalDomain_latticeBasis] at estimate
  have realbound := ENNReal.toReal_mono (by finiteness) estimate
  rw [ball_volume] at realbound
  simpa [ENNReal.toReal_mul,ENNReal.toReal_pow,ENNReal.toReal_inv,mul_assoc] using realbound

/-- Packing disjoint translates of the mixed half-unit ball. -/
theorem mixed_box_upper (K : Type*) [Field K] [NumberField K] (X : ℝ≥0) :
    ((inputBox K X).card:ℝ) ≤ (2*(X:ℝ)+1)^Module.finrank ℚ K := by
  classical
  let B := inputBox K X
  let V := ballAtPlaces K (1/2)
  let emb (a : 𝓞 K) := mixedEmbedding K (a:K)
  let A (a : 𝓞 K) : Set (mixedSpace K) := (fun z => z-emb a) ⁻¹' V
  have vols (a) : volume (A a)=volume V := by
    simp [A,sub_eq_add_neg]
  have meas (a) : MeasurableSet (A a) := (ball_meas (K:=K) (1/2)).preimage (measurable_id.sub_const _)
  have disj : (B:Set (𝓞 K)).PairwiseDisjoint A := by
    intro a _ b _ h
    apply Set.disjoint_left.mpr
    intro z ha hb
    have ne : a-b≠0 := sub_ne_zero.mpr h
    have near (w : InfinitePlace K) : w ((a-b:𝓞 K):K)<1 := by
      have wa := (mem_ballAtPlaces (1/2) _).mp ha w
      have wb := (mem_ballAtPlaces (1/2) _).mp hb w
      have bound := norm_sub w (z-emb b) (z-emb a)
      rw [show z-emb b-(z-emb a)=emb a-emb b by abel] at bound
      change normAtPlace w (mixedEmbedding K (a:K)-mixedEmbedding K (b:K)) ≤ _ at bound
      rw [←map_sub,normAtPlace_apply] at bound
      push_cast at wa wb ⊢
      linarith
    let w : InfinitePlace K := Classical.choice inferInstance
    exact (not_lt_of_ge (one_le_of_lt_one (w:=w) ne (fun v _ => near v))) (near w)
  have sub : (⋃ a∈B,A a) ⊆ ballAtPlaces K (X+1/2) := by
    intro z hz
    obtain ⟨a,ha,hz⟩ := Set.mem_iUnion₂.mp hz
    apply (mem_ballAtPlaces _ _).mpr
    intro w
    have sv := (mem_ballAtPlaces (1/2) _).mp hz w
    have bv := mem_inputBox.mp ha w
    have plus := normAtPlace_add_le w (z-emb a) (emb a)
    rw [sub_add_cancel,show normAtPlace w (emb a)=w (a:K) from normAtPlace_apply ..] at plus
    push_cast at sv ⊢
    linarith
  have count := measure_mono (μ:=volume) sub
  rw [measure_biUnion_finset disj (fun a _ => meas a)] at count
  simp only [vols,sum_const,nsmul_eq_mul] at count
  have realbound := ENNReal.toReal_mono (ball_finite _) count
  rw [ENNReal.toReal_mul,ENNReal.toReal_natCast,show V=ballAtPlaces K (1/2) from rfl,ball_volume,ball_volume] at realbound
  have factor : 0<(convexBodyLTFactor K:ℝ) := by exact_mod_cast (pos_iff_ne_zero.mpr (convexBodyLTFactor_ne_zero (K:=K)))
  push_cast at realbound
  have hf : 0<(convexBodyLTFactor K:ℝ)*(1/2:ℝ)^Module.finrank ℚ K := by positivity
  apply (le_of_mul_le_mul_right ?_ hf)
  convert realbound using 1
  rw [mul_left_comm,←mul_pow]
  congr 2
  ring

/-- The report's (d,d)-signature bounds. Its root-discriminant input gives
H=D_*^(3/2), equivalently the displayed bound for the square root of the discriminant. -/
theorem mixed_signature_population (K : Type*) [Field K] [NumberField K] (d : ℕ)
    (realPlaces : nrRealPlaces K=d) (complexPlaces : nrComplexPlaces K=d) (X : ℝ≥0) {H : ℝ}
    (hH : 0<H) (disc : Real.sqrt |(discr K:ℝ)|≤H^d) :
    ((Real.pi/2)*(X:ℝ)^3/H)^d ≤ ((inputBox K X).card:ℝ) ∧
      ((inputBox K X).card:ℝ) ≤ (2*(X:ℝ)+1)^(3*d) := by
  have dim : Module.finrank ℚ K=3*d := by have hh := card_add_two_mul_card_eq_rank (K:=K);omega
  have lower := mixed_box_lower K X
  rw [dim,complexPlaces] at lower
  have factor : (convexBodyLTFactor K:ℝ)=(2:ℝ)^d*Real.pi^d := by
    simp [convexBodyLTFactor,realPlaces,complexPlaces]
  rw [factor] at lower
  have upper := mul_le_mul_of_nonneg_left disc (show 0≤((inputBox K X).card:ℝ)*(2:ℝ)⁻¹^d by positivity)
  have c := lower.trans upper
  constructor
  · rw [div_pow]
    apply (div_le_iff₀ (pow_pos hH _)).mpr
    have half : 0<(2:ℝ)⁻¹^d := by positivity
    apply le_of_mul_le_mul_right _ half
    convert c using 1
    · rw [←mul_pow,pow_mul,←mul_pow,←mul_pow]
      congr 1
      ring
    · ring
  · simpa [dim] using mixed_box_upper K X

end SplitRigidity.UROP
