import SplitRigidity.FieldWeightBounds

open Finset
open scoped Classical
namespace SplitRigidity.FieldWeights

theorem correction_positive {k l h q D : ℝ} (hl : 0<l) (hlk : l<k)
    (hlh : l≤h) (_hhk : h≤k) (crossed : k*l≤h^2) (hq : 19≤q) (hD : Real.sqrt q<D) :
    0<D*(h-l)-(k-h)+max (k-q*l) 0 := by
  let s := Real.sqrt q
  have sqs : s^2=q := Real.sq_sqrt (by linarith)
  have spos : 0≤s := Real.sqrt_nonneg _
  have dh : 0<h-l := by
    by_contra! no
    have he : h=l := by linarith
    subst h
    nlinarith only [crossed,mul_pos hl (sub_pos.mpr hlk)]
  have estimate : min k (q*l)-h≤s*(h-l) := by
    rcases le_total h (s*l) with lo|hi
    · have compare := mul_le_mul_of_nonneg_right lo dh.le
      have bound : k-h≤s*(h-l) := by
        apply le_of_mul_le_mul_right (a:=l) _ hl
        nlinarith only [crossed,compare]
      linarith only [min_le_left k (q*l), bound]
    · have hpos : 0≤(s+1)*(h-s*l) := mul_nonneg (by linarith) (by linarith)
      have substitute := congrArg (fun v : ℝ => v*l) sqs
      dsimp at substitute
      nlinarith only [min_le_right k (q*l),hpos,substitute]
  have gain := mul_lt_mul_of_pos_right hD dh
  change s*(h-l)<D*(h-l) at gain
  rcases le_total k (q*l) with lo|hi
  · rw [min_eq_left lo] at estimate
    rw [max_eq_right (sub_nonpos.mpr lo)]
    linarith
  · rw [min_eq_right hi] at estimate
    rw [max_eq_left (sub_nonneg.mpr hi)]
    linarith

variable {K : Type*} [Fintype K] [Zero K]

/-- Opposite axis pairs formed from an attaining punctured zero pair give
two genuine nonzero-output witnesses. Their product is exactly the crossed weight. -/
theorem crossed_bound (f : K×K → K) (A B : K→ℝ) (hA : ∀ x, 0≤A x) (hB : ∀ x, 0≤B x)
    (ax : ∀ x:K, x≠0 → f (x,0)≠0) (ay : ∀ y:K, y≠0 → f (0,y)≠0) :
    let w := pairWeight A B
    let k := w 0
    let l := punctured f w 0
    let H := nonzeroMaximum f w
    k*l ≤ H^2 ∧ (l≤k → l≤min k H ∧ k*l≤(min k H)^2) := by
  classical
  let w := pairWeight A B
  let l := punctured f w 0
  let H := nonzeroMaximum f w
  have hl : 0≤l := maxOn_nonneg _ _
  have hH : 0≤H := maxOn_nonneg _ _
  have hw (p : K×K) : 0≤w p := mul_nonneg (hA _) (hB _)
  have cl : w 0*l≤H^2 := by
    rcases eq_or_lt_of_le hl with he|hp
    · rw [←he,mul_zero]; positivity
    obtain ⟨⟨x,y⟩,mem,weight⟩ := maxOn_attained hp
    obtain ⟨m,z⟩ := mem_filter.mp mem
    have nz : (x,y)≠(0:K×K) := (mem_erase.mp m).1
    have hx : x≠0 := by
      rintro rfl
      by_cases e : y=0
      · exact nz (Prod.ext rfl e)
      · exact ay y e z
    have hy : y≠0 := by rintro rfl; exact ax x hx z
    have left : w (x,0)≤H := le_maxOn w (mem_filter.mpr ⟨mem_univ _,ax x hx⟩)
    have right : w (0,y)≤H := le_maxOn w (mem_filter.mpr ⟨mem_univ _,ay y hy⟩)
    change w (x,y)=l at weight
    calc
      _ = w (x,0)*w (0,y) := by rw [←weight]; unfold w pairWeight; dsimp; ring
      _ ≤ H^2 := by rw [sq]; exact mul_le_mul left right (hw _) hH
  refine ⟨cl,?_⟩
  intro lk
  have lh : l≤H := by
    by_contra! bad
    nlinarith only [cl,mul_nonneg hl (sub_nonneg.mpr lk),mul_pos (sub_pos.mpr bad) (show 0<l+H by linarith)]
  refine ⟨le_min lk lh,?_⟩
  rcases le_total (w 0) H with hk|hh
  · rw [min_eq_left hk]; nlinarith only [mul_nonneg (hw 0) (sub_nonneg.mpr lk)]
  · rw [min_eq_right hh]; exact cl

end SplitRigidity.FieldWeights
