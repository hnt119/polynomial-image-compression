import SplitRigidity.LocalCriterion
import SplitRigidity.Image
import Mathlib.Data.Finset.Max

open scoped BigOperators

namespace SplitRigidity
open LocalCriterion


variable {X T : Type*} [Fintype X] [Fintype T]

/-- Mean absolute deviation about the mean, for a finite probability law. -/
def meanDeviation (μ : Law X) (f : X → ℝ) := mean μ (fun x => |f x - mean μ f|)

private theorem avg_mono (μ : Law X) {f g : X → ℝ} (hp : ∀ x, f x ≤ g x) :
    mean μ f ≤ mean μ g := Finset.sum_le_sum fun x _ => mul_le_mul_of_nonneg_left (hp x) (μ.nonneg _)

private theorem avg_const (μ : Law X) (c : ℝ) : mean μ (fun _ => c) = c := by
  simp [mean, ← Finset.sum_mul, μ.total]

private theorem avg_add_scale (μ : Law X) (f g : X → ℝ) (a : ℝ) :
    mean μ (fun x => f x + a * g x) = mean μ f + a * mean μ g := by
  simp only [mean, mul_add, Finset.sum_add_distrib, Finset.mul_sum]
  congr 1
  exact Finset.sum_congr rfl fun x _ => mul_left_comm ..

private theorem deviation_add_scale (μ : Law X) (f g : X → ℝ) {a : ℝ} (ha : 0 ≤ a) :
    meanDeviation μ (fun x => f x + a * g x) ≤ meanDeviation μ f + a * meanDeviation μ g := by
  unfold meanDeviation
  rw [avg_add_scale μ f g a]
  calc
    _ ≤ mean μ (fun x => |f x-mean μ f| + a*|g x-mean μ g|) := by
      apply avg_mono
      intro x
      calc
        |f x + a * g x - (mean μ f + a * mean μ g)| = |(f x - mean μ f) + a * (g x - mean μ g)| := by ring_nf
        _ ≤ |f x - mean μ f| + |a * (g x - mean μ g)| := abs_add_le ..
        _ = _ := by rw [abs_mul, abs_of_nonneg ha]
    _ = _ := avg_add_scale μ _ _ a

private theorem deviation_flag (μ : Law X) (S : Set X) :
    meanDeviation μ (flag S) = 2 * mass μ S * (1 - mass μ S) := by
  classical
  let p := mass μ S
  have hp0 : 0 ≤ p := mass_nonneg _ _
  have hp1 : p ≤ 1 := mass_le_one _ _
  have point (x : X) : |flag S x - p| = p + (1 - 2*p)*flag S x := by
    by_cases hx : x ∈ S
    · simp [flag, hx, abs_of_nonneg (sub_nonneg.mpr hp1)]; ring
    · simp [flag, hx, abs_of_nonneg hp0]
  unfold meanDeviation
  rw [mean_flag]
  change mean μ (fun x => |flag S x-p|) = _
  simp_rw [point]
  rw [avg_add_scale, avg_const, mean_flag]
  dsimp [p]; ring

/-- The scalar form of the set inequality, avoiding division by the coefficient. -/
def SetDeficitBound (r : X → T → Prop) (μ : Law X) (ν : Law T) (C : ℝ) : Prop :=
  ∀ S : Set X, 2*mass μ S*(1-mass μ S) ≤ C*(mass ν (fwd r S)-mass μ S)

private noncomputable def posSet (f : X → ℝ) : Finset X := by
  classical
  exact Finset.univ.filter (fun x => 0 < f x)

private theorem mem_posSet (f : X → ℝ) (x : X) : x ∈ posSet f ↔ 0 < f x := by
  classical
  simp [posSet]

