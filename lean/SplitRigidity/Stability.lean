import SplitRigidity.StabilityStep
import SplitRigidity.PerturbationDVR

/-! Theorem 2 and Corollary 13 on the actual finite product. -/
open Finset
open scoped BigOperators Classical symmDiff
noncomputable section
namespace SplitRigidity

variable {X Y : Type*} [Fintype X] [Fintype Y]

/-- Pull back a joint law by a bijective change of coordinates. -/
private def pullLaw (e : X ≃ Y) (μ : Law Y) : Law X where
  weight x := μ.weight (e x)
  nonneg _ := μ.nonneg _
  total := (e.sum_comp μ.weight).trans μ.total

private theorem deficit_equiv (e : X ≃ Y) (f : X→X→X) (g : Y→Y→Y)
    (eqn : ∀ x y,g (e x) (e y)=e (f x y)) (α β : Law Y) :
    deficit f (pullLaw e α).weight (pullLaw e β).weight = deficit g α.weight β.weight := by
  have one (t : X) : fiberMax f (pullLaw e α).weight (pullLaw e β).weight t =
      fiberMax g α.weight β.weight (e t) := by
    apply le_antisymm
    · apply fiberMax_le_of_forall _ _ _ _ (NNReal.coe_nonneg _)
      intro x y h
      rw [←h,←eqn];exact selected_le_fiberMax g α.weight β.weight _ _
    · apply fiberMax_le_of_forall _ _ _ _ (NNReal.coe_nonneg _)
      intro x y h
      obtain ⟨x,rfl⟩ := e.surjective x
      obtain ⟨y,rfl⟩ := e.surjective y
      rw [eqn] at h
      rw [← e.injective h]
      exact selected_le_fiberMax f (pullLaw e α).weight (pullLaw e β).weight x y
  unfold deficit phi
  rw [Fintype.card_congr e]
  simp_rw [one]
  rw [e.sum_comp]

private theorem distance_equiv (e : X ≃ Y) (μ : Law Y) {I : Set X} {J : Set Y}
    (comp : ∀ x,x∈I ↔ e x∈J) :
    l1 (pullLaw e μ).weight (uniformOn I) = l1 μ.weight (uniformOn J) := by
  have sz : setSize I=setSize J := by
    rw [setSize_eq_natCard,setSize_eq_natCard,Nat.card_congr (e.subtypeEquiv comp)]
  have eqn (x : X) : uniformOn I x=uniformOn J (e x) := by
    by_cases hx : x∈I
    · rw [uniformOn_of_mem hx,uniformOn_of_mem ((comp x).mp hx),sz]
    · rw [uniformOn_of_notMem hx,uniformOn_of_notMem (mt (comp x).mpr hx)]
  unfold l1
  change (∑ x,|μ.weight (e x)-uniformOn I x|)=_
  simp_rw [eqn]
  exact e.sum_comp (fun x => |μ.weight x-uniformOn J x|)

private theorem merge_constant {CX CZ : ℝ} (hx : 17≤CX) (hz : 17≤CZ) :
    17*CX+8*CZ+4*CX*CZ ≤ 6*CX*CZ := by
  nlinarith only [mul_nonneg (sub_nonneg.mpr hz) (show 0≤CX by linarith),
    mul_nonneg (show 0≤CX-8 by linarith) (show 0≤CZ by linarith)]

private abbrev stabilityConstant {n : ℕ} {O : Fin n → Type*} [∀ i,CommRing (O i)]
    [∀ i,IsDomain (O i)] [∀ i,IsDiscreteValuationRing (O i)] (_F : ∀ i,Factor (O i)) :=
  (6:ℝ)^(n-1)*∏ i,16*(residueOrder (O i):ℝ)^2

private theorem constant_large {n : ℕ} {O : Fin (n+1) → Type*} [∀ i,CommRing (O i)]
    [∀ i,IsDomain (O i)] [∀ i,IsDiscreteValuationRing (O i)] (F : ∀ i,Factor (O i)) :
    17 ≤ stabilityConstant F := by
  have big (i : Fin (n+1)) : 17 ≤ 16*(residueOrder (O i):ℝ)^2 := by
    have q : (19:ℝ) ≤ residueOrder (O i) := by exact_mod_cast (F i).largeOrder
    nlinarith [sq_nonneg ((residueOrder (O i):ℝ)-1)]
  have tail : 1 ≤ ∏ i : Fin n,16*(residueOrder (O i.succ):ℝ)^2 := by
    have le := Finset.prod_le_prod (s:=univ) (f:=fun _ : Fin n => (1:ℝ))
      (fun _ _=>zero_le_one) (fun i _=>show 1≤16*(residueOrder (O i.succ):ℝ)^2 by linarith only [big i.succ])
    simpa using le
  rw [stabilityConstant,Fin.prod_univ_succ]
  exact (big 0).trans ((le_mul_of_one_le_right (by positivity) tail).trans
    (le_mul_of_one_le_left (by positivity) (one_le_pow₀ (by norm_num : (1:ℝ)≤6))))

