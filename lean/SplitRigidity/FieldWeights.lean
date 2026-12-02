import SplitRigidity.FieldWeightResidue
import SplitRigidity.FieldWeightScalar

/-! Paper Proposition 5, including both equality characterizations. -/
open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.FieldWeights

variable {K : Type*} [Fintype K] [Zero K]

def Constant (A : K→ℝ) : Prop := ∀ x, A x=A 0
def AtOrigin (A : K→ℝ) : Prop := ∀ x, x≠0 → A x=0

private theorem origin_score (f : K×K → K) (A B : K→ℝ) (hA : ∀ x,0≤A x) (hB : ∀ y,0≤B y)
    (aa : AtOrigin A) (bb : AtOrigin B) :
    score f (pairWeight A B) = (∑ u, pairWeight A B u) := by
  let w := pairWeight A B
  have vanish (p : K×K) (ne : p≠0) : w p=0 := by
    by_cases x : p.1=0
    · have y : p.2≠0 := fun hy => ne (Prod.ext x hy)
      simp [w,pairWeight,bb _ y]
    · simp [w,pairWeight,aa _ x]
  have L (t : K) : punctured f w t=0 := le_antisymm
    (maxOn_le le_rfl (fun u hu => (vanish u ((mem_erase.mp (mem_filter.mp hu).1).1)).le))
    (maxOn_nonneg ..)
  have center : 0≤w 0 := mul_nonneg (hA _) (hB _)
  change score f w=∑ u,w u
  rw [score,sum_eq_single (0:K×K) (fun u _ ne => vanish u ne) (by simp)]
  simp [L,max_eq_left center]

private theorem ordinary_constant {f : K×K → K} {D : ℝ} (E : Expansion f D)
    (A B : K→ℝ) (hA : ∀ x,0≤A x) (hB : ∀ y,0≤B y)
    (pa : 0<∑ x,A x) (pb : 0<∑ y,B y) :
    let w := pairWeight A B
    (Fintype.card K:ℝ)*∑ t, fiber f univ w t = (∑ p,w p) ↔ Constant A ∧ Constant B := by
  let w := pairWeight A B
  let q : ℝ := Fintype.card K
  change q*∑ t,fiber f univ w t = (∑ p,w p) ↔ _
  constructor
  · intro eq
    have le (p r : K×K) : w p≤w r := by
      have h := ordinary_spread E A B hA hB p r
      change (∑ u,w u)+(w p-w r)≤q*∑ t,fiber f univ w t at h
      rw [eq] at h
      linarith
    have same (p r : K×K) := le_antisymm (le p r) (le r p)
    have existsPos (v : K→ℝ) (hv : 0<∑ x,v x) : ∃ x, 0<v x := by
      by_contra! no
      exact hv.not_ge (sum_nonpos (fun i _ => no i))
    obtain ⟨x,hx⟩ := existsPos A pa
    obtain ⟨y,hy⟩ := existsPos B pb
    exact ⟨fun i => (mul_left_inj' hy.ne').mp (same (i,y) (0,y)),
      fun j => (mul_right_inj' hx.ne').mp (same (x,j) (x,0))⟩
  · rintro ⟨ca,cb⟩
    have cw (u : K×K) : w u=w 0 := by dsimp [w,pairWeight]; rw [ca u.1,cb u.2]
    have upper (t) : fiber f univ w t ≤ w 0 := maxOn_le (mul_nonneg (hA _) (hB _)) (fun u _ => (cw u).le)
    have tot : (∑ p,w p)=q*(q*w 0) := by
      calc
        _ = ∑ _p : K×K, w 0 := sum_congr rfl (fun p _ => cw p)
        _ = _ := by simp [q,Fintype.card_prod];ring
    have bound := sum_le_sum (s:=univ) (fun t _ => upper t)
    simp only [sum_const,card_univ,nsmul_eq_mul] at bound
    have lower := ordinary_spread E A B hA hB (0,0) (0,0)
    exact le_antisymm (tot ▸ mul_le_mul_of_nonneg_left bound (by dsimp [q]; positivity))
      (by simpa only [sub_self,add_zero] using lower)

