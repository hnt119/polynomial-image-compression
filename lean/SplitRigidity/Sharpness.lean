import SplitRigidity.Coarea
import SplitRigidity.Target
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.FieldTheory.Finite.Basic

open scoped BigOperators

namespace SplitRigidity

variable {R : Type*} [Fintype R]

private theorem univ_size : setSize (Set.univ : Set R) = (Fintype.card R : ℝ) := by
  classical
  simp [setSize]

private theorem del_size (z : R) : setSize ({z}ᶜ : Set R) = (Fintype.card R : ℝ)-1 := by
  classical
  have hn : 0 < Fintype.card R := Fintype.card_pos_iff.mpr ⟨z⟩
  calc
    _ = ((Finset.univ.erase z).card : ℝ) := by
      unfold setSize
      apply congrArg (fun s : Finset R => (s.card : ℝ))
      ext; simp
    _ = _ := by rw [Finset.card_erase_of_mem (Finset.mem_univ z),Finset.card_univ,Nat.cast_sub (Nat.succ_le_of_lt hn)]; simp

/-- Exact distance and deficit for one puncture whenever every target can be
reached using a first input different from the puncture. -/
theorem punctured_exact (F : R → R → R) (z : R) [Nontrivial R]
    (hsur : ∀ t, ∃ x y, x ≠ z ∧ F x y = t) :
    l1 (uniformOn {z}ᶜ) (uniformOn Set.univ) = 2/(Fintype.card R : ℝ) ∧
    deficit F (uniformOn {z}ᶜ) (uniformOn Set.univ) = 1/((Fintype.card R : ℝ)-1) := by
  classical
  let N : ℝ := Fintype.card R
  have hN : 1 < N := by dsimp [N]; exact_mod_cast Fintype.one_lt_card_iff_nontrivial.mpr (inferInstance : Nontrivial R)
  have hN0 : 0 < N := by linarith
  have hM : 0 < N-1 := by linarith
  have hc : ({z}ᶜ : Set R).Nonempty := by obtain ⟨w,hw⟩ := exists_ne z; exact ⟨w, hw⟩
  have full (x : R) : uniformOn Set.univ x = N⁻¹ := (uniformOn_of_mem (Set.mem_univ x)).trans (congrArg Inv.inv univ_size)
  have punct (x : R) (hx : x ≠ z) : uniformOn {z}ᶜ x = (N-1)⁻¹ :=
    (uniformOn_of_mem (show x ∈ ({z}ᶜ : Set R) from hx)).trans (congrArg Inv.inv (del_size z))
  have empty : uniformOn {z}ᶜ z = 0 := uniformOn_of_notMem (show z ∉ ({z}ᶜ : Set R) by simp)
  have hcmp : N⁻¹ ≤ (N-1)⁻¹ := (inv_le_inv₀ hN0 hM).mpr (by linarith)
  constructor
  · have point (x : R) : |uniformOn {z}ᶜ x - uniformOn Set.univ x| =
        uniformOn {z}ᶜ x - uniformOn Set.univ x + (if x=z then 2/N else 0) := by
      rw [full]
      by_cases hx : x=z
      · subst x; simp [empty, abs_of_pos (inv_pos.mpr hN0),div_eq_mul_inv]; ring
      · simp [punct x hx,hx,abs_of_nonneg (sub_nonneg.mpr hcmp)]
    unfold l1
    simp_rw [point]
    have hm1 : (∑ x, uniformOn {z}ᶜ x) = 1 := (uniformLawOn {z}ᶜ hc).total
    have hm2 : (∑ x, uniformOn (Set.univ : Set R) x) = 1 := (uniformLawOn Set.univ Set.univ_nonempty).total
    rw [Finset.sum_add_distrib,Finset.sum_sub_distrib,hm1,hm2]
    simp [N]
  · let a := uniformOn ({z}ᶜ : Set R)
    let b := uniformOn (Set.univ : Set R)
    let m := (N-1)⁻¹*N⁻¹
    have hm : 0 ≤ m := mul_nonneg (inv_nonneg.mpr hM.le) (inv_nonneg.mpr hN0.le)
    have exactMax (t : R) : fiberMax F a b t = m := by
      apply le_antisymm
      · calc
          fiberMax F a b t ≤ (Real.toNNReal m : ℝ) := NNReal.coe_le_coe.mpr
            (Finset.sup_le fun p _ => Real.toNNReal_mono (show a p.1 * b p.2 ≤ m by
              by_cases hp : p.1 = z
              · simpa [a,b,hp,empty] using hm
              · exact le_of_eq (by rw [show a p.1 = (N-1)⁻¹ from punct _ hp, show b p.2 = N⁻¹ from full _])))
          _ = _ := Real.coe_toNNReal _ hm
      · obtain ⟨x,y,hx,hxy⟩ := hsur t
        have sel := selected_le_fiberMax F a b x y
        rw [hxy, show a x = (N-1)⁻¹ from punct x hx, show b y = N⁻¹ from full y] at sel
        exact sel
    change (Fintype.card R : ℝ) * (∑ t, fiberMax F a b t) - 1 = 1 / (N-1)
    simp_rw [exactMax]
    rw [Finset.sum_const,Finset.card_univ,nsmul_eq_mul]
    change N*(N*((N-1)⁻¹*N⁻¹))-1=1/(N-1)
    field_simp; ring

