import SplitRigidity.UROPCubicSlices

open Finset NumberField NumberField.InfinitePlace
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity.UROP.CubicTransfer
variable {K : Type*} [Field K] [NumberField K] [IsTotallyReal K]

theorem one_type_bound (S : Finset ((𝓞 K)×(𝓞 K))) (Q : ℕ) (qp : 0<Q)
    (box : ∀ z∈S,∀ w : InfinitePlace K,w (z.1:K)≤(Q:ℝ)/4 ∧ w (z.2:K)≤(Q:ℝ)/4)
    (off : ∀ z∈S,z.1≠z.2) (J I H : Ideal (𝓞 K))
    (pj : 0<J.absNorm) (pi : 0<I.absNorm) (ph : 0<H.absNorm)
    (norms : J.absNorm*I.absNorm=(Q^(Module.finrank ℚ K))^2)
    (high : (Q^(Module.finrank ℚ K))^2≤J.absNorm*H.absNorm)
    (jmem : ∀ x∈S,x.1-x.2∈J)
    (imem : ∀ x∈S,∀ y∈S,x.1-x.2=y.1-y.2 → (x.1+x.2)-(y.1+y.2)∈I)
    (hmem : ∀ x∈S,∀ y∈S,(x.1-y.1)^2+(x.1-y.1)*(x.2-y.2)+(x.2-y.2)^2∈H) :
    (S.card:ℝ)≤(4*Real.sqrt Q)^(Module.finrank ℚ K) := by
  let d := Module.finrank ℚ K
  have dp : d≠0 := ne_of_gt Module.finrank_pos
  let root (n : ℕ) := (n:ℝ)^((d:ℝ)⁻¹)
  have rootpow (n : ℕ) : (root n)^d=(n:ℝ) := Real.rpow_inv_natCast_pow (Nat.cast_nonneg _) dp
  have rootpos (n : ℕ) (h : 0<n) : 0<root n := Real.rpow_pos_of_pos (by exact_mod_cast h) _
  let L := root J.absNorm
  let W := root I.absNorm
  let V := Real.sqrt (root H.absNorm)
  have lp : 0<L := rootpos _ pj
  have wp : 0<W := rootpos _ pi
  have vp : 0<V := Real.sqrt_pos.mpr (rootpos _ ph)
  have v2 : V^2=root H.absNorm := Real.sq_sqrt (rootpos _ ph).le
  have hq : (1:ℝ)≤Q := by exact_mod_cast qp
  have qroot : 1≤Real.sqrt Q := by simpa using Real.sqrt_le_sqrt hq
  have sqQ := Real.sq_sqrt (Nat.cast_nonneg Q)
  have normEq : L*W=(Q:ℝ)^2 := by
    apply (pow_left_inj₀ (mul_nonneg lp.le wp.le) (sq_nonneg _) dp).mp
    rw [mul_pow,rootpow,rootpow,←pow_mul,Nat.mul_comm, pow_mul]
    exact_mod_cast norms
  have normHi : (Q:ℝ)^2≤L*V^2 := by
    apply (pow_le_pow_iff_left₀ (sq_nonneg _) (mul_nonneg lp.le (sq_nonneg _)) dp).mp
    rw [mul_pow,v2,rootpow,rootpow,←pow_mul,Nat.mul_comm,pow_mul]
    exact_mod_cast high
  rcases S.eq_empty_or_nonempty with empty|⟨z,hz⟩
  · simp [empty,pow_nonneg (by positivity : 0≤4*Real.sqrt Q)]
  by_cases first : Real.sqrt Q≤L
  · obtain ⟨w,big⟩ := ideal_place J L (rootpow _).le (z.1-z.2) (sub_ne_zero.mpr (off _ hz)) (jmem _ hz)
    let σ := embedding_of_isReal (IsTotallyReal.isReal w)
    have bounds := box z hz w
    rw [←norm_embedding_of_isReal (IsTotallyReal.isReal w),Real.norm_eq_abs] at big
    change L≤|σ ((z.1:K)-(z.2:K))| at big
    rw [map_sub] at big
    have B1 : |σ (z.1:K)|≤(Q:ℝ)/4 := by rw [←Real.norm_eq_abs,norm_embedding_of_isReal];exact bounds.1
    have B2 : |σ (z.2:K)|≤(Q:ℝ)/4 := by rw [←Real.norm_eq_abs,norm_embedding_of_isReal];exact bounds.2
    have Lq : L≤Q := by linarith [abs_sub (σ (z.1:K)) (σ (z.2:K))]
    have low : (Q:ℝ)/L≤Real.sqrt Q := (div_le_iff₀ lp).mpr (by nlinarith only [sqQ,mul_le_mul_of_nonneg_left first (Real.sqrt_nonneg (Q:ℝ))])
    have wq : (Q:ℝ)≤W := by
      apply le_of_mul_le_mul_left _ lp
      nlinarith only [normEq,mul_le_mul_of_nonneg_right Lq (Nat.cast_nonneg Q)]
    have sm : (Q:ℝ)/W≤1 := (div_le_one wp).mpr wq
    apply (sum_difference_packing S Q L W (Nat.cast_nonneg _) J I lp wp (rootpow _).le (rootpow _).le box jmem imem).trans
    apply pow_le_pow_left₀ (by positivity)
    have b := mul_le_mul (add_le_add_right low 1) (add_le_add_right sm 1) (by positivity) (by positivity)
    linarith only [b,qroot]
  · let v := Real.sqrt (Real.sqrt Q)
    have vp' : 1≤v := by simpa [v] using Real.sqrt_le_sqrt qroot
    have vsq : v^2=Real.sqrt Q := Real.sq_sqrt (Real.sqrt_nonneg _)
    have bound : (Q:ℝ)/V≤v := by
      apply (div_le_iff₀ vp).mpr
      apply (sq_le_sq₀ (Nat.cast_nonneg Q) (by positivity : 0≤v*V)).mp
      rw [mul_pow,vsq]
      exact normHi.trans (mul_le_mul_of_nonneg_right (le_of_not_ge first) (sq_nonneg _))
    have basic := quadratic_pair_packing H V ((Q:ℝ)/4) ((v2 ▸ rootpow _).le) vp (by positivity) S box hmem
    apply basic.trans
    rw [pow_mul,show 2*((Q:ℝ)/4)/(V/2)=(Q:ℝ)/V by field_simp;ring]
    apply pow_le_pow_left₀ (sq_nonneg _)
    have a := pow_le_pow_left₀ (by positivity : 0≤(Q:ℝ)/V+1) (show (Q:ℝ)/V+1≤2*v by linarith) 2
    nlinarith only [a,vsq]

end SplitRigidity.UROP.CubicTransfer