private theorem field_comparison {f : K×K → K} {D : ℝ} (E : Expansion f D)
    (f0 : f 0=0) (ax : ∀ x : K,x≠0 → f (x,0)≠0) (ay : ∀ y : K,y≠0 → f (0,y)≠0)
    (pun : ∃ r : K×K,r≠0 ∧ f r=0)
    (hq : (19:ℝ)≤Fintype.card K) (hD : Real.sqrt (Fintype.card K)<D)
    (A B : K→ℝ) (hA : ∀ x,0≤A x) (hB : ∀ y,0≤B y) :
    let w := pairWeight A B
    (∑ u,w u) ≤ score f w ∧ (score f w=(∑ u,w u) →
      (Fintype.card K:ℝ)*∑ t, fiber f univ w t = (∑ u,w u) ∨ AtOrigin A ∧ AtOrigin B) := by
  let w := pairWeight A B
  let q : ℝ := Fintype.card K
  let k := w 0
  let l := punctured f w 0
  let H := nonzeroMaximum f w
  let h := min k H
  let M := ∑ u,w u
  change M≤score f w ∧ (score f w=M → q*∑ t,fiber f univ w t=M ∨ _)
  by_cases small : k≤l
  · have eq := score_eq_ordinary f0 w small
    have bound := ordinary_spread E A B hA hB (0,0) (0,0)
    exact ⟨eq ▸ (by simpa only [sub_self,add_zero] using bound),fun he => Or.inl (eq.symm.trans he)⟩
  have lk := lt_of_not_ge small
  have hl : 0≤l := maxOn_nonneg ..
  have hH : 0≤H := maxOn_nonneg ..
  have hk : 0<k := hl.trans_lt lk
  have trim := (crossed_bound f A B hA hB ax ay).2 lk.le
  change l≤h ∧ k*l≤h^2 at trim
  have hh := hl.trans trim.1
  obtain ⟨r,ne,fr⟩ := pun
  have wr : w r≤l := le_maxOn w (mem_filter.mpr ⟨mem_erase.mpr ⟨ne,mem_univ _⟩,fr⟩)
  have bound := punctured_spread E f0 A B hA hB (0,0) r trim.1
  change M+(k-w r)-(k-l)+(D+1)*h-D*l-k ≤ q*∑ t,punctured f w t at bound
  have total := score_correction f w
  change score f w=q*(∑ t,punctured f w t)+max (k-q*l) 0 at total
  have corrected : M+D*(h-l)-(k-h)+max (k-q*l) 0≤score f w := by
    rw [total]; linarith only [bound,wr]
  by_cases pos : 0<l
  · have gain := correction_positive pos lk trim.1 (min_le_left ..) trim.2 hq hD
    have strict : M<score f w := by linarith only [corrected,gain]
    exact ⟨strict.le,fun eq => False.elim (strict.ne eq.symm)⟩
  · have zero := le_antisymm (le_of_not_gt pos) hl
    rw [zero,mul_zero,sub_zero,sub_zero,max_eq_left hk.le] at corrected
    have dp : 0<D := (Real.sqrt_nonneg _).trans_lt hD
    have gain : 0 ≤ D*h := mul_nonneg dp.le hh
    refine ⟨by linarith only [corrected,gain,hh],fun eq => Or.inr ?_⟩
    have zeroH : H=0 := by
      have hempty : h=0 := by linarith only [corrected,gain,hh,eq]
      rcases min_cases k H with ⟨c,_⟩|⟨c,_⟩
      · exact False.elim (hk.ne' (c.symm.trans hempty))
      · exact c.symm.trans hempty
    have pa : 0<A 0 ∧ 0<B 0 :=
      (mul_pos_iff.mp (show 0<A 0*B 0 from hk)).resolve_right (fun neg => (hA 0).not_gt neg.1)
    have off (u : K×K) (fu : f u≠0) : w u=0 := by
      have up : w u≤H := le_maxOn w (mem_filter.mpr ⟨mem_univ _,fu⟩)
      exact le_antisymm (up.trans_eq zeroH) (mul_nonneg (hA _) (hB _))
    exact ⟨fun x ne => (mul_eq_zero.mp (off (x,0) (ax x ne))).resolve_right pa.2.ne',
      fun y ne => (mul_eq_zero.mp (off (0,y) (ay y ne))).resolve_left pa.1.ne'⟩

section Field
variable {F : Type*} [Field F] [Fintype F]

/-- Proposition 5 on the original coefficient triple. At positive masses the
ordinary equality case consists of constant inputs. The strengthened equality
also permits both inputs to be concentrated at the origin. -/
theorem proposition5 (h2 : (2:F)≠0) (hq : 19≤Fintype.card F)
    (a b c d : F) (ha : a≠0) (hc : c≠0) (hd : d≠0) (disc : d^2=b^2-4*a*c)
    (A B : F→ℝ) (hA : ∀ x,0≤A x) (hB : ∀ y,0≤B y) :
    let f := fun p : F×F => Row.form a b c p.1 p.2
    let w := pairWeight A B
    let M := (∑ x,A x)*(∑ y,B y)
    M ≤ score f w ∧ M ≤ phi (Row.form a b c) A B ∧
      (0<∑ x,A x → 0<∑ y,B y →
        (score f w=M ↔ (Constant A ∧ Constant B) ∨ (AtOrigin A ∧ AtOrigin B)) ∧
        (phi (Row.form a b c) A B=M ↔ Constant A ∧ Constant B)) := by
  let f (p : F×F) := Row.form a b c p.1 p.2
  let w := pairWeight A B
  let q : ℝ := Fintype.card F
  let D := 8*q/19
  let M := ∑ u,w u
  have E := field_expansion h2 hq a b c d ha hc hd disc
  have zero : f 0=0 := by simp [f,Row.form]
  have ax (x : F) (hx : x≠0) : f (x,0)≠0 := by simp [f,Row.form,ha,hx]
  have ay (y : F) (hy : y≠0) : f (0,y)≠0 := by simp [f,Row.form,hc,hy]
  have qr : (19:ℝ)≤q := by dsimp [q]; exact_mod_cast hq
  have hdq : Real.sqrt q < D := by
    apply (Real.sqrt_lt' (show 0<D by dsimp [D];linarith)).mpr
    dsimp [D];nlinarith only [mul_nonneg (show 0≤q by linarith) (show 0≤q-19 by linarith),qr]
  have comp := field_comparison E zero ax ay (field_fiber_punctured h2 hq a b c d hc hd disc 0)
    qr hdq A B hA hB
  have ordinary : phi (Row.form a b c) A B = q*∑ t,fiber f univ w t := rfl
  dsimp only
  rw [←pair_sum A B,ordinary]
  change M≤score f w ∧ M≤q*∑ t,fiber f univ w t ∧ _
  refine ⟨comp.1,comp.1.trans (score_le_ordinary zero w),fun pa pb => ?_⟩
  have iffOrd := ordinary_constant E A B hA hB pa pb
  refine ⟨⟨fun eq => (comp.2 eq).imp iffOrd.mp id,?_⟩,iffOrd⟩
  rintro (con|at0)
  · exact le_antisymm ((score_le_ordinary zero w).trans_eq (iffOrd.mpr con)) comp.1
  · exact origin_score f A B hA hB at0.1 at0.2

/-- If either input has zero mass, both field functionals vanish for every
opposite nonnegative input. -/
theorem zero_mass (f : F → F → F) (A B : F→ℝ) (hA : ∀ x,0≤A x) (hB : ∀ y,0≤B y)
    (zero : (∑ x,A x)=0 ∨ (∑ y,B y)=0) :
    score (fun p => f p.1 p.2) (pairWeight A B)=0 ∧ phi f A B=0 := by
  let w := pairWeight A B
  have vanish (p : F×F) : w p=0 := by
    rcases zero with ha|hb
    · have ord := (sum_eq_zero_iff_of_nonneg (s:=univ) (fun x _ => hA x)).mp ha p.1 (mem_univ _)
      simp [w,pairWeight,ord]
    · have ord := (sum_eq_zero_iff_of_nonneg (s:=univ) (fun y _ => hB y)).mp hb p.2 (mem_univ _)
      simp [w,pairWeight,ord]
  have none (S : Finset (F×F)) : maxOn S w=0 :=
    le_antisymm (maxOn_le le_rfl (fun p _ => (vanish p).le)) (maxOn_nonneg ..)
  change score (fun p => f p.1 p.2) w=0 ∧
    (Fintype.card F:ℝ)*∑ t,fiber (fun p => f p.1 p.2) univ w t=0
  simp [score,punctured,fiber,none,vanish]

end Field
end SplitRigidity.FieldWeights