private theorem two_selectors {K A : Type*} [Field K] [CommRing A] [Nontrivial A]
    (j : K →+* A) (h2 : (2 : K) ≠ 0) {c : K} (hc : c ≠ 0) (hc2 : c^2 ≠ 1) (t : A) :
    ∃ x y : A, x ≠ 0 ∧ y^2 - x^2 = t := by
  let a := j ((2:K)⁻¹)
  have ha : 2*a=1 := by
    have h := congrArg j (mul_inv_cancel₀ h2)
    simpa only [map_mul,map_ofNat,map_one] using h
  have make (w z : A) (hw : z*w=1) (hne : t ≠ w^2) : ∃ x y : A, x ≠ 0 ∧ y^2-x^2=t := by
    refine ⟨(t*z-w)*a,(t*z+w)*a,?_,?_⟩
    · intro hx
      have recover : ((t*z-w)*a)*(2*w) = (2*a)*(t*(z*w)-w^2) := by ring
      rw [hx,hw,ha] at recover
      apply hne
      simpa using (sub_eq_zero.mp (by simpa using recover.symm) : t = w^2)
    · calc
        _ = (2*a)^2 * t * (z*w) := by ring
        _ = _ := by rw [ha,hw]; ring
  by_cases ht : t = 1
  · refine make (j c) (j c⁻¹) ?_ ?_
    · simpa only [map_mul,map_one] using congrArg j (inv_mul_cancel₀ hc)
    · intro h
      apply hc2
      apply j.injective
      simpa [map_pow,map_one,ht] using h.symm
  · apply make 1 1 (by simp) (by simpa using ht)

private theorem field_selectors {K : Type*} [Field K] [Fintype K]
    (hq : 19 ≤ Fintype.card K) (hodd : Fintype.card K % 2 = 1) :
    (2:K) ≠ 0 ∧ ∃ c : K, c ≠ 0 ∧ c^2 ≠ 1 := by
  classical
  have h2 : (2:K) ≠ 0 := Ring.two_ne_zero (fun hz => by
    have h := FiniteField.even_card_iff_char_two.mp hz
    omega)
  refine ⟨h2, ?_⟩
  by_contra! hn
  have cover : (Finset.univ : Finset K) ⊆ {0,1,-1} := by
    intro x _
    by_cases hz : x=0
    · simp [hz]
    have hsq : x^2 = (1:K)^2 := by simpa using hn x hz
    rcases sq_eq_sq_iff_eq_or_eq_neg.mp hsq with h | h <;> simp [h]
  have hle := (Finset.card_le_card cover).trans Finset.card_le_three
  rw [Finset.card_univ] at hle
  omega

/-- A concrete fixed-residue-field, variable-depth DVR family. -/
abbrev SeriesQuot (K : Type*) [Field K] (k : ℕ) := DVRQuot (PowerSeries K) k

/-- r copies of the same local quotient. -/
abbrev SeriesProduct (K : Type*) [Field K] (k r : ℕ) := Fin r → SeriesQuot K k

theorem series_residue_order (K : Type*) [Field K] : residueOrder (PowerSeries K) = Nat.card K :=
  Nat.card_congr PowerSeries.residueFieldOfPowerSeries.toEquiv

noncomputable local instance seriesQuotFintype (K : Type*) [Field K] [Fintype K] (k : ℕ) :
    Fintype (SeriesQuot K k) := by
  letI := finite_dvrQuot (O := PowerSeries K) (show 0 < residueOrder (PowerSeries K) by
    rw [series_residue_order,Nat.card_eq_fintype_card]; exact Fintype.card_pos) k
  exact Fintype.ofFinite _

