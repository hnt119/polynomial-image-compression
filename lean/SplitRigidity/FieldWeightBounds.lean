import SplitRigidity.FieldLayers

/-! From the two set inequalities in Lemma 4 to their integrated forms. -/
open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.FieldWeights

variable {K : Type*} [Fintype K] [Zero K]

def pairWeight (A B : K → ℝ) (p : K×K) := A p.1*B p.2

def fiber (f : K×K → K) (S : Finset (K×K)) (w : K×K → ℝ) (t : K) :=
  maxOn (S.filter (fun p => f p=t)) w

def punctured (f : K×K → K) (w : K×K → ℝ) := fiber f (univ.erase 0) w

def nonzeroMaximum (f : K×K → K) (w : K×K → ℝ) :=
  maxOn (univ.filter (fun p => f p≠0)) w

def level (w : K×K → ℝ) (z : ℝ) := univ.filter (fun p => z<w p)

omit [Zero K] in
theorem fiber_levels (f : K×K → K) (S : Finset (K×K)) (w : K×K → ℝ)
    {z : ℝ} (hz : 0<z) :
    levelSum (fiber f S w) z = ((S.filter (fun p => z<w p)).image f).card := by
  rw [levelSum_card _ hz]
  congr 2
  ext t
  simp only [mem_filter,mem_univ,true_and, fiber,lt_maxOn_iff hz.le,mem_image]
  aesop

def IsNested (S : Finset (K×K)) := Ferrers.Nested fun x y => (x,y)∈S

omit [Zero K] in
theorem level_nested (A B : K → ℝ) (hB : ∀ y, 0 ≤ B y) (z : ℝ) :
    IsNested (level (pairWeight A B) z) := by
  intro x v
  rcases le_total (A x) (A v) with h|h
  · left; intro y hy
    exact mem_filter.mpr ⟨mem_univ _,(mem_filter.mp hy).2.trans_le (mul_le_mul_of_nonneg_right h (hB y))⟩
  · right; intro y hy
    exact mem_filter.mpr ⟨mem_univ _,(mem_filter.mp hy).2.trans_le (mul_le_mul_of_nonneg_right h (hB y))⟩

/-- The two estimates on labeled diagrams used by the weighted argument. -/
structure Expansion (f : K×K → K) (D : ℝ) : Prop where
  onto : Function.Surjective f
  strict : ∀ S, IsNested S → S.Nonempty → S≠univ →
    S.card < Fintype.card K*(S.image f).card
  gap : ∀ S, IsNested S → (∀ p∈S, f p=0 → p=0) → ((S.image f).erase 0).Nonempty →
    D ≤ (Fintype.card K:ℝ)*((S.image f).erase 0).card-S.card

private theorem weak {f : K×K → K} {D : ℝ} (E : Expansion f D)
    (S : Finset (K×K)) (nest : IsNested S) : S.card ≤ Fintype.card K*(S.image f).card := by
  classical
  rcases S.eq_empty_or_nonempty with he|hs
  · simp [he]
  by_cases full : S=univ
  · subst S
    rw [Finset.image_univ_of_surjective E.onto,card_univ,card_univ,Fintype.card_prod]
  · exact (E.strict _ nest hs full).le

private theorem level_spread {f : K×K → K} {D : ℝ} (E : Expansion f D)
    (A B : K → ℝ) (hB : ∀ y, 0≤B y) (P p : K×K) {z : ℝ} (hz : 0<z) :
    let w := pairWeight A B
    let S := level w z
    (S.card:ℝ) + (step (w P) z-step (w p) z) ≤ (Fintype.card K:ℝ)*(S.image f).card := by
  let w := pairWeight A B
  let S := level w z
  change (S.card:ℝ) + (step (w P) z-step (w p) z) ≤ (Fintype.card K:ℝ)*(S.image f).card
  have nest : IsNested S := level_nested A B hB z
  have basic : (S.card:ℝ) ≤ (Fintype.card K:ℝ)*(S.image f).card := by exact_mod_cast weak E S nest
  by_cases high : z<w P <;> by_cases low : z<w p
  · simpa [step,hz,high,low] using basic
  · have sp : S≠univ := fun h => low ((mem_filter.mp (show p∈S from h ▸ mem_univ _)).2)
    have plus := E.strict S nest ⟨P,mem_filter.mpr ⟨mem_univ _,high⟩⟩ sp
    have cast : (S.card:ℝ)+1 ≤ (Fintype.card K:ℝ)*(S.image f).card := by exact_mod_cast plus
    simpa [step,hz,high,low] using cast
  · simp [step,hz,high,low]; linarith
  · simpa [step,hz,high,low] using basic

