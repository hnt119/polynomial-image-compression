import SplitRigidity.CoordinateSelector

open scoped BigOperators
namespace SplitRigidity

variable {r : ℕ} {O : Fin r → Type*} [∀ i, CommRing (O i)] [∀ i, IsDomain (O i)]
    [∀ i, IsDiscreteValuationRing (O i)] (F : ∀ i, Factor (O i))

theorem idealSet_card (s : Fin r → ℕ) (hs : ∀ i, s i ≤ (F i).depth) :
    Nat.card (idealSet F s) = ∏ i, residueOrder (O i)^((F i).depth-s i) := by
  let e : (idealSet F s) ≃ (∀ i, dvrIdeal (O i) (F i).depth (s i)) :=
    {toFun := fun x i => ⟨x.1 i,x.2 i⟩
     invFun := fun x => ⟨fun i => (x i).1,fun i => (x i).2⟩
     left_inv := fun _ => rfl
     right_inv := fun _ => rfl}
  rw [Nat.card_congr e,Nat.card_pi]
  apply Finset.prod_congr rfl
  intro i _
  have aux (k s : ℕ) (h : s≤k) : Nat.card (dvrIdeal (O i) k s) = residueOrder (O i)^(k-s) := by
    obtain ⟨n,rfl⟩ := Nat.exists_eq_add_of_le h
    simpa using (dvrIdeal_card (O:=O i) s n)
  exact aux _ _ (hs i)

theorem idealSet_nonempty (s : Fin r → ℕ) : (idealSet F s).Nonempty :=
  ⟨fun _ => 0,fun _ => Ideal.zero_mem _⟩

private theorem setSize_card_eq {A : Type*} [Fintype A] (S : Set A) : setSize S = Nat.card S := by
  classical
  simp only [setSize,Nat.card_eq_fintype_card,Fintype.card_subtype]
  congr 2
  ext
  simp

theorem idealSet_normalizations (s : Fin r → ℕ) (hs : ∀ i, 2*s i ≤ (F i).depth) :
    (Nat.card (idealSet F s)) * (∏ i, residueOrder (O i)^(s i)) = Nat.card (TotalRing F) ∧
    (Nat.card (idealSet F s))^2 =
      Nat.card (TotalRing F)*Nat.card (idealSet F (fun i => 2*s i)) := by
  have hs' (i) : s i ≤ (F i).depth := by have := hs i; omega
  have total : Nat.card (TotalRing F) = ∏ i, residueOrder (O i)^(F i).depth := by
    rw [Nat.card_pi]
    simp only [dvrQuot_card]
  rw [idealSet_card F s hs',idealSet_card F _ hs,total]
  constructor
  · rw [← Finset.prod_mul_distrib]
    apply Finset.prod_congr rfl
    intro i _
    rw [←pow_add,Nat.sub_add_cancel (hs' i)]
  · rw [←Finset.prod_pow,←Finset.prod_mul_distrib]
    apply Finset.prod_congr rfl
    intro i _
    rw [←pow_mul,←pow_add]
    congr 1
    have := hs i
    omega

/-- The full exterior argument on the manuscript ring. Its only mathematical
input still needed for the upper bound is the stated interior neighborhood expansion. -/
theorem anchored_of_interior (s : Fin r → ℕ) (hs : ∀ i, 2*s i ≤ (F i).depth)
    (expands : FwdBound (idealRows (fullForm F) (idealSet F s))
      (uniformLawOn _ (idealSet_nonempty F s))
      (uniformLawOn _ (idealSet_nonempty F (fun i => 2*s i)))) (α : Law (TotalRing F)) :
    jointDistance (allowedIdeals F) α.weight (uniformOn (idealSet F s)) =
      l1 α.weight (uniformOn (idealSet F s)) ∧
    l1 α.weight (uniformOn (idealSet F s)) ≤ min 2 (2*deficit (fullForm F) α.weight (uniformOn (idealSet F s))) := by
  classical
  let I := idealSet F s
  let L := idealSet F (fun i => 2*s i)
  let M (i : Fin r) := residueOrder (O i)^s i
  obtain ⟨norm,card⟩ := idealSet_normalizations F s hs
  refine ⟨jointDistance_uniform_right (allowedIdeals F) (I:=idealSet F s) ⟨s,hs,rfl⟩ _,?_⟩
  choose g hit mem bound outside using fun i => coordinate_selector (F i) (s i) (hs i)
  let sel (x : TotalRing F) (i : Fin r) := g i (x i)
  apply anchored_of_selector (fullForm F) I L (idealSet_nonempty F _) (idealSet_nonempty F _) _ expands sel
  · intro x hx hsel
    apply hx
    intro i
    exact (mem i (x i)).mp (by simpa [two_mul] using hsel i)
  · intro x _
    choose y hy hxy using fun i => hit i (x i)
    exact ⟨y,hy,funext hxy⟩
  · intro t ht
    obtain ⟨j,hj⟩ : ∃ j, t j ∉ dvrIdeal (O j) (F j).depth (s j+s j) := by
      by_contra! h
      exact ht (fun i => by simpa [two_mul] using h i)
    let m (i : Fin r) := Nat.card {x // g i x=t i}
    have full : Nat.card {x : TotalRing F // sel x=t} = ∏ i, m i := by
      let e : {x : TotalRing F // sel x=t} ≃ ∀ i, {x // g i x=t i} :=
        {toFun := fun x i => ⟨x.1 i, congrFun x.2 i⟩
         invFun := fun x => ⟨fun i => (x i).1, funext fun i => (x i).2⟩
         left_inv := fun _ => rfl
         right_inv := fun _ => rfl}
      exact (Nat.card_congr e).trans Nat.card_pi
    have twice : 2*(∏ i, m i) ≤ ∏ i, M i := by
      rw [←Finset.mul_prod_erase Finset.univ m (Finset.mem_univ j),
        ←Finset.mul_prod_erase Finset.univ M (Finset.mem_univ j), ←mul_assoc]
      exact Nat.mul_le_mul (outside j _ hj) (Finset.prod_le_prod' fun i _ => bound i _)
    have mono : Nat.card {x : TotalRing F // x ∉ I ∧ sel x=t} ≤ Nat.card {x // sel x=t} :=
      Nat.card_le_card_of_injective (fun x => ⟨x.1,x.2.2⟩) (fun _ _ h => Subtype.ext (congrArg (fun u : {x // sel x=t} => u.val) h))
    rw [full] at mono
    have cap := Nat.mul_le_mul_left (Nat.card I) ((Nat.mul_le_mul_left 2 mono).trans twice)
    change Nat.card I * (∏ i,M i) = Nat.card (TotalRing F) at norm
    rw [norm] at cap
    rw [setSize_card_eq,setSize_card_eq,←Nat.card_eq_fintype_card]
    exact_mod_cast (show 2 * Nat.card I * Nat.card {x : TotalRing F // x ∉ I ∧ sel x=t} ≤ Nat.card (TotalRing F) by
      convert cap using 1; ring)
  · rw [setSize_card_eq,setSize_card_eq,←Nat.card_eq_fintype_card]
    exact_mod_cast card

end SplitRigidity
