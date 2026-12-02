import SplitRigidity.UROP
import SplitRigidity.UROPLattice
import SplitRigidity.Transfer

open Finset NumberField NumberField.InfinitePlace
open scoped BigOperators Classical NNReal

namespace SplitRigidity.UROP
noncomputable section

/-- The integral square-class density, including the zero square in each residue field. -/
def squareDensity (P : Finset ℕ) : ℝ := ∏ p ∈ P, (((p+1)/2 : ℕ):ℝ)/(p:ℝ)

private theorem squareDensity_bounds (P : Finset ℕ) (hp : ∀ p ∈ P, 5≤p) :
    0<squareDensity P ∧ squareDensity P ≤ (3/5:ℝ)^P.card := by
  unfold squareDensity
  constructor
  · apply prod_pos
    intro p h
    have h5 := hp p h
    have ht : 0<(p+1)/2 := by omega
    exact div_pos (by exact_mod_cast ht) (by exact_mod_cast (show 0<p by omega))
  · rw [←prod_const]
    apply prod_le_prod
    · intro p _; positivity
    · intro p h
      have h5 := hp p h
      have htwo : 2*((p+1)/2) ≤ p+1 := by omega
      have r5 : (5:ℝ)≤p := by exact_mod_cast h5
      have rt : (2:ℝ)*(((p+1)/2:ℕ):ℝ)≤p+1 := by exact_mod_cast htwo
      apply (div_le_iff₀ (show (0:ℝ)<p by linarith)).mpr
      linarith

