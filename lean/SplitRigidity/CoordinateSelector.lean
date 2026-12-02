import SplitRigidity.Valuation
import SplitRigidity.Exterior

open IsLocalRing
namespace SplitRigidity
variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
local notation "P" => maximalIdeal O

theorem two_unit_upstairs (hq : 0 < residueOrder O) (odd : Odd (residueOrder O)) :
    IsUnit (2 : O) := by
  haveI : Finite (ResidueField O) := Nat.finite_of_card_ne_zero hq.ne'
  letI : Fintype (ResidueField O) := Fintype.ofFinite _
  apply (residue_ne_zero_iff_isUnit _).mp
  rw [map_ofNat]
  apply Ring.two_ne_zero
  intro hc
  have he := FiniteField.even_card_of_char_two hc
  rw [← Nat.card_eq_fintype_card] at he
  obtain ⟨m,hm⟩ := odd
  change Nat.card (ResidueField O) = _ at hm
  omega

private theorem square_scaled (π : O) (hπ : Irreducible π) (v n : ℕ)
    (a : DVRQuot O (v+(v+n))) (x : dvrIdeal O (v+(v+n)) v) :
    a*(x : DVRQuot O _)^2 = outputEmbedding π hπ v n
        (Ideal.Quotient.factorPow P (show n ≤ v+(v+n) by omega) a *
          (rowReduction π hπ v n x)^2) := by
  simpa only [formEval,zero_mul,add_zero,map_zero] using
    (reduced_form π hπ v n a 0 0 x x)