/-- Finite layer-cake inequality. The output weight may be any nonnegative
majorant on the relation, including the actual fiber maximum. Each induction
step removes the smallest strictly positive real value of f from its support. -/
theorem coarea_majorant {r : X → T → Prop} {μ : Law X} {ν : Law T} {C : ℝ}
    (hC : 0 ≤ C) (hset : SetDeficitBound r μ ν C) (f : X → ℝ) (h : T → ℝ)
    (hf : ∀ x, 0 ≤ f x) (hh : ∀ t, 0 ≤ h t) (hedge : ∀ x t, r x t → f x ≤ h t) :
    meanDeviation μ f ≤ C*(mean ν h-mean μ f) := by
  classical
  suffices aux : ∀ (n : ℕ) (f : X → ℝ) (h : T → ℝ), (posSet f).card ≤ n →
      (∀ x, 0 ≤ f x) → (∀ t, 0 ≤ h t) → (∀ x t, r x t → f x ≤ h t) →
      meanDeviation μ f ≤ C*(mean ν h-mean μ f) from aux _ f h le_rfl hf hh hedge
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro f h hcard hf hh hedge
    by_cases hnon : (posSet f).Nonempty
    · obtain ⟨x0, hx0, hmin⟩ := (posSet f).exists_min_image f hnon
      let S : Set X := {x | 0 < f x}
      let a := f x0
      have ha : 0 < a := (mem_posSet f x0).mp hx0
      let g (x : X) := f x - a * flag S x
      let k (t : T) := h t - a * flag (fwd r S) t
      have low (x : X) (hx : x ∈ S) : a ≤ f x := hmin x ((mem_posSet f x).mpr hx)
      have hg (x : X) : 0 ≤ g x := by
        by_cases hx : x ∈ S
        · simpa [g, flag, hx] using sub_nonneg.mpr (low x hx)
        · simpa [g, flag, hx] using hf x
      have hk (t : T) : 0 ≤ k t := by
        by_cases ht : t ∈ fwd r S
        · obtain ⟨x, hx, hxt⟩ := ht
          have reach : t ∈ fwd r S := ⟨x,hx,hxt⟩
          simpa [k, flag, reach] using sub_nonneg.mpr ((low x hx).trans (hedge x t hxt))
        · simpa [k, flag, ht] using hh t
      have hsmall (x : X) (t : T) (hxt : r x t) : g x ≤ k t := by
        by_cases hx : x ∈ S
        · have ht : t ∈ fwd r S := ⟨x,hx,hxt⟩
          simpa [g,k,flag,hx,ht] using sub_le_sub_right (hedge x t hxt) a
        · have fx : f x = 0 := le_antisymm (le_of_not_gt hx) (hf x)
          simpa [g,flag,hx,fx] using hk t
      have hsub : posSet g ⊂ posSet f := by
        apply Finset.ssubset_iff_subset_ne.mpr
        refine ⟨?_, ?_⟩
        · intro x hx
          apply (mem_posSet f x).mpr
          have hx' := (mem_posSet g x).mp hx
          by_contra! hz
          have hn : x ∉ S := not_lt.mpr hz
          simp [g,flag,hn,not_lt.mpr hz] at hx'
        · intro heq
          have hin : x0 ∈ posSet g := heq.symm ▸ hx0
          have hgs := (mem_posSet g x0).mp hin
          have hx : x0 ∈ S := ha
          simp [g,flag,hx,a] at hgs
      have hnext := ih (posSet g).card ((Finset.card_lt_card hsub).trans_le hcard)
        g k le_rfl hg hk hsmall
      have hfdec : f = fun x => g x + a * flag S x := funext fun x => by simp [g]
      have hhdec : h = fun t => k t + a * flag (fwd r S) t := funext fun t => by simp [k]
      have mfin : mean μ f = mean μ g + a * mass μ S := by
        calc
          _ = mean μ (fun x => g x + a * flag S x) := congrArg _ hfdec
          _ = _ := by rw [avg_add_scale,mean_flag]
      have mfout : mean ν h = mean ν k + a * mass ν (fwd r S) := by
        calc
          _ = mean ν (fun t => k t + a * flag (fwd r S) t) := congrArg _ hhdec
          _ = _ := by rw [avg_add_scale,mean_flag]
      calc
        meanDeviation μ f = meanDeviation μ (fun x => g x + a * flag S x) := congrArg _ hfdec
        _ ≤ meanDeviation μ g + a * meanDeviation μ (flag S) := deviation_add_scale μ g (flag S) ha.le
        _ ≤ C*(mean ν k-mean μ g) + a*(C*(mass ν (fwd r S)-mass μ S)) := by
          rw [deviation_flag]
          exact add_le_add hnext (mul_le_mul_of_nonneg_left (hset S) ha.le)
        _ = C*(mean ν h-mean μ f) := by rw [mfin,mfout]; ring
    · have hfzero : f = fun _ => 0 := funext fun x => le_antisymm
        (le_of_not_gt fun hpos => hnon ⟨x, (mem_posSet f x).mpr hpos⟩) (hf x)
      subst f
      simp only [meanDeviation, avg_const, sub_zero, sub_self, abs_zero]
      exact mul_nonneg hC (Finset.sum_nonneg fun t _ => mul_nonneg (ν.nonneg _) (hh t))

