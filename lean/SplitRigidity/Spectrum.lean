import SplitRigidity.Row
import Mathlib.Data.Fintype.Units

namespace SplitRigidity.Spectrum
open Finset
open scoped BigOperators Classical

noncomputable section
variable {F : Type*} [Field F] [Fintype F]

private def delta {T : Type*} (u v : T) : ℝ := if u = v then 1 else 0

private theorem delta_test {T : Type*} [Fintype T] (a : T) (g : T → ℝ) :
    ∑ t, delta a t * g t = g a := by
  classical
  simp [delta, ite_mul]

private theorem delta_dot {T : Type*} [Fintype T] (a b : T) :
    ∑ t, delta a t * delta b t = delta a b := by
  rw [delta_test]
  simp [delta, eq_comm]

def fullCount (x t : F) : ℝ := ∑ y : F, delta (y^2-x^2) t

/-- Row weights before normalization, expressed in the translated column variable Y.
Exactly the column Y=x is excluded. -/
def pinnedCount (x t : F) : ℝ := ∑ y : F, if y = x then 0 else delta (y^2-x^2) t

theorem pinnedCount_eq (x t : F) : pinnedCount x t = fullCount x t - delta (0:F) t := by
  classical
  apply eq_sub_iff_add_eq.mpr
  calc
    pinnedCount x t + delta (0:F) t =
        (∑ y, if y=x then 0 else delta (y^2-x^2) t) +
        ∑ y : F, if y=x then delta (y^2-x^2) t else 0 := by simp [pinnedCount]
    _ = _ := by
      rw [← sum_add_distrib]
      apply sum_congr rfl
      intro y _
      by_cases hy : y=x <;> simp [hy]

/-- The two factors of a difference of squares give unrestricted coordinates. -/
private def diffSumEquiv (h2 : (2:F) ≠ 0) : (F × F) ≃ (F × F) where
  toFun p := (p.1-p.2,p.1+p.2)
  invFun p := ((p.1+p.2)/2,(p.2-p.1)/2)
  left_inv p := by ext <;> dsimp <;> field_simp [h2] <;> ring
  right_inv p := by ext <;> dsimp <;> field_simp [h2] <;> ring

private theorem mul_fiber (u h : F) :
    ∑ v, delta (u*v) h =
      1 + (if u=0 then (if h=0 then (Fintype.card F : ℝ) else 0) - 1 else 0) := by
  classical
  by_cases hu : u=0
  · subst u
    by_cases hh : h=0 <;> simp [delta,hh,eq_comm]
  · have heq (v:F) : u*v=h ↔ v=h/u := by
      rw [eq_div_iff hu, mul_comm u v]
    simp [delta,heq,hu]

theorem fullCount_gram (h2 : (2:F) ≠ 0) (x z : F) :
    ∑ t, fullCount x t * fullCount z t =
      Fintype.card F - 1 + (if x^2=z^2 then (Fintype.card F:ℝ) else 0) := by
  classical
  let H := x^2-z^2
  calc
    ∑ t, fullCount x t * fullCount z t =
        ∑ y : F, ∑ w : F, ∑ t, delta (y^2-x^2) t * delta (w^2-z^2) t := by
      simp only [fullCount, sum_mul]
      simp only [mul_sum]
      rw [sum_comm]
      apply sum_congr rfl
      intro y _
      rw [sum_comm]
    _ = ∑ y : F, ∑ w : F, delta ((y-w)*(y+w)) H := by
      simp_rw [delta_dot]
      congr 1
      ext y
      apply sum_congr rfl
      intro w _
      have hm : y^2-x^2=w^2-z^2 ↔ (y-w)*(y+w)=H := by
        dsimp [H]; constructor <;> intro h <;> linear_combination h
      simp only [delta,hm]
    _ = ∑ u : F, ∑ v : F, delta (u*v) H := by
      have e := (diffSumEquiv h2).sum_comp (fun p : F × F => delta (p.1*p.2) H)
      simpa only [Fintype.sum_prod_type, diffSumEquiv, Equiv.coe_fn_mk] using e
    _ = _ := by
      simp only [mul_fiber, sum_add_distrib, sum_const, card_univ, nsmul_eq_mul, mul_one]
      simp [H, sub_eq_zero]
      ring

