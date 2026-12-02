import SplitRigidity.Proposition15

open scoped BigOperators Classical symmDiff
namespace SplitRigidity

private theorem fiber_witness {X : Type*} [Fintype X] (F : X → X → X) (μ ν : Law X) (t : X)
    (pos : 0 < fiberMax F μ.weight ν.weight t) :
    ∃ x y, F x y=t ∧ fiberMax F μ.weight ν.weight t=μ.weight x*ν.weight y := by
  classical
  let U := Finset.univ.filter fun p : X × X => F p.1 p.2=t
  have ne : U.Nonempty := by
    by_contra h
    have he := Finset.not_nonempty_iff_eq_empty.mp h
    change 0 < ((U.sup (fun p => Real.toNNReal (μ.weight p.1*ν.weight p.2)) : NNReal):ℝ) at pos
    simp [he] at pos
  obtain ⟨p,hp,he⟩ := Finset.exists_mem_eq_sup U ne (fun p => Real.toNNReal (μ.weight p.1*ν.weight p.2))
  exact ⟨p.1,p.2,(Finset.mem_filter.mp hp).2,(congrArg NNReal.toReal he).trans
    (Real.coe_toNNReal _ (mul_nonneg (μ.nonneg _) (ν.nonneg _)))⟩

/-- Positive local maxima have independent witnesses; an empty local fiber,
or one of zero weight, makes the full output maximum zero. -/
theorem fiberMax_pi {r : ℕ} {X : Fin r → Type*} [∀ i, Fintype (X i)]
    (F : ∀ i, X i → X i → X i) (μ ν : ∀ i, Law (X i)) (t : ∀ i, X i) :
    fiberMax (fun x y i => F i (x i) (y i)) (piLaw μ).weight (piLaw ν).weight t =
      ∏ i, fiberMax (F i) (μ i).weight (ν i).weight (t i) := by
  classical
  let M i := fiberMax (F i) (μ i).weight (ν i).weight (t i)
  have Mn i : 0≤M i := NNReal.coe_nonneg _
  have non : 0≤ ∏ i,M i := Finset.prod_nonneg (fun i _ => Mn i)
  apply le_antisymm
  · calc
      _ ≤ (Real.toNNReal (∏ i,M i) : ℝ) := NNReal.coe_le_coe.mpr (Finset.sup_le (by
        intro p hp
        apply Real.toNNReal_mono
        change (∏ i,(μ i).weight (p.1 i))*(∏ i,(ν i).weight (p.2 i)) ≤ _
        rw [←Finset.prod_mul_distrib]
        apply Finset.prod_le_prod (fun i _ => mul_nonneg ((μ i).nonneg _) ((ν i).nonneg _))
        intro i _
        have h := selected_le_fiberMax (F i) (μ i).weight (ν i).weight (p.1 i) (p.2 i)
        simp only [Finset.mem_filter,Finset.mem_univ,true_and] at hp
        change _ ≤ fiberMax (F i) (μ i).weight (ν i).weight (t i)
        simpa only [congrFun hp i] using h))
      _ = _ := Real.coe_toNNReal _ non
  · by_cases hp : ∀ i, 0<M i
    · choose x y hit best using fun i => fiber_witness (F i) (μ i) (ν i) (t i) (hp i)
      calc
        _ = (piLaw μ).weight x*(piLaw ν).weight y := by simp only [best,piLaw,Finset.prod_mul_distrib]
        _ ≤ _ := (funext hit) ▸ selected_le_fiberMax (fun x y i => F i (x i) (y i))
          (piLaw μ).weight (piLaw ν).weight x y
    · obtain ⟨j,hj⟩ := not_forall.mp hp
      change (∏ i,M i) ≤ _
      rw [Finset.prod_eq_zero (Finset.mem_univ j) (le_antisymm (le_of_not_gt hj) (Mn j))]
      exact NNReal.coe_nonneg _

