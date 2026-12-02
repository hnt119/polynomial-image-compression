import SplitRigidity.SingularEnvelope
import SplitRigidity.RigidityLower
import SplitRigidity.Stability

/-! Equality in the weighted image inequality and in its finite-set specialization. -/
open Finset
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity
variable {X : Type*} [Fintype X]

private theorem total_indicator (B : Set X) (u : ℝ) :
    (∑ x,B.indicator (fun _ => u) x) = setSize B*u := by
  classical
  simpa only [Set.indicator_apply] using sum_const_on B u

/-- The fiber maximum of two constant weights on sets is their product on the image. -/
theorem phi_indicator (F : X→X→X) (B C : Set X) (u v : ℝ) (hu : 0≤u) (hv : 0≤v) :
    phi F (B.indicator (fun _ => u)) (C.indicator (fun _ => v)) =
      Fintype.card X*setSize (Set.image2 F B C)*(u*v) := by
  classical
  let a := B.indicator (fun _ => u)
  let b := C.indicator (fun _ => v)
  let D := Set.image2 F B C
  have fiber (t : X) : fiberMax F a b t=if t∈D then u*v else 0 := by
    by_cases ht : t∈D
    · rw [if_pos ht]
      obtain ⟨x,hx,y,hy,eq⟩ := ht
      apply le_antisymm
      · apply fiberMax_le_of_forall _ _ _ _ (mul_nonneg hu hv)
        intro x y _
        by_cases h : x∈B <;> by_cases h' : y∈C <;> simp [a,b,h,h',mul_nonneg hu hv]
      · have L := selected_le_fiberMax F a b x y
        simpa [a,b,hx,hy,eq] using L
    · rw [if_neg ht]
      apply le_antisymm _ (NNReal.coe_nonneg _)
      apply fiberMax_le_of_forall _ _ _ _ le_rfl
      intro x y eq
      by_cases hx : x∈B <;> by_cases hy : y∈C
      · exact (ht ⟨x,hx,y,hy,eq⟩).elim
      all_goals simp [a,b,hx,hy]
  change (Fintype.card X:ℝ)*(∑ t,fiberMax F a b t)=_
  simp_rw [fiber]
  rw [sum_const_on,mul_assoc]

theorem set_image_lower (F : X→X→X) (lower : ImageInequality F) (B C : Set X) :
    setSize B*setSize C≤Fintype.card X*setSize (Set.image2 F B C) := by
  let a := B.indicator (fun _ => (1:ℝ))
  let b := C.indicator (fun _ => (1:ℝ))
  have h := lower a b (fun x => Set.indicator_nonneg (fun _ _ => zero_le_one) _) (fun y => Set.indicator_nonneg (fun _ _ => zero_le_one) _)
  rw [show phi F a b=Fintype.card X*setSize (Set.image2 F B C)*(1*1) from phi_indicator F B C 1 1 zero_le_one zero_le_one] at h
  simpa only [a,b,total_indicator,mul_one] using h

private theorem weight_zero_of_total_zero (a : X→ℝ) (ha : ∀ x,0≤a x) (h : ∑ x,a x=0) : a=0 := by
  funext x
  exact le_antisymm ((single_le_sum (fun y _ => ha y) (mem_univ x)).trans_eq h) (ha x)

/-- At zero mass, equality holds for every nonnegative opposite weight. -/
theorem image_equality_zero (F : X→X→X) (a b : X→ℝ) (ha : ∀ x,0≤a x) (hb : ∀ x,0≤b x)
    (zero : (∑ x,a x)=0 ∨ (∑ y,b y)=0) :
    phi F a b=0 ∧ phi F a b=(∑ x,a x)*(∑ y,b y) := by
  have pair (x y) : a x*b y=0 := by
    rcases zero with h|h
    · simp [weight_zero_of_total_zero a ha h]
    · simp [weight_zero_of_total_zero b hb h]
  have vanish (t) : fiberMax F a b t=0 := le_antisymm
    (fiberMax_le_of_forall _ _ _ _ le_rfl fun x y _ => (pair x y).le) (NNReal.coe_nonneg _)
  have h : phi F a b=0 := by simp [phi,vanish]
  refine ⟨h,?_⟩
  rcases zero with z|z <;> simp [h,z]

