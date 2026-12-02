import SplitRigidity.Coarea
import SplitRigidity.Reduction

open scoped BigOperators
namespace SplitRigidity
open LocalCriterion

/-- Fiber multiplicities for a selector on an arbitrary finite list, including
the unique empty tuple; no weight function occurs in the hypothesis. -/
theorem pi_selector_fibers {ι : Type*} [Fintype ι] {X T : ι → Type*}
    (sel : ∀ i, X i → T i) (m : ι → ℕ) (hm : ∀ i t, Nat.card {x // sel i x = t} = m i)
    (t : ∀ i, T i) :
    Nat.card {x : ∀ i, X i // (fun i => sel i (x i)) = t} = ∏ i, m i := by
  let e : {x : ∀ i, X i // (fun i => sel i (x i)) = t} ≃ ∀ i, {x // sel i x = t i} :=
    { toFun := fun x i => ⟨x.1 i, congrFun x.2 i⟩
      invFun := fun x => ⟨fun i => (x i).1, funext (fun i => (x i).2)⟩
      left_inv := fun _ => rfl
      right_inv := fun _ => rfl }
  simp only [Nat.card_congr e, Nat.card_pi, hm]

/-- Local normalization for arbitrary (even correlated) row weights on the selected
domains. It is enough to exhibit one opposite-input witness per row. -/
theorem good_selector_weighted {R : Type*} [Fintype R] (F : R → R → R)
    (I L : Set R) (hi : I.Nonempty) [Fintype I] [Fintype L]
    (sel : I → L) (m : ℕ) (fib : ∀ t, Nat.card {x // sel x = t} = m)
    (norm : (m : ℝ) * setSize I = Fintype.card R)
    (witness : ∀ x : I, ∃ y ∈ I, F x y = (sel x : R)) (a : R → ℝ) :
    ∑ x : I, a x ≤ (Fintype.card R : ℝ) * ∑ t : L, fiberMax F a (uniformOn I) t := by
  have pos := setSize_pos hi
  calc
    _ ≤ (m : ℝ) * ∑ t : L, setSize I * fiberMax F a (uniformOn I) t := by
      apply balanced_sum sel m fib
      intro x
      obtain ⟨y, hy, hxy⟩ := witness x
      have h := selected_le_fiberMax F a (uniformOn I) x y
      rw [hxy, uniformOn_of_mem hy] at h
      calc
        a x = setSize I * (a x * (setSize I)⁻¹) := by field_simp
        _ ≤ _ := mul_le_mul_of_nonneg_left h pos.le
    _ = _ := by rw [← Finset.mul_sum, ← mul_assoc, norm]

/-- The coefficient two for arbitrary laws, given the interior expansion and an
exterior selector of the indicated capacity. Each bound is on the actual fiber
maximum; null interior mass needs no conditional distribution. -/
theorem anchored_of_selector {R : Type*} [Fintype R] (F : R → R → R)
    (I L : Set R) (hi : I.Nonempty) (hl : L.Nonempty)
    (norm : setSize I ^ 2 = (Fintype.card R : ℝ) * setSize L)
    (expands : FwdBound (idealRows F I) (uniformLawOn I hi) (uniformLawOn L hl))
    (sel : R → R) (outside : ∀ x ∉ I, sel x ∉ L)
    (witness : ∀ x ∉ I, ∃ y ∈ I, F x y = sel x)
    (cap : ∀ t ∉ L, 2 * setSize I * setSize {x | x ∉ I ∧ sel x = t} ≤ Fintype.card R)
    (α : Law R) : l1 α.weight (uniformOn I) ≤ min 2 (2 * deficit F α.weight (uniformOn I)) := by
  classical
  refine le_min (l1_le_two α (uniformLawOn I hi)) ?_
  let N := setSize I
  let U := uniformLawOn I hi
  let V := uniformLawOn L hl
  let f (x : R) := N * α.weight x
  let M := fiberMax F α.weight (uniformOn I)
  let h (t : R) := N ^ 2 * M t
  let m := mean U f
  have hN : 0 < N := setSize_pos hi
  have hL : 0 < setSize L := setSize_pos hl
  have hM (t : R) : 0 ≤ M t := NNReal.coe_nonneg _
  have um (x : R) : 0 ≤ uniformOn I x := (uniformLawOn I hi).nonneg x
  have avg : m = mass α I := by
    unfold m mean mass
    apply Finset.sum_congr rfl
    intro x _
    change uniformOn I x * (N * α.weight x) = _
    by_cases hx : x ∈ I
    · simp [hx,uniformOn_of_mem hx,←mul_assoc,show (setSize I)⁻¹*N=1 from inv_mul_cancel₀ hN.ne']
    · simp [hx,uniformOn_of_notMem hx]
  have outMass : (∑ x, if x ∉ I then α.weight x else 0) = 1-m := by
    rw [avg, ← mass_compl]
    unfold mass
    apply Finset.sum_congr rfl
    intro x _
    by_cases hx : x ∈ I <;> simp [hx]
  have hm : m ≤ 1 := avg ▸ mass_le_one α I
  have edge (x t : R) (he : idealRows F I x t) : f x ≤ h t := by
    obtain ⟨_,y,hy,hxy⟩ := he
    have g := selected_le_fiberMax F α.weight (uniformOn I) x y
    rw [hxy,uniformOn_of_mem hy] at g
    calc
      f x = N^2 * (α.weight x * N⁻¹) := by dsimp [f]; field_simp
      _ ≤ _ := mul_le_mul_of_nonneg_left g (sq_nonneg N)
  have inward := coarea_majorant (C:=2) (by norm_num)
    (show SetDeficitBound (idealRows F I) U V 2 from fun S => by nlinarith only [expands S])
    f h (fun x => mul_nonneg hN.le (α.nonneg x)) (fun t => mul_nonneg (sq_nonneg _) (hM t)) edge
  have dev : l1 α.weight (uniformOn I) ≤ meanDeviation U f + 2*(1-m) := by
    have triangle (x : R) : |α.weight x - uniformOn I x| ≤
        U.weight x * |f x - m| + (1-m)*uniformOn I x + (if x ∉ I then α.weight x else 0) := by
      by_cases hx : x ∈ I
      · simp only [hx, not_true_eq_false, if_false, add_zero]
        change _ ≤ uniformOn I x * |f x-m| + _
        rw [uniformOn_of_mem hx]
        change |α.weight x - N⁻¹| ≤ N⁻¹ * |N*α.weight x-m| + (1-m)*N⁻¹
        have h₁ : |α.weight x - m*N⁻¹| = N⁻¹*|N*α.weight x-m| := by
          have eqmul : α.weight x-m*N⁻¹ = N⁻¹*(N*α.weight x-m) := by field_simp
          rw [eqmul,abs_mul,abs_of_pos (inv_pos.mpr hN)]
        calc
          _ ≤ |α.weight x - m*N⁻¹| + |m*N⁻¹-N⁻¹| := abs_sub_le _ _ _
          _ = _ := by rw [h₁, ← sub_one_mul, abs_mul, abs_of_nonpos (sub_nonpos.mpr hm), abs_of_nonneg (inv_nonneg.mpr hN.le)]; ring
      · simp [hx,uniformOn_of_notMem hx,U,uniformLawOn,abs_of_nonneg (α.nonneg x)]
    have hsum := Finset.sum_le_sum (s:=Finset.univ) (fun x _ => triangle x)
    simp only [Finset.sum_add_distrib, ← Finset.mul_sum, outMass] at hsum
    have unitSum := (uniformLawOn I hi).total
    change ∑ x, uniformOn I x = 1 at unitSum
    rw [unitSum,mul_one] at hsum
    change (∑ x, |α.weight x-uniformOn I x|) ≤ _ 
    change (∑ x, |α.weight x-uniformOn I x|) ≤ meanDeviation U f + (1-m) + (1-m) at hsum
    linarith
  have ext (x : R) (hx : x ∉ I) : α.weight x ≤ N*M (sel x) := by
    obtain ⟨y,hy,hyx⟩ := witness x hx
    have hs := selected_le_fiberMax F α.weight (uniformOn I) x y
    rw [hyx,uniformOn_of_mem hy] at hs
    calc
      α.weight x = N*(α.weight x*N⁻¹) := by field_simp
      _ ≤ _ := mul_le_mul_of_nonneg_left hs hN.le
  have outcost : 2*(1-m) ≤ ∑ t, if t ∉ L then (Fintype.card R : ℝ)*M t else 0 := by
    rw [←outMass, Finset.mul_sum]
    calc
      _ ≤ ∑ x, ∑ t, if x ∉ I ∧ sel x = t then 2*N*M t else 0 := by
        apply Finset.sum_le_sum
        intro x _
        by_cases hx : x ∉ I
        · simp [hx]; linarith only [ext x hx]
        · simp [hx]
      _ = ∑ t, (2*N*setSize {x | x ∉ I ∧ sel x = t}) * M t := by
        rw [Finset.sum_comm]
        apply Finset.sum_congr rfl
        intro t _
        rw [← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul]
        have eqs : Finset.univ.filter (fun x => x ∉ I ∧ sel x = t) = ({x | x ∉ I ∧ sel x = t} : Set R).toFinset := by ext; simp
        rw [eqs]
        let B : Set R := {x | x ∉ I ∧ sel x = t}
        have eqcard : (B.toFinset.card : ℝ) = setSize B := by
          unfold setSize
          apply congrArg (fun z : Finset R => (z.card : ℝ))
          ext x
          simp
        rw [eqcard]
        ring
      _ ≤ _ := by
        apply Finset.sum_le_sum
        intro t _
        by_cases ht : t ∈ L
        · have empty : {x | x ∉ I ∧ sel x = t} = (∅ : Set R) := by
            ext x
            constructor
            · rintro ⟨hx,hxt⟩; exact (outside x hx) (hxt ▸ ht)
            · simp
          simp [ht, empty, setSize]
        · simp only [ht, not_false_eq_true, if_true]
          exact mul_le_mul_of_nonneg_right (cap t ht) (hM t)
  have scale : (setSize L)⁻¹*N^2 = Fintype.card R := by rw [show N^2=_ from norm]; field_simp
  have total : mean V h + (∑ t, if t ∉ L then (Fintype.card R : ℝ)*M t else 0) = phi F α.weight (uniformOn I) := by
    unfold mean phi
    rw [←Finset.sum_add_distrib, Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro t _
    change uniformOn L t * (N^2*M t) + _ = _
    by_cases ht : t ∈ L
    · simp [ht,uniformOn_of_mem ht,←mul_assoc,scale,M]
    · simp [ht,uniformOn_of_notMem ht,M]
  unfold deficit
  change meanDeviation U f ≤ 2*(mean V h-m) at inward
  linarith

end SplitRigidity