/-- The ordinary slack dominates the difference of any two product weights. -/
theorem ordinary_spread {f : K×K → K} {D : ℝ} (E : Expansion f D)
    (A B : K → ℝ) (hA : ∀ x, 0≤A x) (hB : ∀ y, 0≤ B y) (P p : K×K) :
    let w := pairWeight A B
    (∑ u, w u) + (w P-w p) ≤ (Fintype.card K:ℝ) * ∑ t, fiber f univ w t := by
  let w := pairWeight A B
  have hw (u) : 0≤w u := mul_nonneg (hA _) (hB _)
  let ts : List (ℝ×ℝ) := [(1,w P),(-1,w p)]
  have result := integrate_levels w (fiber f univ w) hw (fun _ => maxOn_nonneg ..) ts (Fintype.card K)
  have bound (z : ℝ) (hz : 0<z) : levelSum w z + correction ts z ≤
      (Fintype.card K:ℝ)*levelSum (fiber f univ w) z := by
    rw [fiber_levels _ _ _ hz,levelSum_card _ hz]
    let S := level w z
    change (S.card:ℝ)+correction ts z ≤ (Fintype.card K:ℝ)*(S.image f).card
    simpa [ts,correction,sub_eq_add_neg] using level_spread E A B hB P p hz
  simpa [w,ts,correctionMass,max_eq_left (hw _),sub_eq_add_neg] using result bound

private theorem punctured_levels (f : K×K → K) (w : K×K → ℝ) {z : ℝ} (hz : 0<z) :
    levelSum (punctured f w) z = (((level w z).erase 0).image f).card := by
  rw [punctured,fiber_levels _ _ _ hz]
  congr 2
  ext u
  simp [level,and_assoc]

/-- The punctured image loses a level only if the origin is active and no
other point maps to zero. -/
private theorem no_loss {f : K×K → K} (h0 : f 0=0) (w : K×K → ℝ) {z : ℝ} (hz : 0<z)
    (out : z<punctured f w 0 ∨ w 0≤z) :
    ((level w z).erase 0).image f = (level w z).image f := by
  apply le_antisymm (image_subset_image (erase_subset ..))
  rintro t ht
  obtain ⟨u,hu,rfl⟩ := mem_image.mp ht
  by_cases ne : u=0
  · subst u
    rcases out with pos|le
    · obtain ⟨v,hv,hv'⟩ := (lt_maxOn_iff hz.le).mp pos
      have vn : v≠0 := (mem_erase.mp (mem_filter.mp hv).1).1
      exact mem_image.mpr ⟨v,mem_erase.mpr ⟨vn,mem_filter.mpr ⟨mem_univ _,hv'⟩⟩,
        (mem_filter.mp hv).2.trans h0.symm⟩
    · exact False.elim (le.not_gt (mem_filter.mp hu).2)
  · exact mem_image.mpr ⟨u,mem_erase.mpr ⟨ne,hu⟩,rfl⟩

