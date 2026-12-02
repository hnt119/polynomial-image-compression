import SplitRigidity.Image
import SplitRigidity.Ferrers
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic

/-! Finite level sets and maxima for the strengthened field inequality. -/
open Finset MeasureTheory
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity.FieldWeights

variable {I J : Type*}

def maxOn (S : Finset I) (w : I → ℝ) : ℝ :=
  ((S.sup (fun p => Real.toNNReal (w p)) : NNReal) : ℝ)

theorem maxOn_nonneg (S : Finset I) (w : I → ℝ) : 0 ≤ maxOn S w :=
  NNReal.coe_nonneg _

theorem le_maxOn {S : Finset I} (w : I → ℝ) {p : I} (hp : p∈S) : w p ≤ maxOn S w :=
  (Real.le_coe_toNNReal _).trans (NNReal.coe_le_coe.mpr (Finset.le_sup (f:=fun x => Real.toNNReal (w x)) hp))

theorem maxOn_le {S : Finset I} {w : I → ℝ} {r : ℝ} (hr : 0≤r)
    (h : ∀ p∈S, w p ≤ r) : maxOn S w ≤ r := by
  rw [←Real.coe_toNNReal r hr]
  apply NNReal.coe_le_coe.mpr
  exact Finset.sup_le (fun p hp => Real.toNNReal_mono (h p hp))

theorem lt_maxOn_iff {S : Finset I} {w : I → ℝ} {z : ℝ} (hz : 0≤z) :
    z < maxOn S w ↔ ∃ p∈S, z < w p := by
  constructor
  · intro h
    by_contra! none
    exact (maxOn_le hz none).not_gt h
  · rintro ⟨p,hp,h⟩
    exact h.trans_le (le_maxOn _ hp)

theorem maxOn_attained {S : Finset I} {w : I → ℝ} (pos : 0 < maxOn S w) :
    ∃ p∈S, w p = maxOn S w := by
  obtain ⟨x,hx,_⟩ := (lt_maxOn_iff le_rfl).mp pos
  obtain ⟨p,hp,high⟩ := S.exists_max_image w ⟨x,hx⟩
  refine ⟨p,hp,le_antisymm (le_maxOn w hp) ?_⟩
  obtain ⟨y,hy,hy'⟩ := (lt_maxOn_iff le_rfl).mp pos
  exact maxOn_le (hy'.le.trans (high y hy)) high

/-- A horizontal level contributes to the weight precisely inside this interval. -/
def step (r z : ℝ) : ℝ := if 0<z ∧ z<r then 1 else 0

private theorem step_indicator (r : ℝ) : step r = (Set.Ioo 0 r).indicator (1 : ℝ → ℝ) := by
  funext z
  simp [step,Set.indicator,Set.mem_Ioo]

private theorem step_int (r : ℝ) : Integrable (step r) := by
  rw [step_indicator,integrable_indicator_iff measurableSet_Ioo]
  exact integrableOn_const (by simp)

private theorem step_sum {r : ℝ} (hr : 0≤r) : ∫ z, step r z = r := by
  rw [step_indicator,integral_indicator_one measurableSet_Ioo,Real.volume_real_Ioo_of_le hr,sub_zero]

def levelSum [Fintype I] (w : I → ℝ) (z : ℝ) : ℝ := ∑ i, step (w i) z

theorem levelSum_card [Fintype I] (w : I → ℝ) {z : ℝ} (hz : 0<z) :
    levelSum w z = ((univ.filter (fun i => z<w i)).card:ℝ) := by
  simp only [levelSum,step,hz,true_and,Finset.sum_boole]

private theorem level_int [Fintype I] (w : I → ℝ) : Integrable (levelSum w) :=
  integrable_finset_sum _ fun i _ => step_int (w i)

private theorem level_sum [Fintype I] (w : I → ℝ) (hw : ∀ i, 0≤w i) :
    ∫ z, levelSum w z = ∑ i, w i := by
  unfold levelSum
  rw [integral_finset_sum _ (fun i _ => step_int (w i))]
  simp only [step_sum (hw _)]

/-- Each term is a coefficient and a nonnegative endpoint of a level interval. -/
def correction : List (ℝ×ℝ) → ℝ → ℝ
  | [], _ => 0
  | (c,r)::ts, z => c*step r z + correction ts z

def correctionMass : List (ℝ×ℝ) → ℝ
  | [] => 0
  | (c,r)::ts => c*max r 0 + correctionMass ts

private theorem correction_int (ts : List (ℝ×ℝ)) : Integrable (correction ts) := by
  induction ts with
  | nil => exact integrable_zero ..
  | cons t ts ih => exact ((step_int t.2).const_mul t.1).add ih

private theorem correction_sum (ts : List (ℝ×ℝ)) :
    ∫ z, correction ts z = correctionMass ts := by
  induction ts with
  | nil => simp [correction,correctionMass]
  | cons t ts ih =>
    change (∫ z, t.1*step t.2 z + correction ts z) = _
    rw [integral_add ((step_int t.2).const_mul t.1) (correction_int ts),integral_const_mul,ih]
    have st : ∫ z, step t.2 z = max t.2 0 := by
      rw [step_indicator,integral_indicator_one measurableSet_Ioo, Real.volume_real_Ioo,sub_zero]
    rw [st]
    rfl

/-- A comparison of the finite level sets, with additional interval
contributions, integrates to the corresponding comparison of total masses. -/
theorem integrate_levels [Fintype I] [Fintype J] (w : I → ℝ) (v : J → ℝ)
    (hw : ∀ i, 0≤w i) (hv : ∀ j, 0≤v j) (ts : List (ℝ×ℝ)) (q : ℝ)
    (bound : ∀ z, 0<z → levelSum w z + correction ts z ≤ q*levelSum v z) :
    (∑ i, w i) + correctionMass ts ≤ q*∑ j, v j := by
  have point (z : ℝ) : levelSum w z + correction ts z ≤ q*levelSum v z := by
    by_cases hz : 0<z
    · exact bound z hz
    · have vanish (ms : List (ℝ×ℝ)) : correction ms z=0 := by
        induction ms with
        | nil => rfl
        | cons t ms ih => simp [correction,step,hz,ih]
      simp [levelSum,step,hz,vanish]
  have res := integral_mono ((level_int w).add (correction_int ts))
    ((level_int v).const_mul q) point
  change (∫ z, levelSum w z + correction ts z) ≤ (∫ z, q*levelSum v z) at res
  rw [integral_add (level_int w) (correction_int ts),integral_const_mul,
    correction_sum,level_sum w hw,level_sum v hv] at res
  exact res

end SplitRigidity.FieldWeights