/-- The field row Gram identity for the actual pinned relation. -/
theorem pinnedCount_gram (h2 : (2:F) ≠ 0) (x z : F) :
    ∑ t, pinnedCount x t * pinnedCount z t =
      Fintype.card F - fullCount x 0 - fullCount z 0 +
      (if x^2=z^2 then (Fintype.card F:ℝ) else 0) := by
  classical
  calc
    _ = ∑ t, ((fullCount x t * fullCount z t - delta (0:F) t * fullCount x t)
        - delta (0:F) t * fullCount z t + delta (0:F) t * delta (0:F) t) := by
      apply sum_congr rfl
      intro t _
      rw [pinnedCount_eq,pinnedCount_eq]
      ring
    _ = _ := by
      rw [sum_add_distrib, sum_sub_distrib, sum_sub_distrib, fullCount_gram h2,
        delta_test, delta_test, delta_dot]
      simp [delta]
      ring

/-- The unnormalized field operator with the unit column condition. -/
def fieldOp (g : F → ℝ) (x : F) : ℝ := ∑ t, pinnedCount x t * g t

theorem fieldOp_rows (g : F → ℝ) (x : F) :
    fieldOp g x = ∑ y, if y=x then 0 else g (y^2-x^2) := by
  classical
  unfold fieldOp pinnedCount
  simp_rw [sum_mul]
  rw [sum_comm]
  apply sum_congr rfl
  intro y _
  by_cases hy : y=x
  · simp [hy]
  · simp [hy,delta_test]

theorem fieldOp_sum_zero (h2 : (2:F) ≠ 0) {g : F → ℝ} (hg : ∑ t,g t=0) :
    ∑ x, fieldOp g x=0 := by
  classical
  have hw (x:F) : fieldOp g x = ∑ w:F, if w=0 then 0 else g ((2*w)*x+w^2) := by
    rw [fieldOp_rows,
      ← Equiv.sum_comp (Equiv.addLeft x) (fun y => if y=x then 0 else g (y^2-x^2))]
    apply sum_congr rfl; intro w _
    by_cases hw : w=0
    · simp [hw]
    · simp only [Equiv.coe_addLeft, add_eq_left, hw,if_false]
      congr 1
      ring
  simp_rw [hw]
  rw [sum_comm]
  apply sum_eq_zero
  intro w _
  by_cases hw0 : w=0
  · simp [hw0]
  · simp only [hw0,if_false]
    exact (Equiv.sum_comp ((Equiv.mulLeft₀ (2*w) (mul_ne_zero h2 hw0)).trans (Equiv.addRight (w^2))) g).trans hg

def fieldAdj (g : F → ℝ) (t : F) : ℝ := ∑ x, g x * pinnedCount x t

theorem fieldAdj_pair (g h : F → ℝ) :
    ∑ t, fieldAdj g t * h t = ∑ x, g x * fieldOp h x := by
  unfold fieldAdj fieldOp
  simp_rw [sum_mul, mul_sum]
  rw [sum_comm]
  simp only [mul_assoc]

private theorem signSum (g : F → ℝ) (x : F) :
    ∑ z, (if x^2=z^2 then g z else 0) =
      g x + (if x= -x then 0 else g (-x)) := by
  classical
  calc
    _ = ∑ z, ((if z=x then g z else 0) +
          if x ≠ -x ∧ z= -x then g z else 0) := by
      apply sum_congr rfl; intro z _
      have eqn : x^2=z^2 ↔ z=x ∨ z= -x :=
        eq_comm.trans sq_eq_sq_iff_eq_or_eq_neg
      rw [eqn]
      by_cases hz : z = x
      · have hno : ¬ (x ≠ -x ∧ z= -x) := fun h => h.1 (hz.symm.trans h.2)
        rw [if_neg hno,if_pos (Or.inl hz),if_pos hz,add_zero]
      · by_cases hn : z= -x
        · have hx : x ≠ -x := by intro h; exact hz (hn.trans h.symm)
          rw [if_pos (Or.inr hn),if_neg hz,if_pos ⟨hx,hn⟩,zero_add]
        · simp only [hz,hn,false_or,and_false,if_false,add_zero]
    _ = _ := by
      rw [sum_add_distrib]
      by_cases hx : x= -x
      · have hno : ¬ x ≠ -x := not_not_intro hx
        simp only [hno,false_and,if_false,if_pos hx,sum_const_zero,add_zero]
        simp
      · simp [hx]