/-- Number of roots on the entire ideal of order at least v of a square with
exact order 2v. Both the coefficient and the original row are actual elements
of the quotient ring. -/
theorem square_fiber_on_ideal {k v : ℕ} (hvk : 2*v<k) (a z : DVRQuot O k) (ha : IsUnit a)
    (hz : exactOrder k v z) (hq : 0 < residueOrder O) (odd : Odd (residueOrder O)) :
    Nat.card {x : dvrIdeal O k v // a*(x : DVRQuot O k)^2 = a*z^2} = 2*residueOrder O^v := by
  obtain ⟨n, hn⟩ : ∃ n, k=v+(v+n) ∧ 0<n := ⟨k-2*v,by omega,by omega⟩
  rcases hn with ⟨rfl,hn⟩
  obtain ⟨π,hπ⟩ := IsDiscreteValuationRing.exists_irreducible O
  let red := Ideal.Quotient.factorPow P (show n ≤ v+(v+n) by omega)
  letI : Nontrivial (DVRQuot O n) :=
    (Ideal.Quotient.factor_surjective (Ideal.pow_le_self (I:=P) hn.ne')).nontrivial
  letI : IsLocalRing (DVRQuot O n) := IsLocalRing.of_surjective' _ (Ideal.Quotient.mk_surjective (I:=P^n))
  have htwo : IsUnit (2 : DVRQuot O n) := by
    simpa using (two_unit_upstairs hq odd).map (Ideal.Quotient.mk (P^n))
  let z' : dvrIdeal O (v+(v+n)) v := ⟨z,hz.1⟩
  obtain ⟨u,hu⟩ := (exactOrder_iff_lift π hπ (by omega) z).mp hz
  have repr : z' = scaleIdealEquiv π hπ v (v+n) (Ideal.Quotient.mk _ (u:O)) :=
    Subtype.ext hu
  have hunit : IsUnit (rowReduction π hπ v n z') := by
    rw [repr]
    simpa [rowReduction,Ideal.Quotient.factorPow] using u.isUnit.map (Ideal.Quotient.mk (P^n))
  have changeSquare (x : dvrIdeal O (v+(v+n)) v) : a*(x:DVRQuot O _)^2=a*z^2 ↔
      outputEmbedding π hπ v n (red a*(rowReduction π hπ v n x)^2) =
        outputEmbedding π hπ v n (red a*(rowReduction π hπ v n z')^2) := by
    rw [←square_scaled,←square_scaled]
  exact (Nat.card_congr (Equiv.subtypeEquivRight changeSquare)).trans
    (shell_square_fibers π hπ v n hq htwo _ _ (ha.map red) hunit)

/-- The w=1 selector over the genuine manuscript coefficients and at arbitrary
allowed depths. The opposite-input witness is in the original ideal. -/
theorem good_selector (F : Factor O) (s : ℕ) (hs : 2*s ≤ F.depth) :
    ∃ sel : dvrIdeal O F.depth s → dvrIdeal O F.depth (s+s),
      (∀ t, Nat.card {x // sel x=t} = residueOrder O^s) ∧
      ∀ x : dvrIdeal O F.depth s, ∃ y : dvrIdeal O F.depth s,
        quadratic F.a F.b F.c x y = (sel x : DVRQuot O F.depth) := by
  obtain ⟨π,hπ⟩ := IsDiscreteValuationRing.exists_irreducible O
  let n := F.depth-2*s
  have hn : n ≤ F.depth := Nat.sub_le .. 
  obtain ⟨coef,u,v,hunit,hf⟩ := Row.factor_split_at_reduction F n hn
  have general (k : ℕ) (hk : k=s+(s+n)) (hle : n≤k) (a b c : DVRQuot O k)
      (split : ∀ x y, quadratic (Ideal.Quotient.factorPow P hle a)
        (Ideal.Quotient.factorPow P hle b) (Ideal.Quotient.factorPow P hle c) x y =
          (coef : DVRQuot O n) * (x-u*y)*(x-v*y)) :
      ∃ sel : dvrIdeal O k s → dvrIdeal O k (s+s),
        (∀ t, Nat.card {x // sel x=t} = residueOrder O^s) ∧ ∀ x : dvrIdeal O k s,
        ∃ y : dvrIdeal O k s, quadratic a b c x y = (sel x : DVRQuot O k) := by
    subst k
    obtain ⟨g,hg,hw⟩ := lifted_balanced_selector π hπ s n a b c coef u v hunit split
    let e : DVRQuot O n ≃ dvrIdeal O (s+(s+n)) (s+s) :=
      (Equiv.ofInjective _ (outputEmbedding_injective π hπ s n)).trans (Equiv.setCongr (outputEmbedding_range π hπ s n))
    refine ⟨fun x => e (g x),fun t => ?_,hw⟩
    exact (Nat.card_congr (Equiv.subtypeEquivRight (fun x => e.apply_eq_iff_eq_symm_apply (x:=g x) (y:=t)))).trans (hg (e.symm t))
  exact general _ (by dsimp [n]; omega) hn F.a F.b F.c hf

/-- A single selector on each original quotient. For targets outside the output
ideal its fiber is at most half the ordinary fiber bound. The proof counts the
attained square inside the unique possible valuation stratum. -/
theorem coordinate_selector (F : Factor O) (s : ℕ) (hs : 2*s ≤ F.depth) :
    ∃ sel : DVRQuot O F.depth → DVRQuot O F.depth,
      (∀ x, ∃ y ∈ dvrIdeal O F.depth s, quadratic F.a F.b F.c x y = sel x) ∧
      (∀ x, sel x ∈ dvrIdeal O F.depth (s+s) ↔ x ∈ dvrIdeal O F.depth s) ∧
      (∀ t, Nat.card {x // sel x=t} ≤ residueOrder O^s) ∧
      ∀ t ∉ dvrIdeal O F.depth (s+s), 2*Nat.card {x // sel x=t} ≤ residueOrder O^s := by
  classical
  let R := DVRQuot O F.depth
  let I := dvrIdeal O F.depth s
  let L := dvrIdeal O F.depth (s+s)
  let q := residueOrder O
  have hq : 19 ≤ q := F.largeOrder
  haveI : Finite R := finite_dvrQuot (O:=O) (by change 0<q; omega) _
  obtain ⟨g,hg,hw⟩ := good_selector F s hs
  let sel (x : R) : R := if hx : x∈I then (g ⟨x,hx⟩ : R) else F.a*x^2
  have good (x : I) : sel x = (g x : R) := by simp [sel,x.2]
  have bad {x : R} (hx : x∉I) : sel x = F.a*x^2 := dif_neg hx
  have shell {x : R} (hx : x∉I) : ∃ v<s, exactOrder F.depth v x ∧ exactOrder F.depth (v+v) (sel x) := by
    obtain ⟨v,hv,ord⟩ := exists_order_of_outside hx
    refine ⟨v,hv,ord,?_⟩
    simpa [bad hx,quadratic] using quadratic_order hs hv F.a F.b F.c x 0 F.unitA ord (I.zero_mem)
  have mem (x : R) : sel x ∈ L ↔ x∈I := by
    by_cases hx : x∈I
    · simp [sel,hx,L,(g ⟨x,hx⟩).2]
    · obtain ⟨v,hv,_,ht⟩ := shell hx
      exact iff_of_false (fun H => ht.2 (ideal_antitone (by omega : v+v+1≤s+s) H)) hx
  have exterior {t : R} (ht : t∉L) : 2*Nat.card {x // sel x=t} ≤ q^s := by
    by_cases ex : ∃ x, sel x=t
    · obtain ⟨z,rfl⟩ := ex
      have hz := mt (mem z).mpr ht
      obtain ⟨v,hv,hzv,htv⟩ := shell hz
      have hkv : 2*v<F.depth := by omega
      have send (x : {x // sel x=sel z}) :
          ∃ hx : x.1∈dvrIdeal O F.depth v, F.a*x.1^2=F.a*z^2 := by
        have hbad : x.1∉I := by intro hi; exact ht (x.2 ▸ (mem x.1).mpr hi)
        obtain ⟨w,_,hw',htw⟩ := shell hbad
        rw [x.2] at htw
        have eqv := exactOrder_unique htw htv
        have : w=v := by omega
        subst w
        exact ⟨hw'.1, (bad hbad).symm.trans (x.2.trans (bad hz))⟩
      let inj (x : {x // sel x=sel z}) : {x : dvrIdeal O F.depth v // F.a*(x:R)^2=F.a*z^2} :=
        ⟨⟨x.1,(send x).choose⟩,(send x).choose_spec⟩
      have hi : Function.Injective inj := fun x y h => Subtype.ext (congrArg (fun u => (u.1:R)) h)
      have small := Nat.card_le_card_of_injective inj hi
      rw [square_fiber_on_ideal hkv _ _ F.unitA hzv (by change 0<q; omega) F.oddOrder] at small
      calc
        2*Nat.card {x // sel x=sel z} ≤ 4*q^v := by change _ ≤ 4*(residueOrder O)^v; omega
        _ ≤ q^v*q := by nlinarith only [Nat.mul_le_mul_left (q^v) (show 4≤q by omega)]
        _ = q^(v+1) := (pow_succ _ _).symm
        _ ≤ q^s := Nat.pow_le_pow_right (by omega) hv
    · haveI : IsEmpty {x // sel x=t} := ⟨fun x => ex ⟨x.1,x.2⟩⟩
      simp
  refine ⟨sel,?_,mem,?_,fun _ ht => exterior ht⟩
  · intro x
    by_cases hx : x∈I
    · obtain ⟨y,hy⟩ := hw ⟨x,hx⟩
      exact ⟨y,y.2,hy.trans (good ⟨x,hx⟩).symm⟩
    · exact ⟨0,I.zero_mem,by simp [quadratic,bad hx]⟩
  · intro t
    by_cases ht : t∈L
    · let inj (x : {x // sel x=t}) : {z : I // g z=⟨t,ht⟩} := by
        have hmem := (mem x.1).mp (by rw [x.2]; exact ht)
        exact ⟨⟨x.1,hmem⟩,Subtype.ext ((good ⟨x.1,hmem⟩).symm.trans x.2)⟩
      have hle := Nat.card_le_card_of_injective inj (fun x y h => Subtype.ext (congrArg (fun u => (u.1:R)) h))
      exact hle.trans_eq (hg ⟨t,ht⟩)
    · exact (Nat.le_mul_of_pos_left _ (by decide : 0<2)).trans (exterior ht)

end SplitRigidity