private theorem eq_of_zero_l1 (a b : X→ℝ) (zero : l1 a b≤0) : a=b := by
  funext x
  exact sub_eq_zero.mp (abs_nonpos_iff.mp ((single_le_sum (fun y _ => abs_nonneg (a y-b y)) (mem_univ x)).trans zero))

variable {r : ℕ} {O : Fin r → Type*} [∀ i, CommRing (O i)] [∀ i, IsDomain (O i)]
    [∀ i, IsDiscreteValuationRing (O i)] (F : ∀ i, Factor (O i))

/-- Cardinal equality on every common allowed ideal, including the critical half-depth ideal. -/
theorem ideal_image_equality (s : Fin r → ℕ) (hs : ∀ i,2*s i≤(F i).depth) :
    Fintype.card (TotalRing F)*setSize (Set.image2 (fullForm F) (idealSet F s) (idealSet F s)) =
      setSize (idealSet F s)*setSize (idealSet F s) := by
  let L := idealSet F fun i => 2*s i
  let D := Set.image2 (fullForm F) (idealSet F s) (idealSet F s)
  have ds : setSize D ≤ setSize L := by
    simp only [setSize_eq_natCard]
    exact_mod_cast Nat.card_le_card_of_injective (Set.inclusion (idealSet_image_subset F s)) (Set.inclusion_injective _)
  have hh := (idealSet_normalizations F s hs).2
  have eq : (Fintype.card (TotalRing F):ℝ)*setSize L = setSize (idealSet F s)*setSize (idealSet F s) := by
    simp only [setSize_eq_natCard,←Nat.card_eq_fintype_card,←sq]
    exact_mod_cast hh.symm
  exact le_antisymm ((mul_le_mul_of_nonneg_left ds (Nat.cast_nonneg _)).trans_eq eq)
    (set_image_lower (fullForm F) (rigidity_image_bound F) _ _)

variable (stab : ∀ μ ν : Law (TotalRing F), jointDistance (allowedIdeals F) μ.weight ν.weight ≤
      min 4 ((6:ℝ)^(r-1)*(∏ i,16*(residueOrder (O i):ℝ)^2)*deficit (fullForm F) μ.weight ν.weight))

include stab

