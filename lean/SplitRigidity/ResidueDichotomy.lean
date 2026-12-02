import SplitRigidity.FieldWeightResidue
import SplitRigidity.FieldWeightScalar
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import SplitRigidity.Basic

/-! Quantitative alternatives in Lemma 6. -/
open Finset
open scoped BigOperators Classical
namespace SplitRigidity.ResidueStability

/-- Integrating the origin gap yields either small spread or an upper bound on
the largest noncentral product. Here h is the smaller of the central product
and the largest product at a nonzero output. -/
private theorem positive_gap_alternative {q P p κ l h e : ℝ} (hq : 19 ≤ q)
    (hl : 0 ≤ l) (hlκ : l < κ) (hh : 0 ≤ h) (cross : κ*l ≤ h^2)
    (p_le : p ≤ l) (P_ge : κ ≤ P)
    (integral : P-p-(κ-l)+(8*q/19+1)*h-(8*q/19)*l-κ+max (κ-q*l) 0 ≤ e) :
    P-p ≤ 3*e ∨ P-κ+2*h ≤ e := by
  let D := 8*q/19
  have Q : 0 ≤ q := by linarith
  have Dpos : 0 ≤ D := by dsimp [D];positivity
  change P-p-(κ-l)+(D+1)*h-D*l-κ+max (κ-q*l) 0 ≤ e at integral
  by_cases low : q*l ≤ κ
  · right
    rw [max_eq_left (sub_nonneg.mpr low)] at integral
    have small : 4*l ≤ h := by
      apply (sq_le_sq₀ (by positivity) hh).mp
      nlinarith only [cross,mul_le_mul_of_nonneg_right low hl,
        mul_nonneg (show 0≤q-16 by linarith) (sq_nonneg l)]
    have slack : 0 ≤ (D-1)*h-(D+q)*l := by
      nlinarith only [mul_nonneg (show 0≤D-1 by dsimp [D];linarith) (sub_nonneg.mpr small),
        mul_nonneg hl (show 0≤3*D-4-q by dsimp [D];linarith)]
    linarith only [integral,slack,p_le]
  · left
    have kc : 0 < κ := lt_of_le_of_lt hl hlκ
    let s := Real.sqrt (l/κ)
    have sp : 0 ≤ s := Real.sqrt_nonneg _
    have s2 : s^2 = l/κ := Real.sq_sqrt (div_nonneg hl kc.le)
    have eq : κ*s^2=l := by rw [s2];field_simp
    have sle : s ≤ 1 := (sq_le_sq₀ sp zero_le_one).mp (by
      rw [s2,one_pow];exact (div_le_one kc).mpr hlκ.le)
    have hs : κ*s ≤ h := by
      apply (sq_le_sq₀ (mul_nonneg kc.le sp) hh).mp
      calc
        (κ*s)^2 = κ*(κ*s^2) := by ring
        _ ≤ h^2 := by rw [eq];exact cross
    have qs2 : 1 ≤ q*s^2 := by
      apply (le_of_mul_le_mul_left _ kc)
      calc
        κ*1 ≤ q*l := by linarith only [low]
        _ = κ*(q*s^2) := by rw [←eq];ring
    have qs : 4 ≤ q*s := by
      apply (sq_le_sq₀ (by norm_num) (mul_nonneg Q sp)).mp
      nlinarith only [mul_le_mul_of_nonneg_left qs2 Q,hq]
    have pos : 4 ≤ (3*D-1)*s := by
      linarith only [qs,mul_le_mul_of_nonneg_right (show q≤3*D-1 by dsimp [D];linarith) sp]
    have contribution : κ-l ≤ 3*((D+1)*h-D*l-κ) := by
      have factor := mul_nonneg (mul_nonneg kc.le (sub_nonneg.mpr sle)) (sub_nonneg.mpr pos)
      rw [←eq]
      nlinarith only [factor,mul_le_mul_of_nonneg_left hs (show 0≤D+1 by linarith)]
    linarith only [integral,contribution,p_le,P_ge,le_max_right (κ-q*l) 0]

/-- If all noncentral products are bounded by H, and min (w 0) H is
small, averaging shows that the minimum selects H and that the origin has
at least seven eighths of the mass. -/
private theorem central_concentration {K : Type*} [Fintype K] [Zero K]
    (w : K×K → ℝ) (total : ∑ u, w u = 1) (P H e : ℝ)
    (Hpos : 0 ≤ H) (orig : 0 ≤ w 0) (ub : ∀ u, w u ≤ P)
    (others : ∀ u ≠ 0, w u ≤ H)
    (small : e ≤ 1/(4*(Fintype.card K:ℝ)^2))
    (bound : P-w 0+2*min (w 0) H ≤ e) : 7/8 ≤ w 0 := by
  classical
  let q : ℝ := Fintype.card K
  have qpos : 0 < q := by dsimp [q];positivity
  have q2 : 0 ≤ q^2 := sq_nonneg _
  have er : q^2*e ≤ 1/4 := by
    have b := (le_div_iff₀ (show 0 < 4*q^2 by positivity)).mp small
    nlinarith only [b]
  have sumUpper : 1 ≤ q^2*P := by
    have b := Finset.sum_le_sum (s:=univ) (fun u _ => ub u)
    rw [total] at b
    simpa [q,Fintype.card_prod,pow_two,mul_assoc] using b
  have hc : H ≤ w 0 := by
    by_contra! bad
    rw [min_eq_left bad.le] at bound
    have pe : P ≤ e := by linarith only [bound,orig]
    linarith only [sumUpper,mul_le_mul_of_nonneg_left pe q2,er]
  rw [min_eq_right hc] at bound
  have half : 2*H ≤ e := by linarith only [ub 0,bound]
  have elsewhere : (∑ u ∈ univ.erase (0:K×K),w u) ≤ q^2*H := by
    calc
      _ ≤ ∑ _u ∈ univ.erase (0:K×K),H :=
        sum_le_sum (fun u hu => others u (mem_erase.mp hu).1)
      _ ≤ ∑ _u : K×K,H := sum_le_sum_of_subset_of_nonneg (erase_subset ..) (fun _ _ _ => Hpos)
      _ = _ := by simp [q,Fintype.card_prod,pow_two,mul_assoc]
  have decomp := sum_erase_add univ w (mem_univ (0:K×K))
  rw [total] at decomp
  nlinarith only [decomp,elsewhere,mul_le_mul_of_nonneg_left half q2,er]

