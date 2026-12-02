import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic

/-! The numerical implication for the complementary-prime witness, UROP §4.4.
Distinct primes below 64 in the required progression are 13, 37, and 61.
Accounting for just these three gives the required growth of their product. -/
open Finset
open scoped BigOperators
namespace SplitRigidity.UROP.CubicTransfer

noncomputable def delta (Q t : ℕ) (D : ℝ) :=
  (1/2)*Real.log Q-(t:ℝ)*Real.log 4-Real.log (32*Real.sqrt D)

theorem rate_identity (Q t : ℕ) (D : ℝ) (hQ : 0<Q) (hD : 0<D) :
    4^(t+1)*Real.sqrt Q/((Q:ℝ)/(8*Real.sqrt D))=Real.exp (-delta Q t D) := by
  have q : 0<(Q:ℝ) := by exact_mod_cast hQ
  have s := Real.sq_sqrt q.le
  have scale : -delta Q t D = Real.log (32*Real.sqrt D)+Real.log ((4:ℝ)^t)-
      Real.log (Real.sqrt Q) := by rw [Real.log_pow,Real.log_sqrt q.le];unfold delta;ring
  rw [scale,Real.exp_sub,Real.exp_add,Real.exp_log (by positivity),
    Real.exp_log (by positivity),Real.exp_log (by positivity),pow_succ]
  field_simp
  linear_combination 32*s

private theorem prime_product (P : Finset ℕ) (prime : ∀ p∈P,Nat.Prime p)
    (res : ∀ p∈P,p%12=1) :
    64^P.card ≤ 20*(∏ p∈P,p) := by
  let w (p : ℕ) := (if p=13 then 5 else 1)*(if p=37 then 2 else 1)*(if p=61 then 2 else 1)
  have each (p : ℕ) (hp : p∈P) : 64≤p*w p := by
    have r := res p hp
    have pr := prime p hp
    by_cases big : 64≤p
    · exact big.trans (Nat.le_mul_of_pos_right p (by dsimp [w];split_ifs <;> decide))
    · have cases : p=1 ∨ p=13 ∨ p=25 ∨ p=37 ∨ p=49 ∨ p=61 := by omega
      rcases cases with rfl|rfl|rfl|rfl|rfl|rfl <;> norm_num [w] at *
  have h := Finset.prod_le_prod' each
  have sum : (∏ p∈P,w p)≤20 := by
    simp only [w,Finset.prod_mul_distrib,Finset.prod_ite_eq' ]
    split_ifs <;> decide
  calc
    64^P.card ≤ (∏ p∈P,p)*(∏ p∈P,w p) := by simpa [Finset.prod_mul_distrib] using h
    _ ≤ _ := by simpa [mul_comm] using Nat.mul_le_mul_left (∏ p∈P,p) sum

/-- Every successful quadratic witness from this progression has positive cubic rate. -/
theorem rate_positive (P : Finset ℕ) (prime : ∀ p∈P,Nat.Prime p) (res : ∀ p∈P,p%12=1)
    (D : ℝ) (hD : 1≤D)
    (success : D*(∏ p∈P,((p:ℝ)+1)/(2*p))*(164+64/(↑(∏ p∈P,p):ℝ))<1) :
    0<delta (∏ p∈P,p) P.card D := by
  let Q := ∏ p∈P,p
  let t := P.card
  have hQ : 0<Q := Finset.prod_pos fun p hp => (prime p hp).pos
  have q : 0<(Q:ℝ) := by exact_mod_cast hQ
  have d : 0<D := by linarith
  let rho := ∏ p∈P,((p:ℝ)+1)/(2*p)
  change D*rho*(164+64/(Q:ℝ))<1 at success
  have half : (1/2:ℝ)^t≤rho := by
    dsimp [t,rho]
    rw [←Finset.prod_const]
    apply Finset.prod_le_prod (by intros;norm_num)
    intro p hp
    have hp' : 0<(p:ℝ) := by exact_mod_cast (prime p hp).pos
    apply (le_div_iff₀ (by positivity)).mpr
    linarith
  have rpos : 0<rho := lt_of_lt_of_le (by positivity) half
  have a := mul_le_mul_of_nonneg_left half d.le
  have b := mul_nonneg (mul_nonneg d.le rpos.le) (show 0≤64/(Q:ℝ) by positivity)
  have budget : 164*D<(2:ℝ)^t := by
    rw [one_div,inv_pow] at a
    have h : 164*(D/(2:ℝ)^t)<1 := by rw [div_eq_mul_inv];nlinarith only [a,b,success]
    rw [←mul_div_assoc] at h
    exact (div_lt_one (by positivity)).mp h
  have eight : 8≤t := by
    by_contra! small
    have h := pow_le_pow_right₀ (by norm_num : (1:ℝ)≤2) (show t≤7 by omega)
    norm_num at h
    linarith
  have size : (64:ℝ)^t≤20*(Q:ℝ) := by exact_mod_cast prime_product P prime res
  have two : (256:ℝ)≤2^t := by exact_mod_cast (show 2^8≤2^t from Nat.pow_le_pow_right (by decide) eight)
  have sw : (64:ℝ)^t=2^t*2^t*16^t := by rw [←mul_pow,←mul_pow];norm_num
  have scale : 1024*D*(16:ℝ)^t < Q := by
    rw [sw] at size
    have b1 := mul_lt_mul_of_pos_right budget (by positivity : 0<(16:ℝ)^t)
    have b2 := mul_le_mul_of_nonneg_right two (by positivity : 0≤(2:ℝ)^t*16^t)
    nlinarith only [b1,b2,size,mul_pos d (by positivity : 0<(16:ℝ)^t)]
  have hsq := Real.sq_sqrt d.le
  have qs := Real.sq_sqrt q.le
  have four : ((4:ℝ)^t)^2=16^t := by rw [←pow_mul, mul_comm, pow_mul];norm_num
  have cmp : 32*Real.sqrt D*(4:ℝ)^t<Real.sqrt Q := by
    apply (sq_lt_sq₀ (by positivity) (by positivity)).mp
    rw [mul_pow,mul_pow,hsq,qs,four]
    norm_num
    exact scale
  have id := rate_identity Q t D hQ d
  apply neg_neg_iff_pos.mp
  apply Real.exp_lt_one_iff.mp
  rw [←id,pow_succ]
  apply (div_lt_one (by positivity)).mpr
  apply (lt_div_iff₀ (by positivity)).mpr
  calc
    4^t*4*Real.sqrt Q*(8*Real.sqrt D) = (32*Real.sqrt D*4^t)*Real.sqrt Q := by ring
    _ < Real.sqrt Q*Real.sqrt Q := mul_lt_mul_of_pos_right cmp (Real.sqrt_pos.mpr q)
    _ = _ := by nlinarith only [qs]

end SplitRigidity.UROP.CubicTransfer
