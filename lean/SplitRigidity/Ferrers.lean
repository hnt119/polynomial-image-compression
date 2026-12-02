import Mathlib.Data.Fin.Tuple.Sort
import Mathlib.Algebra.Order.Chebyshev
import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

open scoped BigOperators Classical symmDiff
open Finset
namespace SplitRigidity.Ferrers

variable {X Y : Type*} [Fintype X] [Fintype Y]

/-- The labels are kept: only the order in which vertices are inspected can change. -/
def Nested (G : X → Y → Prop) : Prop :=
  ∀ x z, (∀ y, G x y → G z y) ∨ (∀ y, G z y → G x y)

/-- A row enumeration in which the neighbors of every column form an initial segment. -/
def PrefixOrder (G : X → Y → Prop) (e : Fin (Fintype.card X) ≃ X) : Prop :=
  ∀ ⦃i j⦄, i≤j → ∀ y, G (e j) y → G (e i) y

noncomputable def rowDegree (G : X → Y → Prop) (x : X) : ℕ := (univ.filter (G x)).card

omit [Fintype X] [Fintype Y] in
theorem nested_swap {G : X → Y → Prop} (hn : Nested G) : Nested (Function.swap G) := by
  classical
  intro y w
  by_contra! bad
  obtain ⟨x,hxy,hxw⟩ := bad.1
  obtain ⟨z,hzw,hzy⟩ := bad.2
  rcases hn x z with h|h
  · exact hzy (h y hxy)
  · exact hxw (h w hzw)

omit [Fintype X] in
private theorem row_inclusion_of_degree {G : X → Y → Prop} (hn : Nested G) {x z : X}
    (h : rowDegree G z ≤ rowDegree G x) : ∀ y, G z y → G x y := by
  classical
  rcases hn x z with inc|inc
  · have hs : univ.filter (G x) ⊆ univ.filter (G z) := fun y hy =>
      mem_filter.mpr ⟨mem_univ _,inc y (mem_filter.mp hy).2⟩
    have eq := eq_of_subset_of_card_le hs h
    intro y hy
    exact (mem_filter.mp (eq ▸ (mem_filter.mpr ⟨mem_univ _,hy⟩ : y∈univ.filter (G z)))).2
  · exact inc

private theorem prefix_of_nested {G : X → Y → Prop} (hn : Nested G) :
    ∃ e : Fin (Fintype.card X) ≃ X, PrefixOrder G e := by
  classical
  let e := (Fintype.equivFin X).symm
  let d (i) : ℕᵒᵈ := OrderDual.toDual (rowDegree G (e i))
  refine ⟨(Tuple.sort d).trans e,?_⟩
  intro i j hij
  exact row_inclusion_of_degree hn (Tuple.monotone_sort d hij)

/-- Nested labeled row sets are equivalent to the simultaneous existence of the
two independent prefix orders. Sorting by decreasing row size resolves ties
without changing the graph because nested equal-sized neighborhoods coincide. -/
theorem nested_iff_prefix_orders (G : X → Y → Prop) :
    Nested G ↔ (∃ e : Fin (Fintype.card X) ≃ X, PrefixOrder G e) ∧
      (∃ e : Fin (Fintype.card Y) ≃ Y, PrefixOrder (Function.swap G) e) := by
  constructor
  · exact fun h => ⟨prefix_of_nested h,prefix_of_nested (nested_swap h)⟩
  · rintro ⟨⟨e,h⟩,_⟩ x z
    obtain ⟨i,rfl⟩ := e.surjective x
    obtain ⟨j,rfl⟩ := e.surjective z
    rcases le_total i j with hij|hji
    · exact Or.inr (h hij)
    · exact Or.inl (h hji)

private noncomputable def flag (p : Prop) : ℝ := if p then 1 else 0

private theorem sum_flag (p : X → Prop) : (∑ x,flag (p x))=((univ.filter p).card:ℝ) := by
  classical
  simp only [flag,←sum_filter,sum_const,nsmul_eq_mul,mul_one]

