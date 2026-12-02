import SplitRigidity.Complete

open scoped BigOperators Classical
namespace SplitRigidity

variable {R : Type*} [Fintype R]

theorem sum_const_on (S : Set R) (c : ℝ) [DecidablePred (· ∈ S)] :
    (∑ x, if x ∈ S then c else 0) = setSize S * c := by
  classical
  have e : (Finset.univ.filter fun x => x∈S) = S.toFinset := by ext; simp
  rw [← Finset.sum_filter,e,Finset.sum_const,nsmul_eq_mul,setSize_eq_natCard,
    Set.toFinset_card,Nat.card_eq_fintype_card]

/-- All nonzero input products on S × I are the same, so the output maximum
is that constant at each point of the image and zero elsewhere. -/
private theorem fiberMax_sets (F : R → R → R) (S I : Set R)
    (hs : S.Nonempty) (hi : I.Nonempty) (t : R) :
    fiberMax F (uniformOn S) (uniformOn I) t =
      if t ∈ Set.image2 F S I then (setSize S)⁻¹*(setSize I)⁻¹ else 0 := by
  classical
  let v := if t ∈ Set.image2 F S I then (setSize S)⁻¹*(setSize I)⁻¹ else 0
  have hv : 0≤v := by
    dsimp [v]; split
    · exact mul_nonneg (inv_nonneg.mpr (setSize_pos hs).le) (inv_nonneg.mpr (setSize_pos hi).le)
    · exact le_rfl
  apply le_antisymm
  · calc
      _ ≤ (Real.toNNReal v : ℝ) := NNReal.coe_le_coe.mpr (Finset.sup_le (by
        intro p hp
        apply Real.toNNReal_mono
        obtain ⟨_,he⟩ := Finset.mem_filter.mp hp
        by_cases hx : p.1∈S <;> by_cases hy : p.2∈I
        · have ht : t ∈ Set.image2 F S I := ⟨p.1,hx,p.2,hy,he⟩
          simp [uniformOn_of_mem hx,uniformOn_of_mem hy,v,ht]
        · simpa [uniformOn_of_notMem hy] using hv
        · simpa [uniformOn_of_notMem hx] using hv
        · simpa [uniformOn_of_notMem hx] using hv))
      _ = _ := Real.coe_toNNReal _ hv
  · split_ifs with ht
    · obtain ⟨x,hx,y,hy,rfl⟩ := ht
      simpa only [uniformOn_of_mem hx, uniformOn_of_mem hy] using
        selected_le_fiberMax F (uniformOn S) (uniformOn I) x y
    · exact NNReal.coe_nonneg _

/-- Exact functional on the uniform test law of any nonempty subset. -/
theorem phi_uniform_sets (F : R → R → R) (S I : Set R) (hs : S.Nonempty) (hi : I.Nonempty) :
    phi F (uniformOn S) (uniformOn I) =
      Fintype.card R * (setSize (Set.image2 F S I) * ((setSize S)⁻¹*(setSize I)⁻¹)) := by
  classical
  simp only [phi,fiberMax_sets F S I hs hi,sum_const_on]

theorem l1_uniform_subset (S I : Set R) (hs : S.Nonempty) (hi : I.Nonempty) (sub : S ⊆ I) :
    l1 (uniformOn S) (uniformOn I) = 2*(1-mass (uniformLawOn I hi) S) := by
  classical
  have ss : setSize S ≤ setSize I := by
    simp only [setSize_eq_natCard]
    exact_mod_cast Nat.card_le_card_of_injective (Set.inclusion sub) (Set.inclusion_injective sub)
  have invss := inv_anti₀ (setSize_pos hs) ss
  have point (x : R) : |uniformOn S x-uniformOn I x| = uniformOn S x + uniformOn I x -
      2*(if x∈S then uniformOn I x else 0) := by
    by_cases hx : x∈S
    · rw [if_pos hx,uniformOn_of_mem hx,uniformOn_of_mem (sub hx),abs_of_nonneg (sub_nonneg.mpr invss)]
      ring
    · rw [if_neg hx,uniformOn_of_notMem hx,zero_sub,abs_neg,abs_of_nonneg (show 0≤uniformOn I x from (uniformLawOn I hi).nonneg x)]
      ring
  unfold l1
  simp_rw [point]
  rw [Finset.sum_sub_distrib,Finset.sum_add_distrib,← Finset.mul_sum]
  change (∑ x,(uniformLawOn S hs).weight x)+(∑ x,(uniformLawOn I hi).weight x)-
    2*mass (uniformLawOn I hi) S = _
  rw [Law.total,Law.total]; ring