theorem series_product_card (K : Type*) [Field K] [Fintype K] (k r : ℕ) :
    Fintype.card (SeriesProduct K k r) = (Fintype.card K ^ k)^r := by
  rw [← Nat.card_eq_fintype_card, Nat.card_fun, Nat.card_fin, dvrQuot_card,
    series_residue_order,Nat.card_eq_fintype_card]

/-- At every positive depth and factor count, each target has a punctured-row
witness for the split form y²−x². Constants in K embed into each quotient. -/
theorem series_puncture_surj (K : Type*) [Field K] [Fintype K]
    (hq : 19 ≤ Fintype.card K) (hodd : Fintype.card K % 2 = 1)
    {k r : ℕ} (hk : 0 < k) (hr : 0 < r) (t : SeriesProduct K k r) :
    ∃ x y : SeriesProduct K k r, x ≠ 0 ∧ y^2-x^2=t := by
  classical
  have hcard : Fintype.card (SeriesQuot K k) = Fintype.card K ^ k := by
    rw [← Nat.card_eq_fintype_card,dvrQuot_card,series_residue_order,Nat.card_eq_fintype_card]
  letI : Nontrivial (SeriesQuot K k) := Fintype.one_lt_card_iff_nontrivial.mp (by
    rw [hcard]; exact Nat.one_lt_pow hk.ne' (by omega))
  let j : K →+* SeriesQuot K k := (Ideal.Quotient.mk _).comp PowerSeries.C
  obtain ⟨h2,c,hc,hc2⟩ := field_selectors hq hodd
  choose x y hx hform using fun i => two_selectors j h2 hc hc2 (t i)
  refine ⟨x,y,?_,?_⟩
  · intro hz
    exact hx ⟨0,hr⟩ (congrFun hz ⟨0,hr⟩)
  · funext i; exact hform i

/-- The punctured pair at every positive depth, with the actual paper distance
and normalized weighted fiber-maximum deficit. -/
theorem series_punctured_exact (K : Type*) [Field K] [Fintype K]
    (hq : 19 ≤ Fintype.card K) (hodd : Fintype.card K % 2 = 1)
    {k r : ℕ} (hk : 0 < k) (hr : 0 < r) :
    let R := SeriesProduct K k r
    let n : ℝ := (Fintype.card K ^ k)^r
    l1 (uniformOn ({0}ᶜ : Set R)) (uniformOn Set.univ) = 2/n ∧
    deficit (fun x y : R => y^2-x^2) (uniformOn {0}ᶜ) (uniformOn Set.univ) = 1/(n-1) := by
  have hcard := series_product_card K k r
  letI : Nontrivial (SeriesProduct K k r) := Fintype.one_lt_card_iff_nontrivial.mp (by
    rw [hcard]; exact Nat.one_lt_pow hr.ne' (Nat.one_lt_pow hk.ne' (by omega)))
  have h := punctured_exact (fun x y : SeriesProduct K k r => y^2-x^2) 0
    (series_puncture_surj K hq hodd hk hr)
  simpa only [hcard,Nat.cast_pow] using h

/-- An actual failure of each coefficient C < 2, for every fixed finite field K
of covered odd order and fixed positive number of factors, at arbitrarily large
depths in the specified power-series DVR family. -/
theorem sharpness_fixed_field_factors (K : Type*) [Field K] [Fintype K]
    (hq : 19 ≤ Fintype.card K) (hodd : Fintype.card K % 2 = 1)
    {r : ℕ} (hr : 0 < r) {C : ℝ} (hC : C < 2) (k₀ : ℕ) :
    ∃ k > k₀, let R := SeriesProduct K k r
      C * deficit (fun x y : R => y^2-x^2) (uniformOn {0}ᶜ) (uniformOn Set.univ) <
      l1 (uniformOn ({0}ᶜ : Set R)) (uniformOn Set.univ) := by
  obtain ⟨m,hm⟩ := exists_nat_gt (2/(2-C))
  let k := m+k₀+1
  have hk : 0 < k := by dsimp [k]; omega
  refine ⟨k, by dsimp [k]; omega, ?_⟩
  dsimp only
  obtain ⟨hd,he⟩ := series_punctured_exact K hq hodd hk hr
  rw [hd,he]
  let n : ℝ := ((Fintype.card K : ℝ)^k)^r
  have hnNat : m < (Fintype.card K^k)^r := calc
    m < k := by dsimp [k]; omega
    _ < Fintype.card K^k := Nat.lt_pow_self (by omega)
    _ ≤ (Fintype.card K^k)^r := Nat.le_pow hr
  have wnNat : 1 < (Fintype.card K^k)^r := Nat.one_lt_pow hr.ne' (Nat.one_lt_pow hk.ne' (by omega))
  have hnm : (m : ℝ) < n := by dsimp [n]; exact_mod_cast hnNat
  have hnn : 1 < n := by dsimp [n]; exact_mod_cast wnNat
  have hgap := (div_lt_iff₀ (show 0 < 2-C by linarith)).mp (hm.trans hnm)
  change C*(1/(n-1)) < 2/n
  rw [← mul_div_assoc,mul_one]
  apply (div_lt_div_iff₀ (by linarith : 0<n-1) (by linarith : 0<n)).mpr
  linarith

