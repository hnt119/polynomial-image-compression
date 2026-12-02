import SplitRigidity.Ferrers
import Mathlib.Data.Finset.Prod

/-! Support of a finite Ferrers diagram, used for the edge cases of paper Lemma 4. -/
open scoped Classical
open Finset
namespace SplitRigidity.Ferrers

variable {X Y : Type*} [Fintype X] [Fintype Y]

/-- The first row in a decreasing prefix order contains every active column. -/
private theorem covering_row [Nonempty X] {G : X → Y → Prop} (hG : Nested G) :
    ∃ z, ∀ x y, G x y → G z y := by
  obtain ⟨e,he⟩ := ((nested_iff_prefix_orders G).mp hG).1
  refine ⟨e ⟨0,Fintype.card_pos⟩,?_⟩
  intro x y hx
  obtain ⟨i,rfl⟩ := e.surjective x
  exact he (Nat.zero_le i.val) y hx

private theorem rectangle {G : X → Y → Prop} {z : X} {w : Y}
    (row : ∀ x y, G x y → G z y) (col : ∀ y x, G x y → G x w) :
    (cells G).card ≤ rowDegree G z * rowDegree (Function.swap G) w := by
  let S := univ.filter (Function.swap G w)
  let T := univ.filter (G z)
  have h : cells G ⊆ S ×ˢ T := by
    intro p hp
    have hxy := (mem_filter.mp hp).2
    exact mem_product.mpr ⟨mem_filter.mpr ⟨mem_univ _,col _ _ hxy⟩,
      mem_filter.mpr ⟨mem_univ _,row _ _ hxy⟩⟩
  simpa only [card_product,mul_comm S.card T.card] using card_le_card h

/-- Bounding both degrees restricts a Ferrers diagram to one rectangle. -/
theorem cells_le_degree_product (G : X → Y → Prop) (hG : Nested G) (A B : ℕ)
    (hr : ∀ x, rowDegree G x ≤ A) (hc : ∀ y, rowDegree (Function.swap G) y ≤ B) :
    (cells G).card ≤ A*B := by
  rcases (cells G).eq_empty_or_nonempty with empty | ⟨⟨x,y⟩,_⟩
  · simp [empty]
  letI : Nonempty X := ⟨x⟩
  letI : Nonempty Y := ⟨y⟩
  obtain ⟨z,hz⟩ := covering_row hG
  obtain ⟨w,hw⟩ := covering_row (nested_swap hG)
  exact (rectangle hz hw).trans (Nat.mul_le_mul (hr z) (hc w))

private noncomputable def rowLine (G : X → Y → Prop) (z : X) : Finset (X×Y) :=
  {z} ×ˢ univ.filter (G z)

private noncomputable def colLine (G : X → Y → Prop) (w : Y) : Finset (X×Y) :=
  univ.filter (fun x => G x w) ×ˢ {w}

omit [Fintype X] in
private theorem mem_rowLine (G : X → Y → Prop) (z : X) (p : X×Y) :
    p∈rowLine G z ↔ p.1=z ∧ G p.1 p.2 := by
  simp only [rowLine,mem_product,mem_singleton,mem_filter,mem_univ,true_and]
  constructor <;> rintro ⟨h,hy⟩ <;> exact ⟨h,by simpa [h] using hy⟩

omit [Fintype Y] in
private theorem mem_colLine (G : X → Y → Prop) (w : Y) (p : X×Y) :
    p∈colLine G w ↔ p.2=w ∧ G p.1 p.2 := by
  simp only [colLine,mem_product,mem_singleton,mem_filter,mem_univ,true_and]
  constructor
  · rintro ⟨hx,h⟩; exact ⟨h,by simpa [h] using hx⟩
  · rintro ⟨h,hx⟩; exact ⟨by simpa [h] using hx,h⟩

/-- If the rows and columns of H have degree at most 2n, the largest row and
column of C use at most 4n cells of H. All their other cells lie in C \ H, and
their intersection has at most one cell. -/
theorem covered_support (C H : X → Y → Prop) (hC : Nested C) (sub : cells H ⊆ cells C)
    (n : ℕ) (hr : ∀ x, rowDegree H x ≤ 2*n) (hc : ∀ y, rowDegree (Function.swap H) y ≤ 2*n) :
    4*(cells H).card ≤ (4*n+(cells C \ cells H).card+1)^2 := by
  rcases (cells C).eq_empty_or_nonempty with empty | ⟨⟨x,y⟩,_⟩
  · have h : cells H=∅ := by
      apply eq_empty_iff_forall_notMem.mpr
      intro p hp
      simpa [empty] using sub hp
    simp [h]
  letI : Nonempty X := ⟨x⟩
  letI : Nonempty Y := ⟨y⟩
  obtain ⟨z,hz⟩ := covering_row hC
  obtain ⟨w,hw⟩ := covering_row (nested_swap hC)
  let A := rowDegree C z
  let B := rowDegree (Function.swap C) w
  have rect : (cells H).card ≤ A*B := (card_le_card sub).trans (rectangle hz hw)
  have intersect : rowLine C z ∩ colLine C w ⊆ {(z,w)} := by
    intro p hp
    obtain ⟨hpz,hpw⟩ := mem_inter.mp hp
    exact mem_singleton.mpr (Prod.ext ((mem_rowLine ..).mp hpz).1 ((mem_colLine ..).mp hpw).1)
  have cover : rowLine C z ∪ colLine C w ⊆
      (rowLine H z ∪ colLine H w) ∪ (cells C \ cells H) := by
    intro p hp
    simp only [mem_union,mem_rowLine,mem_colLine,mem_sdiff,cells,mem_filter,mem_univ,true_and] at hp ⊢
    by_cases h : H p.1 p.2 <;> simp_all <;> tauto
  have intercard : (rowLine C z ∩ colLine C w).card ≤ 1 :=
    (card_le_card intersect).trans_eq (card_singleton _)
  have linecard (G : X → Y → Prop) : (rowLine G z).card = rowDegree G z ∧
      (colLine G w).card = rowDegree (Function.swap G) w := by
    simp [rowLine,colLine,rowDegree]
  have sumcap : A+B ≤ 4*n+(cells C \ cells H).card+1 := by
    have h1 := card_union_add_card_inter (rowLine C z) (colLine C w)
    have h2 := (card_le_card cover).trans (card_union_le _ _)
    have h3 := card_union_le (rowLine H z) (colLine H w)
    obtain ⟨c1,c2⟩ := linecard C
    obtain ⟨h1',h2'⟩ := linecard H
    have boundR := hr z
    have boundC := hc w
    dsimp [A,B]
    omega
  calc
    _ ≤ 4*(A*B) := Nat.mul_le_mul_left 4 rect
    _ ≤ (A+B)^2 := by
      exact_mod_cast (show 4*((A:ℤ)*B) ≤ (A+B)^2 by nlinarith only [sq_nonneg ((A:ℤ)-B)])
    _ ≤ _ := Nat.pow_le_pow_left sumcap 2

end SplitRigidity.Ferrers
