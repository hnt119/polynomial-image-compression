import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Tactic

open Finset
open scoped BigOperators
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits

def cutoff (T : ℝ) := Real.log (48*T^6)/2

/-- Reciprocal multipliers at a complex place, with both endpoints in the window. -/
private theorem pair_bound {T s p m : ℝ} (hT : 0<T) (hm : 0<m)
    (p0 : p≤2*T) (m0 : m≤2*T) (p1 : p*Real.exp s≤2*T) (m1 : m*Real.exp (-s)≤2*T) :
    p*m*Real.exp |s| ≤4*T^2 := by
  by_cases hs : 0≤s
  · rw [abs_of_nonneg hs]
    nlinarith only [mul_le_mul p1 m0 hm.le (by positivity : 0≤2*T)]
  · rw [abs_of_nonpos (le_of_not_ge hs)]
    nlinarith only [mul_le_mul p0 m1 (by positivity : 0≤m*Real.exp (-s)) (by positivity : 0≤2*T)]

/-- The product formula and the two endpoint windows force the report's cutoff,
with both occurrences of each complex place in the absolute norm. -/
theorem return_cutoff {d : ℕ} {T : ℝ} (hT : 0<T)
    (realPlace plus minus t : Fin d→ℝ) (rpos : ∀ i,0<realPlace i)
    (ppos : ∀ i,0<plus i) (mpos : ∀ i,0<minus i)
    (rwin : ∀ i,realPlace i≤3*T^2) (pwin : ∀ i,plus i≤2*T) (mwin : ∀ i,minus i≤2*T)
    (preturn : ∀ i,plus i*Real.exp (t i) ≤2*T) (mreturn : ∀ i,minus i*Real.exp (-t i) ≤2*T)
    (normLower : 1≤(∏ i,realPlace i)*(∏ i,plus i*minus i)^2) :
    ∑ i,|t i| ≤ d*cutoff T := by
  let z i := plus i*minus i
  have zp (i) : 0<z i := mul_pos (ppos _) (mpos _)
  have rp : 0<∏ i,realPlace i := prod_pos fun i _ => rpos _
  have mp : 0<∏ i,z i := prod_pos fun i _ => zp _
  change 1≤(∏ i,realPlace i)*(∏ i,z i)^2 at normLower
  have prod := Real.log_nonneg normLower
  rw [Real.log_mul rp.ne' (pow_ne_zero _ mp.ne'),Real.log_pow, Real.log_prod _ _ (fun i _ => (rpos i).ne'), Real.log_prod _ _ (fun i _ => (zp i).ne')] at prod
  have hi (i) : Real.log (z i)+|t i| ≤ Real.log (4*T^2) := by
    have p := pair_bound hT (mpos i) (pwin i) (mwin i) (preturn i) (mreturn i)
    change z i*Real.exp |t i| ≤ _ at p
    have hh := Real.log_le_log (mul_pos (zp _) (Real.exp_pos _)) p
    rwa [Real.log_mul (zp _).ne' (Real.exp_pos _).ne',Real.log_exp] at hh
  have rr := sum_le_sum (s:=univ) (fun i _ => Real.log_le_log (rpos i) (rwin i))
  have zz := sum_le_sum (s:=univ) (fun i _ => hi i)
  simp only [sum_const,card_univ,Fintype.card_fin,nsmul_eq_mul,sum_add_distrib] at rr zz
  have logid : Real.log (48*T^6)=2*Real.log (4*T^2)+Real.log (3*T^2) := by
    rw [show 48*T^6=(4*T^2)^2*(3*T^2) by ring,Real.log_mul (by positivity) (by positivity),Real.log_pow];norm_num
  unfold cutoff
  rw [logid]
  push_cast at prod
  linarith only [prod,rr,zz]

/-- The lattice count gives the claimed candidate population as soon as its
explicit radius dominates twice the order-unit covolume constant. -/
theorem candidate_population (d w U : ℕ) (hw : 1≤w) {H K : ℝ} (hK : 0<K) (hH : 2*K≤H)
    (count : w*((d:ℝ)*H)^d/((d.factorial:ℝ)*K^d) ≤ U) : 2^d≤U := by
  have fd : (0:ℝ)<d.factorial := by exact_mod_cast d.factorial_pos
  have kd : 0<K^d := pow_pos hK _
  have win : (1:ℝ)≤w := by exact_mod_cast hw
  have fbound : (d.factorial:ℝ)≤(d:ℝ)^d := by exact_mod_cast d.factorial_le_pow
  have lower : (2:ℝ)^d*K^d≤H^d := by
    rw [←mul_pow]
    exact pow_le_pow_left₀ (by positivity) hH _
  apply (Nat.cast_le (α:=ℝ)).mp
  push_cast
  apply le_trans _ count
  apply (le_div_iff₀ (mul_pos fd kd)).mpr
  rw [mul_pow]
  have nh : 0≤(d:ℝ)^d*H^d := mul_nonneg (by positivity) (pow_nonneg (by linarith) _)
  calc
    _ = (d.factorial:ℝ)*(2^d*K^d) := by ring
    _ ≤ (d:ℝ)^d*H^d := mul_le_mul fbound lower (by positivity) (by positivity)
    _ ≤ _ := le_mul_of_one_le_left nh win

/-- T chosen as in Appendix C.2 automatically has the required logarithmic radius. -/
theorem cutoff_ge {K : ℝ} (T : ℝ) (large : Real.exp (2*K/3)≤T) : 2*K≤cutoff T := by
  have hT := (Real.exp_pos _).trans_le large
  have lo := Real.log_le_log (Real.exp_pos _) large
  rw [Real.log_exp] at lo
  unfold cutoff
  rw [Real.log_mul (by norm_num : (48:ℝ)≠0) (pow_ne_zero _ hT.ne'),Real.log_pow]
  linarith [Real.log_nonneg (by norm_num : (1:ℝ)≤48)]

end SplitRigidity.UROP.UnitOrbits
