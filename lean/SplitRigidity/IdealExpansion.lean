import SplitRigidity.Coarea
import SplitRigidity.FiniteProduct
import SplitRigidity.Reduction
import SplitRigidity.RowDVR
import SplitRigidity.CoordinateSelector

open scoped BigOperators
open SplitRigidity.LocalCriterion

namespace SplitRigidity

variable {R : Type*} [Fintype R]

theorem setSize_eq_natCard (S : Set R) : setSize S = (Nat.card S : ℝ) := by
  classical
  unfold setSize
  rw [Set.toFinset_card,Nat.card_eq_fintype_card]

/-- Counting mass in an ambient uniform-on-I law counts the intersection with I. -/
theorem mass_uniformLawOn (I : Set R) (hi : I.Nonempty) (S : Set R) :
    mass (uniformLawOn I hi) S = setSize (S ∩ I) / setSize I := by
  classical
  calc
    _ = ∑ x, if x ∈ S ∩ I then (setSize I)⁻¹ else 0 := by
      unfold mass
      apply Finset.sum_congr rfl
      intro x _
      by_cases hx : x ∈ S <;> by_cases hy : x ∈ I <;>
        simp [hx,hy,uniformLawOn,uniformOn_of_mem,uniformOn_of_notMem]
    _ = _ := by
      rw [← Finset.sum_filter,Finset.sum_const,nsmul_eq_mul,div_eq_mul_inv]
      congr 1
      unfold setSize
      apply congrArg (fun s : Finset R => (s.card : ℝ))
      ext; simp

omit [Fintype R] in
/-- No factorization of the first-input set is imposed by this identity. -/
theorem fwd_idealRows (F : R → R → R) (I S : Set R) :
    fwd (idealRows F I) S = Set.image2 F (S ∩ I) I := by
  ext t
  constructor
  · rintro ⟨x,hx,hI,y,hy,hf⟩
    exact ⟨x,⟨hx,hI⟩,y,hy,hf⟩
  · rintro ⟨x,⟨hx,hi⟩,y,hy,hf⟩
    exact ⟨x,hx,hi,y,hy,hf⟩

/-- Transfer between the paper's cardinality statement on S ⊆ I and the ambient
finite-probability formulation used by `supported_l1_le_two_deficit`. -/
theorem fwdBound_idealRows_iff_counts (F : R → R → R) (I L : Set R)
    (hi : I.Nonempty) (hl : L.Nonempty) (hout : Set.image2 F I I ⊆ L) :
    FwdBound (idealRows F I) (uniformLawOn I hi) (uniformLawOn L hl) ↔
      ∀ S : Set R, S ⊆ I → 1-(1-(Nat.card S : ℝ)/Nat.card I)^2 ≤
        (Nat.card (Set.image2 F S I) : ℝ)/Nat.card L := by
  have img {S : Set R} (hsi : S ⊆ I) : Set.image2 F S I ⊆ L :=
    fun _ ⟨x,hx,y,hy,he⟩ => hout ⟨x,hsi hx,y,hy,he⟩
  constructor
  · intro h S hsi
    have w := h S
    simpa only [mass_uniformLawOn, fwd_idealRows, Set.inter_eq_left.mpr hsi,
      Set.inter_eq_left.mpr (img hsi),setSize_eq_natCard] using w
  · intro h S
    have hsi : S ∩ I ⊆ I := Set.inter_subset_right
    have w := h (S ∩ I) hsi
    simpa only [mass_uniformLawOn,fwd_idealRows,Set.inter_eq_left.mpr (img hsi),setSize_eq_natCard] using w

/-- Uniform probability on the whole of a nonempty finite type. -/
noncomputable def countingLaw (X : Type*) [Fintype X] [Nonempty X] : Law X :=
  uniformLawOn Set.univ Set.univ_nonempty

theorem countingLaw_weight (X : Type*) [Fintype X] [Nonempty X] (x : X) :
    (countingLaw X).weight x = (Nat.card X : ℝ)⁻¹ := by
  classical
  change uniformOn Set.univ x = _
  rw [uniformOn_of_mem (Set.mem_univ x)]
  simp [setSize,Nat.card_eq_fintype_card]