/-- The example as data of the frozen target: a = −1, b = 0, c = 1, with
nonzero residual discriminant root 2. -/
noncomputable abbrev seriesDifferenceFactor (K : Type*) [Field K] [Fintype K]
    (hq : 19 ≤ Fintype.card K) (hodd : Fintype.card K % 2 = 1) {k : ℕ} (hk : 0 < k) :
    Factor (PowerSeries K) where
  depth := k
  positive := hk
  oddOrder := by rw [series_residue_order,Nat.card_eq_fintype_card]; exact Nat.odd_iff.mpr hodd
  largeOrder := by rw [series_residue_order,Nat.card_eq_fintype_card]; exact hq
  a := -1
  b := 0
  c := 1
  unitA := by simp
  unitC := by simp
  split := by
    refine ⟨2, ?_, ?_⟩
    · intro hz
      have h := congrArg (PowerSeries.residueFieldOfPowerSeries (k := K)) hz
      exact (field_selectors hq hodd).1 (by simpa only [map_ofNat,map_zero] using h)
    · norm_num; exact (map_ofNat _ 4).symm

private theorem whole_allowed {r : ℕ} {O : Fin r → Type*} [∀ i, CommRing (O i)]
    [∀ i, IsDomain (O i)] [∀ i, IsDiscreteValuationRing (O i)] (F : ∀ i, Factor (O i)) :
    (Set.univ : Set (TotalRing F)) ∈ allowedIdeals F := by
  refine ⟨fun _ => 0, fun _ => by simp, ?_⟩
  ext x
  simp [idealSet,dvrIdeal,Ideal.map_top]

/-- A smaller coefficient fails for actual instances of the frozen target,
even on its whole-ring allowed ideal, with fixed field and fixed factor count. -/
theorem anchored_sharpness_realized (K : Type*) [Field K] [Fintype K]
    (hq : 19 ≤ Fintype.card K) (hodd : Fintype.card K % 2 = 1)
    {r : ℕ} (hr : 0 < r) {C : ℝ} (hC : C < 2) (k₀ : ℕ) :
    ∃ (k : ℕ) (hk : k₀ < k), let F := fun _ : Fin r =>
        seriesDifferenceFactor K hq hodd ((Nat.zero_le k₀).trans_lt hk)
      (Set.univ : Set (TotalRing F)) ∈ allowedIdeals F ∧ ∃ α : Law (TotalRing F),
        C * deficit (fullForm F) α.weight (uniformOn Set.univ) <
          jointDistance (allowedIdeals F) α.weight (uniformOn Set.univ) := by
  obtain ⟨k,hk,hbad⟩ := sharpness_fixed_field_factors K hq hodd hr hC k₀
  let F := fun _ : Fin r => seriesDifferenceFactor K hq hodd ((Nat.zero_le k₀).trans_lt hk)
  have hn : 1 < Fintype.card (SeriesProduct K k r) := by
    rw [series_product_card]
    exact Nat.one_lt_pow hr.ne' (Nat.one_lt_pow (Nat.ne_of_gt ((Nat.zero_le _).trans_lt hk)) (by omega))
  letI : Nontrivial (SeriesProduct K k r) := Fintype.one_lt_card_iff_nontrivial.mp hn
  have hp : ({0}ᶜ : Set (TotalRing F)).Nonempty := by
    obtain ⟨w,hw⟩ := exists_ne (0 : SeriesProduct K k r)
    exact ⟨w,hw⟩
  have hwhole := whole_allowed F
  refine ⟨k,hk,hwhole,uniformLawOn _ hp, ?_⟩
  rw [jointDistance_uniform_right (allowedIdeals F) hwhole]
  have hform : fullForm F = (fun x y : SeriesProduct K k r => y^2-x^2) := by
    change (fun x y : SeriesProduct K k r => fun i =>
      quadratic (-1) 0 1 (x i) (y i)) = _
    funext x y i
    change quadratic (-1) 0 1 (x i) (y i) = (y i)^2 - (x i)^2
    unfold quadratic; ring
  rw [hform]
  exact hbad

end SplitRigidity
