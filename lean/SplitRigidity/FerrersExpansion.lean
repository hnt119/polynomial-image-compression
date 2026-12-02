import Mathlib.FieldTheory.Finite.Basic
import SplitRigidity.FieldFibers
import SplitRigidity.FerrersSupport

open Finset
open scoped BigOperators symmDiff Classical
namespace SplitRigidity
namespace FieldExpansion

/-- The large-missing-set case reduces to this strict numerical inequality.
For n=3 the residue order forces m≥16. For n≥4 split at m=8; on the
remaining range 5≤m≤7 the residue order gives n≥12. -/
private theorem missing_contradiction {q m n : ℕ} (hq : 19≤q) (sum : m+n=q)
    (hm : 5≤m) (hn : 3≤n) :
    Real.sqrt (2*(q:ℝ)*n*m) < (n:ℝ)*((m:ℝ)-1) := by
  have M : (5:ℝ)≤m := by exact_mod_cast hm
  have N : (3:ℝ)≤n := by exact_mod_cast hn
  have sum' : (m:ℝ)+n=q := by exact_mod_cast sum
  have pos : 0≤(m:ℝ)^2-4*m+1 := by nlinarith [mul_nonneg (show (0:ℝ)≤m by positivity) (show (0:ℝ)≤m-4 by linarith)]
  have pol : 2*(q:ℝ)*m < (n:ℝ)*((m:ℝ)-1)^2 := by
    rw [←sum']
    by_cases h3 : n=3
    · subst n
      norm_num
      have lo : (12:ℝ)≤m := by exact_mod_cast (show 12≤m by omega)
      nlinarith only [mul_nonneg (show (0:ℝ)≤m by positivity) (sub_nonneg.mpr lo)]
    · by_cases h8 : 8≤m
      · have M8 : (8:ℝ)≤m := by exact_mod_cast h8
        have N4 : (4:ℝ)≤n := by exact_mod_cast (show 4≤n by omega)
        nlinarith only [mul_nonneg (sub_nonneg.mpr N4) pos,
          mul_nonneg (show (0:ℝ)≤m by positivity) (sub_nonneg.mpr M8)]
      · have N12 : (12:ℝ)≤n := by exact_mod_cast (show 12≤n by omega)
        nlinarith only [mul_nonneg (sub_nonneg.mpr N12) pos,M,
          mul_nonneg (show (0:ℝ)≤m by positivity) (sub_nonneg.mpr M)]
  have Npos : (0:ℝ)<n := by linarith
  apply (Real.sqrt_lt' (mul_pos Npos (by linarith))).mpr
  nlinarith only [mul_lt_mul_of_pos_left pol Npos]

private theorem tiny_missing {q n : ℕ} (hq : 19≤q) (hp : 1≤n) (hs : n≤2)
    (h : 4*(n*(q-1)) ≤ (5*n+1)^2) : False := by
  interval_cases n <;> norm_num at h <;> omega

private theorem origin_arithmetic {q m : ℕ} {δ : ℝ} (hq : 19≤q) (hm : 1≤m)
    (linear : (m:ℝ)-1≤δ) (area : (q:ℝ)*m-(2*m+1)^2≤δ)
    (strip : (m:ℝ)-2+(m:ℝ)*((q:ℝ)-m)-Real.sqrt (2*(q:ℝ)*m*((q:ℝ)-m))≤δ) :
    8*(q:ℝ)/19≤δ := by
  have Q : (19:ℝ)≤q := by exact_mod_cast hq
  by_cases small : m≤3
  · interval_cases m <;> norm_num at area <;> linarith
  by_cases high : q<2*m
  · have lo : (q:ℝ)+1≤2*m := by exact_mod_cast (show q+1≤2*m by omega)
    linarith
  have M : (4:ℝ)≤m := by exact_mod_cast (show 4≤m by omega)
  have upper : 2*(m:ℝ)≤q := by exact_mod_cast (le_of_not_gt high)
  let v := (m:ℝ)*((q:ℝ)-m)
  have size : 4*((q:ℝ)-4)≤v := by
    dsimp [v]
    nlinarith only [mul_nonneg (sub_nonneg.mpr M) (show 0≤(q:ℝ)-m-4 by linarith)]
  have vpos : 0≤v := by linarith
  have bound : Real.sqrt (2*(q:ℝ)*v)≤4*v/5 := by
    apply Real.sqrt_le_iff.mpr
    refine ⟨by positivity,?_⟩
    nlinarith only [mul_nonneg vpos (show 0≤16*v-50*(q:ℝ) by linarith)]
  have eq : 2*(q:ℝ)*m*((q:ℝ)-m)=2*(q:ℝ)*v := by dsimp [v];ring
  rw [eq] at strip
  change (m:ℝ)-2+v-Real.sqrt (2*(q:ℝ)*v)≤δ at strip
  linarith only [Q,M,strip,size,bound]

private theorem origin_gt_sqrt {q : ℕ} (hq : 19≤q) : Real.sqrt (q:ℝ)<8*(q:ℝ)/19 := by
  have Q : (19:ℝ)≤q := by exact_mod_cast hq
  apply (Real.sqrt_lt' (by linarith)).mpr
  nlinarith only [mul_nonneg (show (0:ℝ)≤q by positivity) (show (0:ℝ)≤q-19 by linarith),Q]

variable {X : Type*} [Fintype X]

/-- The image retains all labels of the ordered cells. -/
noncomputable def outputs (f : X → X → X) (G : X → X → Prop) : Finset X :=
  (Ferrers.cells G).image (fun p => f p.1 p.2)

private theorem mem_cells (G : X → X → Prop) (p : X × X) : p∈Ferrers.cells G ↔ G p.1 p.2 := by
  simp [Ferrers.cells]

private theorem attained {f : X → X → X} {G : X → X → Prop} {x y} (h : G x y) : f x y ∈ outputs f G :=
  mem_image.mpr ⟨(x,y),(mem_cells G _).mpr h,rfl⟩

omit [Fintype X] in
private theorem nested_not {G : X → X → Prop} (h : Ferrers.Nested G) : Ferrers.Nested (fun x y => ¬G x y) := by
  intro x z
  rcases h x z with inc|inc
  · exact Or.inr fun y => mt (inc y)
  · exact Or.inl fun y => mt (inc y)

private theorem degree_mono {G H : X → X → Prop} (sub : ∀ x y,G x y → H x y) (x : X) :
    Ferrers.rowDegree G x≤Ferrers.rowDegree H x :=
  card_le_card (fun y (hy : y∈univ.filter (G x)) => mem_filter.mpr ⟨mem_univ _,sub x y (mem_filter.mp hy).2⟩)

private theorem one_extra_degree [Zero X] {G H : X → X → Prop}
    (sub : ∀ x y, G x y → H x y ∨ y=0) (x : X) :
    Ferrers.rowDegree G x ≤ Ferrers.rowDegree H x+1 := by
  classical
  apply le_trans _ (card_insert_le 0 (univ.filter (H x)))
  apply card_le_card
  intro y hy
  rcases sub x y (mem_filter.mp hy).2 with h|h
  · exact mem_insert_of_mem (mem_filter.mpr ⟨mem_univ _,h⟩)
  · exact mem_insert.mpr (Or.inl h)

omit [Fintype X] in
private theorem symm_card [DecidableEq X] {A B : Finset X} : (A ∆ B).card=(A\B).card+(B\A).card := by
  rw [symmDiff_def]
  apply card_union_of_disjoint
  exact disjoint_left.mpr (fun _ h k => (mem_sdiff.mp h).2 (mem_sdiff.mp k).1)

variable {K : Type*} [Field K] [Fintype K]

/-- Every nonempty proper labeled Ferrers graph expands strictly for a covered field form. -/
theorem strict_expansion (h2 : (2:K)≠0) (hq : 19≤Fintype.card K)
    (a b c d : K) (ha : a≠0) (hc : c≠0) (hd : d≠0) (disc : d^2=b^2-4*a*c)
    (G : K → K → Prop) (nest : Ferrers.Nested G)
    (nonempty : (Ferrers.cells G).Nonempty) (proper : Ferrers.cells G≠univ) :
    (Ferrers.cells G).card < (Fintype.card K)*(outputs (Row.form a b c) G).card := by
  classical
  let f := Row.form a b c
  let T := outputs f G
  let m := T.card
  let q := Fintype.card K
  change (Ferrers.cells G).card < q*m
  have hm : 0<m := card_pos.mpr (nonempty.image _)
  have m_le : m≤q := card_le_univ T
  have lie : ∀ x y,G x y → f x y∈T := fun _ _ h => attained h
  by_cases z : 0∉T
  · have sub : Ferrers.cells G ⊆ Ferrers.cells (fun x y => f x y∈T) := fun p hp =>
      (mem_cells _ _).mpr (lie _ _ ((mem_cells _ _).mp hp))
    have cnt := (card_le_card sub).trans_eq (FieldFibers.cells_card h2 a b c d ha hc hd disc T z)
    change (Ferrers.cells G).card ≤ m*(q-1) at cnt
    calc
      _ ≤ _ := cnt
      _ < m*q := Nat.mul_lt_mul_of_pos_left (by dsimp [q];omega) hm
      _ = q*m := Nat.mul_comm ..
  by_cases full : m=q
  · rw [full]
    have h := card_lt_card (ssubset_of_subset_of_ne (subset_univ _) proper)
    simpa only [card_univ,Fintype.card_prod,q] using h
  by_cases small : 4*m≤q
  · have odd : q%2=1 := FiniteField.odd_card_of_char_ne_two (F:=K) (by
      intro eq2; apply h2; simpa [eq2] using (ringChar.Nat.cast_ringChar (R:=K)))
    have strict : 4*m<q := by omega
    have bound := Ferrers.cells_le_degree_product G nest (2*m) (2*m)
      (fun x => (degree_mono lie x).trans (FieldFibers.row_cap h2 a b c hc T x))
      (fun y => (degree_mono (G:=Function.swap G) (H:=Function.swap (fun x y=>f x y∈T))
        (fun u v => lie v u) y).trans (FieldFibers.col_cap h2 a b c ha T y))
    have := Nat.mul_lt_mul_of_pos_right strict hm
    nlinarith only [this,bound]
  let N := Tᶜ
  let n := N.card
  let H := fun x y => f x y∈N
  let C := fun x y => ¬G x y
  have sum : m+n=q := by simp [m,n,N,q]
  have np : 1≤n := by omega
  have nz : 0∉N := by simpa [N] using not_not.mp z
  have sub : Ferrers.cells H ⊆ Ferrers.cells C := by
    intro p hp
    have no := mem_compl.mp ((mem_cells H _).mp hp)
    exact (mem_cells C _).mpr (fun hg => no (lie _ _ hg))
  have Hcard : (Ferrers.cells H).card=n*(q-1) := FieldFibers.cells_card h2 a b c d ha hc hd disc N nz
  have sumH : (Ferrers.cells H).card+n=q*n := by
    rw [Hcard,Nat.mul_comm q n,←Nat.mul_succ,Nat.succ_eq_add_one,Nat.sub_add_cancel (by dsimp [q];omega : 1≤q)]
  have Ccard : (Ferrers.cells C).card+(Ferrers.cells G).card=q*q := by
    have e : Ferrers.cells C=(Ferrers.cells G)ᶜ := by ext p; simp [Ferrers.cells,C]
    rw [e,card_compl_add_card,Fintype.card_prod]
  by_contra! fail
  let g := (Ferrers.cells C \ Ferrers.cells H).card
  have edits : g+(Ferrers.cells H).card=(Ferrers.cells C).card := card_sdiff_add_card_eq_card sub
  have parts : q*m+q*n=q*q := by rw [←Nat.mul_add,sum]
  have g_le : g≤n := by omega
  by_cases tiny : n≤2
  · have bound := Ferrers.covered_support C H (nested_not nest) sub n
      (FieldFibers.row_cap h2 a b c hc N) (FieldFibers.col_cap h2 a b c ha N)
    change 4*(Ferrers.cells H).card ≤ (4*n+g+1)^2 at bound
    have ub : 4*(Ferrers.cells H).card ≤ (5*n+1)^2 :=
      bound.trans (Nat.pow_le_pow_left (by omega) 2)
    rw [Hcard] at ub
    exact tiny_missing hq np tiny ub
  · have strip := (separate_degree_estimates h2 a b c d ha hc hd disc N nz).2.2.2.2 C (nested_not nest)
    have lower := strip.2.trans strip.1
    have sd : (Ferrers.cells C ∆ Ferrers.cells H).card=g := by
      rw [symm_card,sdiff_eq_empty_iff_subset.mpr sub,card_empty,add_zero]
    change (n:ℝ)*((q:ℝ)-n)-Real.sqrt (2*(q:ℝ)*n*((q:ℝ)-n)) ≤ ((Ferrers.cells C ∆ Ferrers.cells H).card:ℝ) at lower
    rw [sd] at lower
    have sumR : (m:ℝ)+n=q := by exact_mod_cast sum
    have eq : (q:ℝ)-n=m := by linarith only [sumR]
    rw [eq] at lower
    have qmin : 19≤q := hq
    have bad := missing_contradiction qmin sum (by omega) (by omega)
    have gg : (g:ℝ)≤n := by exact_mod_cast g_le
    nlinarith only [lower,bad,gg]

/-- The distinguished-origin gap holds whenever every zero-output cell of G
is the origin and G attains a nonzero output. -/
theorem origin_gap (h2 : (2:K)≠0) (hq : 19≤Fintype.card K)
    (a b c d : K) (ha : a≠0) (hc : c≠0) (hd : d≠0) (disc : d^2=b^2-4*a*c)
    (G : K → K → Prop) (nest : Ferrers.Nested G)
    (only : ∀ x y,G x y → Row.form a b c x y=0 → x=0 ∧ y=0)
    (nz : ((outputs (Row.form a b c) G).erase 0).Nonempty) :
    8*(Fintype.card K:ℝ)/19 ≤ (Fintype.card K:ℝ)*((outputs (Row.form a b c) G).erase 0).card-
      (Ferrers.cells G).card ∧ Real.sqrt (Fintype.card K)<8*(Fintype.card K:ℝ)/19 := by
  classical
  let f := Row.form a b c
  let T := (outputs f G).erase 0
  let H := fun x y => f x y∈T
  let m := T.card
  let q := Fintype.card K
  let u := (Ferrers.cells G \ Ferrers.cells H).card
  let l := (Ferrers.cells H \ Ferrers.cells G).card
  have hm : 1≤m := card_pos.mpr nz
  have hT : 0∉T := by simp [T]
  have cap : ∀ x y, G x y → H x y ∨ x=0 ∧ y=0 := by
    intro x y hg
    by_cases z : f x y=0
    · exact Or.inr (only x y hg z)
    · exact Or.inl (mem_erase.mpr ⟨z,attained hg⟩)
  have uLe : u≤1 := by
    have sub : Ferrers.cells G \ Ferrers.cells H ⊆ {(0,0)} := by
      intro p hp
      obtain ⟨hg,nh⟩ := mem_sdiff.mp hp
      rcases cap _ _ ((mem_cells _ _).mp hg) with h|⟨hx,hy⟩
      · exact False.elim (nh ((mem_cells _ _).mpr h))
      · exact mem_singleton.mpr (Prod.ext hx hy)
    simpa [u] using card_le_card sub
  have count : (Ferrers.cells H).card=m*(q-1) := FieldFibers.cells_card h2 a b c d ha hc hd disc T hT
  have count' : ((Ferrers.cells H).card:ℝ)=(m:ℝ)*((q:ℝ)-1) := by
    rw [count,Nat.cast_mul,Nat.cast_sub (show 1≤q by dsimp [q];omega),Nat.cast_one]
  have diff : l+(Ferrers.cells G).card=u+(Ferrers.cells H).card := by
    have p := card_sdiff_add_card_inter (Ferrers.cells G) (Ferrers.cells H)
    have h := card_sdiff_add_card_inter (Ferrers.cells H) (Ferrers.cells G)
    rw [inter_comm] at h
    dsimp [u,l];omega
  have dr : (l:ℝ)+(Ferrers.cells G).card=(u:ℝ)+(Ferrers.cells H).card := by exact_mod_cast diff
  have ur : (u:ℝ)≤1 := by exact_mod_cast uLe
  have bound := Ferrers.cells_le_degree_product G nest (2*m+1) (2*m+1)
    (fun x => (one_extra_degree (G:=G) (H:=H) (fun i j h => (cap i j h).imp_right And.right) x).trans
      (Nat.succ_le_succ (FieldFibers.row_cap h2 a b c hc T x)))
    (fun y => (one_extra_degree (G:=Function.swap G) (H:=Function.swap H)
      (fun j i h => (cap i j h).imp_right And.left) y).trans
        (Nat.succ_le_succ (FieldFibers.col_cap h2 a b c ha T y)))
  have area : ((Ferrers.cells G).card:ℝ)≤(2*(m:ℝ)+1)*(2*m+1) := by exact_mod_cast bound
  have hstrip := (separate_degree_estimates h2 a b c d ha hc hd disc T hT).2.2.2.2 G nest
  have low := hstrip.2.trans hstrip.1
  have sd : (Ferrers.cells G ∆ Ferrers.cells H).card=u+l := symm_card
  change (m:ℝ)*((q:ℝ)-m)-Real.sqrt (2*(q:ℝ)*m*((q:ℝ)-m)) ≤ ((Ferrers.cells G ∆ Ferrers.cells H).card:ℝ) at low
  rw [sd,Nat.cast_add] at low
  change 8*(q:ℝ)/19 ≤ (q:ℝ)*m-(Ferrers.cells G).card ∧ Real.sqrt (q:ℝ)<8*(q:ℝ)/19
  refine ⟨origin_arithmetic (q:=q) (m:=m) hq hm ?_ ?_ ?_,origin_gt_sqrt hq⟩
  · nlinarith only [dr,count',ur,show 0≤(l:ℝ) by positivity]
  · nlinarith only [area]
  · nlinarith only [dr,count',ur,low]

end FieldExpansion
end SplitRigidity
