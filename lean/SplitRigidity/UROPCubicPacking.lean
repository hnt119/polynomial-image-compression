import SplitRigidity.UROPCubicTransfer
import Mathlib.NumberTheory.NumberField.Norm

/-! Sup-norm packing for the two regimes in the complementary-prime checkpoint, §D. -/
open Finset NumberField NumberField.InfinitePlace
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity.UROP.CubicTransfer
variable {K : Type*} [Field K] [NumberField K] [IsTotallyReal K]

private theorem place_count : Fintype.card (InfinitePlace K)=Module.finrank ℚ K := by
  rw [card_eq_nrRealPlaces_add_nrComplexPlaces,IsTotallyReal.nrComplexPlaces_eq_zero,
    add_zero,IsTotallyReal.finrank]

/-- A nonzero member of an integral ideal has at least one conjugate whose
absolute value is at least the d-th root of its ideal norm. -/
theorem ideal_place (I : Ideal (𝓞 K)) (L : ℝ) (norm : L^(Module.finrank ℚ K)≤I.absNorm)
    (z : 𝓞 K) (hz : z≠0) (mem : z∈I) : ∃ w : InfinitePlace K,L≤w (z:K) := by
  have span : Ideal.span {z}≠⊥ := mt Ideal.span_singleton_eq_bot.mp hz
  have absnorm := Nat.le_of_dvd (Nat.pos_of_ne_zero (mt Ideal.absNorm_eq_zero_iff.mp span))
    (Ideal.absNorm_dvd_absNorm_of_le ((Ideal.span_singleton_le_iff_mem _).mpr mem))
  rw [Ideal.absNorm_span_singleton] at absnorm
  have upper : (I.absNorm:ℝ)≤|Algebra.norm ℚ (z:K)| := by
    rw [←Algebra.coe_norm_int]
    have inZ : (I.absNorm:ℤ)≤|Algebra.norm ℤ z| := by
      rw [←Int.natCast_natAbs];exact_mod_cast absnorm
    exact_mod_cast inZ
  have prod := InfinitePlace.prod_eq_abs_norm (z:K)
  simp only [mult, IsTotallyReal.isReal,if_true,pow_one] at prod
  by_contra! h
  have less := prod_lt_prod_of_nonempty (s:=univ) (f:=fun w : InfinitePlace K => w (z:K)) (g:=fun _=>L)
    (fun w _ => pos_iff.mpr ((Subalgebra.coe_eq_zero _).not.mpr hz)) (fun w _ => h w) univ_nonempty
  rw [prod,prod_const,card_univ,place_count] at less
  linarith

/-- The coset-box estimate D.2. The ideal may be nonprincipal. -/
theorem ideal_box_packing (I : Ideal (𝓞 K)) (L H : ℝ) (norm : L^(Module.finrank ℚ K)≤I.absNorm)
    (lp : 0<L) (hH : 0≤H) (S : Finset (𝓞 K)) (box : ∀ z∈S,∀ w : InfinitePlace K,w (z:K)≤H)
    (coset : ∀ x∈S,∀ y∈S,x-y∈I) :
    (S.card:ℝ)≤(2*H/L+1)^(Module.finrank ℚ K) := by
  rw [←place_count]
  apply box_packing S (fun z w => embedding_of_isReal (IsTotallyReal.isReal w) (z:K)) H L hH lp
  · intro z hz w
    rw [←Real.norm_eq_abs,norm_embedding_of_isReal];exact box z hz w
  · intro x hx y hy ne
    obtain ⟨w,large⟩ := ideal_place I L norm (x-y) (sub_ne_zero.mpr ne) (coset x hx y hy)
    refine ⟨w,?_⟩
    rw [←map_sub,←Real.norm_eq_abs,norm_embedding_of_isReal]
    exact large