private theorem flag_mono {p q : Prop} (h : p → q) : flag p ≤ flag q := by
  classical
  by_cases hp : p <;> by_cases hq : q <;> simp_all [flag]

/-- An exact cell edit is counted once, with its original labels. -/
noncomputable def cells (G : X → Y → Prop) : Finset (X × Y) :=
  univ.filter fun p => G p.1 p.2

private noncomputable def edits (G H : X → Y → Prop) : ℝ :=
  ∑ x, ∑ y, |flag (G x y)-flag (H x y)|

private theorem edits_card (G H : X → Y → Prop) :
    edits G H = ((cells G ∆ cells H).card : ℝ) := by
  classical
  let p (z : X × Y) := z∈cells G ∆ cells H
  have e : (∑ z, flag (p z))=((cells G ∆ cells H).card:ℝ) := by
    rw [sum_flag p]
    apply congrArg (fun a : Finset (X × Y) => (a.card:ℝ))
    ext; simp [p]
  rw [←e,Fintype.sum_prod_type]
  apply sum_congr rfl; intro x _
  apply sum_congr rfl; intro y _
  by_cases g : G x y <;> by_cases h : H x y <;> norm_num [p,cells,symmDiff_def,flag,g,h]

private theorem edits_swap (G H : X → Y → Prop) :
    edits (Function.swap G) (Function.swap H)=edits G H := by
  unfold edits; exact sum_comm

private theorem edits_triangle (A B C : X → Y → Prop) : edits A C ≤ edits A B+edits B C := by
  unfold edits
  rw [←sum_add_distrib]
  apply sum_le_sum; intro x _
  rw [←sum_add_distrib]
  apply sum_le_sum; intro y _
  exact abs_sub_le _ _ _

private noncomputable def first (e : Fin (Fintype.card X) ≃ X) (m : ℕ) : X → Prop :=
  fun x => (e.symm x).val<m

private theorem first_size (e : Fin (Fintype.card X) ≃ X) {m : ℕ} (hm : m≤Fintype.card X) :
    (∑ x, flag (first e m x))=m := by
  classical
  let a : Fin m ↪ X := (Fin.castLEEmb hm).trans e.toEmbedding
  have id : univ.filter (first e m) = univ.map a := by
    ext x
    simp only [mem_filter,mem_univ,true_and,mem_map]
    constructor
    · intro hx
      exact ⟨⟨(e.symm x).val,hx⟩,e.apply_symm_apply x⟩
    · rintro ⟨i,rfl⟩
      change (e.symm (e (Fin.castLE hm i))).val<m
      rw [e.symm_apply_apply]; exact i.isLt
  rw [sum_flag,id,card_map,card_univ,Fintype.card_fin]

private theorem initial_comparable (e : Fin (Fintype.card X) ≃ X) (a b : X → Prop)
    (ha : ∀ ⦃i j⦄, i≤j → a (e j) → a (e i)) (hb : ∀ ⦃i j⦄, i≤j → b (e j) → b (e i)) :
    (∀ x, a x → b x) ∨ (∀ x, b x → a x) := by
  classical
  by_contra! h
  obtain ⟨x,hx,nx⟩ := h.1
  obtain ⟨z,hz,nz⟩ := h.2
  obtain ⟨i,rfl⟩ := e.surjective x
  obtain ⟨j,rfl⟩ := e.surjective z
  rcases le_total i j with ij|ji
  · exact nx (hb ij hz)
  · exact nz (ha ji hx)