/-- The estimate tested on all probability laws supported in I, with the actual
quadratic image functional on ambient R. -/
def SupportedEstimate (F : R → R → R) (I : Set R) (C : ℝ) : Prop :=
  ∀ α : Law R, (∀ x, x∉I → α.weight x=0) →
    l1 α.weight (uniformOn I) ≤ C * deficit F α.weight (uniformOn I)

private theorem setDeficit_iff_subsets (F : R → R → R) (I L : Set R)
    (hi : I.Nonempty) (hl : L.Nonempty) (hout : Set.image2 F I I ⊆ L) (C : ℝ) :
    SetDeficitBound (idealRows F I) (uniformLawOn I hi) (uniformLawOn L hl) C ↔
      ∀ S : Set R, S ⊆ I →
        let p := setSize S / setSize I
        let v := setSize (Set.image2 F S I) / setSize L
        2*p*(1-p) ≤ C*(v-p) := by
  have img {S : Set R} (hs : S ⊆ I) : Set.image2 F S I ⊆ L :=
    fun _ ⟨x,hx,y,hy,he⟩ => hout ⟨x,hs hx,y,hy,he⟩
  constructor
  · intro h S hs
    simpa only [mass_uniformLawOn,fwd_idealRows,Set.inter_eq_left.mpr hs,
      Set.inter_eq_left.mpr (img hs)] using h S
  · intro h S
    have hs : S ∩ I ⊆ I := Set.inter_subset_right
    simpa only [mass_uniformLawOn,fwd_idealRows,Set.inter_eq_left.mpr (img hs)] using h (S∩I) hs