/-- Necessity comes from the indicator of a set and of its forward neighborhood. -/
theorem coarea_iff_majorants {r : X → T → Prop} {μ : Law X} {ν : Law T} {C : ℝ}
    (hC : 0 ≤ C) : SetDeficitBound r μ ν C ↔
      ∀ f h, (∀ x, 0 ≤ f x) → (∀ t, 0 ≤ h t) → (∀ x t, r x t → f x ≤ h t) →
        meanDeviation μ f ≤ C*(mean ν h-mean μ f) := by
  classical
  constructor
  · exact coarea_majorant hC
  · intro hall S
    have hi := hall (flag S) (flag (fwd r S))
      (fun x => by by_cases hx : x ∈ S <;> simp [flag,hx])
      (fun t => by by_cases ht : t ∈ fwd r S <;> simp [flag,ht]) (fun x t hxt => by
        by_cases hx : x ∈ S
        · have ht : t ∈ fwd r S := ⟨x,hx,hxt⟩
          simp [flag,hx,ht]
        · by_cases ht : t ∈ fwd r S <;> simp [flag,hx,ht])
    simpa [deviation_flag,mean_flag] using hi

/-- The largest nonnegative input weight in an output column; empty maximum zero. -/
noncomputable def rowMax (r : X → T → Prop) (f : X → ℝ) (t : T) : ℝ := by
  classical
  exact (((Finset.univ.filter (fun x => r x t)).sup (fun x => Real.toNNReal (f x)) : NNReal) : ℝ)

theorem coarea_rowMax {r : X → T → Prop} {μ : Law X} {ν : Law T} {C : ℝ}
    (hC : 0 ≤ C) (hset : SetDeficitBound r μ ν C) (f : X → ℝ) (hf : ∀ x, 0 ≤ f x) :
    meanDeviation μ f ≤ C*(mean ν (rowMax r f)-mean μ f) := by
  classical
  apply coarea_majorant hC hset f (rowMax r f) hf (fun _ => NNReal.coe_nonneg _)
  intro x t hxt
  have hm : x ∈ Finset.univ.filter (fun i => r i t) := by simp [hxt]
  exact (Real.le_coe_toNNReal _).trans
    (NNReal.coe_le_coe.mpr (Finset.le_sup (f := fun i => Real.toNNReal (f i)) hm))

/-- Real-valued size of a subset of a finite ambient type. -/
noncomputable def setSize (I : Set X) : ℝ := by
  classical
  exact (I.toFinset.card : ℝ)

theorem setSize_pos {I : Set X} (hI : I.Nonempty) : 0 < setSize I := by
  classical
  unfold setSize
  exact_mod_cast Finset.card_pos.mpr (Set.toFinset_nonempty.mpr hI)

theorem uniformOn_of_mem {I : Set X} {x : X} (hx : x ∈ I) : uniformOn I x = (setSize I)⁻¹ := by
  classical
  simp [uniformOn,setSize,hx]

theorem uniformOn_of_notMem {I : Set X} {x : X} (hx : x ∉ I) : uniformOn I x = 0 := by
  classical
  simp [uniformOn,hx]

