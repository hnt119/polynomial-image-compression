import SplitRigidity.RadicalGrowth
import SplitRigidity.UROPTransferFamily
open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.Radical

/-- A good core of the old input controls every remaining branch except
the explicitly counted labels involving at least one omitted index. -/
theorem good_core_step (A B : Finset ℝ) (sub : B⊆A) (non : A.Nonempty) (C M γ H s : ℝ)
    (height : ∀ a∈A,|a|≤M) (legal : M<C) (γpos : 0<γ) (u : ℝ→ℝ)
    (good : ∀ a∈B,0<u a ∧ C+a=γ*(u a)^2)
    (few : (A.card:ℝ)-B.card≤H*Real.sqrt A.card)
    (rate : (((image₂ eisenstein (signedRoots B u) (signedRoots B u)).image (γ*·)).card:ℝ) ≤
      (15/4)*s+H*((A.card:ℝ)*Real.sqrt A.card)) :
    ∃ C'∈candidates A M, M<C' ∧
      ((image₂ eisenstein (inputs A M C') (inputs A M C')).card:ℝ) ≤
        (15/4)*s+4*H*((A.card:ℝ)*Real.sqrt A.card) := by
  obtain ⟨z,hz,legal',best,_⟩ := least_best_parameter A M height
  have e : B.card*(B.card+1) ≤ A.card*(A.card+1) := Nat.mul_le_mul (card_le_card sub) (Nat.add_le_add_right (card_le_card sub) 1)
  have omitted := omitted_labels A B sub C
  have counted := card_le_card (common_square_classes B C γ γpos u good)
  have om : ((branches A C).card:ℝ)≤(branches B C).card+
      ((A.card:ℝ)*(A.card+1)-B.card*(B.card+1)) := by
    have realBound : ((branches A C).card:ℝ) ≤ (((branches B C).card +
        (A.card*(A.card+1)-B.card*(B.card+1)):ℕ):ℝ) := by exact_mod_cast omitted
    simpa only [Nat.cast_add,Nat.cast_sub e,Nat.cast_mul,Nat.cast_one] using realBound
  have bA : (B.card:ℝ)≤A.card := by exact_mod_cast card_le_card sub
  have one : (1:ℝ)≤A.card := by exact_mod_cast card_pos.mpr non
  have err : (A.card:ℝ)*(A.card+1)-B.card*(B.card+1) ≤ 3*H*(A.card*Real.sqrt A.card) := by
    nlinarith only [mul_le_mul_of_nonneg_right (show (A.card:ℝ)+B.card+1≤3*A.card by linarith) (sub_nonneg.mpr bA),
      mul_le_mul_of_nonneg_left few (show 0≤3*(A.card:ℝ) by positivity)]
  refine ⟨z,hz,legal',?_⟩
  rw [image_branches A M z legal' height,card_image_of_injective _ (fun _ _ he => (div_left_inj' (sub_ne_zero.mpr legal'.ne')).mp he)]
  have cb : ((branches B C).card:ℝ)≤((image₂ eisenstein (signedRoots B u) (signedRoots B u)).image (γ*·)).card := by exact_mod_cast counted
  have cz : ((branches A z).card:ℝ)≤(branches A C).card := by exact_mod_cast best C legal
  linarith only [cz,om,err,cb,rate]

end SplitRigidity.UROP.Radical
