import SplitRigidity.Transfer

open Finset
noncomputable section
namespace SplitRigidity.UROP

/-- The report's growing-family transfer. Every strictly smaller exponent is
available under the two fixed quantitative witness hypotheses. -/
theorem growing_shift_transfer {K D c η : ℝ} (hK : 0<K) (hD : 0<D) (hc : 0<c) (hc1 : c≤1)
    (hη : 0≤η) (hηc : η<c/2)
    (witness : ∀ n : ℕ, ∃ C : Finset ℝ, n≤C.card ∧
      ((image₂ eisenstein C C).card:ℝ) ≤ K*(C.card:ℝ)^(2-c) ∧
      ((image₂ (·-·) C C).card:ℝ) ≤ D*(C.card:ℝ)^(1+η)) :
    let c' := (c-2*η)/(1-η)
    0<c' ∧ ∀ ε : ℝ, 0<ε → ε<c' → ∀ N : ℕ, ∃ A : Finset ℝ, N≤A.card ∧
      ((image₂ (fun x y => eisenstein x y+x) A A).card:ℝ) ≤ (A.card:ℝ)^(2-ε) := by
  let c' := (c-2*η)/(1-η)
  have he : 0<1-η := by linarith
  have hc' : 0<c' := div_pos (by linarith) he
  refine ⟨hc',?_⟩
  intro ε _ gap N
  change ε<c' at gap
  let M := K*(2*D)^(2-c')
  have mpos : 0<M := mul_pos hK (Real.rpow_pos_of_pos (by positivity) _)
  let L : ℝ := max (N:ℝ) (max 1 (M^(c'-ε)⁻¹))
  have qual : M^(c'-ε)⁻¹ ≤ L := (le_max_right ..).trans (le_max_right ..)
  have lp : 0<L := (by norm_num : (0:ℝ)<1).trans_le ((le_max_left ..).trans (le_max_right ..))
  obtain ⟨m,hm⟩ := exists_nat_ge ((2*D*L)^(1-η)⁻¹)
  obtain ⟨C,size,small,diff⟩ := witness (max 2 m)
  have pC : 2≤C.card := (le_max_left ..).trans size
  obtain ⟨_,A,pop,img⟩ := real_shift_transfer C pC hK hD hc hc1 hη hηc small diff
  change (C.card:ℝ)^(1-η)/(2*D) ≤ A.card at pop
  change ((image₂ _ A A).card:ℝ) ≤ M*(A.card:ℝ)^(2-c') at img
  have bound : (2*D*L)^(1-η)⁻¹ ≤ (C.card:ℝ) := hm.trans (by exact_mod_cast (le_max_right 2 m).trans size)
  have large : L≤(A.card:ℝ) := by
    have h := (Real.rpow_inv_le_iff_of_pos (by positivity) (by positivity) he).mp bound
    apply le_trans _ pop
    exact (le_div_iff₀ (show (0:ℝ)<2*D by positivity)).mpr (by linarith only [h])
  have absorb : M≤(A.card:ℝ)^(c'-ε) :=
    (Real.rpow_inv_le_iff_of_pos mpos.le (Nat.cast_nonneg _) (sub_pos.mpr gap)).mp (qual.trans large)
  have Apos := lp.trans_le large
  refine ⟨A,by exact_mod_cast ((le_max_left (N:ℝ) _).trans large),img.trans ?_⟩
  calc
    _ ≤ (A.card:ℝ)^(c'-ε)*(A.card:ℝ)^(2-c') := mul_le_mul_of_nonneg_right absorb (Real.rpow_nonneg Apos.le _)
    _ = (A.card:ℝ)^(2-ε) := by rw [←Real.rpow_add Apos];congr 1;ring

end SplitRigidity.UROP