/-- Finite product induction with one shared exponent vector for the two laws.
The joint law on the remaining coordinates is arbitrary at every step. -/
private theorem stability_witness : ∀ (n : ℕ) {O : Fin (n+1)→Type*}
    [∀ i,CommRing (O i)] [∀ i,IsDomain (O i)] [∀ i,IsDiscreteValuationRing (O i)]
    (F : ∀ i,Factor (O i)) (α β : Law (TotalRing F)),
    ∃ s, (∀ i,2*s i≤(F i).depth) ∧
      l1 α.weight (uniformOn (idealSet F s))+l1 β.weight (uniformOn (idealSet F s)) ≤
      stabilityConstant F*deficit (fullForm F) α.weight β.weight := by
  intro n
  induction n with
  | zero =>
    intro O _ _ _ F α β
    letI : Unique (Fin (0+1)) := ⟨⟨0⟩,fun i=>Fin.eq_zero i⟩
    let e := (Equiv.piUnique (fun i => DVRQuot (O i) (F i).depth)).symm
    let f := quadratic (F 0).a (F 0).b (F 0).c
    have comp (x y) : fullForm F (e x) (e y)=e (f x y) := by
      apply e.symm.injective
      rfl
    obtain ⟨j,hj,one⟩ := factor_stability_witness (F 0) (pullLaw e α) (pullLaw e β)
    let s := fun _ : Fin 1=>j
    have mem (x) : x∈(dvrIdeal (O 0) (F 0).depth j : Set _) ↔ e x ∈ idealSet F s := by
      constructor
      · intro hx i;fin_cases i;exact hx
      · intro hx;exact hx 0
    refine ⟨s,fun i => ?_,?_⟩
    · fin_cases i;exact hj
    · rw [distance_equiv e α mem,distance_equiv e β mem,deficit_equiv e f (fullForm F) comp] at one
      simpa [stabilityConstant] using one
  | succ n ih =>
    intro O _ _ _ F α β
    let X i := DVRQuot (O i) (F i).depth
    let T := fun i : Fin (n+1) => F i.succ
    let Z := TotalRing T
    let e := Fin.consEquiv X
    let f := quadratic (F 0).a (F 0).b (F 0).c
    let G := fun a b : X 0×Z => (f a.1 b.1,fullForm T a.2 b.2)
    let CZ := stabilityConstant T
    let CX := 16*(residueOrder (O 0):ℝ)^2
    let E := deficit (fullForm F) α.weight β.weight
    have nonneg : 0≤E := by
      have h := rigidity_image_bound F α.weight β.weight α.nonneg β.nonneg
      rw [α.total,β.total,one_mul] at h
      exact sub_nonneg.mpr h
    have cx17 : 17≤CX := by
      have Q : (19:ℝ)≤residueOrder (O 0) := by exact_mod_cast (F 0).largeOrder
      dsimp [CX]; nlinarith [sq_nonneg ((residueOrder (O 0):ℝ)-1)]
    have cz17 : 17≤CZ := constant_large T
    have inner (a b : Law Z) : jointDistance (allowedIdeals T) a.weight b.weight ≤ CZ*deficit (fullForm T) a.weight b.weight := by
      obtain ⟨s,hs,bd⟩ := ih T a b
      exact (jointDistance_le (allowedIdeals T) (I:=idealSet T s) ⟨s,hs,rfl⟩ a.weight b.weight).trans bd
    have hasIdeal : ∃ J∈allowedIdeals T,J.Nonempty :=
      ⟨_,⟨fun _=>0,by simp,rfl⟩,idealSet_nonempty T _⟩
    obtain ⟨j,hj,J,⟨s,hs,rfl⟩,bound⟩ := factor_stability_step (F 0) (fullForm T)
      (rigidity_image_bound T) (allowedIdeals T) hasIdeal CZ (by linarith only [cz17]) inner
      (pullLaw e α) (pullLaw e β)
    let v : Fin ((n+1)+1) → ℕ := Fin.cons j s
    let I : Set (X 0×Z) := (dvrIdeal (O 0) (F 0).depth j : Set (X 0)) ×ˢ idealSet T s
    have mem (x : X 0×Z) : x∈I ↔ e x∈idealSet F v := by
      constructor
      · rintro ⟨hx,hy⟩ i
        cases i using Fin.cases with
        | zero => exact hx
        | succ i => exact hy i
      · intro hx;exact ⟨hx 0,fun i=>hx i.succ⟩
    have comp (x y : X 0×Z) : fullForm F (e x) (e y)=e (G x y) := by
      funext i
      cases i using Fin.cases <;> rfl
    have constant : stabilityConstant F=6*CX*CZ := by
      unfold CZ CX stabilityConstant
      rw [show n+1+1-1=n+1 by omega,show n+1-1=n by omega,pow_succ (6:ℝ) n,Fin.prod_univ_succ]
      ring
    refine ⟨v,?_,?_⟩
    · intro i
      cases i using Fin.cases with
      | zero => exact hj
      | succ i => exact hs i
    · change l1 (pullLaw e α).weight (uniformOn I)+l1 (pullLaw e β).weight (uniformOn I) ≤
        (17*CX+8*CZ+4*CX*CZ)*deficit G (pullLaw e α).weight (pullLaw e β).weight at bound
      rw [distance_equiv e α mem,distance_equiv e β mem,deficit_equiv e G (fullForm F) comp] at bound
      rw [constant]
      exact bound.trans (mul_le_mul_of_nonneg_right (merge_constant cx17 cz17) nonneg)

