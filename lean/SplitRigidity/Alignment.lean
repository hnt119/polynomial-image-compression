import SplitRigidity.Corollaries

open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity
variable {X Z : Type*} [Fintype X] [Nonempty X] [Fintype Z]

omit [Nonempty X] in
/-- Reindex the sum of a function of the right endpoint of each edge. -/
theorem sum_right_edges (G : X → Finset X) (d : ℕ)
    (cols : ∀ y, (univ.filter fun x => y ∈ G x).card=d) (h : X → ℝ) :
    (∑ x, ∑ y∈G x,h y) = (d:ℝ)*∑ y,h y := by
  have e (x : X) : (∑ y∈G x,h y) = ∑ y,if y∈G x then h y else 0 := by
    rw [←sum_filter];simp
  simp_rw [e]
  rw [sum_comm,mul_sum]
  apply sum_congr rfl
  intro y _
  rw [←sum_filter,sum_const,nsmul_eq_mul,cols y]

/-- In a dense regular graph the costs on its edges select a common
comparison ideal for both entire families of inner rows. -/
theorem align_dense_rows (G : X → Finset X) (d : ℕ) (rows : ∀ x, (G x).card=d)
    (cols : ∀ y,(univ.filter fun x => y∈G x).card=d) (dense : 5*Fintype.card X≤6*d)
    (p r : X → Z → ℝ) (ideals : Set (Set Z)) (nonempty : ideals.Nonempty) :
    ∃ J ∈ ideals, (d:ℝ)*((∑ x,l1 (p x) (uniformOn J))+(∑ y,l1 (r y) (uniformOn J))) ≤
      8*∑ x,∑ y∈G x,jointDistance ideals (p x) (r y) := by
  classical
  let c := fun x y => jointDistance ideals (p x) (r y)
  let s := fun x => ∑ y∈G x,c x y
  let S := ∑ x,s x
  have cnon (x y) : 0≤c x y := by
    obtain ⟨_,_,eqn⟩ := jointDistance_minimizer ideals nonempty (p x) (r y)
    dsimp [c];rw [eqn];exact add_nonneg (sum_nonneg fun _ _ => abs_nonneg _) (sum_nonneg fun _ _ => abs_nonneg _)
  have edge (x y) : l1 (p x) (r y) ≤ c x y := by
    obtain ⟨J,_,eqn⟩ := jointDistance_minimizer ideals nonempty (p x) (r y)
    rw [show c x y=_ from eqn,l1_comm (r y) (uniformOn J)]
    exact l1_triangle ..
  have comp (x z) : 4*d*l1 (p x) (p z) ≤ 5*(s x+s z) := by
    let C := G x ∩ G z
    have unionSize := card_union_add_card_inter (G x) (G z)
    have leN := card_le_univ (G x ∪ G z)
    have cc : 4*d ≤ 5*C.card := by dsimp [C];rw [rows,rows] at unionSize;omega
    have pair (y : X) : l1 (p x) (p z) ≤ c x y+c z y := by
      apply (l1_triangle (p x) (r y) (p z)).trans
      rw [l1_comm (r y) (p z)]
      exact add_le_add (edge x y) (edge z y)
    have sum := sum_le_sum (s:=C) (fun y _ => pair y)
    rw [sum_const,nsmul_eq_mul,sum_add_distrib] at sum
    have left := sum_le_sum_of_subset_of_nonneg (show C ⊆ G x from inter_subset_left) (fun y _ _ => cnon x y)
    have right := sum_le_sum_of_subset_of_nonneg (show C ⊆ G z from inter_subset_right) (fun y _ _ => cnon z y)
    have e : (C.card:ℝ)*l1 (p x) (p z) ≤ s x+s z := sum.trans (add_le_add left right)
    have z0 : 0≤l1 (p x) (p z) := sum_nonneg fun _ _ => abs_nonneg _
    have scalar := mul_le_mul_of_nonneg_right (show 4*(d:ℝ)≤5*C.card by exact_mod_cast cc) z0
    linarith only [e,scalar]
  obtain ⟨x,_,xmin⟩ := univ.exists_min_image s univ_nonempty
  have Npos := Fintype.card_pos (α:=X)
  have dpos : 0<d := by omega
  obtain ⟨y,_,ymin⟩ := (G x).exists_min_image (c x) (card_pos.mp ((rows x).symm ▸ dpos))
  obtain ⟨J,mem,hit⟩ := jointDistance_minimizer ideals nonempty (p x) (r y)
  let u := uniformOn J
  refine ⟨J,mem,?_⟩
  have Nmin : (Fintype.card X:ℝ)*s x ≤ S := by
    simpa [S] using sum_le_sum (s:=univ) (fun z hz => xmin z hz)
  have dmin : (d:ℝ)*c x y ≤ s x := by
    simpa [s,rows] using sum_le_sum (s:=G x) (fun z hz => ymin z hz)
  have pc : l1 (p x) u ≤ c x y := by
    change _ ≤ jointDistance _ _ _
    rw [hit];exact le_add_of_nonneg_right (sum_nonneg fun _ _ => abs_nonneg _)
  have point (z) : 4*d*l1 (p z) u ≤ 5*(s z+s x)+4*s x := by
    have t := mul_le_mul_of_nonneg_left (l1_triangle (p z) (p x) u) (show 0≤4*(d:ℝ) by positivity)
    have b := mul_le_mul_of_nonneg_left pc (show 0≤(d:ℝ) by positivity)
    linarith only [t,comp z x,b,dmin]
  have left := sum_le_sum (s:=univ) (fun z _ => point z)
  simp only [←mul_sum,sum_add_distrib,sum_const,card_univ,nsmul_eq_mul] at left
  have rr (z) : ∑ w∈G z,l1 (r w) u ≤ s z + d*l1 (p z) u := by
    have t (w) : l1 (r w) u ≤ c z w+l1 (p z) u := by
      apply (l1_triangle (r w) (p z) u).trans
      rw [l1_comm (r w) (p z)]
      exact add_le_add_right (edge z w) _
    simpa [s,sum_add_distrib,rows] using sum_le_sum (s:=G z) (fun w _ => t w)
  have right := sum_le_sum (s:=univ) (fun z _ => rr z)
  rw [sum_right_edges G d cols,sum_add_distrib,←mul_sum] at right
  change (d:ℝ)*((∑ z,l1 (p z) u)+(∑ z,l1 (r z) u)) ≤ 8*S
  change _ ≤ 5*(S+_)+_ at left
  change _ ≤ S+_ at right
  linarith only [left,right,Nmin]

end SplitRigidity
