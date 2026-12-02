import SplitRigidity.FieldWeightBounds
import SplitRigidity.FerrersExpansion

/-! Actual quadratic fibers and the distinguished residue functional. -/
open Finset
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity.FieldWeights

variable {K : Type*} [Fintype K] [Zero K]

def score (f : K×K → K) (w : K×K → ℝ) : ℝ :=
  max (w 0) (Fintype.card K * punctured f w 0) +
    Fintype.card K * ∑ t ∈ univ.erase 0, punctured f w t

theorem score_correction (f : K×K → K) (w : K×K → ℝ) :
    score f w = (Fintype.card K:ℝ)*∑ t, punctured f w t +
      max (w 0 - Fintype.card K*punctured f w 0) 0 := by
  rw [score,←sum_erase_add _ _ (mem_univ (0:K))]
  rcases le_total (w 0) (Fintype.card K*punctured f w 0) with h|h
  · rw [max_eq_right h,max_eq_right (sub_nonpos.mpr h)];ring
  · rw [max_eq_left h,max_eq_left (sub_nonneg.mpr h)];ring

private theorem full_zero {f : K×K → K} (f0 : f 0=0) (w : K×K → ℝ) :
    fiber f univ w 0 = max (w 0) (punctured f w 0) := by
  apply le_antisymm
  · apply maxOn_le ((maxOn_nonneg ..).trans (le_max_right _ _))
    intro p hp
    by_cases eq : p=0
    · rw [eq]; exact le_max_left ..
    · exact (le_maxOn w (mem_filter.mpr ⟨mem_erase.mpr ⟨eq,mem_univ _⟩,
        (mem_filter.mp hp).2⟩)).trans (le_max_right _ _)
  · apply max_le
    · exact le_maxOn w (mem_filter.mpr ⟨mem_univ _,f0⟩)
    · apply maxOn_le (maxOn_nonneg ..)
      intro p hp; exact le_maxOn w (mem_filter.mpr ⟨mem_univ _,(mem_filter.mp hp).2⟩)

private theorem full_nonzero {f : K×K → K} (f0 : f 0=0) (w : K×K → ℝ) {t : K} (ht : t≠0) :
    fiber f univ w t = punctured f w t := by
  apply congrArg (fun S => maxOn S w)
  ext p
  simp only [mem_filter,mem_univ,true_and,mem_erase,and_true]
  exact ⟨fun h => ⟨fun e => ht (h.symm.trans (e ▸ f0)),h⟩, And.right⟩

theorem ordinary_split {f : K×K → K} (f0 : f 0=0) (w : K×K → ℝ) :
    (Fintype.card K:ℝ)*∑ t, fiber f univ w t =
      (Fintype.card K:ℝ)*max (w 0) (punctured f w 0) +
      (Fintype.card K:ℝ)*∑ t ∈ univ.erase 0, punctured f w t := by
  rw [←sum_erase_add _ _ (mem_univ (0:K)),full_zero f0]
  have eq : (∑ t ∈ univ.erase 0, fiber f univ w t) =
      ∑ t ∈ univ.erase 0, punctured f w t :=
    sum_congr rfl fun t ht => full_nonzero f0 w (mem_erase.mp ht).1
  rw [eq]; ring

theorem score_eq_ordinary {f : K×K → K} (f0 : f 0=0) (w : K×K → ℝ)
    (low : w 0≤punctured f w 0) :
    score f w = (Fintype.card K:ℝ)*∑ t, fiber f univ w t := by
  have hq : (1:ℝ)≤Fintype.card K := by exact_mod_cast Fintype.card_pos (α:=K)
  have g : punctured f w 0 ≤ Fintype.card K*punctured f w 0 :=
    le_mul_of_one_le_left (maxOn_nonneg ..) hq
  rw [score,ordinary_split f0,max_eq_right low,max_eq_right (low.trans g)]

theorem score_le_ordinary {f : K×K → K} (f0 : f 0=0) (w : K×K → ℝ) :
    score f w ≤ (Fintype.card K:ℝ)*∑ t, fiber f univ w t := by
  have hq : (1:ℝ)≤Fintype.card K := by exact_mod_cast Fintype.card_pos (α:=K)
  have pos : 0≤max (w 0) (punctured f w 0) := (maxOn_nonneg ..).trans (le_max_right ..)
  rw [score,ordinary_split f0]
  apply add_le_add_right
  exact max_le ((le_max_left ..).trans (le_mul_of_one_le_left pos hq))
    (mul_le_mul_of_nonneg_left (le_max_right ..) (by positivity))

omit [Zero K] in
theorem pair_sum (A B : K → ℝ) :
    (∑ p, pairWeight A B p) = (∑ x,A x)*(∑ y,B y) := by
  rw [Fintype.sum_prod_type,sum_mul_sum]; rfl

section Field
variable {F : Type*} [Field F] [Fintype F]

/-- Every field fiber has a representative other than the origin. -/
theorem field_fiber_punctured (h2 : (2:F)≠0) (hq : 19≤ Fintype.card F)
    (a b c d : F) (hc : c≠0) (hd : d≠0) (disc : d^2=b^2-4*a*c) (t : F) :
    ∃ p : F×F, p≠0 ∧ Row.form a b c p.1 p.2=t := by
  have count := Row.goodRows_count h2 a b c d t hc hd disc
  have pos : 0<(Row.goodRows a b c t).card := by omega
  obtain ⟨x,hx⟩ := card_pos.mp pos
  obtain ⟨y,smooth,eq⟩ := (mem_filter.mp hx).2
  refine ⟨(x,y),?_,eq⟩
  intro he
  have l : x=0 := congrArg Prod.fst he
  have r : y=0 := congrArg Prod.snd he
  simp [l,r] at smooth

theorem field_expansion (h2 : (2:F)≠0) (hq : 19≤Fintype.card F)
    (a b c d : F) (ha : a≠0) (hc : c≠0) (hd : d≠0) (disc : d^2=b^2-4*a*c) :
    Expansion (fun p => Row.form a b c p.1 p.2) (8*(Fintype.card F:ℝ)/19) := by
  let f (p : F×F) := Row.form a b c p.1 p.2
  have cells (S : Finset (F×F)) : Ferrers.cells (fun x y => (x,y)∈S) = S := by
    ext p; simp [Ferrers.cells]
  have outs (S : Finset (F×F)) : FieldExpansion.outputs (Row.form a b c) (fun x y => (x,y)∈S)
      = S.image f := by rw [FieldExpansion.outputs,cells]
  constructor
  · intro t; obtain ⟨p,_,hp⟩ := field_fiber_punctured h2 hq a b c d hc hd disc t
    exact ⟨p,hp⟩
  · intro S nest hs hp
    have g := FieldExpansion.strict_expansion h2 hq a b c d ha hc hd disc
      (fun x y => (x,y)∈S) nest ((cells S).symm ▸ hs) (by simpa only [cells] using hp)
    simpa only [cells,outs] using g
  · intro S nest only nz
    have h := FieldExpansion.origin_gap h2 hq a b c d ha hc hd disc (fun x y => (x,y)∈S) nest
      (fun x y hx hxy => ⟨congrArg Prod.fst (only (x,y) hx hxy),congrArg Prod.snd (only (x,y) hx hxy)⟩)
      ((outs S).symm ▸ nz)
    simpa only [outs,cells] using h.1

end Field
end SplitRigidity.FieldWeights