private theorem cost_comparable (a b : X → Prop)
    (comp : (∀ x, a x → b x) ∨ (∀ x, b x → a x)) :
    (∑ x, |flag (a x)-flag (b x)|)=|∑ x,flag (a x)-∑ x,flag (b x)| := by
  have one (u v : X → Prop) (hu : ∀ x, u x → v x) :
      (∑ x, |flag (u x)-flag (v x)|)=(∑ x,flag (v x))-(∑ x,flag (u x)) := by
    rw [←sum_sub_distrib]
    apply sum_congr rfl; intro x _
    rw [abs_of_nonpos (sub_nonpos.mpr (flag_mono (hu x))),neg_sub]
  rcases comp with h|h
  · rw [one a b h,abs_of_nonpos (sub_nonpos.mpr (sum_le_sum fun x _ => flag_mono (h x))),neg_sub]
  · simp_rw [abs_sub_comm (flag (a _)) (flag (b _))]
    rw [one b a h,abs_of_nonneg (sub_nonneg.mpr (sum_le_sum fun x _ => flag_mono (h x)))]

private theorem strip_cost (G : X → Y → Prop) (e : Fin (Fintype.card Y) ≃ Y)
    (pref : PrefixOrder (Function.swap G) e) {m : ℕ} (hm : m≤Fintype.card Y) :
    edits G (fun _ y => first e m y) = ∑ x,|(rowDegree G x:ℝ)-m| := by
  apply sum_congr rfl
  intro x _
  have init : ∀ ⦃i j⦄, i≤j → first e m (e j) → first e m (e i) := by
    intro i j le hj
    simpa [first] using (lt_of_le_of_lt (show (i:ℕ)≤(j:ℕ) from le) (show (j:ℕ)<m by simpa [first] using hj))
  have cmp := initial_comparable e (G x) (first e m) (fun _ _ h => pref h x) init
  rw [cost_comparable _ _ cmp,first_size e hm,sum_flag]
  rfl

private theorem degree_edits (G H : X → Y → Prop) :
    (∑ x,|(rowDegree G x:ℝ)-rowDegree H x|) ≤ edits G H := by
  apply sum_le_sum; intro x _
  change |((univ.filter (G x)).card:ℝ)-(univ.filter (H x)).card| ≤ _
  rw [←sum_flag (G x),←sum_flag (H x),←sum_sub_distrib]
  exact abs_sum_le_sum_abs _ _

private theorem strip_bound (G H : X → Y → Prop) (e : Fin (Fintype.card Y) ≃ Y)
    (pref : PrefixOrder (Function.swap G) e) {m : ℕ} (hm : m≤Fintype.card Y) :
    edits G (fun _ y => first e m y) ≤ edits G H+∑ x,|(rowDegree H x:ℝ)-m| := by
  rw [strip_cost G e pref hm]
  calc
    _ ≤ ∑ x, (|(rowDegree G x:ℝ)-rowDegree H x|+|(rowDegree H x:ℝ)-m|) :=
      sum_le_sum (fun x _ => abs_sub_le _ _ _)
    _ ≤ _ := by rw [sum_add_distrib];exact add_le_add_right (degree_edits G H) _

private theorem strips_distance (e f : Fin (Fintype.card X) ≃ X) {m : ℕ} (hm : m≤Fintype.card X) :
    edits (fun _ y => first f m y) (fun x _ => first e m x)=2*m*((Fintype.card X:ℝ)-m) := by
  let a x := flag (first e m x)
  let b y := flag (first f m y)
  have point (x y:X) : |b y-a x| = a x + b y - (2*a x)*b y := by
    by_cases he : first e m x <;> by_cases hf : first f m y <;> norm_num [a,b,flag,he,hf]
  unfold edits
  change (∑ x,∑ y,|b y-a x|)=_
  simp_rw [point]
  have A : (∑ x, a x)=m := first_size e hm
  have B : (∑ y, b y)=m := first_size f hm
  simp only [sum_sub_distrib,sum_add_distrib,←mul_sum,B,sum_const,card_univ,nsmul_eq_mul,←sum_mul,A]
  ring