theorem phi_pi {r : ℕ} {X : Fin r → Type*} [∀ i, Fintype (X i)]
    (F : ∀ i, X i → X i → X i) (μ ν : ∀ i, Law (X i)) :
    phi (fun x y i => F i (x i) (y i)) (piLaw μ).weight (piLaw ν).weight =
      ∏ i, phi (F i) (μ i).weight (ν i).weight := by
  classical
  simp only [phi,fiberMax_pi,Fintype.card_pi,Nat.cast_prod,Finset.prod_mul_distrib]
  rw [Fintype.prod_sum]

private theorem l1_prod {X Y : Type*} [Fintype X] [Fintype Y] (μ μ' : Law X) (ν ν' : Law Y) :
    l1 (prodLaw μ ν).weight (prodLaw μ' ν').weight ≤ l1 μ.weight μ'.weight + l1 ν.weight ν'.weight := by
  unfold l1
  rw [Fintype.sum_prod_type]
  calc
    _ ≤ ∑ x, ∑ y, (|μ.weight x-μ'.weight x| * ν.weight y+ μ'.weight x * |ν.weight y-ν'.weight y|) := by
      apply Finset.sum_le_sum; intro x _
      apply Finset.sum_le_sum; intro y _
      have h := abs_add_le ((μ.weight x-μ'.weight x)*ν.weight y) (μ'.weight x*(ν.weight y-ν'.weight y))
      rw [abs_mul,abs_mul,abs_of_nonneg (ν.nonneg y),abs_of_nonneg (μ'.nonneg x)] at h
      convert h using 2
      dsimp [prodLaw]; ring
    _ = _ := by
      simp only [Finset.sum_add_distrib,← Finset.mul_sum,Law.total,mul_one]
      rw [←Finset.sum_mul, Law.total,one_mul]

/-- A simultaneous change of arbitrary finite product probability measures has
L1 distance at most the sum of the marginal distances. -/
theorem l1_pi : ∀ {r : ℕ} {X : Fin r → Type*} [∀ i, Fintype (X i)]
    (μ ν : ∀ i, Law (X i)),
    l1 (piLaw μ).weight (piLaw ν).weight ≤ ∑ i, l1 (μ i).weight (ν i).weight := by
  intro r
  induction r with
  | zero =>
    intro X _ μ ν
    simp [l1,piLaw]
  | succ r ih =>
    intro X _ μ ν
    let u := piLaw (fun i => μ i.succ)
    let v := piLaw (fun i => ν i.succ)
    have eq : l1 (piLaw μ).weight (piLaw ν).weight =
        l1 (prodLaw (μ 0) u).weight (prodLaw (ν 0) v).weight := by
      unfold l1
      rw [← (Fin.consEquiv X).sum_comp (fun x => |(piLaw μ).weight x-(piLaw ν).weight x|)]
      apply Finset.sum_congr rfl
      rintro ⟨x,z⟩ _
      simp [piLaw,prodLaw,Fin.prod_univ_succ,Fin.consEquiv,u,v]
    rw [eq,Fin.sum_univ_succ]
    exact (l1_prod (μ 0) (ν 0) u v).trans (add_le_add_left (ih _ _) _)

/-- The joint distance to a nonempty family of finite sets has an actual
minimizing set; this also permits one common ideal for both inputs. -/
theorem jointDistance_minimizer {X : Type*} [Fintype X] (A : Set (Set X))
    (ha : A.Nonempty) (a b : X → ℝ) :
    ∃ I ∈ A, jointDistance A a b = l1 a (uniformOn I)+l1 b (uniformOn I) := by
  let g (I : Set X) := l1 a (uniformOn I)+l1 b (uniformOn I)
  obtain ⟨I,hi,he⟩ := (ha.image g).csInf_mem ((Set.toFinite A).image g)
  exact ⟨I,hi,he.symm⟩

theorem jointDistance_le {X : Type*} [Fintype X] (A : Set (Set X)) {I : Set X}
    (hi : I∈A) (a b : X → ℝ) : jointDistance A a b ≤ l1 a (uniformOn I)+l1 b (uniformOn I) :=
  csInf_le (((Set.toFinite A).image _).bddBelow) ⟨I,hi,rfl⟩

variable {R : Type*} [Fintype R]

private theorem size_symmDiff (S I : Set R) :
    setSize (S ∆ I) = setSize S + setSize I-2*setSize (S∩I) := by
  classical
  have eq (x:R) : (if x∈S ∆ I then (1:ℝ) else 0) =
      (if x∈S then 1 else 0)+(if x∈I then 1 else 0)-2*(if x∈S∩I then 1 else 0) := by
    by_cases hs : x∈S <;> by_cases hi : x∈I <;> norm_num [symmDiff_def,hs,hi]
  have h := Finset.sum_congr (s₁:=Finset.univ) rfl (fun x _ => eq x)
  simpa only [Finset.sum_sub_distrib,Finset.sum_add_distrib,←Finset.mul_sum,sum_const_on,mul_one] using h

/-- Exact normalized symmetric-difference formula for two arbitrary nonempty sets. -/
theorem l1_uniform_sets (S I : Set R) (hs : S.Nonempty) (hi : I.Nonempty) :
    l1 (uniformOn S) (uniformOn I)=
      (setSize (S ∆ I)+|setSize S-setSize I|)/max (setSize S) (setSize I) := by
  let m := max (setSize S) (setSize I)
  have hm : 0<m := (setSize_pos hs).trans_le (le_max_left ..)
  have p (x : R) : |uniformOn S x-uniformOn I x| = uniformOn S x+uniformOn I x-
      2*(if x∈S∩I then m⁻¹ else 0) := by
    by_cases a : x∈S <;> by_cases b : x∈I
    · rw [uniformOn_of_mem a,uniformOn_of_mem b,if_pos ⟨a,b⟩]
      rcases le_total (setSize S) (setSize I) with h|h
      · rw [abs_of_nonneg (sub_nonneg.mpr (inv_anti₀ (setSize_pos hs) h))]
        dsimp only [m]; rw [max_eq_right h];ring
      · rw [abs_of_nonpos (sub_nonpos.mpr (inv_anti₀ (setSize_pos hi) h))]
        dsimp only [m]; rw [max_eq_left h];ring
    · simp [uniformOn_of_mem a,uniformOn_of_notMem b,a,b,abs_of_pos (inv_pos.mpr (setSize_pos hs))]
    · simp [uniformOn_of_notMem a,uniformOn_of_mem b,a,b,abs_of_pos (inv_pos.mpr (setSize_pos hi))]
    · simp [uniformOn_of_notMem a,uniformOn_of_notMem b,a,b]
  unfold l1
  simp_rw [p]
  rw [Finset.sum_sub_distrib,Finset.sum_add_distrib,←Finset.mul_sum,sum_const_on (S∩I) m⁻¹,
    (show (∑ x, uniformOn S x)=1 from (uniformLawOn S hs).total),
    (show (∑ x, uniformOn I x)=1 from (uniformLawOn I hi).total),size_symmDiff]
  change 1+1-2*(setSize (S∩I)*m⁻¹)=_/m
  field_simp [hm.ne']
  rcases le_total (setSize S) (setSize I) with h|h
  · dsimp [m];rw [max_eq_right h,abs_of_nonpos (sub_nonpos.mpr h)];ring
  · dsimp [m];rw [max_eq_left h,abs_of_nonneg (sub_nonneg.mpr h)];ring

theorem deficit_uniform_sets (F : R → R → R) (B C : Set R) (hb : B.Nonempty) (hc : C.Nonempty) :
    deficit F (uniformOn B) (uniformOn C) =
    (Fintype.card R * setSize (Set.image2 F B C))/(setSize B * setSize C)-1 := by
  rw [deficit, phi_uniform_sets F B C hb hc]
  ring

private theorem sum_le_product {ι : Type*} [DecidableEq ι] (s : Finset ι) (e : ι → ℝ)
    (he : ∀ i, 0≤e i) : 1+∑ i∈s,e i ≤ ∏ i∈s,(1+e i) := by
  induction s using Finset.induction_on with
  | empty => simp
  | @insert i s hi ih =>
    rw [Finset.sum_insert hi,Finset.prod_insert hi]
    have prod := mul_le_mul_of_nonneg_left ih (by linarith [he i] : 0≤1+e i)
    nlinarith only [prod,mul_nonneg (he i) (Finset.sum_nonneg (s:=s) (fun j _ => he j))]

/-- The allowed family in a single coordinate of the product. -/
def factorIdeals {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
    (f : Factor O) : Set (Set (DVRQuot O f.depth)) :=
  {I | ∃ s, 2*s≤f.depth ∧ I=(dvrIdeal O f.depth s : Set _)}

variable {r : ℕ} {O : Fin r → Type*} [∀ i, CommRing (O i)] [∀ i, IsDomain (O i)]
    [∀ i, IsDiscreteValuationRing (O i)] (F : ∀ i, Factor (O i))

/-- Corollary 12 from the one-factor bound of Theorem 2.
Joint laws in this assertion are products of the specified probability marginals. -/
theorem corollary12_of_one_factor (hr : 0<r) (μ ν : ∀ i, Law (DVRQuot (O i) (F i).depth))
    (hlocal : ∀ i, jointDistance (factorIdeals (F i)) (μ i).weight (ν i).weight ≤
      16*(residueOrder (O i):ℝ)^2 * deficit (quadratic (F i).a (F i).b (F i).c) (μ i).weight (ν i).weight) :
    jointDistance (allowedIdeals F) (piLaw μ).weight (piLaw ν).weight ≤
      min 4 (16*(Finset.univ.sup' ⟨⟨0,hr⟩,Finset.mem_univ _⟩ (fun i => (residueOrder (O i):ℝ)^2))*
        deficit (fullForm F) (piLaw μ).weight (piLaw ν).weight) := by
  classical
  let E i := deficit (quadratic (F i).a (F i).b (F i).c) (μ i).weight (ν i).weight
  let Q := Finset.univ.sup' ⟨⟨0,hr⟩,Finset.mem_univ _⟩ (fun i => (residueOrder (O i):ℝ)^2)
  have qbound (i : Fin r) : (residueOrder (O i):ℝ)^2 ≤ Q :=
    Finset.le_sup' (fun j : Fin r => (residueOrder (O j):ℝ)^2) (Finset.mem_univ i)
  have Q0 : 0≤Q := (sq_nonneg _).trans (qbound ⟨0,hr⟩)
  have chooseI (i : Fin r) : ∃ s, 2*s≤(F i).depth ∧
      l1 (μ i).weight (uniformOn (dvrIdeal (O i) (F i).depth s))+
      l1 (ν i).weight (uniformOn (dvrIdeal (O i) (F i).depth s)) ≤ 16*(residueOrder (O i):ℝ)^2*E i := by
    have existsI : (factorIdeals (F i)).Nonempty :=
      ⟨_,0,by simp, rfl⟩
    obtain ⟨_,⟨s,hs,rfl⟩,eq⟩ := jointDistance_minimizer (factorIdeals (F i)) existsI (μ i).weight (ν i).weight
    exact ⟨s,hs,eq ▸ hlocal i⟩
  choose s hs bound using chooseI
  let I (i : Fin r) : Set (DVRQuot (O i) (F i).depth) := dvrIdeal (O i) (F i).depth (s i)
  have hi (i) : (I i).Nonempty := ⟨0,Ideal.zero_mem _⟩
  let U := fun i => uniformLawOn (I i) (hi i)
  have up : (piLaw U).weight = uniformOn (idealSet F s) := funext (piLaw_uniform_weight I hi)
  have E0 (i : Fin r) : 0≤E i := by
    have lhs : 0≤ l1 (μ i).weight (uniformOn (I i))+l1 (ν i).weight (uniformOn (I i)) :=
      add_nonneg (Finset.sum_nonneg fun _ _ => abs_nonneg _) (Finset.sum_nonneg fun _ _ => abs_nonneg _)
    have hq : (0:ℝ)<residueOrder (O i) := by exact_mod_cast (lt_of_lt_of_le (by decide : 0<19) (F i).largeOrder)
    exact nonneg_of_mul_nonneg_right (lhs.trans (bound i)) (by positivity)
  have total : (∑ i,E i) ≤ deficit (fullForm F) (piLaw μ).weight (piLaw ν).weight := by
    have add := sum_le_product Finset.univ E E0
    have each (i : Fin r) : 1+E i=phi (quadratic (F i).a (F i).b (F i).c) (μ i).weight (ν i).weight := by
      dsimp [E,deficit]; ring
    simp only [each] at add
    rw [←phi_pi] at add
    change 1+(∑ i,E i) ≤ phi (fullForm F) (piLaw μ).weight (piLaw ν).weight at add
    change _ ≤ phi (fullForm F) (piLaw μ).weight (piLaw ν).weight-1
    linarith only [add]
  have compete := jointDistance_le (allowedIdeals F) (I:=idealSet F s) ⟨s,hs,rfl⟩ (piLaw μ).weight (piLaw ν).weight
  rw [←up] at compete
  apply le_min
  · linarith only [compete,l1_le_two (piLaw μ) (piLaw U),l1_le_two (piLaw ν) (piLaw U)]
  · calc
      _ ≤ (∑ i,l1 (μ i).weight (U i).weight)+(∑ i,l1 (ν i).weight (U i).weight) :=
          compete.trans (add_le_add (l1_pi μ U) (l1_pi ν U))
      _ ≤ ∑ i,16*Q*E i := by
          rw [←Finset.sum_add_distrib]
          exact Finset.sum_le_sum (fun i _ => (bound i).trans (mul_le_mul_of_nonneg_right
            (mul_le_mul_of_nonneg_left (qbound i) (by norm_num)) (E0 i)))
      _ ≤ _ := by rw [←Finset.mul_sum];exact mul_le_mul_of_nonneg_left total (by positivity)

/-- The error in Corollary 13 also charges the difference of the two sizes. -/
noncomputable def setError (S I : Set R) : ℝ :=
  (setSize (S ∆ I)+|setSize S-setSize I|)/max (setSize S) (setSize I)

/-- Corollary 13 from the two-law stability bound of Theorem 2. The same I
controls both inputs, including when B=C. The denominator is the larger set size. -/
theorem corollary13_of_stability
    (stab : ∀ μ ν : Law (TotalRing F), jointDistance (allowedIdeals F) μ.weight ν.weight ≤
      min 4 ((6:ℝ)^(r-1)*(∏ i,16*(residueOrder (O i):ℝ)^2)*deficit (fullForm F) μ.weight ν.weight))
    (B C : Set (TotalRing F)) (hb : B.Nonempty) (hc : C.Nonempty) :
    let δ := (Fintype.card (TotalRing F)*setSize (Set.image2 (fullForm F) B C))/(setSize B*setSize C)-1
    let c := (6:ℝ)^(r-1)*∏ i,16*(residueOrder (O i):ℝ)^2
    ∃ I ∈ allowedIdeals F, setError B I+setError C I ≤ min 4 (c*δ) ∧
      setSize (B ∆ I)/max (setSize B) (setSize I)+setSize (C ∆ I)/max (setSize C) (setSize I) ≤ min 4 (c*δ) := by
  have ex : (allowedIdeals F).Nonempty := ⟨_,(fun _ => 0),by simp,rfl⟩
  obtain ⟨I,hi,he⟩ := jointDistance_minimizer (allowedIdeals F) ex (uniformOn B) (uniformOn C)
  have hn : I.Nonempty := by
    obtain ⟨s,_,rfl⟩ := hi
    exact idealSet_nonempty F s
  have bound := stab (uniformLawOn B hb) (uniformLawOn C hc)
  change jointDistance _ (uniformOn B) (uniformOn C) ≤ min 4 (_*deficit _ (uniformOn B) (uniformOn C)) at bound
  rw [he,l1_uniform_sets B I hb hn,l1_uniform_sets C I hc hn,deficit_uniform_sets _ B C hb hc] at bound
  refine ⟨I,hi,bound,?_⟩
  apply le_trans _ bound
  apply add_le_add
  · exact div_le_div_of_nonneg_right (le_add_of_nonneg_right (abs_nonneg _))
      (le_trans (setSize_pos hb).le (le_max_left ..))
  · exact div_le_div_of_nonneg_right (le_add_of_nonneg_right (abs_nonneg _))
      (le_trans (setSize_pos hc).le (le_max_left ..))

end SplitRigidity