theorem fieldAdj_energy (h2 : (2:F) ≠ 0) (g : F → ℝ) (hg : ∑ z,g z=0) :
    ∑ t,(fieldAdj g t)^2 =
      (Fintype.card F:ℝ)*∑ x,g x*(g x + if x= -x then 0 else g (-x)) := by
  classical
  let q : ℝ := Fintype.card F
  let d (x:F) := fullCount x 0
  have expand (t:F) : (fieldAdj g t)^2 =
      ∑ x, ∑ z, (g x*g z)*(pinnedCount x t*pinnedCount z t) := by
    rw [sq,fieldAdj,Fintype.sum_mul_sum]
    apply sum_congr rfl; intro x _
    apply sum_congr rfl; intro z _
    ring
  have inner (x:F) :
      ∑ z, g x*g z*(q-d x-d z+(if x^2=z^2 then q else 0)) =
      -(g x*∑ z,g z*d z) + q*g x*∑ z,if x^2=z^2 then g z else 0 := by
    calc
      _ = ∑ z, ((g x*(q-d x))*g z - g x*(g z*d z) +
          (q*g x)*(if x^2=z^2 then g z else 0)) := by
        apply sum_congr rfl; intro z _
        by_cases hh : x^2=z^2 <;> simp [hh] <;> ring
      _ = _ := by simp only [sum_add_distrib,sum_sub_distrib,←mul_sum,hg,mul_zero,zero_sub]
  calc
    _ = ∑ x, ∑ z, (g x*g z) * ∑ t,pinnedCount x t*pinnedCount z t := by
      simp_rw [expand]
      rw [sum_comm]
      apply sum_congr rfl; intro x _
      rw [sum_comm]
      simp_rw [mul_sum]
    _ = ∑ x, (-(g x*∑ z,g z*d z) + q*g x*∑ z,if x^2=z^2 then g z else 0) := by
      simp_rw [pinnedCount_gram h2]
      exact sum_congr rfl (fun x _ => inner x)
    _ = _ := by
      simp_rw [signSum]
      simp only [sum_add_distrib,sum_neg_distrib,←sum_mul,hg,zero_mul,neg_zero,zero_add,
        mul_assoc,←mul_sum,q]

theorem fieldAdj_centered_sq (h2 : (2:F) ≠ 0) (g : F → ℝ) (hg : ∑ z,g z=0) :
    ∑ t,(fieldAdj g t)^2 ≤ 2*(Fintype.card F:ℝ)*∑ x,(g x)^2 := by
  classical
  rw [fieldAdj_energy h2 g hg]
  have hsign : ∑ x, g x*(g x + if x= -x then 0 else g (-x)) ≤ 2*∑ x,(g x)^2 := by
    calc
      _ ≤ ∑ x, ((g x)^2 + ((g x)^2+(g (-x))^2)/2) := by
        apply sum_le_sum; intro x _
        by_cases hx : x= -x
        · rw [if_pos hx,add_zero]
          nlinarith [sq_nonneg (g x),sq_nonneg (g (-x))]
        · rw [if_neg hx]
          nlinarith [sq_nonneg (g x - g (-x))]
      _ = _ := by
        rw [sum_add_distrib]
        simp_rw [div_eq_mul_inv]
        rw [←sum_mul,sum_add_distrib]
        have hneg := Equiv.sum_comp (Equiv.neg F) (fun x => (g x)^2)
        change (∑ x,(g (-x))^2) = _ at hneg
        rw [hneg]
        ring
  calc
    _ ≤ (Fintype.card F:ℝ)*(2*∑ x,(g x)^2) := mul_le_mul_of_nonneg_left hsign (Nat.cast_nonneg _)
    _ = _ := by ring

theorem fieldOp_centered_sq (h2 : (2:F) ≠ 0) {g : F → ℝ} (hg : ∑ t,g t=0) :
    ∑ x,(fieldOp g x)^2 ≤ 2*(Fintype.card F:ℝ)*∑ t,(g t)^2 := by
  let L := ∑ x,(fieldOp g x)^2
  have hdot : ∑ t, fieldAdj (fieldOp g) t * g t = L := by
    rw [fieldAdj_pair]
    simp only [L,sq]
  have hL : 0 ≤ L := sum_nonneg fun x _ => sq_nonneg _
  have hg2 : 0 ≤ ∑ t,(g t)^2 := sum_nonneg fun t _ => sq_nonneg _
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fieldAdj (fieldOp g)) g
  rw [hdot] at hcs
  have hadj := fieldAdj_centered_sq h2 (fieldOp g) (fieldOp_sum_zero h2 hg)
  have h := hcs.trans (mul_le_mul_of_nonneg_right hadj hg2)
  change L ≤ _
  rcases hL.eq_or_lt with hz|hp
  · rw [←hz]
    positivity
  · apply (mul_le_mul_iff_left₀ hp).mp
    change L^2 ≤ (2*(Fintype.card F)*L)*(∑ t,(g t)^2) at h
    nlinarith only [h]