/-- The uniform law on a nonempty subset, extended by zero to the ambient type. -/
noncomputable def uniformLawOn (I : Set X) (hI : I.Nonempty) : Law X where
  weight := uniformOn I
  nonneg x := by
    by_cases hx : x ∈ I
    · rw [uniformOn_of_mem hx]; exact inv_nonneg.mpr (setSize_pos hI).le
    · rw [uniformOn_of_notMem hx]
  total := by
    classical
    unfold uniformOn
    rw [← Finset.sum_filter]
    have hf : Finset.univ.filter (fun x => x ∈ I) = I.toFinset := by ext; simp
    rw [hf, Finset.sum_const, nsmul_eq_mul]
    exact mul_inv_cancel₀ (setSize_pos hI).ne'

/-- A first input in I can reach t using a second input in I. -/
def idealRows {R : Type*} (F : R → R → R) (I : Set R) (x t : R) : Prop :=
  x ∈ I ∧ ∃ y ∈ I, F x y = t

/-- Supported-law specialization of Proposition 15, with the paper's actual
`l1`, `uniformOn` and `deficit`. The exact cardinality normalization is an
explicit hypothesis. Mass outside the proposed output set can only improve
this upper bound. -/
theorem supported_l1_le_deficit {R : Type*} [Fintype R] (F : R → R → R)
    (I L : Set R) (hi : I.Nonempty) (hl : L.Nonempty)
    (hcard : setSize I ^ 2 = (Fintype.card R : ℝ) * setSize L)
    {C : ℝ} (hC : 0 ≤ C)
    (hset : SetDeficitBound (idealRows F I) (uniformLawOn I hi) (uniformLawOn L hl) C)
    (α : Law R) (hsupp : ∀ x, x ∉ I → α.weight x = 0) :
    l1 α.weight (uniformOn I) ≤ C * deficit F α.weight (uniformOn I) := by
  classical
  let N := setSize I
  let U := uniformLawOn I hi
  let V := uniformLawOn L hl
  let f (x : R) := N * α.weight x
  let h (t : R) := N ^ 2 * fiberMax F α.weight (uniformOn I) t
  have hN : 0 < N := setSize_pos hi
  have hL : 0 < setSize L := setSize_pos hl
  have hav : mean U f = 1 := by
    change (∑ x, uniformOn I x * (N * α.weight x)) = 1
    rw [← α.total]
    apply Finset.sum_congr rfl
    intro x _
    by_cases hx : x ∈ I
    · rw [uniformOn_of_mem hx]
      change N⁻¹ * (N * α.weight x) = α.weight x
      simp [hN.ne']
    · simp [uniformOn_of_notMem hx,hsupp x hx]
  have hdev : meanDeviation U f = l1 α.weight (uniformOn I) := by
    unfold meanDeviation
    rw [hav]
    apply Finset.sum_congr rfl
    intro x _
    change uniformOn I x * |N * α.weight x - 1| = |α.weight x - uniformOn I x|
    by_cases hx : x ∈ I
    · rw [uniformOn_of_mem hx]
      change N⁻¹ * |N * α.weight x - 1| = |α.weight x - N⁻¹|
      calc
        _ = |N⁻¹ * (N * α.weight x - 1)| := by rw [abs_mul, abs_of_pos (inv_pos.mpr hN)]
        _ = _ := by congr 1; field_simp
    · simp [uniformOn_of_notMem hx,hsupp x hx]
  have hmax (t : R) : 0 ≤ fiberMax F α.weight (uniformOn I) t := NNReal.coe_nonneg _
  have hed (x t : R) (he : idealRows F I x t) : f x ≤ h t := by
    obtain ⟨_, y, hy, hxy⟩ := he
    have hsel := selected_le_fiberMax F α.weight (uniformOn I) x y
    rw [hxy,uniformOn_of_mem hy] at hsel
    calc
      f x = N ^ 2 * (α.weight x * N⁻¹) := by dsimp [f]; field_simp
      _ ≤ h t := mul_le_mul_of_nonneg_left hsel (sq_nonneg _)
  have hscale : (setSize L)⁻¹ * N ^ 2 = Fintype.card R := by
    change (setSize L)⁻¹ * setSize I ^ 2 = _
    rw [hcard]; field_simp
  have hout : mean V h ≤ phi F α.weight (uniformOn I) := by
    unfold mean phi
    rw [Finset.mul_sum]
    apply Finset.sum_le_sum
    intro t _
    change uniformOn L t * (N ^ 2 * fiberMax F α.weight (uniformOn I) t) ≤ _
    by_cases ht : t ∈ L
    · rw [uniformOn_of_mem ht, ← mul_assoc, hscale]
    · rw [uniformOn_of_notMem ht,zero_mul]
      exact mul_nonneg (Nat.cast_nonneg _) (hmax t)
  have bound := coarea_majorant hC hset f h
    (fun x => mul_nonneg hN.le (α.nonneg x)) (fun t => mul_nonneg (sq_nonneg _) (hmax t)) hed
  change meanDeviation U f ≤ C*(mean V h-mean U f) at bound
  rw [hdev,hav] at bound
  exact bound.trans (mul_le_mul_of_nonneg_left (sub_le_sub_right hout 1) hC)

/-- The coefficient two for arbitrary supported laws from forward set expansion. -/
theorem supported_l1_le_two_deficit {R : Type*} [Fintype R] (F : R → R → R)
    (I L : Set R) (hi : I.Nonempty) (hl : L.Nonempty)
    (hcard : setSize I ^ 2 = (Fintype.card R : ℝ) * setSize L)
    (hset : FwdBound (idealRows F I) (uniformLawOn I hi) (uniformLawOn L hl))
    (α : Law R) (hsupp : ∀ x, x ∉ I → α.weight x = 0) :
    l1 α.weight (uniformOn I) ≤ 2 * deficit F α.weight (uniformOn I) := by
  apply supported_l1_le_deficit F I L hi hl hcard (by norm_num) _ α hsupp
  intro S
  nlinarith only [hset S]

omit [Fintype T] in

private theorem rowMax_le_majorant {r : X → T → Prop} {f : X → ℝ} {h : T → ℝ}
    (hh : ∀ t, 0 ≤ h t) (he : ∀ x t, r x t → f x ≤ h t) (t : T) : rowMax r f t ≤ h t := by
  classical
  calc
    rowMax r f t ≤ (Real.toNNReal (h t) : ℝ) := NNReal.coe_le_coe.mpr
      (Finset.sup_le fun x hmem => Real.toNNReal_mono (he x t (Finset.mem_filter.mp hmem).2))
    _ = _ := Real.coe_toNNReal _ (hh t)

/-- Exact set-to-weight criterion with the true maximum, restricted to probability
densities relative to the reference law. This normalization is lost on a null set,
whose numerator vanishes separately. -/
theorem coarea_iff_densities {r : X → T → Prop} {μ : Law X} {ν : Law T} {C : ℝ}
    (hC : 0 ≤ C) : SetDeficitBound r μ ν C ↔
      ∀ f, (∀ x, 0 ≤ f x) → mean μ f = 1 → meanDeviation μ f ≤ C*(mean ν (rowMax r f)-1) := by
  classical
  constructor
  · intro hsets f hf hmass
    simpa only [hmass] using coarea_rowMax hC hsets f hf
  · intro hall S
    let p := mass μ S
    let v := mass ν (fwd r S)
    have hp : 0 ≤ p := mass_nonneg _ _
    have hv : 0 ≤ v := mass_nonneg _ _
    change 2*p*(1-p) ≤ C*(v-p)
    obtain hzero | hpos := hp.eq_or_lt
    · rw [← hzero]; simpa using mul_nonneg hC hv
    let f (x : X) := 0 + p⁻¹ * flag S x
    let h (t : T) := 0 + p⁻¹ * flag (fwd r S) t
    have mf : mean μ f = 1 := by
      change mean μ (fun x => 0+p⁻¹ * flag S x) = 1
      rw [avg_add_scale,avg_const,mean_flag,zero_add]
      exact inv_mul_cancel₀ hpos.ne'
    have mh : mean ν h = p⁻¹*v := by
      change mean ν (fun t => 0+p⁻¹ * flag (fwd r S) t) = _
      rw [avg_add_scale,avg_const,mean_flag,zero_add]
    have nh (t : T) : 0 ≤ h t := by
      by_cases ht : t ∈ fwd r S <;> simp [h,flag,ht,hpos.le]
    have nf (x : X) : 0 ≤ f x := by
      by_cases hx : x ∈ S <;> simp [f,flag,hx,hpos.le]
    have edge (x : X) (t : T) (hxt : r x t) : f x ≤ h t := by
      by_cases hx : x ∈ S
      · have ht : t ∈ fwd r S := ⟨x,hx,hxt⟩
        simp [f,h,flag,hx,ht]
      · simpa [f,flag,hx] using nh t
    have lower : meanDeviation μ f = p⁻¹ * (2*p*(1-p)) := by
      have point (x : X) : |f x - 1| = 0 + p⁻¹ * |flag S x - mean μ (flag S)| := by
        rw [mean_flag, zero_add]
        calc
          _ = |p⁻¹ * (flag S x - p)| := by congr 1; dsimp [f]; rw [mul_sub,inv_mul_cancel₀ hpos.ne',zero_add]
          _ = _ := by rw [abs_mul,abs_of_pos (inv_pos.mpr hpos)]
      unfold meanDeviation
      rw [mf]
      simp_rw [point]
      rw [avg_add_scale,avg_const,zero_add]
      change p⁻¹ * meanDeviation μ (flag S) = _
      rw [deviation_flag]
    have ub := (hall f nf mf).trans (mul_le_mul_of_nonneg_left
      (sub_le_sub_right (avg_mono ν (rowMax_le_majorant nh edge)) 1) hC)
    rw [lower,mh] at ub
    field_simp [hpos.ne'] at ub
    nlinarith only [ub]

/-- The maximum of indicator ratios. The zero numerator at trivial cuts
contributes zero, using Lean's convention for division by zero. -/
noncomputable def bestSetCoefficient (r : X → T → Prop) (μ : Law X) (ν : Law T) : ℝ := by
  classical
  exact Finset.univ.sup' Finset.univ_nonempty (fun S : Set X =>
    (2*mass μ S*(1-mass μ S))/(mass ν (fwd r S)-mass μ S))

/-- In the nondegenerate case the largest indicator ratio is the least valid
coefficient. Strict expansion is only needed on cuts of mass strictly between
zero and one. The empty/full cases contribute zero. -/
theorem bestSetCoefficient_le_iff {r : X → T → Prop} {μ : Law X} {ν : Law T} {C : ℝ}
    (hC : 0 ≤ C) (base : ∀ S, mass μ S ≤ mass ν (fwd r S))
    (strict : ∀ S, 0 < mass μ S → mass μ S < 1 → mass μ S < mass ν (fwd r S)) :
    bestSetCoefficient r μ ν ≤ C ↔ SetDeficitBound r μ ν C := by
  classical
  unfold bestSetCoefficient
  rw [Finset.sup'_le_iff]
  constructor
  · intro ub S
    have hv := base S
    obtain ze | pos := hv.eq_or_lt
    · have hp0 := mass_nonneg μ S
      have hp1 := mass_le_one μ S
      have hp : mass μ S = 0 ∨ mass μ S = 1 := by
        by_contra! hh
        exact (strict S (lt_of_le_of_ne hp0 (Ne.symm hh.1)) (lt_of_le_of_ne hp1 hh.2)).ne ze
      rcases hp with h | h <;> rw [← ze,h] <;> simp
    · exact (div_le_iff₀ (sub_pos.mpr pos)).mp (ub S (Finset.mem_univ S))
  · intro hs S _
    obtain ze | pos := (base S).eq_or_lt
    · rw [← ze,sub_self,div_zero]; exact hC
    · exact (div_le_iff₀ (sub_pos.mpr pos)).mpr (hs S)

end SplitRigidity