/-- Theorem 2. Uniform in quotient depths, for arbitrary joint row and column laws. -/
theorem stability {r : ℕ} {O : Fin r→Type*} [∀ i,CommRing (O i)] [∀ i,IsDomain (O i)]
    [∀ i,IsDiscreteValuationRing (O i)] (F : ∀ i,Factor (O i)) (hr : 0<r)
    (α β : Law (TotalRing F)) :
    jointDistance (allowedIdeals F) α.weight β.weight ≤
      min 4 ((6:ℝ)^(r-1)*(∏ i,16*(residueOrder (O i):ℝ)^2)*deficit (fullForm F) α.weight β.weight) := by
  obtain ⟨n,rfl⟩ := Nat.exists_eq_succ_of_ne_zero hr.ne'
  obtain ⟨s,hs,bound⟩ := stability_witness n F α β
  let U := uniformLawOn (idealSet F s) (idealSet_nonempty F s)
  have h := jointDistance_le (allowedIdeals F) ⟨s,hs,rfl⟩ α.weight β.weight
  apply le_min _ (h.trans bound)
  have a : l1 α.weight (uniformOn (idealSet F s))≤2 := l1_le_two α U
  have b : l1 β.weight (uniformOn (idealSet F s))≤2 := l1_le_two β U
  exact h.trans (by linarith only [a,b])

/-- Corollary 13, with a common allowed comparison ideal for both input sets. -/
theorem corollary13 {r : ℕ} {O : Fin r→Type*} [∀ i,CommRing (O i)] [∀ i,IsDomain (O i)]
    [∀ i,IsDiscreteValuationRing (O i)] (F : ∀ i,Factor (O i)) (hr : 0<r)
    (B C : Set (TotalRing F)) (hb : B.Nonempty) (hc : C.Nonempty) :
    let δ := (Fintype.card (TotalRing F)*setSize (Set.image2 (fullForm F) B C))/(setSize B*setSize C)-1
    let c := (6:ℝ)^(r-1)*∏ i,16*(residueOrder (O i):ℝ)^2
    ∃ I ∈ allowedIdeals F, setError B I+setError C I ≤ min 4 (c*δ) ∧
      setSize (B ∆ I)/max (setSize B) (setSize I)+setSize (C ∆ I)/max (setSize C) (setSize I) ≤ min 4 (c*δ) :=
  corollary13_of_stability F (stability F hr) B C hb hc

/-- At any fixed admissible depth-one list the error can be arbitrarily small
and positive while the distance-to-deficit ratio remains exactly 4/q₁. -/
theorem stability_sharp_at_zero {r : ℕ} {O : Fin (r+1) → Type*} [∀ i,CommRing (O i)]
    [∀ i,IsDomain (O i)] [∀ i,IsDiscreteValuationRing (O i)] (F : ∀ i,Factor (O i))
    (depth : ∀ i,(F i).depth=1) (ε : ℝ) (positive : 0<ε) :
    ∃ α β : Law (TotalRing F),
      let E := deficit (fullForm F) α.weight β.weight
      0<E ∧ E<ε ∧ jointDistance (allowedIdeals F) α.weight β.weight=4*E/(residueOrder (O 0):ℝ) := by
  let q : ℝ := residueOrder (O 0)
  have qlarge : 19≤q := by dsimp [q];exact_mod_cast (F 0).largeOrder
  have qpos : 0<q := by linarith
  let h := min (1/2:ℝ) (ε/q)
  have h0 : 0<h := lt_min (by norm_num) (div_pos positive qpos)
  have h1 : h<1 := lt_of_le_of_lt (min_le_left ..) (by norm_num)
  have p := FieldPerturbation.proposition11_depth_one F depth h h0 h1
  let μ : ∀ i,Law (DVRQuot (O i) (F i).depth) :=
    Fin.cons (FieldPerturbation.spike h h0 h1) (fun i=>countingLaw (DVRQuot (O i.succ) (F i.succ).depth))
  let ν := fun i=>countingLaw (DVRQuot (O i) (F i).depth)
  refine ⟨piLaw μ,piLaw ν,?_,?_,p.2.2⟩
  · rw [p.1]
    exact div_pos (mul_pos h0 (show 0<q-1 by linarith)) (by norm_num)
  · rw [p.1]
    have cap := (le_div_iff₀ qpos).mp (show h≤ε/q from min_le_right ..)
    change h*(q-1)/2<ε
    linarith only [cap,h0,positive]

end SplitRigidity