/-- Proposition 15's iff for the actual image deficit. Necessity is witnessed
by the uniform law on each nonempty S; sufficiency is finite layer cake. -/
theorem supportedEstimate_iff_subsets (F : R → R → R) (I L : Set R)
    (hi : I.Nonempty) (hl : L.Nonempty) (hout : Set.image2 F I I ⊆ L)
    (hcard : setSize I ^ 2 = (Fintype.card R : ℝ) * setSize L) {C : ℝ} (hC : 0≤C) :
    SupportedEstimate F I C ↔ ∀ S : Set R, S ⊆ I →
      let p := setSize S / setSize I
      let v := setSize (Set.image2 F S I) / setSize L
      2*p*(1-p) ≤ C*(v-p) := by
  constructor
  · intro hall S sub
    rcases S.eq_empty_or_nonempty with rfl | hs
    · simp [setSize]
    let p := setSize S / setSize I
    let v := setSize (Set.image2 F S I) / setSize L
    have hp : 0 < p := div_pos (setSize_pos hs) (setSize_pos hi)
    have test := hall (uniformLawOn S hs) (fun x hx =>
      uniformOn_of_notMem (fun h => hx (sub h)))
    change l1 (uniformOn S) (uniformOn I) ≤ C*deficit F (uniformOn S) (uniformOn I) at test
    rw [l1_uniform_subset S I hs hi sub,mass_uniformLawOn,Set.inter_eq_left.mpr sub,
      deficit,phi_uniform_sets F S I hs hi] at test
    have prod : ((Fintype.card R:ℝ) * (setSize (Set.image2 F S I) *
        ((setSize S)⁻¹ * (setSize I)⁻¹))) * p = v := by
      dsimp [p,v]
      field_simp [(setSize_pos hi).ne',(setSize_pos hs).ne',(setSize_pos hl).ne']
      linear_combination -(setSize (Set.image2 F S I))*hcard
    have ht := mul_le_mul_of_nonneg_right test hp.le
    change 2*p*(1-p) ≤ C*(v-p)
    rw [←prod]
    dsimp only [p] at *
    nlinarith only [ht]
  · intro h α hs
    exact supported_l1_le_deficit F I L hi hl hcard hC
      ((setDeficit_iff_subsets F I L hi hl hout C).mpr h) α hs

noncomputable def cutRatio (F : R → R → R) (I L S : Set R) : ℝ :=
  let p := setSize S / setSize I
  (2*p*(1-p))/(setSize (Set.image2 F S I)/setSize L-p)

/-- Maximum over the nonempty proper subsets of I. Adjoining zero gives
the usual empty-family convention when I has just one point. -/
noncomputable def supportedCoefficient (F : R → R → R) (I L : Set R) : ℝ :=
  (insert 0 ((Finset.univ.filter (fun S : Set R => S.Nonempty ∧ S ⊂ I)).image
    (cutRatio F I L))).max' (Finset.insert_nonempty ..)

private theorem cut_positive (I S : Set R) (hi : I.Nonempty) (hs : S.Nonempty) (sub : S ⊂ I) :
    0 < setSize S / setSize I ∧ setSize S / setSize I < 1 := by
  refine ⟨div_pos (setSize_pos hs) (setSize_pos hi),(div_lt_one (setSize_pos hi)).mpr ?_⟩
  classical
  unfold setSize
  exact_mod_cast Finset.card_lt_card (Set.toFinset_ssubset_toFinset.mpr sub)

/-- All nontrivial denominators are positive under forward set expansion.
The nonnegative valid constants form the interval starting at this finite maximum. -/
theorem supportedCoefficient_le_iff (F : R → R → R) (I L : Set R)
    (hi : I.Nonempty) (hl : L.Nonempty) (hout : Set.image2 F I I ⊆ L)
    (hcard : setSize I ^ 2 = (Fintype.card R : ℝ) * setSize L)
    (expands : FwdBound (idealRows F I) (uniformLawOn I hi) (uniformLawOn L hl)) {C : ℝ} :
    supportedCoefficient F I L ≤ C ↔ 0≤C ∧ SupportedEstimate F I C := by
  classical
  let P := Finset.univ.filter (fun S : Set R => S.Nonempty ∧ S ⊂ I)
  have memP (S : Set R) : S∈P ↔ S.Nonempty ∧ S ⊂ I := by simp [P]
  let p (S : Set R) := setSize S / setSize I
  let v (S : Set R) := setSize (Set.image2 F S I) / setSize L
  have growth (S : Set R) (sub : S ⊆ I) : 1-(1-p S)^2 ≤ v S := by
    simpa only [p,v,setSize_eq_natCard] using
      (fwdBound_idealRows_iff_counts F I L hi hl hout).mp expands S sub
  have gap {S : Set R} (mem : S∈P) : 0 < v S-p S := by
    obtain ⟨hs,sub⟩ := (memP S).mp mem
    obtain ⟨a,b⟩ := cut_positive I S hi hs sub
    have pos := mul_pos a (sub_pos.mpr b)
    change 0 < p S*(1-p S) at pos
    nlinarith only [pos,growth S sub.subset]
  unfold supportedCoefficient
  rw [Finset.max'_le_iff]
  constructor
  · intro bound
    have hC := bound 0 (Finset.mem_insert_self ..)
    refine ⟨hC,(supportedEstimate_iff_subsets F I L hi hl hout hcard hC).mpr ?_⟩
    intro S sub
    change 2*p S*(1-p S) ≤ C*(v S-p S)
    rcases S.eq_empty_or_nonempty with rfl | hs
    · have empty : p ∅=0 := by
        change setSize (∅ : Set R)/setSize I=0
        rw [setSize_eq_natCard]; simp
      have non : 0≤v ∅ := by simpa [empty] using growth ∅ sub
      simpa only [empty,mul_zero,zero_mul,sub_zero] using (mul_nonneg hC non)
    by_cases eqI : S=I
    · subst S
      have pp : p I=1 := div_self (setSize_pos hi).ne'
      have one : 1 ≤ v I := by simpa [pp] using growth I (Set.Subset.rfl)
      rw [pp,sub_self,mul_zero]
      exact mul_nonneg hC (sub_nonneg.mpr one)
    · have mem := (memP S).mpr ⟨hs,ssubset_of_subset_of_ne sub eqI⟩
      have val := bound (cutRatio F I L S) (Finset.mem_insert_of_mem
        (Finset.mem_image_of_mem (cutRatio F I L) mem))
      exact (div_le_iff₀ (gap mem)).mp val
  · rintro ⟨hC,estimate⟩ w hw
    rcases Finset.mem_insert.mp hw with rfl | hw
    · exact hC
    · obtain ⟨S,hS,rfl⟩ := Finset.mem_image.mp hw
      obtain ⟨_,hs⟩ := (memP S).mp hS
      exact (div_le_iff₀ (gap hS)).mpr
        ((supportedEstimate_iff_subsets F I L hi hl hout hcard hC).mp estimate S hs.subset)

variable {r : ℕ} {O : Fin r → Type*} [∀ i, CommRing (O i)] [∀ i, IsDomain (O i)]
    [∀ i, IsDiscreteValuationRing (O i)] (F : ∀ i, Factor (O i))

private theorem ideal_proper_subset (hr : 0<r) (s : Fin r → ℕ) (hs : ∀ i, 2*s i≤(F i).depth) :
    ∃ S : Set (TotalRing F), S.Nonempty ∧ S ⊂ idealSet F s := by
  classical
  have large (i : Fin r) : 1 < residueOrder (O i)^((F i).depth-s i) := by
    have q := (F i).largeOrder
    have k := (F i).positive
    have sk := hs i
    exact one_lt_pow₀ (by omega) (by omega)
  have hc : 1 < Nat.card (idealSet F s) := by
    rw [idealSet_card F s (fun i => by have := hs i; omega)]
    let j : Fin r := ⟨0,hr⟩
    exact (large j).trans_le (Finset.single_le_prod' (fun i _ => (large i).le) (Finset.mem_univ j))
  have : 1 < Fintype.card (idealSet F s) := by rwa [← Nat.card_eq_fintype_card]
  obtain ⟨u,v,ne⟩ := Fintype.exists_pair_of_one_lt_card this
  refine ⟨{u.val},Set.singleton_nonempty _,Set.singleton_subset_iff.mpr u.property,?_⟩
  intro all
  exact ne (Subtype.ext (Set.mem_singleton_iff.mp (all v.property)).symm)

/-- Proposition 15 for the original covered product and actual image deficit.
The best constant is attained by a nonempty proper uniform test set. -/
theorem proposition15 (hr : 0<r) (s : Fin r → ℕ) (hs : ∀ i, 2*s i≤(F i).depth) :
    let I := idealSet F s
    let L := idealSet F (fun i => 2*s i)
    (∀ C : ℝ, 0<C → (SupportedEstimate (fullForm F) I C ↔
      ∀ S : Set (TotalRing F), S ⊆ I →
        let p := setSize S/setSize I
        (2/C)*p*(1-p) ≤ setSize (Set.image2 (fullForm F) S I)/setSize L-p)) ∧
    IsLeast {C : ℝ | 0≤C ∧ SupportedEstimate (fullForm F) I C} (supportedCoefficient (fullForm F) I L) ∧
    IsGreatest {v : ℝ | ∃ S : Set (TotalRing F), S.Nonempty ∧ S ⊂ I ∧
      v=cutRatio (fullForm F) I L S} (supportedCoefficient (fullForm F) I L) := by
  classical
  let I := idealSet F s
  let L := idealSet F (fun i => 2*s i)
  have hi := idealSet_nonempty F s
  have hl := idealSet_nonempty F (fun i => 2*s i)
  have img := idealSet_image_subset F s
  have norm : setSize I ^ 2 = (Fintype.card (TotalRing F):ℝ)*setSize L := by
    rw [setSize_eq_natCard,setSize_eq_natCard,←Nat.card_eq_fintype_card]
    exact_mod_cast (idealSet_normalizations F s hs).2
  have criterion (C : ℝ) (hC : 0≤C) := supportedEstimate_iff_subsets (fullForm F) I L hi hl img norm hC
  have counts := ((theorem14 F) hr s hs).2
  have expands := (fwdBound_idealRows_iff_counts (fullForm F) I L hi hl img).mpr counts
  have char (C:ℝ) := @supportedCoefficient_le_iff _ _ (fullForm F) I L hi hl img norm expands C
  refine ⟨?_,⟨(char _).mp le_rfl,fun c hc => (char c).mpr hc⟩,?_⟩
  · intro C hC
    rw [criterion C hC.le]
    apply forall_congr'; intro S
    apply forall_congr'; intro _
    dsimp only
    rw [show (2/C)*(setSize S/setSize I)*(1-setSize S/setSize I) =
        (2*(setSize S/setSize I)*(1-setSize S/setSize I))/C by ring]
    rw [div_le_iff₀ hC, mul_comm _ C]
  · let cuts := Finset.univ.filter (fun S : Set (TotalRing F) => S.Nonempty ∧ S ⊂ I)
    let vals := cuts.image (cutRatio (fullForm F) I L)
    let best := supportedCoefficient (fullForm F) I L
    have small {S : Set (TotalRing F)} (hn : S.Nonempty) (sub : S ⊂ I) :
        cutRatio (fullForm F) I L S ≤ best :=
      Finset.le_max' (insert 0 vals) _ (Finset.mem_insert_of_mem (Finset.mem_image_of_mem _
        (Finset.mem_filter.mpr ⟨Finset.mem_univ _,hn,sub⟩)))
    refine ⟨?_,fun _ ⟨S,hn,sub,he⟩ => he ▸ small hn sub⟩
    have attained : best∈insert 0 vals := Finset.max'_mem _ _
    rcases Finset.mem_insert.mp attained with zero | hv
    · obtain ⟨S,hsS,sub⟩ := ideal_proper_subset F hr s hs
      obtain ⟨hp,hlt⟩ := cut_positive I S hi hsS sub
      have gr := counts S sub.subset
      simp only [←setSize_eq_natCard] at gr
      have pos : 0 < cutRatio (fullForm F) I L S := by
        apply div_pos (mul_pos (mul_pos (by norm_num) hp) (sub_pos.mpr hlt))
        dsimp [I,L] at *
        nlinarith only [gr,mul_pos hp (sub_pos.mpr hlt)]
      exact False.elim (pos.not_ge ((small hsS sub).trans_eq zero))
    · obtain ⟨S,hm,he⟩ := Finset.mem_image.mp hv
      exact ⟨S,(Finset.mem_filter.mp hm).2.1,(Finset.mem_filter.mp hm).2.2,he.symm⟩

end SplitRigidity