/-- The integrated estimate with the proper-level contribution outside the
exceptional interval. P and p can be any two input pairs, in particular a
maximizer and a minimizer. -/
theorem punctured_spread {f : K×K → K} {D : ℝ} (E : Expansion f D)
    (h0 : f 0=0) (A B : K → ℝ) (hA : ∀ x,0≤A x) (hB : ∀ y,0≤B y)
    (P p : K×K) :
    let w := pairWeight A B
    let k := w 0
    let l := punctured f w 0
    let h := min k (nonzeroMaximum f w)
    l ≤ h → (∑ u, w u) + (w P-w p) -(k-l) + (D+1)*h-D*l-k ≤
      (Fintype.card K:ℝ)*∑ t, punctured f w t := by
  let w := pairWeight A B
  let k := w 0
  let l := punctured f w 0
  let H := nonzeroMaximum f w
  let h := min k H
  let q : ℝ := Fintype.card K
  have hw (u) : 0≤w u := mul_nonneg (hA _) (hB _)
  have hl : 0≤l := maxOn_nonneg ..
  have hh : 0≤h := le_min (hw _) (maxOn_nonneg ..)
  dsimp only
  intro le'
  change l≤h at le'
  let ts : List (ℝ×ℝ) := [(1,w P),(-1,w p),(-2,k),(1-D,l),(D+1,h)]
  have bounded (z : ℝ) (hz : 0<z) :
      levelSum w z + correction ts z ≤ q*levelSum (punctured f w) z := by
    let S := level w z
    let V := (S.erase 0).image f
    rw [levelSum_card _ hz,punctured_levels _ _ hz]
    change (S.card:ℝ) + correction ts z ≤ q*V.card
    have nest : IsNested S := level_nested A B hB z
    have main := level_spread E A B hB P p hz
    change (S.card:ℝ)+(step (w P) z-step (w p) z) ≤ q*(S.image f).card at main
    have kcap : h≤k := min_le_left ..
    have out (cond : z<l ∨ k≤z) : V=S.image f := no_loss h0 w hz cond
    have headle : step (w P) z-step (w p) z≤1 := by simp only [step,hz,true_and]; split_ifs <;> norm_num
    by_cases low : z<l
    · rw [out (Or.inl low)]
      simp only [ts,correction,show step k z=1 by simp [step,hz,low.trans_le (le'.trans kcap)],
        show step l z=1 by simp [step,hz,low],show step h z=1 by simp [step,hz,low.trans_le le']]
      linarith only [main]
    by_cases high : z<k
    swap
    · rw [out (Or.inr (le_of_not_gt high))]
      simp only [ts,correction,show step k z=0 by simp [step,hz,high],
        show step l z=0 by simp [step,hz,low],show step h z=0 by simp [step,hz,show ¬z<h from fun a => high (a.trans_le kcap)]]
      linarith only [main]
    have only (u : K×K) (hu : u∈S) (fu : f u=0) : u=0 := by
      by_contra ne
      have keep : u∈(univ.erase (0:K×K)).filter (fun p => f p=0) :=
        mem_filter.mpr ⟨mem_erase.mpr ⟨ne,mem_univ _⟩,fu⟩
      exact low (((mem_filter.mp hu).2).trans_le (le_maxOn w keep))
    have eqV : V=(S.image f).erase 0 := by
      ext t
      constructor
      · rintro ht
        obtain ⟨u,hu,rfl⟩ := mem_image.mp ht
        obtain ⟨ne,mem⟩ := mem_erase.mp hu
        exact mem_erase.mpr ⟨fun eq => ne (only u mem eq),mem_image_of_mem _ mem⟩
      · intro ht
        obtain ⟨ne,mem⟩ := mem_erase.mp ht
        obtain ⟨u,hu,rfl⟩ := mem_image.mp mem
        exact mem_image_of_mem _ (mem_erase.mpr ⟨fun e => ne (e ▸ h0),hu⟩)
    by_cases middle : z<h
    · have nz : V.Nonempty := by
        have below : z<H := middle.trans_le (min_le_right ..)
        obtain ⟨u,hu,hi⟩ := (lt_maxOn_iff hz.le).mp below
        have hfu := (mem_filter.mp hu).2
        exact ⟨f u,mem_image_of_mem _ (mem_erase.mpr ⟨fun e => hfu (e ▸ h0),
          mem_filter.mpr ⟨mem_univ _,hi⟩⟩)⟩
      have gap := E.gap S nest only (eqV ▸ nz)
      rw [←eqV] at gap
      change D ≤ q*V.card-S.card at gap
      simp only [ts,correction,show step k z=1 by simp [step,hz,high],
        show step l z=0 by simp [step,hz,low],show step h z=1 by simp [step,hz,middle]]
      linarith only [gap,headle]
    · have zH : ¬z<H := fun lt => middle (lt_min high lt)
      have sub : S⊆{0} := by
        intro u hu
        apply mem_singleton.mpr
        apply only u hu
        by_contra nzero
        exact zH (((mem_filter.mp hu).2).trans_le (le_maxOn w (mem_filter.mpr ⟨mem_univ _,nzero⟩)))
      have small : (S.card:ℝ)≤1 := by exact_mod_cast (card_le_card sub).trans_eq (card_singleton _)
      have nonneg : 0≤q*(V.card:ℝ) := by dsimp [q];positivity
      simp only [ts,correction,show step k z=1 by simp [step,hz,high],
        show step l z=0 by simp [step,hz,low],show step h z=0 by simp [step,hz,middle]]
      linarith only [headle,small,nonneg]
  have res := integrate_levels w _ hw (fun _ => maxOn_nonneg ..) ts q bounded
  simp only [ts,correctionMass,max_eq_left (hw _),max_eq_left hl,max_eq_left hh,max_eq_left (show 0≤k from hw _)] at res
  change (∑ u, w u)+(w P-w p)-(k-l)+(D+1)*h-D*l-k ≤ q*∑ t,punctured f w t
  calc
    _ = (∑ i, w i) + (1*w P+(-1*w p+(-2*k+((1-D)*l+((D+1)*h+0))))) := by ring
    _ ≤ _ := res

end SplitRigidity.FieldWeights