/-- Positive-mass equality is equivalent to positive constants on one common allowed ideal. -/
theorem image_equality_of_stability (a b : TotalRing F→ℝ) (ha : ∀ x,0≤a x) (hb : ∀ x,0≤b x)
    (pa : 0<∑ x,a x) (pb : 0<∑ y,b y) :
    phi (fullForm F) a b=(∑ x,a x)*(∑ y,b y) ↔
    ∃ I∈allowedIdeals F, ∃ u v : ℝ, 0<u ∧ 0<v ∧
      a=I.indicator (fun _ => u) ∧ b=I.indicator (fun _ => v) := by
  constructor
  · intro eq
    let A := normalizedWeights a ha pa
    let B := normalizedWeights b hb pb
    have upper := normalized_phi_le (fullForm F) a b ha hb pa pb
    rw [eq] at upper
    have phi1 : phi (fullForm F) A.weight B.weight≤1 := by
      apply (le_of_mul_le_mul_left _ (mul_pos pa pb)); simpa only [mul_one] using upper
    have de : deficit (fullForm F) A.weight B.weight≤0 := sub_nonpos.mpr phi1
    have dist := (stab A B).trans (min_le_right ..)
    have coeff : 0≤(6:ℝ)^(r-1)*(∏ i,16*(residueOrder (O i):ℝ)^2) := by positivity
    have dj := dist.trans (mul_nonpos_of_nonneg_of_nonpos coeff de)
    have ex : (allowedIdeals F).Nonempty := ⟨_,fun _ => 0,by simp,rfl⟩
    obtain ⟨I,hi,minimal⟩ := jointDistance_minimizer _ ex A.weight B.weight
    rw [minimal] at dj
    have nn (f : TotalRing F→ℝ) : 0≤l1 f (uniformOn I) := sum_nonneg fun _ _ => abs_nonneg _
    have eA := eq_of_zero_l1 A.weight (uniformOn I) (by linarith only [dj,nn B.weight])
    have eB := eq_of_zero_l1 B.weight (uniformOn I) (by linarith only [dj,nn A.weight])
    have hn : I.Nonempty := by obtain ⟨s,_,rfl⟩ := hi; exact idealSet_nonempty F s
    have flat (w : TotalRing F→ℝ) (nn : ∀ x,0≤w x) (pw : 0<∑ x,w x)
        (eqw : (normalizedWeights w nn pw).weight=uniformOn I) :
        w=I.indicator (fun _ => (∑ x,w x)/setSize I) := by
      funext x
      have point := congrFun eqw x
      change w x / (∑ x,w x)=uniformOn I x at point
      rw [div_eq_iff pw.ne'] at point
      by_cases hx : x∈I
      · simpa [hx,uniformOn_of_mem hx,div_eq_mul_inv,mul_comm] using point
      · simpa [hx,uniformOn_of_notMem hx] using point
    exact ⟨I,hi,_,_,div_pos pa (setSize_pos hn),div_pos pb (setSize_pos hn),flat a ha pa eA,flat b hb pb eB⟩
  · rintro ⟨I,⟨s,hs,rfl⟩,u,v,hu,hv,rfl,rfl⟩
    rw [phi_indicator _ _ _ _ _ hu.le hv.le,ideal_image_equality F s hs]
    simp only [total_indicator]
    ring


/-- The exact set equality cases, including an empty input paired with any set. -/
theorem sets_equality_of_stability (B C : Set (TotalRing F)) :
    Fintype.card (TotalRing F)*setSize (Set.image2 (fullForm F) B C) = setSize B*setSize C ↔
      B=∅ ∨ C=∅ ∨ ∃ I∈allowedIdeals F, B=I ∧ C=I := by
  classical
  by_cases hb : B.Nonempty
  · by_cases hc : C.Nonempty
    · have classify := image_equality_of_stability F stab
          (B.indicator (fun _ => (1:ℝ))) (C.indicator (fun _ => (1:ℝ)))
          (fun _ => Set.indicator_nonneg (fun _ _ => zero_le_one) _) (fun _ => Set.indicator_nonneg (fun _ _ => zero_le_one) _)
          (by simpa only [total_indicator,mul_one] using setSize_pos hb)
          (by simpa only [total_indicator,mul_one] using setSize_pos hc)
      rw [phi_indicator _ _ _ _ _ zero_le_one zero_le_one] at classify
      simp only [total_indicator,mul_one] at classify
      constructor
      · intro eq
        obtain ⟨I,hi,u,v,hu,hv,A,E⟩ := classify.mp eq
        have support (S : Set (TotalRing F)) (w : ℝ) (hw : 0<w)
            (e : (fun x => if x∈S then (1:ℝ) else 0)=(fun x => if x∈I then w else 0)) : S=I := by
          ext x
          have point := congrFun e x
          by_cases hs : x∈S <;> by_cases hi : x∈I <;> simp_all
        exact Or.inr (Or.inr ⟨I,hi,support B u hu (by simpa only [Set.indicator_apply] using A),support C v hv (by simpa only [Set.indicator_apply] using E)⟩)
      · rintro (h|h|⟨I,⟨s,hs,rfl⟩,rfl,rfl⟩)
        · exact (hb.ne_empty h).elim
        · exact (hc.ne_empty h).elim
        · exact ideal_image_equality F s hs
    · have z := Set.not_nonempty_iff_eq_empty.mp hc
      simp [z,setSize]
  · have z := Set.not_nonempty_iff_eq_empty.mp hb
    simp [z,setSize]

/-- The same equality in integer cardinalities, including all empty-set cases. -/
theorem sets_card_equality_of_stability (B C : Set (TotalRing F)) :
    Nat.card (TotalRing F)*Nat.card (Set.image2 (fullForm F) B C)=Nat.card B*Nat.card C ↔
      B=∅ ∨ C=∅ ∨ ∃ I∈allowedIdeals F, B=I ∧ C=I := by
  have h := sets_equality_of_stability F stab B C
  simp only [setSize_eq_natCard,←Nat.card_eq_fintype_card] at h
  exact_mod_cast h

omit stab in
/-- Every pair of finite sets satisfies the cardinality lower bound. -/
theorem rigidity_set_bound (B C : Set (TotalRing F)) :
    Nat.card B*Nat.card C≤Nat.card (TotalRing F)*Nat.card (Set.image2 (fullForm F) B C) := by
  have h := set_image_lower (fullForm F) (rigidity_image_bound F) B C
  simp only [setSize_eq_natCard,←Nat.card_eq_fintype_card] at h
  exact_mod_cast h

omit stab in
/-- Any real coefficient valid for all weights is at least the ring cardinality. -/
theorem image_multiplier_optimal (c : ℝ)
    (valid : ∀ a b : TotalRing F→ℝ, (∀ x,0≤a x) → (∀ y,0≤b y) →
      (∑ x,a x)*(∑ y,b y) ≤ c*∑ t,fiberMax (fullForm F) a b t) :
    (Fintype.card (TotalRing F):ℝ)≤c := by
  let N : ℝ := Fintype.card (TotalRing F)
  let a := fun _ : TotalRing F => (1:ℝ)
  let m := ∑ t,fiberMax (fullForm F) a a t
  have p : 0<N := by dsimp [N];exact_mod_cast Fintype.card_pos (α:=TotalRing F)
  have cap : m≤N := by
    calc
      _ ≤ ∑ _t:TotalRing F,(1:ℝ) := sum_le_sum fun t _ => fiberMax_le_of_forall _ _ _ _ zero_le_one (fun x y _ => by simp [a])
      _ = _ := by simp [N]
  have lower := rigidity_image_bound F a a (fun _ => zero_le_one) (fun _ => zero_le_one)
  have eq : N≤m := by
    apply le_of_mul_le_mul_left _ p
    simpa [a,N,m,phi] using lower
  have h := valid a a (fun _ => zero_le_one) (fun _ => zero_le_one)
  change _≤c*m at h
  rw [le_antisymm cap eq] at h
  apply le_of_mul_le_mul_right _ p
  simpa [N,a] using h

omit stab in
/-- The positive-mass equality characterization of Theorem 1. -/
theorem rigidity_equality_positive (hr : 0<r) (a b : TotalRing F→ℝ)
    (ha : ∀ x,0≤a x) (hb : ∀ x,0≤b x) (pa : 0<∑ x,a x) (pb : 0<∑ y,b y) :
    phi (fullForm F) a b=(∑ x,a x)*(∑ y,b y) ↔
    ∃ I∈allowedIdeals F, ∃ u v : ℝ, 0<u ∧ 0<v ∧
      a=I.indicator (fun _ => u) ∧ b=I.indicator (fun _ => v) :=
  image_equality_of_stability F (stability F hr) a b ha hb pa pb

omit stab in
/-- All weighted equality cases, including either input of total mass zero. -/
theorem rigidity_equality (hr : 0<r) (a b : TotalRing F→ℝ) (ha : ∀ x,0≤a x) (hb : ∀ x,0≤b x) :
    phi (fullForm F) a b=(∑ x,a x)*(∑ y,b y) ↔
      (∑ x,a x)=0 ∨ (∑ y,b y)=0 ∨ ∃ I∈allowedIdeals F, ∃ u v : ℝ, 0<u ∧ 0<v ∧
        a=I.indicator (fun _ => u) ∧ b=I.indicator (fun _ => v) := by
  by_cases pa : (∑ x,a x)=0
  · simp [pa,(image_equality_zero (fullForm F) a b ha hb (Or.inl pa)).1]
  by_cases pb : (∑ y,b y)=0
  · simp [pb,(image_equality_zero (fullForm F) a b ha hb (Or.inr pb)).1]
  simp only [pa,pb,false_or]
  exact rigidity_equality_positive F hr a b ha hb
    (lt_of_le_of_ne (sum_nonneg fun x _ => ha x) (Ne.symm pa)) (lt_of_le_of_ne (sum_nonneg fun y _ => hb y) (Ne.symm pb))

omit stab in
/-- The equality classification of Theorem 1 for finite sets. -/
theorem rigidity_set_equality (hr : 0<r) (B C : Set (TotalRing F)) :
    Nat.card (TotalRing F)*Nat.card (Set.image2 (fullForm F) B C)=Nat.card B*Nat.card C ↔
      B=∅ ∨ C=∅ ∨ ∃ I∈allowedIdeals F, B=I ∧ C=I :=
  sets_card_equality_of_stability F (stability F hr) B C

end SplitRigidity
