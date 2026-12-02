import SplitRigidity.SliceDistance

open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity
variable {X Z : Type*} [Fintype X] [Fintype Z] [Nonempty Z]

private theorem clipped_distance {A B lam e c h C : ℝ} (ha : 0≤A) (ha' : A≤1)
    (hb : 0≤B) (hb' : B≤1) (eqn : lam=A*B) (ce : c≤C*e) (C0 : 0≤C)
    (four : c≤4) (point : lam*(1+e)≤h) :
    c ≤ C*(h-1)+(C+4)*((1-A)+(1-B)) := by
  have lam0 : 0≤lam := eqn ▸ mul_nonneg ha hb
  have lam1 : lam≤1 := eqn ▸ ((mul_le_mul_of_nonneg_left hb' ha).trans ((mul_one A).symm ▸ ha'))
  have gaps : 1-lam≤(1-A)+(1-B) := by rw [eqn];nlinarith only [mul_nonneg (sub_nonneg.mpr ha') (sub_nonneg.mpr hb')]
  nlinarith only [mul_le_mul_of_nonneg_left ce lam0,mul_le_mul_of_nonneg_left point C0,
    mul_le_mul_of_nonneg_left four (sub_nonneg.mpr lam1),
    mul_le_mul_of_nonneg_left gaps (show 0≤C+4 by linarith)]

/-- Quantitative alignment on a dense balanced graph over the chosen outer
ideal. The inner subset is selected jointly for all rows in the two inputs. -/
theorem align_product (f : X→X→X) (g : Z→Z→Z) (α β : Law (X×Z)) (I : Set X) (hi : I.Nonempty)
    (ideals : Set (Set Z)) (hasIdeal : ∃ J∈ideals,J.Nonempty) (C : ℝ) (C0 : 0≤C)
    (inner : ∀ p r : Law Z, jointDistance ideals p.weight r.weight ≤ C*deficit g p.weight r.weight)
    (G : I→Finset I) (d : ℕ) (rows : ∀ x,(G x).card=d)
    (cols : ∀ y,(univ.filter fun x => y∈G x).card=d) (density : 5*Fintype.card I≤6*d)
    (capacity : ∀ H:X→ℝ, (∀ t,0≤H t) → (Fintype.card I:ℝ)*(∑ x,∑ y∈G x,H (f x y)) ≤
      d*(Fintype.card X:ℝ)*∑ t,H t) :
    let F := fun (p q : X×Z) => (f p.1 q.1,g p.2 q.2)
    let η := l1 (rowMarginal α).weight (uniformOn I)+l1 (rowMarginal β).weight (uniformOn I)
    ∃ J∈ideals, l1 α.weight (uniformOn (I ×ˢ J))+l1 β.weight (uniformOn (I ×ˢ J)) ≤
        η+8*(C*deficit F α.weight β.weight+(C/2+2)*η) := by
  letI : Nonempty I := hi.to_subtype
  let a := rowMarginal α
  let b := rowMarginal β
  let p := conditionalRow α
  let r := conditionalRow β
  let F := fun (p q : X×Z) => (f p.1 q.1,g p.2 q.2)
  let E := deficit F α.weight β.weight
  let η := l1 a.weight (uniformOn I)+l1 b.weight (uniformOn I)
  let N := setSize I
  have cardN : (Fintype.card I:ℝ)=N := by simp [N,setSize_eq_natCard]
  have Npos : 0<N := setSize_pos hi
  have dp : 0<d := by have cardpos := Fintype.card_pos (α:=I);omega
  have dpos : 0<(d:ℝ) := by exact_mod_cast dp
  let A := fun x:I => min 1 (N*a.weight x)
  let B := fun y:I => min 1 (N*b.weight y)
  let c := fun x y:I => jointDistance ideals (p x).weight (r y).weight
  let H := sliceCapacity f g α β
  have avail (t) : 0≤H t := mul_nonneg (Nat.cast_nonneg _) (sum_nonneg fun _ _ => NNReal.coe_nonneg _)
  obtain ⟨J0,Jm,Jnon⟩ := hasIdeal
  have inon : ideals.Nonempty := ⟨_,Jm⟩
  have edge (x y : I) : c x y ≤ C*(N^2*H (f x y)-1)+(C+4)*((1-A x)+(1-B y)) := by
    have al : 0≤A x := le_min zero_le_one (mul_nonneg Npos.le (a.nonneg _))
    have bl : 0≤B y := le_min zero_le_one (mul_nonneg Npos.le (b.nonneg _))
    have four : c x y≤4 := by
      have prod := jointDistance_le ideals Jm (p x).weight (r y).weight
      apply prod.trans
      have lhs := l1_le_two (p x) (uniformLawOn J0 Jnon)
      have rhs := l1_le_two (r y) (uniformLawOn J0 Jnon)
      change l1 _ (uniformOn J0) ≤ 2 at lhs rhs
      linarith
    apply clipped_distance al (min_le_left ..) bl (min_le_left ..) (lam:=A x*B y) rfl (inner (p x) (r y)) C0 four
    have mult := mul_le_mul (min_le_right 1 (N*a.weight x)) (min_le_right 1 (N*b.weight y)) bl (mul_nonneg Npos.le (a.nonneg _))
    let Φ := phi g (p x).weight (r y).weight
    have Φ0 : 0≤Φ := mul_nonneg (Nat.cast_nonneg _) (sum_nonneg fun _ _ => NNReal.coe_nonneg _)
    have pair := sliceCapacity_pair f g α β x.val y.val
    change (a.weight x*b.weight y)*Φ≤H (f x y) at pair
    change A x*B y*(1+(Φ-1))≤_
    have high := mul_le_mul_of_nonneg_left pair (sq_nonneg N)
    nlinarith only [mul_le_mul_of_nonneg_right mult Φ0,high]
  have sum := sum_le_sum (s:=univ) fun x _ => sum_le_sum (s:=G x) fun y _ => edge x y
  have clipA : (∑ x:I,(1-A x))=N*l1 a.weight (uniformOn I)/2 := row_clip_sum a I hi
  have clipB : (∑ y:I,(1-B y))=N*l1 b.weight (uniformOn I)/2 := row_clip_sum b I hi
  have count : (∑ x:I, ∑ _y∈G x,(1:ℝ))=N*d := by simp only [sum_const,nsmul_eq_mul,rows,mul_one,card_univ,cardN]
  have left : (∑ x:I,∑ _y∈G x,(1-A x))=d*∑ x:I,(1-A x) := by simp only [sum_const,nsmul_eq_mul,rows,←mul_sum]
  have right := sum_right_edges G d (by intro y;convert cols y using 1; congr 1; ext x; simp) (fun y => 1-B y)
  have capacity' := capacity H avail
  rw [cardN] at capacity'
  have total : (Fintype.card X:ℝ)*(∑ t,H t)=1+E := by
    rw [show (Fintype.card X:ℝ)*(∑ t,H t)=phi F α.weight β.weight from sliceCapacity_total f g α β]
    dsimp [E,deficit];ring
  have bound : (∑ x:I, ∑ y∈G x,c x y) ≤ (d:ℝ)*N*(C*E+(C/2+2)*η) := by
    have errorSum : (∑ x:I,∑ y∈G x,(N^2*H (f x y)-1)) =
        N^2*(∑ x:I,∑ y∈G x,H (f x y))-N*d := by
      simp only [sum_sub_distrib,←mul_sum,count]
    simp only [sum_add_distrib,←mul_sum] at sum
    rw [errorSum,left,right,clipA,clipB] at sum
    rw [mul_assoc,total] at capacity'
    have g1 := mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left capacity' Npos.le) C0
    dsimp only [η]
    nlinarith only [sum,g1]
  obtain ⟨J,jmem,ok⟩ := align_dense_rows G d rows (by intro y;convert cols y using 1; congr 1; ext x; simp) density (fun x=> (p x).weight)
    (fun y => (r y).weight) ideals inon
  use J,jmem
  let cost := (∑ x:I,l1 (p x).weight (uniformOn J))+(∑ y:I,l1 (r y).weight (uniformOn J))
  have combined : d*cost≤8*((d:ℝ)*N*(C*E+(C/2+2)*η)) := ok.trans (mul_le_mul_of_nonneg_left bound (by norm_num))
  have avg : N⁻¹*cost≤8*(C*E+(C/2+2)*η) := by
    apply (inv_mul_le_iff₀ Npos).mpr
    apply (le_of_mul_le_mul_left _ dpos)
    nlinarith only [combined]
  have l := distance_from_rows α I J
  have rr := distance_from_rows β I J
  change _ ≤ η+8*(C*E+(C/2+2)*η)
  dsimp only [cost] at avg
  rw [mul_add] at avg
  dsimp only [η] at *
  linarith only [l,rr,avg]

end SplitRigidity
