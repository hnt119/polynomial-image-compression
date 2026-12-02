import SplitRigidity.UROPUnitCutoff
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls
import Mathlib.Tactic

open Finset MeasureTheory
open scoped BigOperators ENNReal
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits

def logSize {d : ℕ} (x : Fin d→ℝ) := ∑ i, |x i|

private theorem logSize_sub {d : ℕ} (x y : Fin d→ℝ) : logSize (x-y)≤logSize x+logSize y := by
  unfold logSize
  rw [←sum_add_distrib]
  exact sum_le_sum fun i _ => abs_sub (x i) (y i)

private theorem logSize_neg {d : ℕ} (x : Fin d→ℝ) : logSize (-x)=logSize x := by simp [logSize]

def logBall (d : ℕ) (s : ℝ) := {x : Fin d→ℝ | logSize x≤s}

theorem logBall_volume {d : ℕ} [Nonempty (Fin d)] (s : ℝ) (hs : 0≤s) :
    (volume (logBall d s)).toReal = s^d* (2^d / (d.factorial:ℝ)) := by
  have vol := volume_sum_rpow_le (Fin d) (le_rfl : (1:ℝ)≤1) s
  simp only [Real.rpow_one,Fintype.card_fin,div_one,Real.Gamma_nat_eq_factorial] at vol
  change (volume {x : Fin d→ℝ | ∑ i, |x i|≤s}).toReal=_
  rw [vol]
  norm_num [Real.Gamma_add_one,Real.Gamma_one,ENNReal.toReal_mul,ENNReal.toReal_pow,ENNReal.toReal_ofReal,hs,
    show (0:ℝ)≤2^d/(d.factorial:ℝ) by positivity]

theorem logBall_finite {d : ℕ} [Nonempty (Fin d)] (s : ℝ) : volume (logBall d s)≠⊤ := by
  have vol := volume_sum_rpow_le (Fin d) (le_rfl : (1:ℝ)≤1) s
  simp only [Real.rpow_one,one_div,inv_one] at vol
  rw [show logBall d s = {x : Fin d→ℝ | ∑ i, |x i|≤s} from rfl,vol]
  finiteness

/-- Covering the full relative logarithm space by finitely many translates of
a subgroup plus a small ball gives an actual count of distinct short subgroup vectors. -/
theorem lattice_vectors_of_cover {d : ℕ} (hd : 0<d) {s R : ℝ} (hs : 0<s) (hR : 0≤R)
    (Λ : AddSubgroup (Fin d→ℝ)) (centers U : Finset (Fin d→ℝ))
    (cover : ∀ x : Fin d→ℝ, ∃ c∈centers, ∃ l∈Λ, logSize (x-(c+l))≤s)
    (bounded : ∀ u∈Λ,logSize u≤2*(R+s) → u∈U) :
    (R/s)^d ≤ (centers.card : ℝ)*U.card := by
  classical
  letI : Nonempty (Fin d) := ⟨⟨0,hd⟩⟩
  let active (c l : Fin d→ℝ) := l∈Λ ∧ logSize (c+l)≤R+s
  let base (c : Fin d→ℝ) := if h : ∃ l,active c l then h.choose else 0
  have works (c) (h : ∃l,active c l) : active c (base c) := by simp [base,h,h.choose_spec]
  let D (c u : Fin d→ℝ) : Set (Fin d→ℝ) := (fun x => x-(c+base c+u)) ⁻¹' logBall d s
  have covered : logBall d R ⊆ ⋃ c∈centers,⋃ u∈U,D c u := by
    intro x hx
    obtain ⟨c,hc,l,hl,near⟩ := cover x
    have far := logSize_sub x (x-(c+l))
    rw [sub_sub_cancel] at far
    have good : active c l := ⟨hl,far.trans (add_le_add hx near)⟩
    have ref := works c ⟨l,good⟩
    let u := l-base c
    have norm := logSize_sub (c+l) (c+base c)
    rw [add_sub_add_left_eq_sub] at norm
    have hu : u∈U := bounded u (Λ.sub_mem hl ref.1) (norm.trans (by linarith [good.2,ref.2]))
    exact Set.mem_iUnion₂.mpr ⟨c,hc,Set.mem_iUnion₂.mpr ⟨u,hu,by
      change logSize (x-(c+base c+(l-base c))) ≤ s
      rw [show c+base c+(l-base c)=c+l by abel]
      exact near⟩⟩
  have iVol (c u : Fin d→ℝ) : volume (D c u)=volume (logBall d s) := by simp [D,sub_eq_add_neg]
  have ub := (measure_mono (μ:=volume) covered).trans (measure_biUnion_finset_le centers _)
  have ub' : volume (logBall d R) ≤ (centers.card:ℝ≥0∞)*(U.card:ℝ≥0∞)*volume (logBall d s) := by
    apply ub.trans
    calc
      _ ≤ ∑ c∈centers, ∑ u∈U,volume (D c u) := sum_le_sum fun c _ => measure_biUnion_finset_le U _
      _ = _ := by simp [iVol,mul_assoc]
  have realbound := ENNReal.toReal_mono (show (centers.card:ℝ≥0∞)*U.card*volume (logBall d s)≠⊤ from
    ENNReal.mul_ne_top (by finiteness) (logBall_finite _)) ub'
  rw [ENNReal.toReal_mul,ENNReal.toReal_mul,ENNReal.toReal_natCast,ENNReal.toReal_natCast,
    logBall_volume _ hR,logBall_volume _ hs.le,←mul_assoc] at realbound
  rw [div_pow]
  exact (div_le_iff₀ (pow_pos hs _)).mpr (le_of_mul_le_mul_right realbound (by positivity))