open FieldWeights

/-- Lemma 6. The first alternative controls every difference of two products,
equivalently the difference between their maximum and their minimum. -/
theorem residue_dichotomy {K : Type*} [Field K] [Fintype K]
    (h2 : (2:K)≠0) (hq : 19≤Fintype.card K)
    (a b c d : K) (ha : a≠0) (hc : c≠0) (hd : d≠0) (disc : d^2=b^2-4*a*c)
    (A B : Law K) (e : ℝ)
    (budget : score (fun u => Row.form a b c u.1 u.2) (pairWeight A.weight B.weight)-1 ≤ e)
    (small : e≤1/(4*(Fintype.card K:ℝ)^2)) :
    (∀ u v : K×K, pairWeight A.weight B.weight u-pairWeight A.weight B.weight v≤3*e) ∨
    7/8≤A.weight 0 ∧ 7/8≤B.weight 0 := by
  classical
  let f (u : K×K) := Row.form a b c u.1 u.2
  let w := pairWeight A.weight B.weight
  let q : ℝ := Fintype.card K
  let l := punctured f w 0
  let H := nonzeroMaximum f w
  let h := min (w 0) H
  have wl (u) : 0≤w u := mul_nonneg (A.nonneg _) (B.nonneg _)
  have total : ∑ u, w u = 1 := by rw [pair_sum,A.total,B.total,one_mul]
  have f0 : f 0=0 := by simp [f,Row.form]
  have E := field_expansion h2 hq a b c d ha hc hd disc
  obtain ⟨P,_,hP'⟩ := univ.exists_max_image w univ_nonempty
  obtain ⟨p,_,hp'⟩ := univ.exists_min_image w univ_nonempty
  have hp (u) := hp' u (mem_univ u)
  have hP (u) := hP' u (mem_univ u)
  suffices w P-w p≤3*e ∨ 7/8≤w 0 by
    rcases this with spread|large
    · exact Or.inl (fun u v => by linarith only [spread,hp v,hP u])
    · have cap (μ : Law K) : μ.weight 0≤1 := by
        rw [←μ.total];exact single_le_sum (fun u _ => μ.nonneg u) (mem_univ 0)
      exact Or.inr ⟨large.trans (mul_le_of_le_one_right (A.nonneg _) (cap B)),
        large.trans (mul_le_of_le_one_left (B.nonneg _) (cap A))⟩
  change score f w - 1 ≤ e at budget
  by_cases low : w 0 ≤ l
  · left
    have ord := ordinary_spread E A.weight B.weight A.nonneg B.nonneg P p
    change (∑ u,w u)+(w P-w p) ≤ q*∑ t,fiber f univ w t at ord
    rw [total,←score_eq_ordinary f0 w low] at ord
    linarith only [ord,budget,hP p]
  have hl : 0 ≤ l := maxOn_nonneg ..
  have hH : 0 ≤ H := maxOn_nonneg ..
  have hh : 0 ≤ h := le_min (wl _) hH
  have cross := (crossed_bound f A.weight B.weight A.nonneg B.nonneg
    (fun x hx => by simp [f,Row.form,ha,hx])
    (fun y hy => by simp [f,Row.form,hc,hy])).2 (le_of_not_ge low)
  have ps := punctured_spread E f0 A.weight B.weight A.nonneg B.nonneg P p cross.1
  change (∑ u,w u)+(w P-w p)-(w 0-l)+(8*q/19+1)*h-(8*q/19)*l-w 0 ≤
    q*∑ t,punctured f w t at ps
  rw [total] at ps
  rw [score_correction] at budget
  change q*(∑ t,punctured f w t)+max (w 0-q*l) 0-1≤e at budget
  obtain ⟨u,hu,hfu⟩ := field_fiber_punctured h2 hq a b c d hc hd disc 0
  have p_le : w p≤l := (hp u).trans (le_maxOn w (mem_filter.mpr
    ⟨mem_erase.mpr ⟨hu,mem_univ _⟩,hfu⟩))
  rcases positive_gap_alternative (q:=q) (e:=e) (by dsimp [q];exact_mod_cast hq) hl (lt_of_not_ge low)
    hh cross.2 p_le (hP 0) (by linarith only [budget,ps]) with spread|central
  · exact Or.inl spread
  · right
    apply central_concentration w total (w P) H e hH (wl _) hP _ small central
    intro u hu
    by_cases zero : f u=0
    · exact (le_maxOn w (mem_filter.mpr ⟨mem_erase.mpr ⟨hu,mem_univ _⟩,zero⟩)).trans
        (cross.1.trans (min_le_right ..))
    · exact le_maxOn w (mem_filter.mpr ⟨mem_univ _,zero⟩)

end SplitRigidity.ResidueStability
