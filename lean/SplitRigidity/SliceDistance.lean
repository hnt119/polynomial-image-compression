import SplitRigidity.SliceBounds
import SplitRigidity.Alignment

open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity

variable {X Z : Type*} [Fintype X] [Fintype Z]

private theorem sum_supported (I : Set X) (f : X→ℝ) (off : ∀ x,x∉I → f x=0) :
    (∑ x,f x)=∑ x:I,f x := by
  let A := univ.filter (fun x => x∈I)
  have cut : (∑ x,f x)=∑ x∈A,f x := (sum_subset (subset_univ A) (by
    intro x _ hx;apply off x;simpa [A] using hx)).symm
  exact cut.trans (sum_subtype A (by simp [A]) f)

theorem sum_uniform_weight (I : Set X) (h : X→ℝ) :
    (∑ x,uniformOn I x*h x)=(setSize I)⁻¹*∑ x:I,h x := by
  rw [sum_supported I _ (fun x hx => by rw [uniformOn_of_notMem hx,zero_mul]),mul_sum]
  exact sum_congr rfl fun x _ => by rw [uniformOn_of_mem x.property]

/-- The sum of deficits below the uniform reference is half the total
variation in the unhalved L1 convention of the paper. -/
theorem row_clip_sum (α : Law X) (I : Set X) (hi : I.Nonempty) :
    (∑ x:I, (1-min 1 (setSize I*α.weight x))) = setSize I * l1 α.weight (uniformOn I)/2 := by
  let N := setSize I
  have npos : 0<N := setSize_pos hi
  let loss x := max (uniformOn I x-α.weight x) 0
  have loss2 : 2*(∑ x,loss x)=l1 α.weight (uniformOn I) := by
    have pt (x) : 2*loss x=|α.weight x-uniformOn I x|+ (uniformOn I x-α.weight x) := by
      dsimp [loss];rcases le_total (α.weight x) (uniformOn I x) with lo|hi
      · rw [max_eq_left (sub_nonneg.mpr lo),abs_of_nonpos (sub_nonpos.mpr lo)];ring
      · rw [max_eq_right (sub_nonpos.mpr hi),abs_of_nonneg (sub_nonneg.mpr hi)];ring
    rw [mul_sum,sum_congr rfl fun x _ => pt x,sum_add_distrib,sum_sub_distrib,α.total]
    have hu := (uniformLawOn I hi).total
    change (∑ x,uniformOn I x)=1 at hu
    rw [hu,sub_self,add_zero];rfl
  have cut := sum_supported I loss (fun x hx => by simp [loss,uniformOn_of_notMem hx,max_eq_right (neg_nonpos.mpr (α.nonneg x))])
  have atI (x : I) : 1-min 1 (N*α.weight x)=N*loss x := by
    dsimp [loss];rw [uniformOn_of_mem x.property]
    change 1-min 1 (N*α.weight x)=N*max (N⁻¹-α.weight x) 0
    have one := mul_inv_cancel₀ npos.ne'
    by_cases q : α.weight x≤N⁻¹
    · have b := mul_le_mul_of_nonneg_left q npos.le
      rw [one] at b
      rw [min_eq_right b,max_eq_left (sub_nonneg.mpr q),mul_sub,one]
    · have p := (le_of_not_ge q)
      have b := mul_le_mul_of_nonneg_left p npos.le
      rw [one] at b
      rw [min_eq_left b,max_eq_right (sub_nonpos.mpr p),sub_self,mul_zero]
  change (∑ x:I,(1-min 1 (N*α.weight x)))=N*_ /2
  rw [sum_congr rfl fun x _ => atI x,←mul_sum,←cut,←loss2]
  ring

theorem uniformOn_product (I : Set X) (J : Set Z) (x : X) (z : Z) :
    uniformOn (I ×ˢ J) (x,z)=uniformOn I x*uniformOn J z := by
  by_cases hx : x∈I <;> by_cases hz : z∈J
  · have sz : setSize (I ×ˢ J)=setSize I*setSize J := by
      simp only [setSize_eq_natCard, Nat.card_congr (Equiv.Set.prod I J),Nat.card_prod,Nat.cast_mul]
    rw [uniformOn_of_mem (Set.mk_mem_prod hx hz),uniformOn_of_mem hx,uniformOn_of_mem hz,sz,mul_inv]
  all_goals simp [uniformOn,hx,hz]

/-- Changing the outer masses costs their L1 difference, including rows
whose original mass is zero or which lie outside the chosen ideal. -/
theorem distance_from_rows [Nonempty Z] (α : Law (X×Z)) (I : Set X) (J : Set Z) :
    l1 α.weight (uniformOn (I ×ˢ J)) ≤ l1 (rowMarginal α).weight (uniformOn I)+
      (setSize I)⁻¹ * ∑ x:I, l1 (conditionalRow α x).weight (uniformOn J) := by
  let a := rowMarginal α
  let p := conditionalRow α
  let u := uniformOn I
  let v := uniformOn J
  have non (x) : 0≤u x := by dsimp [u,uniformOn];split <;> positivity
  have atom (x z) : |α.weight (x,z)-uniformOn (I ×ˢ J) (x,z)| ≤
      |a.weight x-u x| * (p x).weight z+u x * |(p x).weight z-v z| := by
    rw [uniformOn_product,←row_weight α x z]
    change |a.weight x*(p x).weight z-u x*v z| ≤ _
    have eq : a.weight x*(p x).weight z-u x*v z =
        (a.weight x-u x)*(p x).weight z+u x*((p x).weight z-v z) := by ring
    rw [eq]
    simpa only [abs_mul,abs_of_nonneg ((p x).nonneg z),abs_of_nonneg (non x)] using
      abs_add_le ((a.weight x-u x)*(p x).weight z) (u x*((p x).weight z-v z))
  have row (x) := sum_le_sum (s:=univ) (fun z _ => atom x z)
  simp only [sum_add_distrib,←mul_sum,(p _).total,mul_one] at row
  have all := sum_le_sum (s:=univ) (fun x _ => row x)
  rw [sum_add_distrib] at all
  rw [←sum_uniform_weight I (fun x => l1 (conditionalRow α x).weight (uniformOn J))]
  exact (Fintype.sum_prod_type _).le.trans all

end SplitRigidity