private theorem fieldOp_one (x:F) : fieldOp (fun _ : F => (1:ℝ)) x = Fintype.card F-1 := by
  classical
  rw [fieldOp_rows]
  calc
    _ = ∑ y:F, (1 - delta x y) := by
      apply sum_congr rfl; intro y _
      by_cases hy : x=y <;> simp [delta,hy,eq_comm]
    _ = _ := by simp [sum_sub_distrib,delta]

/-- An extremizing target function. Start with the difference of two full nonzero
sign-class indicators on rows, then apply the adjoint to put the witness on targets. -/
theorem fieldOp_attains (h2 : (2:F) ≠ 0) (hq : 3 < Fintype.card F) :
    ∃ f : F → ℝ, (∑ t, f t = 0) ∧ (0 < ∑ t,(f t)^2) ∧
      (∑ x,(fieldOp f x)^2) = 2*(Fintype.card F:ℝ)*∑ t,(f t)^2 := by
  classical
  have hcard : ({0,1,-1} : Finset F).card < (univ : Finset F).card :=
    card_le_three.trans_lt (by simpa using hq)
  obtain ⟨v, _, hv⟩ := exists_mem_notMem_of_card_lt_card hcard
  simp only [mem_insert,mem_singleton,not_or] at hv
  have hone : (1:F) ≠ -1 := by intro he; apply h2; linear_combination he
  let h (x:F) := delta 1 x - delta v x
  let g (x:F) := h x + h (-x)
  let q : ℝ := Fintype.card F
  have h0 : ∑ x, h x=0 := by simp [h,delta,sum_sub_distrib]
  have hg : ∑ x, g x=0 := by
    change ∑ x,(h x+h (-x))=0
    have hi := Equiv.sum_comp (Equiv.neg F) h
    change (∑ x, h (-x)) = _ at hi
    rw [sum_add_distrib,hi,h0,add_zero]
  have hg0 : g 0=0 := by simp [g,h,delta,hv.1]
  have hg1 : g 1=1 := by simp [g,h,delta,hv.2.1,hv.2.2,hone]
  have ge (x:F) : g (-x)=g x := by simp [g,add_comm]
  have hpos : 0 < ∑ x,(g x)^2 := by
    have H := single_le_sum (s:=univ) (f:=fun x => (g x)^2) (fun x _ => sq_nonneg _) (mem_univ 1)
    change (g 1)^2 ≤ ∑ x,(g x)^2 at H
    rw [hg1,one_pow] at H
    exact zero_lt_one.trans_le H
  have ha : ∑ t,(fieldAdj g t)^2 = 2*q*∑ x,(g x)^2 := by
    rw [fieldAdj_energy h2 g hg]
    have hh (x:F) : g x*(g x+if x= -x then 0 else g (-x)) = 2*(g x)^2 := by
      by_cases hx : x= -x
      · have hz : x=0 := (mul_eq_zero.mp (show (2:F)*x=0 by linear_combination hx)).resolve_left h2
        simp [hz,hg0]
      · rw [if_neg hx,ge]; ring
    simp_rw [hh,←mul_sum,q]
    ring
  have hqpos : 0 < q := by dsimp [q]; exact_mod_cast (Fintype.card_pos (α:=F))
  have Hpos : 0 < ∑ t,(fieldAdj g t)^2 := by rw [ha]; positivity
  have Hcent : ∑ t,fieldAdj g t=0 := by
    have H := fieldAdj_pair g (fun _ => 1)
    simpa [fieldOp_one,←sum_mul,hg] using H
  refine ⟨fieldAdj g,Hcent,Hpos,le_antisymm (fieldOp_centered_sq h2 Hcent) ?_⟩
  have hd : ∑ x,g x*fieldOp (fieldAdj g) x = ∑ t,(fieldAdj g t)^2 := by
    rw [←fieldAdj_pair]; simp [sq]
  have H := sum_mul_sq_le_sq_mul_sq univ g (fieldOp (fieldAdj g))
  rw [hd,ha] at H
  rw [ha]
  apply (mul_le_mul_iff_left₀ hpos).mp
  dsimp [q] at H ⊢
  nlinarith only [H]

end
end SplitRigidity.Spectrum