/-- At the report's cutoff, a log-space cover with the charged number of
centers forces at least two to the degree distinct order-log vectors. -/
theorem candidate_population_of_cover {d : ℕ} (hd : 0<d) {W g T : ℝ} (hW : 1≤W) (hg : 0<g)
    (Λ : AddSubgroup (Fin d→ℝ)) (centers U : Finset (Fin d→ℝ))
    (count : (centers.card:ℝ) ≤ W^d)
    (cover : ∀ x : Fin d→ℝ, ∃ c∈centers, ∃ l∈Λ, logSize (x-(c+l))≤3*d*g)
    (bounded : ∀ u∈Λ, logSize u≤d*cutoff T → u∈U)
    (large : Real.exp (2*(6*Real.exp 1*W*g)/3)≤T) : 2^d≤U.card := by
  have dw : (0:ℝ)<d := by exact_mod_cast hd
  have wp : 0<W := lt_of_lt_of_le zero_lt_one hW
  let s := 3*(d:ℝ)*g
  have hs : 0<s := by dsimp [s]; positivity
  have ee : (2:ℝ)≤Real.exp 1 := by linarith [Real.add_one_le_exp (1:ℝ)]
  have hrad : 2*(2*W*s+s)≤d*cutoff T := by
    calc
      _ = (d:ℝ)*((12*W+6)*g) := by dsimp [s]; ring
      _ ≤ (d:ℝ)*(2*(6*Real.exp 1*W*g)) := by
        apply mul_le_mul_of_nonneg_left _ dw.le
        rw [show 2*(6*Real.exp 1*W*g)=(12*Real.exp 1*W)*g by ring]
        exact mul_le_mul_of_nonneg_right (by nlinarith [mul_le_mul_of_nonneg_right ee wp.le]) hg.le
      _ ≤ _ := mul_le_mul_of_nonneg_left (cutoff_ge T large) dw.le
  have bound := lattice_vectors_of_cover hd hs (R:=2*W*s) (by positivity) Λ centers U cover
    (fun u hu nu => bounded u hu (nu.trans hrad))
  rw [mul_div_cancel_right₀ _ hs.ne',mul_pow] at bound
  have cmp := bound.trans (mul_le_mul_of_nonneg_right count (Nat.cast_nonneg _))
  rw [mul_comm (2^d:ℝ) (W^d)] at cmp
  exact_mod_cast le_of_mul_le_mul_left cmp (pow_pos wp d)

/-- Combining coset representatives for the order subgroup with the maximal
order cover charges the finite index once. -/
theorem refine_cover {d : ℕ} (E R : AddSubgroup (Fin d→ℝ))
    (C B : Finset (Fin d→ℝ)) (s : ℝ)
    (cover : ∀x : Fin d→ℝ, ∃ c∈C, ∃ l∈E, logSize (x-(c+l))≤s)
    (cosets : ∀l∈E, ∃b∈B, l-b∈R) :
    ∃ A : Finset (Fin d→ℝ), A.card≤C.card*B.card ∧
      ∀x : Fin d→ℝ, ∃ a∈A, ∃u∈R, logSize (x-(a+u))≤s := by
  classical
  refine ⟨(C×ˢB).image (fun p => p.1+p.2),card_image_le.trans (by rw [card_product]),?_⟩
  intro x
  obtain ⟨c,hc,l,hl,near⟩ := cover x
  obtain ⟨b,hb,hu⟩ := cosets l hl
  refine ⟨c+b, mem_image.mpr ⟨(c,b),mem_product.mpr ⟨hc,hb⟩,rfl⟩,l-b,hu,?_⟩
  rwa [show c+b+(l-b)=c+l by abel]

end SplitRigidity.UROP.UnitOrbits