/-- The strip inequality on the original labeled square. The two strips contain
the first m rows and first m columns in the independent prefix orders of G.
Arbitrary edited cells of H are counted only once in each degree sum. -/
theorem ferrers_strip (G H : X → X → Prop) (hn : Nested G) {m : ℕ} (hm : m≤Fintype.card X) :
    (m:ℝ)*((Fintype.card X:ℝ)-m)-
      ((∑ x,|(rowDegree H x:ℝ)-m|)+(∑ y,|(rowDegree (Function.swap H) y:ℝ)-m|))/2 ≤
      ((cells G ∆ cells H).card : ℝ) := by
  obtain ⟨⟨e,he⟩,⟨f,hf⟩⟩ := (nested_iff_prefix_orders G).mp hn
  let V := fun (_:X) y => first f m y
  let U := fun x (_:X) => first e m x
  have hV := strip_bound G H f hf hm
  have hU := strip_bound (Function.swap G) (Function.swap H) e he hm
  change edits (Function.swap G) (Function.swap U) ≤ _ at hU
  rw [edits_swap G U,edits_swap G H] at hU
  have path := edits_triangle V G U
  have rev : edits V G=edits G V := by unfold edits; simp_rw [abs_sub_comm (flag (V _ _)) (flag (G _ _))]
  have sep : edits V U=2*m*((Fintype.card X:ℝ)-m) := strips_distance e f hm
  rw [sep,rev] at path
  change edits G V ≤ _ at hV
  rw [←edits_card]
  linarith only [path,hV,hU]

/-- Cauchy--Schwarz applied to a single, separately bounded degree sequence. -/
theorem degree_abs_bound (d : X→ℕ) {m : ℕ}
    (mom : ∑ x,((d x:ℝ)-m)^2 ≤ 2*m*((Fintype.card X:ℝ)-m)) :
    (∑ x, |(d x:ℝ)-m|) ≤ Real.sqrt (2*(Fintype.card X:ℝ)*m*((Fintype.card X:ℝ)-m)) := by
  apply Real.le_sqrt_of_sq_le
  have h := sq_sum_le_card_mul_sum_sq (s:=univ) (f:=fun x => |(d x:ℝ)-m|)
  simp only [card_univ,sq_abs] at h
  exact h.trans (by nlinarith only [mul_le_mul_of_nonneg_left mom (Nat.cast_nonneg (Fintype.card X):0≤(Fintype.card X:ℝ))])

theorem degree_deviations_le (H : X → X → Prop) {m : ℕ}
    (rows : ∑ x, ((rowDegree H x:ℝ)-m)^2 ≤ 2*m*((Fintype.card X:ℝ)-m))
    (cols : ∑ y, ((rowDegree (Function.swap H) y:ℝ)-m)^2 ≤ 2*m*((Fintype.card X:ℝ)-m)) :
    ((∑ x,|(rowDegree H x:ℝ)-m|)+(∑ y,|(rowDegree (Function.swap H) y:ℝ)-m|))/2 ≤
      Real.sqrt (2*(Fintype.card X:ℝ)*m*((Fintype.card X:ℝ)-m)) := by
  linarith only [degree_abs_bound _ rows,degree_abs_bound _ cols]

/-- The full moment bound for a labeled Ferrers graph. -/
theorem ferrers_strip_moments (G H : X → X → Prop) (hn : Nested G) {m : ℕ} (hm : m≤Fintype.card X)
    (rows : ∑ x, ((rowDegree H x:ℝ)-m)^2 ≤ 2*m*((Fintype.card X:ℝ)-m))
    (cols : ∑ y, ((rowDegree (Function.swap H) y:ℝ)-m)^2 ≤ 2*m*((Fintype.card X:ℝ)-m)) :
    (m:ℝ)*((Fintype.card X:ℝ)-m)-Real.sqrt (2*(Fintype.card X:ℝ)*m*((Fintype.card X:ℝ)-m)) ≤
      ((cells G ∆ cells H).card:ℝ) := by
  linarith only [ferrers_strip G H hn hm,degree_deviations_le H rows cols]

end SplitRigidity.Ferrers