theorem mass_countingLaw (X : Type*) [Fintype X] [Nonempty X] (S : Set X) :
    mass (countingLaw X) S = (Nat.card S : ℝ) / Nat.card X := by
  classical
  unfold countingLaw
  rw [mass_uniformLawOn,Set.inter_univ,setSize_eq_natCard]
  congr 1
  simp [setSize,Nat.card_eq_fintype_card]

private theorem count_flags (S : Set R) : (∑ x, flag S x) = (Nat.card S : ℝ) := by
  classical
  unfold flag
  rw [← Finset.sum_filter, Finset.sum_const,nsmul_eq_mul,mul_one]
  rw [← setSize_eq_natCard S]
  unfold setSize
  apply congrArg (fun s : Finset R => (s.card : ℝ))
  ext; simp

/-- Uniform mass is preserved under pullback by a map with positive constant
fiber size. The factor m cancels for every set, including correlated sets. -/
theorem countingLaw_preimage {A B : Type*} [Fintype A] [Fintype B] [Nonempty A] [Nonempty B]
    (f : A → B) {m : ℕ} (hm : 0 < m) (hsize : ∀ b, Nat.card {a // f a=b} = m) (S : Set B) :
    mass (countingLaw A) (f ⁻¹' S) = mass (countingLaw B) S := by
  classical
  have sumEq (g : B → ℝ) : (∑ a, g (f a)) = (m : ℝ)*∑ b, g b := by
    apply le_antisymm (balanced_sum f m hsize (g ∘ f) g (fun _ => le_rfl))
    have neg := balanced_sum f m hsize (fun a => -g (f a)) (fun b => -g b) (fun _ => le_rfl)
    simpa only [Finset.sum_neg_distrib,mul_neg,neg_le_neg_iff] using neg
  have cAll := sumEq (fun _ => 1)
  simp only [Finset.sum_const,Finset.card_univ,nsmul_eq_mul,mul_one] at cAll
  have cSet : (Nat.card (f ⁻¹' S) : ℝ) = (m : ℝ)*Nat.card S := by
    rw [← count_flags, ← count_flags, ← sumEq]
    apply Finset.sum_congr rfl
    intro a _
    simp only [flag,Set.mem_preimage]
  rw [mass_countingLaw,mass_countingLaw,cSet,Nat.card_eq_fintype_card,Nat.card_eq_fintype_card,cAll]
  have hmr : (m : ℝ) ≠ 0 := by exact_mod_cast hm.ne'
  rw [mul_div_mul_left _ _ hmr,Nat.card_eq_fintype_card]

/-- Lift a uniform inverse-neighborhood bound through a balanced row reduction
and a bijective output identification. Only the lifting direction for edges is required. -/
theorem invBound_counting_lift {A B X T : Type*} [Fintype A] [Fintype B] [Fintype X] [Fintype T]
    [Nonempty A] [Nonempty B] [Nonempty X] [Nonempty T]
    {r : X → T → Prop} {r' : A → B → Prop} (f : A → X) {m : ℕ} (hm : 0 < m)
    (hsize : ∀ x, Nat.card {a // f a=x} = m) (e : B ≃ T)
    (hlift : ∀ a b, r (f a) (e b) → r' a b)
    (h : InvBound r (countingLaw X) (countingLaw T)) : InvBound r' (countingLaw A) (countingLaw B) := by
  classical
  intro S
  let V := e '' S
  have he : mass (countingLaw B) S = mass (countingLaw T) V := by
    have hS : e ⁻¹' V = S := e.preimage_image S
    rw [← hS]
    apply mass_preimage_equiv
    intro b
    simp only [countingLaw_weight,Nat.card_congr e]
  have sub : f ⁻¹' inv r V ⊆ inv r' S := by
    rintro a ⟨_,⟨b,hb,rfl⟩,hed⟩
    exact ⟨b,hb,hlift a b hed⟩
  rw [he]
  exact (h V).trans ((countingLaw_preimage f hm hsize (inv r V)).symm.le.trans (mass_mono _ sub))

/-- Coordinatewise membership, allowing an arbitrary set to be tested inside the box. -/
def coordSet {n : ℕ} {A : Fin n → Type*} (I : ∀ i, Set (A i)) : Set ((i : Fin n) → A i) :=
  {x | ∀ i, x i ∈ I i}

private def coordEquiv {n : ℕ} {A : Fin n → Type*} (I : ∀ i, Set (A i)) :
    coordSet I ≃ ((i : Fin n) → I i) where
  toFun x i := ⟨x.val i, x.property i⟩
  invFun x := ⟨fun i => (x i).val, fun i => (x i).property⟩
  left_inv _ := rfl
  right_inv _ := rfl

theorem coordSet_nonempty {n : ℕ} {A : Fin n → Type*} (I : ∀ i, Set (A i))
    (hi : ∀ i, (I i).Nonempty) : (coordSet I).Nonempty :=
  ⟨fun i => (hi i).choose, fun i => (hi i).choose_spec⟩

theorem coordSet_size {n : ℕ} {A : Fin n → Type*} [∀ i, Fintype (A i)] (I : ∀ i, Set (A i)) :
    setSize (coordSet I) = ∏ i, setSize (I i) := by
  classical
  simp only [setSize_eq_natCard, Nat.card_congr (coordEquiv I), Nat.card_pi, Nat.cast_prod]

theorem piLaw_uniform_weight {n : ℕ} {A : Fin n → Type*} [∀ i, Fintype (A i)]
    (I : ∀ i, Set (A i)) (hi : ∀ i, (I i).Nonempty) (x : (i : Fin n) → A i) :
    (piLaw (fun i => uniformLawOn (I i) (hi i))).weight x =
      (uniformLawOn (coordSet I) (coordSet_nonempty I hi)).weight x := by
  classical
  change (∏ i, uniformOn (I i) (x i)) = uniformOn (coordSet I) x
  by_cases hx : x ∈ coordSet I
  · have hall (i) : x i ∈ I i := hx i
    simp only [uniformOn_of_mem hx, uniformOn_of_mem (hall _), coordSet_size,Finset.prod_inv_distrib]
  · have nx : ¬ ∀ i, x i ∈ I i := hx
    obtain ⟨i,hn⟩ := not_forall.mp nx
    rw [uniformOn_of_notMem hx]
    exact Finset.prod_eq_zero (Finset.mem_univ i) (uniformOn_of_notMem hn)

/-- Product image bound under uniform ideal laws. The tested output set and
hence the resulting first-input set may have arbitrary coordinate dependence. -/
theorem idealRows_product {n : ℕ} {A : Fin n → Type*} [∀ i, Fintype (A i)]
    (F : ∀ i, A i → A i → A i) (I L : ∀ i, Set (A i))
    (hi : ∀ i, (I i).Nonempty) (hl : ∀ i, (L i).Nonempty)
    (hlocal : ∀ i, InvBound (idealRows (F i) (I i))
      (uniformLawOn (I i) (hi i)) (uniformLawOn (L i) (hl i))) :
    InvBound (idealRows (fun x y i => F i (x i) (y i)) (coordSet I))
      (uniformLawOn (coordSet I) (coordSet_nonempty I hi))
      (uniformLawOn (coordSet L) (coordSet_nonempty L hl)) := by
  let r := fun i => idealRows (F i) (I i)
  have H := invBound_finProduct r _ _ hlocal
  apply invBound_transport (Equiv.refl _) (Equiv.refl _) (piLaw_uniform_weight I hi) (piLaw_uniform_weight L hl) _ H
  intro x t
  constructor
  · intro hh
    have hxe (i) : x i ∈ I i := (hh i).1
    choose y hmem hval using fun i => (hh i).2
    exact ⟨hxe,y,hmem,funext hval⟩
  · rintro ⟨hx,y,hy,he⟩ i
    exact ⟨hx i,y i,hy i,congrFun he i⟩

private def sliceEquiv (I S : Set R) : (Subtype.val ⁻¹' S : Set I) ≃ (S ∩ I : Set R) where
  toFun x := ⟨x.val.val,x.property,x.val.property⟩
  invFun x := ⟨⟨x.val,x.property.2⟩,x.property.1⟩
  left_inv _ := rfl
  right_inv _ := rfl

theorem mass_subtype_uniform (I S : Set R) (hi : I.Nonempty) [Fintype I] [Nonempty I] :
    mass (countingLaw I) (Subtype.val ⁻¹' S) = mass (uniformLawOn I hi) S := by
  rw [mass_countingLaw,mass_uniformLawOn,setSize_eq_natCard,setSize_eq_natCard,Nat.card_congr (sliceEquiv I S)]

/-- A bound on the uniform source/output subtypes gives the ambient-body bound
by pulling back arbitrary target sets and comparing their inverse neighborhoods. -/
theorem invBound_of_subtype {r : R → R → Prop} (I L : Set R) (hi : I.Nonempty) (hl : L.Nonempty)
    [Fintype I] [Fintype L] [Nonempty I] [Nonempty L]
    (h : InvBound (fun (x : I) (t : L) => r x.val t.val) (countingLaw I) (countingLaw L)) :
    InvBound r (uniformLawOn I hi) (uniformLawOn L hl) := by
  intro S
  have sub : inv (fun (x : I) (t : L) => r x.val t.val) (Subtype.val ⁻¹' S) ⊆
      Subtype.val ⁻¹' inv r S := by
    rintro x ⟨t,ht,he⟩
    exact ⟨t.val,ht,he⟩
  rw [← mass_subtype_uniform L S hl, ← mass_subtype_uniform I (inv r S) hi]
  exact (h _).trans (mass_mono _ sub)

section DVR
open IsLocalRing
variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
local notation "P" => maximalIdeal O

/-- The positive-depth row count supplies precisely the singleton premise
of the square-root expansion criterion. -/
theorem factor_singleton_mass (f : Factor O) [Fintype (DVRQuot O f.depth)] (t : DVRQuot O f.depth) :
    (1/3 : ℝ) ≤ mass (countingLaw (DVRQuot O f.depth))
      (inv (fun x u => ∃ y, quadratic f.a f.b f.c x y=u) {t}) := by
  have eq : inv (fun x u => ∃ y, quadratic f.a f.b f.c x y=u) {t} =
      {x | ∃ y, quadratic f.a f.b f.c x y=t} := by ext; simp [inv]
  rw [mass_countingLaw,eq]
  apply le_trans _ (Row.factor_row_density f t)
  have hq : (19 : ℝ) ≤ residueOrder O := by exact_mod_cast f.largeOrder
  apply (div_le_div_iff₀ (by norm_num) (by linarith)).mpr
  linarith

/-- Reducing a covered quadratic to any smaller positive depth preserves all
factor hypotheses, including the very same nonzero discriminant root. -/
def Factor.reduce (f : Factor O) (n : ℕ) (hn : 0<n) (hle : n≤f.depth) : Factor O where
  depth := n
  positive := hn
  oddOrder := f.oddOrder
  largeOrder := f.largeOrder
  a := Ideal.Quotient.factorPow P hle f.a
  b := Ideal.Quotient.factorPow P hle f.b
  c := Ideal.Quotient.factorPow P hle f.c
  unitA := f.unitA.map _
  unitC := f.unitC.map _
  split := by
    obtain ⟨d,hd,he⟩ := f.split
    refine ⟨d,hd,he.trans ?_⟩
    simp only [Ideal.Quotient.factorPow,map_sub,map_pow,map_mul,map_ofNat,Ideal.Quotient.factor_comp_apply]

/-- The residue field of any positive-depth quotient has the original residue order.
This statement accepts the caller's local ring and counting instances. -/
theorem factor_residue_facts (f : Factor O) [IsLocalRing (DVRQuot O f.depth)]
    [Fintype (ResidueField (DVRQuot O f.depth))] :
    Fintype.card (ResidueField (DVRQuot O f.depth)) = residueOrder O ∧
    (2 : ResidueField (DVRQuot O f.depth)) ≠ 0 ∧
    19 ≤ Fintype.card (ResidueField (DVRQuot O f.depth)) := by
  let S := DVRQuot O f.depth
  let φ : S →+* ResidueField O := Ideal.Quotient.factor (Ideal.pow_le_self (I:=P) f.positive.ne')
  have hφ : Function.Surjective φ := Ideal.Quotient.factor_surjective _
  let e : ResidueField S ≃+* ResidueField O :=
    (Ideal.quotEquivOfEq (ker_eq_maximalIdeal φ hφ).symm).trans (φ.quotientKerEquivOfSurjective hφ)
  have hcard : Fintype.card (ResidueField S) = residueOrder O := by
    rw [← Nat.card_eq_fintype_card, Nat.card_congr e.toEquiv]; rfl
  rw [hcard]
  refine ⟨rfl,?_,f.largeOrder⟩
  apply Ring.two_ne_zero
  intro hc
  have he := FiniteField.even_card_of_char_two hc
  rw [hcard] at he
  obtain ⟨j,hj⟩ := f.oddOrder
  omega

/-- Row density on the very same difference-of-squares relation used by the
normalized spectral kernel. -/
theorem factor_normalized_singleton (f : Factor O) [Fintype (DVRQuot O f.depth)]
    (t : DVRQuot O f.depth) : (1/3 : ℝ) ≤ mass (countingLaw (DVRQuot O f.depth))
      (inv (fun x u => ∃ y, y^2-x^2=u) {t}) := by
  have hunit := two_unit_upstairs (O:=O) (lt_of_lt_of_le (by decide : 0<19) f.largeOrder) f.oddOrder
  have hne : (2 : ResidueField O) ≠ 0 := by
    simpa only [map_ofNat] using (residue_ne_zero_iff_isUnit _).mpr hunit
  let g : Factor O :=
    {f with a := -1, b := 0, c := 1, unitA := isUnit_one.neg, unitC := isUnit_one
            split := ⟨2,hne,by norm_num; exact (map_ofNat _ _).symm⟩}
  have hg := @factor_singleton_mass O _ _ _ g (inferInstance : Fintype (DVRQuot O f.depth)) t
  simpa [g,quadratic,sub_eq_add_neg,add_comm] using hg

/-- Actual uniform ideal expansion at depth k=2s+n follows from expansion
on the reduced quotient. The source map has q^s points per fiber. -/
theorem invBound_ideal_of_reduction (s n k : ℕ) (hk : k=s+(s+n)) (hle : n≤k)
    (hq : 0 < residueOrder O) [Fintype (DVRQuot O k)] [Fintype (DVRQuot O n)]
    (a b c : DVRQuot O k)
    (hred : let red := Ideal.Quotient.factorPow P hle
      InvBound (fun x t => ∃ y, quadratic (red a) (red b) (red c) x y=t)
        (countingLaw (DVRQuot O n)) (countingLaw (DVRQuot O n))) :
    InvBound (idealRows (quadratic a b c) (dvrIdeal O k s))
      (uniformLawOn (dvrIdeal O k s) ⟨0,(dvrIdeal O k s).zero_mem⟩)
      (uniformLawOn (dvrIdeal O k (s+s)) ⟨0,(dvrIdeal O k (s+s)).zero_mem⟩) := by
  classical
  subst k
  obtain ⟨π,hπ⟩ := IsDiscreteValuationRing.exists_irreducible O
  let e : DVRQuot O n ≃ dvrIdeal O (s+(s+n)) (s+s) :=
    (Equiv.ofInjective _ (outputEmbedding_injective π hπ s n)).trans
      (Equiv.setCongr (outputEmbedding_range π hπ s n))
  apply invBound_of_subtype
  apply invBound_counting_lift (rowReduction π hπ s n) (pow_pos hq s)
    (rowReduction_fibers π hπ s n) e.symm _ hred
  rintro x t ⟨z,hz⟩
  obtain ⟨y,hy⟩ := rowReduction_surjective π hπ s n z
  refine ⟨x.property,y.val,y.property,?_⟩
  change formEval a b c x y=_
  rw [reduced_form π hπ,hy]
  exact (congrArg (outputEmbedding π hπ s n) hz).trans
    (congrArg Subtype.val (e.apply_symm_apply t))

/-- Multiplication by units permutes rows and outputs. In a fixed original row,
the column transformation is an affine permutation with slope -2uv. This gives the
difference-of-squares relation on the same finite ring, for every target set. -/
theorem factor_of_normalized (f : Factor O) [Fintype (DVRQuot O f.depth)]
    (h : InvBound (fun x t : DVRQuot O f.depth => ∃ y, y^2-x^2=t)
      (countingLaw _) (countingLaw _)) :
    InvBound (fun x t => ∃ y, quadratic f.a f.b f.c x y=t)
      (countingLaw (DVRQuot O f.depth)) (countingLaw (DVRQuot O f.depth)) := by
  let S := DVRQuot O f.depth
  obtain ⟨u,v,huv,hsplit⟩ := Row.factor_split_units f
  have h2 : IsUnit (2 : S) := by
    simpa only [map_ofNat] using (two_unit_upstairs (O:=O)
      (lt_of_lt_of_le (by decide : 0<19) f.largeOrder) f.oddOrder).map (Ideal.Quotient.mk (P^f.depth))
  let B : Sˣ := h2.unit*u*v
  let W : Sˣ := h2.unit*B*f.unitA.unit⁻¹
  let ex : S ≃ S := huv.unit.mulLeft
  let et : S ≃ S := W.mulLeft
  let col (x y : S) := ((u:S)+v)*x-(B:S)*y
  have Bval : (B:S)=2*(u:S)*v := by simp only [B,Units.val_mul,h2.unit_spec]
  have Wval : (W:S)*f.a = 4*(u:S)*v := by
    change (↑(h2.unit*B) * (↑f.unitA.unit⁻¹:S))*f.a=_
    rw [mul_assoc, f.unitA.val_inv_mul,mul_one,Units.val_mul,h2.unit_spec,Bval]
    ring
  have identity (x y : S) : (col x y)^2-(ex x)^2=et (quadratic f.a f.b f.c x y) := by
    change (col x y)^2-((huv.unit:S)*x)^2=(W:S)*_
    rw [hsplit,← mul_assoc,← mul_assoc,Wval,huv.unit_spec]
    dsimp only [col]
    rw [Bval]
    ring
  have edge (x t : S) : (∃ y, quadratic f.a f.b f.c x y=t) ↔ ∃ Y, Y^2-(ex x)^2=et t := by
    constructor
    · rintro ⟨y,rfl⟩
      exact ⟨col x y,identity x y⟩
    · rintro ⟨Y,hY⟩
      obtain ⟨y,hy⟩ := B.mulLeft.surjective (((u:S)+v)*x-Y)
      have hy' : col x y=Y := by change (B:S)*y=_ at hy; simp [col,hy]
      exact ⟨y,et.injective ((identity x y).symm.trans (hy' ▸ hY))⟩
  apply invBound_transport ex.symm et.symm (fun _ => by simp only [countingLaw_weight])
    (fun _ => by simp only [countingLaw_weight]) _ h
  intro x t
  simpa only [Equiv.apply_symm_apply] using (edge (ex.symm x) (et.symm t)).symm

/-- The one positive-depth statement needed from the local calculation. -/
def PositiveDepthExpansion (O : Type*) [CommRing O] [IsDomain O] [IsDiscreteValuationRing O] : Prop :=
  ∀ (f : Factor O) [Fintype (DVRQuot O f.depth)],
    InvBound (fun x t => ∃ y, quadratic f.a f.b f.c x y=t)
      (countingLaw (DVRQuot O f.depth)) (countingLaw (DVRQuot O f.depth))

theorem factor_ideal_invBound (f : Factor O) (s : ℕ) (hs : 2*s≤f.depth)
    [Fintype (DVRQuot O f.depth)] (h : PositiveDepthExpansion O) :
    InvBound (idealRows (quadratic f.a f.b f.c) (dvrIdeal O f.depth s))
      (uniformLawOn (dvrIdeal O f.depth s) ⟨0,Ideal.zero_mem _⟩)
      (uniformLawOn (dvrIdeal O f.depth (s+s)) ⟨0,Ideal.zero_mem _⟩) := by
  let n := f.depth-2*s
  have hn : n≤f.depth := Nat.sub_le ..
  have hk : f.depth=s+(s+n) := by dsimp [n]; omega
  have hq : 0<residueOrder O := lt_of_lt_of_le (by decide : 0<19) f.largeOrder
  letI : Fintype (DVRQuot O n) := @Fintype.ofFinite _ (finite_dvrQuot hq n)
  apply invBound_ideal_of_reduction s n _ hk hn hq _ _ _
  dsimp only
  by_cases hp : 0<n
  · exact @h (f.reduce n hp hn) (inferInstance : Fintype (DVRQuot O n))
  · have hz : n=0 := Nat.eq_zero_of_not_pos hp
    haveI : Subsingleton (DVRQuot O n) := Fintype.card_le_one_iff_subsingleton.mp (by rw [← Nat.card_eq_fintype_card,dvrQuot_card,hz,pow_zero])
    intro S
    rcases S.eq_empty_or_nonempty with rfl | ⟨t,ht⟩
    · simpa only [mass_empty, Real.sqrt_zero] using mass_nonneg _ _
    · have all : inv (fun x u => ∃ y, quadratic
          (Ideal.Quotient.factorPow P hn f.a) (Ideal.Quotient.factorPow P hn f.b)
          (Ideal.Quotient.factorPow P hn f.c) x y=u) S=Set.univ :=
          Set.eq_univ_iff_forall.mpr (fun _ => ⟨t,ht,0,Subsingleton.elim _ _⟩)
      rw [all,mass_univ]
      exact (Real.sqrt_le_sqrt (mass_le_one _ _)).trans_eq Real.sqrt_one

end DVR

variable {r : ℕ} {O : Fin r → Type*} [∀ i, CommRing (O i)] [∀ i, IsDomain (O i)]
    [∀ i, IsDiscreteValuationRing (O i)] (F : ∀ i, Factor (O i))

/-- The two lifted inputs have output in the ideal at twice the input valuation. -/
theorem idealSet_image_subset (s : Fin r → ℕ) :
    Set.image2 (fullForm F) (idealSet F s) (idealSet F s) ⊆ idealSet F (fun i => 2*s i) := by
  rintro _ ⟨x,hx,y,hy,rfl⟩ i
  let L := dvrIdeal (O i) (F i).depth (s i+s i)
  simpa only [two_mul,fullForm,quadratic,pow_two,mul_assoc] using L.add_mem
    (L.add_mem (L.mul_mem_left (F i).a (mul_mem_ideal_power (hx i) (hx i)))
      (L.mul_mem_left (F i).b (mul_mem_ideal_power (hx i) (hy i))))
    (L.mul_mem_left (F i).c (mul_mem_ideal_power (hy i) (hy i)))

/-- Heterogeneous product ideals and arbitrary internally correlated subsets.
Only the local positive-depth one-factor estimate is used as input. -/
theorem interior_of_positive_depth (s : Fin r → ℕ) (hs : ∀ i, 2*s i≤(F i).depth)
    (localBound : ∀ i, PositiveDepthExpansion (O i)) :
    FwdBound (idealRows (fullForm F) (idealSet F s))
      (uniformLawOn (idealSet F s) ⟨0,fun _ => Ideal.zero_mem _⟩)
      (uniformLawOn (idealSet F (fun i => 2*s i)) ⟨0,fun _ => Ideal.zero_mem _⟩) := by
  apply (invBound_iff_fwdBound _ _ _).mp
  let I (i : Fin r) : Set (DVRQuot (O i) (F i).depth) := dvrIdeal (O i) (F i).depth (s i)
  let L (i : Fin r) : Set (DVRQuot (O i) (F i).depth) := dvrIdeal (O i) (F i).depth (s i+s i)
  have hi (i) : (I i).Nonempty := ⟨0,Ideal.zero_mem _⟩
  have hl (i) : (L i).Nonempty := ⟨0,Ideal.zero_mem _⟩
  have H (i) := factor_ideal_invBound (F i) (s i) (hs i) (localBound i)
  have Hprod := idealRows_product (A:=fun i => DVRQuot (O i) (F i).depth)
    (fun i => quadratic (F i).a (F i).b (F i).c) I L hi hl H
  simpa only [two_mul] using Hprod

end SplitRigidity