/-- Packing of pairs whose distinct differences have the positive quadratic
form H in an ideal of large norm. The maximum norm suffices in 2d dimensions. -/
theorem quadratic_pair_packing (I : Ideal (𝓞 K)) (L H : ℝ) (norm : (L^2)^(Module.finrank ℚ K)≤I.absNorm)
    (lp : 0<L) (hH : 0≤H) (S : Finset ((𝓞 K)×(𝓞 K)))
    (box : ∀ z∈S,∀ w : InfinitePlace K,w (z.1:K)≤H ∧ w (z.2:K)≤H)
    (posform : ∀ x∈S,∀ y∈S, (x.1-y.1)^2+(x.1-y.1)*(x.2-y.2)+(x.2-y.2)^2∈I) :
    (S.card:ℝ)≤(2*H/(L/2)+1)^(2*Module.finrank ℚ K) := by
  let coord (z : (𝓞 K)×(𝓞 K)) (k : Bool×InfinitePlace K) :=
    embedding_of_isReal (IsTotallyReal.isReal k.2) (if k.1 then (z.1:K) else z.2)
  rw [show 2*Module.finrank ℚ K=Fintype.card (Bool×InfinitePlace K) by simp [place_count]]
  apply box_packing S coord H (L/2) hH (by positivity)
  · rintro z hz ⟨b,w⟩
    cases b <;> simp [coord,←Real.norm_eq_abs,norm_embedding_of_isReal,box z hz w]
  · intro x hx y hy ne
    let u := x.1-y.1
    let v := x.2-y.2
    let h := u^2+u*v+v^2
    have val (w : InfinitePlace K) :
        embedding_of_isReal (IsTotallyReal.isReal w) (h:K) =
          (embedding_of_isReal (IsTotallyReal.isReal w) (u:K))^2+
          (embedding_of_isReal (IsTotallyReal.isReal w) (u:K))*(embedding_of_isReal (IsTotallyReal.isReal w) (v:K))+
          (embedding_of_isReal (IsTotallyReal.isReal w) (v:K))^2 := by simp [h]
    have nh : h≠0 := by
      intro zero
      let w : InfinitePlace K := Classical.choice inferInstance
      let σ := embedding_of_isReal (IsTotallyReal.isReal w)
      have zero' := val w
      rw [zero] at zero'
      change σ 0 = (σ (u:K))^2+(σ (u:K))*(σ (v:K))+(σ (v:K))^2 at zero'
      rw [map_zero] at zero'
      have qu : σ (u:K)=0 := by nlinarith only [zero',sq_nonneg (σ (u:K)+2*σ (v:K)),sq_nonneg (σ (u:K))]
      have qv : σ (v:K)=0 := by nlinarith [zero',qu]
      apply ne
      apply Prod.ext
      · exact sub_eq_zero.mp (Subtype.val_injective (σ.injective ((map_zero σ).symm ▸ qu)))
      · exact sub_eq_zero.mp (Subtype.val_injective (σ.injective ((map_zero σ).symm ▸ qv)))
    obtain ⟨w,large⟩ := ideal_place I (L^2) norm h nh (posform x hx y hy)
    let σ := embedding_of_isReal (IsTotallyReal.isReal w)
    have pos : 0≤(σ (u:K))^2+(σ (u:K))*(σ (v:K))+(σ (v:K))^2 := by
      nlinarith only [sq_nonneg (σ (u:K)+σ (v:K)),sq_nonneg (σ (u:K)),sq_nonneg (σ (v:K))]
    rw [←norm_embedding_of_isReal (IsTotallyReal.isReal w),Real.norm_eq_abs,val,abs_of_nonneg pos] at large
    by_contra! no
    have a := no (true,w)
    have b := no (false,w)
    change |σ (x.1:K)-σ (y.1:K)|<L/2 at a
    change |σ (x.2:K)-σ (y.2:K)|<L/2 at b
    rw [←map_sub] at a b
    change |σ (u:K)|<L/2 at a
    change |σ (v:K)|<L/2 at b
    have s1 := mul_self_lt_mul_self (abs_nonneg _) a
    have s2 := mul_self_lt_mul_self (abs_nonneg _) b
    rw [←sq, sq_abs] at s1 s2
    nlinarith only [large,s1,s2,sq_nonneg (σ (u:K)-σ (v:K)),sq_pos_of_pos lp]

end SplitRigidity.UROP.CubicTransfer
