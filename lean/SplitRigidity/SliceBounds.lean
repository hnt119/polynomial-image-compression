import SplitRigidity.ProductImage
import SplitRigidity.Corollaries

open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity
variable {X Z : Type*} [Fintype X] [Fintype Z]

def rowMarginal (α : Law (X×Z)) : Law X where
  weight x := ∑ z, α.weight (x,z)
  nonneg _ := sum_nonneg fun _ _ => α.nonneg _
  total := (Fintype.sum_prod_type _).symm.trans α.total

def conditionalRow [Nonempty Z] (α : Law (X×Z)) (x : X) : Law Z :=
  if h : (rowMarginal α).weight x = 0 then countingLaw Z else
    { weight z := α.weight (x,z) / (rowMarginal α).weight x
      nonneg _ := div_nonneg (α.nonneg _) ((rowMarginal α).nonneg _)
      total := by rw [←sum_div]; exact div_self h }

theorem row_weight [Nonempty Z] (α : Law (X×Z)) (x : X) (z : Z) :
    (rowMarginal α).weight x*(conditionalRow α x).weight z = α.weight (x,z) := by
  by_cases hz : (rowMarginal α).weight x=0
  · rw [hz,zero_mul]
    have le := single_le_sum (f:=fun w => α.weight (x,w)) (fun _ _ => α.nonneg _) (mem_univ z)
    exact le_antisymm (α.nonneg _) (le.trans_eq hz)
  · simp only [conditionalRow,hz,↓reduceDIte];field_simp

/-- Inner row contributions share output classes. Taking the largest
weighted row contribution at each outer output handles all overlaps. -/
def sliceCapacity (f : X→X→X) (g : Z→Z→Z) (α β : Law (X×Z)) (t : X) :=
  (Fintype.card Z:ℝ)*∑ u, fiberMax (fun (p q : X×Z) => (f p.1 q.1,g p.2 q.2)) α.weight β.weight (t,u)

theorem sliceCapacity_total (f : X→X→X) (g : Z→Z→Z) (α β : Law (X×Z)) :
    (Fintype.card X:ℝ)*(∑ t, sliceCapacity f g α β t) =
      phi (fun (p q : X×Z) => (f p.1 q.1,g p.2 q.2)) α.weight β.weight := by
  simp only [phi,sliceCapacity,←mul_sum,Fintype.card_prod,Nat.cast_mul,Fintype.sum_prod_type,mul_assoc]

theorem sliceCapacity_pair [Nonempty Z] (f : X→X→X) (g : Z→Z→Z) (α β : Law (X×Z)) (x y : X) :
    ((rowMarginal α).weight x*(rowMarginal β).weight y) *
      phi g (conditionalRow α x).weight (conditionalRow β y).weight ≤ sliceCapacity f g α β (f x y) := by
  let a := (rowMarginal α).weight x
  let b := (rowMarginal β).weight y
  let p := (conditionalRow α x).weight
  let r := (conditionalRow β y).weight
  let F := fun (p q : X×Z) => (f p.1 q.1,g p.2 q.2)
  have a0 : 0≤a := (rowMarginal α).nonneg x
  have b0 : 0≤b := (rowMarginal β).nonneg y
  have one (t) : (a*b)*fiberMax g p r t ≤ fiberMax F α.weight β.weight (f x y,t) := by
    by_cases pos : 0<a*b
    · apply (le_div_iff₀' pos).mp
      apply fiberMax_le_of_forall _ _ _ _ (div_nonneg (NNReal.coe_nonneg _) pos.le)
      intro z w eqn
      apply (le_div_iff₀' pos).mpr
      calc
        _ = (a*p z)*(b*r w) := by ring
        _ = α.weight (x,z)*β.weight (y,w) := by rw [row_weight,row_weight]
        _ ≤ _ := by
          have eq : F (x,z) (y,w)=(f x y,t) := Prod.ext rfl eqn
          exact eq ▸ selected_le_fiberMax F α.weight β.weight (x,z) (y,w)
    · rw [show a*b=0 by linarith only [mul_nonneg a0 b0,le_of_not_gt pos],zero_mul]
      exact NNReal.coe_nonneg _
  change (a*b)*((Fintype.card Z:ℝ)*∑ t, fiberMax g p r t) ≤ _
  rw [mul_left_comm,mul_sum]
  apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
  exact sum_le_sum fun t _ => one t

theorem outer_phi_le [Nonempty Z] (f : X→X→X) (g : Z→Z→Z) (lower : ImageInequality g)
    (α β : Law (X×Z)) : phi f (rowMarginal α).weight (rowMarginal β).weight ≤
      phi (fun (p q : X×Z) => (f p.1 q.1,g p.2 q.2)) α.weight β.weight := by
  rw [←sliceCapacity_total f g α β]
  apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
  apply sum_le_sum
  intro t _
  apply fiberMax_le_of_forall _ _ _ _ (mul_nonneg (Nat.cast_nonneg _) (sum_nonneg fun _ _ => NNReal.coe_nonneg _))
  intro x y eqn
  let p := conditionalRow α x
  let r := conditionalRow β y
  have h := lower p.weight r.weight p.nonneg r.nonneg
  rw [p.total,r.total,one_mul] at h
  rw [←eqn]
  exact (le_mul_of_one_le_right (mul_nonneg ((rowMarginal α).nonneg x) ((rowMarginal β).nonneg y)) h).trans
    (sliceCapacity_pair f g α β x y)

end SplitRigidity
