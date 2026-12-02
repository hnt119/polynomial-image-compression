import SplitRigidity.ProductImage
import SplitRigidity.SmoothBlocks

open Finset IsLocalRing
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity

variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]

theorem maximalIdeal_quot (k : ℕ) (hk : 0<k) [IsLocalRing (DVRQuot O k)] :
    dvrIdeal O k 1 = maximalIdeal (DVRQuot O k) := by
  letI := IsLocalHom.of_surjective (Ideal.Quotient.mk ((maximalIdeal O)^k)) Ideal.Quotient.mk_surjective
  ext x
  obtain ⟨z,rfl⟩ := Ideal.Quotient.mk_surjective x
  simp [dvrIdeal,sup_eq_left.mpr (Ideal.pow_le_self (I:=maximalIdeal O) hk.ne')]

theorem central_residue_sum (k : ℕ) (hk : 0<k) [IsLocalRing (DVRQuot O k)]
    [Fintype (DVRQuot O k)] (α : DVRQuot O k → ℝ) :
    ∑ x ∈ Spectrum.resFiber (0 : ResidueField (DVRQuot O k)),α x =
    ∑ x : dvrIdeal O k 1, α x := by
  classical
  have eq : Spectrum.resFiber (0 : ResidueField (DVRQuot O k)) =
      univ.filter (fun x => x ∈ dvrIdeal O k 1) := by
    ext x
    simp only [Spectrum.resFiber,mem_filter,mem_univ,true_and,maximalIdeal_quot k hk]
    exact Ideal.Quotient.eq_zero_iff_mem
  rw [eq]
  exact Finset.sum_subtype _ (by simp) α

theorem central_capacity (π : O) (hπ : Irreducible π) (n : ℕ)
    [Fintype (DVRQuot O (1+(1+n)))] [Fintype (DVRQuot O n)]
    [IsLocalRing (DVRQuot O (1+(1+n)))]
    (a b c : DVRQuot O (1+(1+n))) (α β : DVRQuot O (1+(1+n)) → ℝ)
    (hα : ∀ x,0≤α x) (hβ : ∀ y,0≤β y) :
    let red := Ideal.Quotient.factorPow (maximalIdeal O) (show n≤1+(1+n) by omega)
    let r := rowReduction π hπ 1 n
    let f := fiberWeight r (fun x => α x.val)
    let g := fiberWeight r (fun x => β x.val)
    (residueOrder O:ℝ)^2 * phi (formEval (red a) (red b) (red c)) f g ≤
      (Fintype.card (DVRQuot O (1+(1+n))):ℝ) *
      ∑ t ∈ Spectrum.resFiber (0 : ResidueField (DVRQuot O (1+(1+n)))),
        fiberMax (formEval a b c) α β t := by
  classical
  dsimp only
  let e := outputEmbedding π hπ 1 n
  let M := fiberMax (formEval a b c) α β
  have inside : univ.image e ⊆ Spectrum.resFiber (0 : ResidueField (DVRQuot O (1+(1+n)))) := by
    rintro t ht
    obtain ⟨u,_,rfl⟩ := mem_image.mp ht
    apply mem_filter.mpr
    refine ⟨mem_univ _,Ideal.Quotient.eq_zero_iff_mem.mpr ?_⟩
    rw [←maximalIdeal_quot _ (by omega)]
    have hh : e u ∈ dvrIdeal O (1+(1+n)) (1+1) := by
      rw [←SetLike.mem_coe,←outputEmbedding_range π hπ 1 n]
      exact ⟨u,rfl⟩
    exact Ideal.map_mono (Ideal.pow_le_pow_right (I:=maximalIdeal O) (by decide : 1≤1+1)) hh
  have comp : ∑ u, M (e u) ≤ ∑ t ∈ Spectrum.resFiber (0 : ResidueField (DVRQuot O (1+(1+n)))), M t := by
    rw [←sum_image (f:=M) (s:=univ) (g:=e) (outputEmbedding_injective π hπ 1 n).injOn]
    exact sum_le_sum_of_subset_of_nonneg inside (fun _ _ _ => NNReal.coe_nonneg _)
  have sz : (residueOrder O:ℝ)^2 * Fintype.card (DVRQuot O n) =
      (Fintype.card (DVRQuot O (1+(1+n))) : ℝ) := by
    simp only [←Nat.card_eq_fintype_card,dvrQuot_card,Nat.cast_pow,Nat.cast_mul,pow_add,pow_one,pow_two]
    ring
  unfold phi
  rw [←mul_assoc,sz]
  apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
  exact (sum_le_sum (fun u _ => central_max_bound π hπ n a b c α β hα hβ u)).trans comp

theorem central_product_bound (π : O) (hπ : Irreducible π) (n : ℕ)
    [Fintype (DVRQuot O (1+(1+n)))] [Fintype (DVRQuot O n)]
    [IsLocalRing (DVRQuot O (1+(1+n)))]
    (a b c : DVRQuot O (1+(1+n))) (α β : DVRQuot O (1+(1+n)) → ℝ)
    (hα : ∀ x,0≤α x) (hβ : ∀ y,0≤β y)
    (smaller : let red := Ideal.Quotient.factorPow (maximalIdeal O) (show n≤1+(1+n) by omega)
               ImageInequality (formEval (red a) (red b) (red c))) :
    let Z := Spectrum.resFiber (0 : ResidueField (DVRQuot O (1+(1+n))))
    (∑ x∈Z,α x)*(∑ y∈Z,β y) ≤ (Fintype.card (DVRQuot O (1+(1+n))):ℝ) *
        ∑ t∈Z,fiberMax (formEval a b c) α β t := by
  classical
  dsimp only
  rw [central_residue_sum _ (by omega),central_residue_sum _ (by omega)]
  let r := rowReduction π hπ 1 n
  let f := fiberWeight r (fun x => α x.val)
  let g := fiberWeight r (fun x => β x.val)
  have size (y) : Nat.card {x // r x=y}=residueOrder O := by
    simpa [r] using rowReduction_fibers π hπ 1 n y
  have A := sum_le_fiberWeight r _ size (fun x => α x.val)
  have B := sum_le_fiberWeight r _ size (fun x => β x.val)
  have bound := mul_le_mul A B (sum_nonneg fun _ _ => hβ _) ((sum_nonneg fun _ _ => hα _).trans A)
  have ind := smaller f g (fun _ => NNReal.coe_nonneg _) (fun _ => NNReal.coe_nonneg _)
  apply bound.trans
  calc
    _ = (residueOrder O:ℝ)^2*((∑ x,f x)*(∑ y,g y)) := by dsimp only [f,g,r];ring
    _ ≤ _ := mul_le_mul_of_nonneg_left ind (sq_nonneg _)
    _ ≤ _ := central_capacity π hπ n a b c α β hα hβ

end SplitRigidity
