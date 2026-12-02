import SplitRigidity.UROPCubicPacking

open Finset NumberField NumberField.InfinitePlace
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.CubicTransfer
variable {K : Type*} [Field K] [NumberField K] [IsTotallyReal K]

/-- A fixed difference and a fixed sum determine an ordered pair. The two
ideal-coset box estimates can therefore be multiplied. -/
theorem sum_difference_packing (S : Finset ((𝓞 K)×(𝓞 K))) (Q L W : ℝ) (q : 0≤Q)
    (J I : Ideal (𝓞 K)) (lp : 0<L) (wp : 0<W)
    (jn : L^(Module.finrank ℚ K)≤J.absNorm) (inorm : W^(Module.finrank ℚ K)≤I.absNorm)
    (box : ∀ z∈S,∀ w : InfinitePlace K, w (z.1:K)≤Q/4 ∧ w (z.2:K)≤Q/4)
    (jmem : ∀ x∈S,x.1-x.2∈J)
    (imem : ∀ x∈S,∀ y∈S,x.1-x.2=y.1-y.2 → (x.1+x.2)-(y.1+y.2)∈I) :
    (S.card:ℝ)≤((Q/L+1)*(Q/W+1))^(Module.finrank ℚ K) := by
  let u (z : (𝓞 K)×(𝓞 K)) := z.1-z.2
  let v (z : (𝓞 K)×(𝓞 K)) := z.1+z.2
  have small (z) (hz : z∈S) (w : InfinitePlace K) : w (u z:K)≤Q/2 ∧ w (v z:K)≤Q/2 := by
    let σ := embedding_of_isReal (IsTotallyReal.isReal w)
    have a : |σ (z.1:K)|≤Q/4 := by rw [←Real.norm_eq_abs,norm_embedding_of_isReal];exact (box z hz w).1
    have b : |σ (z.2:K)|≤Q/4 := by rw [←Real.norm_eq_abs,norm_embedding_of_isReal];exact (box z hz w).2
    rw [←norm_embedding_of_isReal (IsTotallyReal.isReal w),←norm_embedding_of_isReal (IsTotallyReal.isReal w),Real.norm_eq_abs,Real.norm_eq_abs]
    change |σ ((z.1:K)-(z.2:K))| ≤ _ ∧ |σ ((z.1:K)+(z.2:K))|≤_
    rw [map_sub,map_add];constructor <;> linarith only [a,b,abs_sub (σ (z.1:K)) (σ (z.2:K)),abs_add_le (σ (z.1:K)) (σ (z.2:K))]
  have uc := ideal_box_packing J L (Q/2) jn lp (by positivity) (S.image u)
    (by rintro _ him;obtain ⟨z,hz,rfl⟩ := mem_image.mp him;exact fun w => (small z hz w).1)
    (by rintro _ imx _ imy;obtain ⟨x,hx,rfl⟩ := mem_image.mp imx;obtain ⟨y,hy,rfl⟩ := mem_image.mp imy;exact J.sub_mem (jmem x hx) (jmem y hy))
  have fiber (a : 𝓞 K) : ((S.filter (fun x => u x=a)).card:ℝ) ≤ (Q/W+1)^(Module.finrank ℚ K) := by
    let T := S.filter (fun x => u x=a)
    have unique : Set.InjOn v T := by
      intro x hx y hy hsum
      have eq := (mem_filter.mp hx).2.trans (mem_filter.mp hy).2.symm
      change x.1+x.2=y.1+y.2 at hsum
      change x.1-x.2=y.1-y.2 at eq
      apply Prod.ext
      · apply mul_left_cancel₀ (by norm_num : (2:𝓞 K)≠0);linear_combination eq+hsum
      · apply mul_left_cancel₀ (by norm_num : (2:𝓞 K)≠0);linear_combination hsum-eq
    have vc := ideal_box_packing I W (Q/2) inorm wp (by positivity) (T.image v)
      (by rintro _ him;obtain ⟨z,hz,rfl⟩ := mem_image.mp him;exact fun w => (small z (mem_filter.mp hz).1 w).2)
      (by rintro _ imx _ imy;obtain ⟨x,hx,rfl⟩ := mem_image.mp imx;obtain ⟨y,hy,rfl⟩ := mem_image.mp imy;exact imem _ (mem_filter.mp hx).1 _ (mem_filter.mp hy).1 ((mem_filter.mp hx).2.trans (mem_filter.mp hy).2.symm))
    simpa only [card_image_of_injOn unique,show 2*(Q/2)=Q by ring] using vc
  have total := sum_le_sum (s:=S.image u) fun a _ => fiber a
  rw [←Nat.cast_sum,←card_eq_sum_card_image,sum_const,nsmul_eq_mul] at total
  rw [show 2*(Q/2)=Q by ring] at uc
  apply total.trans
  rw [mul_pow]
  exact mul_le_mul_of_nonneg_right uc (by positivity)

end SplitRigidity.UROP.CubicTransfer