/-- A single parameter makes the quadratic splitting-prime count dominate the
discriminant cost C ℓ log ℓ, uniformly for every tower supplied at that ℓ. -/
theorem choose_tower_size {C M : ℝ} (hC : 0≤C) (hM : 1≤M) (ℓ₀ : ℕ) :
    ∃ ℓ ≥ ℓ₀, ∀ (D : ℝ) (P : Finset ℕ), 0<D → Real.log D≤C*ℓ*Real.log ℓ →
      P.card=(ℓ-1)^2/100 → (∀ p ∈ P, 5≤p) → 0<M*D*squareDensity P ∧ M*D*squareDensity P<1 := by
  let k := -Real.log (3/5)
  have hk : 0<k := neg_pos.mpr (Real.log_neg (by norm_num) (by norm_num))
  obtain ⟨j,hj⟩ := exists_nat_gt ((Real.log M + 143*C)/k)
  let n := j+ℓ₀+1
  let ℓ := 10*n^2+1
  have n1 : 1≤n := by dsimp [n]; omega
  have ℓbound : ℓ₀≤ℓ := by
    have h : ℓ₀≤n := by dsimp [n]; omega
    have hh : n≤n^2 := Nat.le_pow (by decide : 0<2)
    dsimp [ℓ]; omega
  have nR : (1:ℝ)≤n := by exact_mod_cast n1
  have npos : (0:ℝ)<n := by linarith
  have lcast : (ℓ:ℝ)=10*(n:ℝ)^2+1 := by simp [ℓ]
  have ll : (ℓ:ℝ)≤11*n^2 := by rw [lcast]; nlinarith [sq_nonneg ((n:ℝ)-1)]
  have llpos : 0<(ℓ:ℝ) := by rw [lcast]; positivity
  have logn := Real.log_le_sub_one_of_pos npos
  have log11 := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ)<11)
  have logl : Real.log (ℓ:ℝ)≤13*n := calc
    _ ≤ Real.log (11*(n:ℝ)^2) := Real.log_le_log llpos ll
    _ = Real.log 11+2*Real.log n := by rw [Real.log_mul (by norm_num) (pow_ne_zero _ npos.ne'),Real.log_pow]; norm_num
    _ ≤ _ := by linarith
  have discr : C*(ℓ:ℝ)*Real.log ℓ ≤ 143*C*(n:ℝ)^3 := calc
    _ ≤ C*(ℓ:ℝ)*(13*n) := mul_le_mul_of_nonneg_left logl (by positivity)
    _ ≤ C*(11*(n:ℝ)^2)*(13*n) := by gcongr
    _ = _ := by ring
  have big : Real.log M+143*C < (n:ℝ)*k := by
    have hjn : (j:ℝ)≤n := by exact_mod_cast (show j≤n by dsimp [n]; omega)
    exact (div_lt_iff₀ hk).mp (hj.trans_le hjn)
  have cube : 1≤(n:ℝ)^3 := one_le_pow₀ nR
  have lgM := Real.log_nonneg hM
  have dominate : Real.log M+143*C*(n:ℝ)^3 < (n:ℝ)^4*k := by
    have hb := mul_lt_mul_of_pos_right big (pow_pos npos 3)
    have hm := mul_le_mul_of_nonneg_left cube lgM
    nlinarith only [hb,hm]
  refine ⟨ℓ,ℓbound,?_⟩
  intro D P hD cost cnt hp
  obtain ⟨rho,frac⟩ := squareDensity_bounds P hp
  have mpos : 0<M := by linarith
  have tval : P.card=n^4 := by
    rw [cnt]; dsimp [ℓ]; rw [show (10*n^2)^2=n^4*100 by ring]; exact Nat.mul_div_cancel _ (by decide)
  constructor
  · positivity
  · apply lt_of_le_of_lt (mul_le_mul_of_nonneg_left frac (mul_pos mpos hD).le)
    apply (Real.log_lt_log_iff (by positivity) (by norm_num)).mp
    rw [Real.log_one,Real.log_mul (mul_pos mpos hD).ne' (by positivity),Real.log_mul mpos.ne' hD.ne',Real.log_pow,tval]
    push_cast
    dsimp [k] at dominate
    linarith only [cost,discr,dominate]

/-- The real coefficient cost governing the auxiliary image box. -/
def coeffCost (a b c e : ℤ) : ℝ := (|(a:ℝ)|+|(b:ℝ)|)^2+|(c:ℝ)|+|(e:ℝ)|

/-- The actual real input, its lower and upper populations, and its entire
image at one supplied layer. The common radius is chosen before the layer. -/
theorem real_layer (K : Type*) [Field K] [NumberField K] [IsTotallyReal K]
    (a b c e : ℤ) (P : Finset ℕ) (prime : ∀ p∈P, p.Prime) (large : ∀ p∈P, 5≤p)
    (D : ℝ) (hD : 0<D) (rd : |(discr K:ℝ)|=D^(Module.finrank ℚ K))
    (crt : Nonempty ((𝓞 K ⧸ Ideal.span {((∏ p∈P,p : ℕ):𝓞 K)}) ≃+*
      (∀ i : P, Fin (Module.finrank ℚ K) → ZMod i.val)))
    (X : ℝ≥0) (hX : (∏ p∈P,p : ℝ)≤X) (hX2 : 2*Real.sqrt D≤X) :
    ∃ A : Finset ℝ,
      (2:ℝ)^(Module.finrank ℚ K) ≤ A.card ∧
      (A.card:ℝ)≤(2*X+1:ℝ)^(Module.finrank ℚ K) ∧
      ((image₂ (auxiliary a b c e (1:ℝ)) A A).card:ℝ) ≤
        ((2*coeffCost a b c e+1)*D*squareDensity P)^(Module.finrank ℚ K)*(A.card:ℝ)^2 := by
  classical
  letI : ∀ i:P, Fact (Nat.Prime i.val) := fun i => ⟨prime i.val i.property⟩
  let R : ℕ := ∏ p∈P,p
  let B := inputBox K X
  let d := Module.finrank ℚ K
  let H := coeffCost a b c e
  have hH : 0≤H := by dsimp [H,coeffCost]; positivity
  have hRp : 0<R := prod_pos fun p hp => (prime p hp).pos
  have Rp : (0:ℝ)<R := Nat.cast_pos.mpr hRp
  have Rle : (R:ℝ)≤X := by simpa [R] using hX
  have rone : 1≤(R:ℝ) := by exact_mod_cast hRp
  have xone : 1≤(X:ℝ) := rone.trans Rle
  have box : ∀ z∈B, ∀ w : InfinitePlace K, w (z:K)≤X :=
    fun z hz => mem_inputBox.mp hz
  let w : InfinitePlace K := Classical.choice inferInstance
  let ι := (embedding_of_isReal (IsTotallyReal.isReal w)).comp (algebraMap (𝓞 K) K)
  have iinj : Function.Injective ι := (embedding_of_isReal (IsTotallyReal.isReal w)).injective.comp
    (show Function.Injective (algebraMap (𝓞 K) K) from Subtype.val_injective)
  have ir : ι (R:𝓞 K)≠0 := by rw [map_natCast]; exact Rp.ne'
  have sqrtD : Real.sqrt |(discr K:ℝ)| = (Real.sqrt D)^d := by
    rw [rd]
    apply (Real.sqrt_eq_iff_mul_self_eq (pow_nonneg hD.le _) (by positivity)).mpr
    rw [←mul_pow,Real.mul_self_sqrt hD.le]
  obtain ⟨hcard,_,hout⟩ := same_set_scaling ι iinj a b c e (R:𝓞 K) ir B
  refine ⟨B.image (fun x => ι x / ι (R:𝓞 K)),?_,?_,?_⟩ <;> rw [hcard]
  · have pop := inputBox_lower K X
    rw [sqrtD] at pop
    have xx := pow_le_pow_left₀ (by positivity : 0≤2*Real.sqrt D) hX2 d
    rw [mul_pow] at xx
    apply le_of_mul_le_mul_right (a:= (Real.sqrt D)^d)
    · exact xx.trans pop
    · positivity
  · simpa [d] using integer_class_packing B X 1 X.property (by decide) box (by simp)
  · rw [hout]
    have odd (i:P) : (2:ZMod i.val)≠0 := by
      intro bad
      have hdv : i.val ∣ 2 := (ZMod.natCast_eq_zero_iff _ _).mp (by simpa using bad)
      have := Nat.le_of_dvd (by decide : 0<2) hdv
      have := large i.val i.property
      omega
    have out := layer_image_bound (K:=K) (fun i:P => ZMod i.val) odd a b c e R hRp crt.some B X Rle box
    change ((image₂ _ B B).card:ℝ) ≤ (∏ i:P, (( ((Fintype.card (ZMod i.val)+1)/2 : ℕ) :ℝ))^d) *
      (2*(H*X^2)/(R:ℝ)+1)^d at out
    simp only [ZMod.card] at out
    let Q : ℝ := ∏ p∈P, (((p+1)/2 :ℕ):ℝ)
    have density : squareDensity P=Q/R := by simp [squareDensity,Q,R,prod_div_distrib]
    have num : (∏ i:P, (((i.val+1)/2:ℕ):ℝ)^d)=Q^d := by
      change (∏ i:P, (fun p : ℕ => (((p+1)/2:ℕ):ℝ)^d) i.val) = (∏ p∈P, (((p+1)/2:ℕ):ℝ))^d
      exact (Finset.prod_coe_sort P (fun p : ℕ => (((p+1)/2:ℕ):ℝ)^d)).trans
        (Finset.prod_pow P d (fun p : ℕ => (((p+1)/2:ℕ):ℝ)))
    rw [num,←mul_pow] at out
    have bh : Q*(2*(H*X^2)/R+1) ≤ squareDensity P*((2*H+1)*X^2) := by
      rw [density]
      have qpos : 0≤Q := by dsimp [Q]; positivity
      have rx : (R:ℝ)≤(X:ℝ)^2 := Rle.trans (by nlinarith [mul_nonneg (sub_nonneg.mpr xone) X.property])
      field_simp [Rp.ne']
      nlinarith only [mul_nonneg qpos (sub_nonneg.mpr rx)]
    have hraw := pow_le_pow_left₀ (by dsimp [Q]; positivity : 0≤Q*(2*(H*X^2)/R+1)) bh d
    have pop := inputBox_lower K X
    rw [sqrtD] at pop
    have xSq : ((X:ℝ)^2)^d ≤ D^d*(B.card:ℝ)^2 := by
      rw [←pow_mul, Nat.mul_comm,pow_mul]
      have sqp := pow_le_pow_left₀ (by positivity : 0≤(X:ℝ)^(Module.finrank ℚ K)) pop 2
      have dsq : ((Real.sqrt D)^d)^2=D^d := by
        rw [←pow_mul, Nat.mul_comm d 2, pow_mul, Real.sq_sqrt hD.le]
      rw [mul_pow, dsq] at sqp
      exact (by simpa [B,d,mul_comm] using sqp)
    calc
      _ ≤ (squareDensity P*((2*H+1)*X^2))^d := out.trans hraw
      _ = (squareDensity P*(2*H+1))^d*((X:ℝ)^2)^d := by rw [←mul_assoc,mul_pow]
      _ ≤ (squareDensity P*(2*H+1))^d*(D^d*(B.card:ℝ)^2) :=
        mul_le_mul_of_nonneg_left xSq (pow_nonneg (mul_nonneg (squareDensity_bounds P large).1.le (by linarith)) _)
      _ = _ := by simp only [mul_pow]; dsimp only [H,d]; ring

end
end SplitRigidity.UROP
