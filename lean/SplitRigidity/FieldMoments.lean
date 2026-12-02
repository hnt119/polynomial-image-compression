import SplitRigidity.Spectrum

/-! The arithmetic part of paper Lemma 3 (P03). -/
open Finset
open scoped BigOperators Classical

noncomputable section
namespace SplitRigidity.FieldMoments
variable {K : Type*} [Field K] [Fintype K]

/-- The number of square roots, written as a real number. -/
def roots (s : K) : ℝ := ∑ y : K, if y^2=s then 1 else 0

private theorem shift_total (s : K) : ∑ z : K, roots (z+s) = Fintype.card K := by
  have bare : ∑ z : K, roots z = Fintype.card K := by
    unfold roots
    rw [sum_comm]
    simp
  exact (Equiv.sum_comp (Equiv.addRight s) roots).trans bare

private theorem full_eq (x t : K) : Spectrum.fullCount x t = roots (t+x^2) := by
  change (∑ y : K, if y^2-x^2=t then (1:ℝ) else 0) = _
  simp only [roots,sub_eq_iff_eq_add]

/-- Uncentered overlap of any two translates of the square-root counts. -/
theorem root_gram (h2 : (2:K) ≠ 0) (s t : K) :
    ∑ z : K, roots (z+s)*roots (z+t) =
      Fintype.card K-1 + (if s=t then (Fintype.card K:ℝ) else 0) := by
  let x := (s-t+1)/2
  let y := (s-t-1)/2
  have diff : x^2-y^2 = s-t := by dsimp [x,y]; field_simp; ring
  have same : x^2=y^2 ↔ s=t := by rw [←sub_eq_zero, diff,sub_eq_zero]
  have gram := Spectrum.fullCount_gram h2 x y
  simp only [full_eq,same] at gram
  calc
    _ = ∑ z : K, roots (z+x^2)*roots (z+y^2) := by
      apply Fintype.sum_equiv (Equiv.addRight (s-x^2))
      intro z
      change roots (z+s)*roots (z+t) = roots (z+(s-x^2)+x^2)*roots (z+(s-x^2)+y^2)
      rw [show z+(s-x^2)+x^2=z+s by ring,show z+(s-x^2)+y^2=z+t by linear_combination -diff]
    _ = _ := gram

/-- For odd finite fields roots(z) - 1 is the quadratic character, including
at zero. Its shift covariance is q-1 on the diagonal and -1 elsewhere. -/
theorem centered_gram (h2 : (2:K) ≠ 0) (s t : K) :
    ∑ z : K, (roots (z+s)-1)*(roots (z+t)-1) =
      (if s=t then (Fintype.card K:ℝ) else 0)-1 := by
  have expand (x y : ℝ) : (x-1)*(y-1) = x*y-x-y+1 := by ring
  simp only [expand,sum_add_distrib,sum_sub_distrib,root_gram h2,shift_total,
    sum_const,card_univ,nsmul_eq_mul,mul_one]
  ring

private theorem square_weight (g : K → ℝ) :
    ∑ x : K, g (x^2) = ∑ z : K, roots z * g z := by
  simp only [roots,sum_mul,ite_mul,one_mul,zero_mul]
  rw [sum_comm]
  simp

private theorem roots_le_two (z : K) : roots z ≤ 2 := by
  let S := univ.filter fun x : K => x^2=z
  have count : roots z = S.card := by simp [roots,S,Finset.sum_boole]
  rw [count]
  rcases S.eq_empty_or_nonempty with he | ⟨w,hw⟩
  · simp [he]
  · have hwz := (mem_filter.mp hw).2
    have sub : S ⊆ {w,-w} := by
      intro x hx
      simpa only [mem_insert,mem_singleton] using
        (sq_eq_sq_iff_eq_or_eq_neg.mp ((mem_filter.mp hx).2.trans hwz.symm))
    exact_mod_cast (card_le_card sub).trans Finset.card_le_two

/-- The full shift energy for any collection of distinct shifts. -/
theorem shifted_energy (h2 : (2:K) ≠ 0) (T : Finset K) (u : K) (hu : u ≠ 0) :
    ∑ z : K, (∑ t ∈ T, (roots (z+u*t)-1))^2 =
      (T.card:ℝ)*(Fintype.card K-T.card) := by
  have expand (z : K) : (∑ t ∈ T, (roots (z+u*t)-1))^2 =
      ∑ s ∈ T, ∑ t ∈ T, (roots (z+u*s)-1)*(roots (z+u*t)-1) := by
    rw [sq,sum_mul_sum]
  simp only [expand]
  rw [sum_comm]
  simp_rw [Finset.sum_comm (s:=univ) (t:=T),centered_gram h2,mul_right_inj' hu]
  calc
    _ = ∑ _s ∈ T, ((Fintype.card K:ℝ)-T.card) := by
      apply sum_congr rfl
      intro s hs
      simp [sum_sub_distrib,hs]
    _ = _ := by simp; ring

private theorem square_shift (h2 : (2:K) ≠ 0) {h : K} (hh : h ≠ 0) :
    ∑ x : K, (roots (x^2+h)-1) = -1 := by
  rw [sum_sub_distrib,square_weight (fun z : K => roots (z+h))]
  have g := root_gram h2 (0:K) h
  simp only [add_zero,if_neg (Ne.symm hh),add_zero] at g
  simp [g]

/-- Degree in the indicated row of the union of the fibers over T. -/
def rowDegree (a b c : K) (T : Finset K) (x : K) : ℝ :=
  (univ.filter fun y => Row.form a b c x y ∈ T).card

private theorem degree_eq (h2 : (2:K) ≠ 0) (a b c d : K) (hc : c ≠ 0)
    (disc : d^2=b^2-4*a*c) (T : Finset K) (x : K) :
    rowDegree a b c T x - T.card =
      ∑ t ∈ T, (roots ((d*x)^2+(4*c)*t)-1) := by
  have hu : 2*c ≠ 0 := mul_ne_zero h2 hc
  have four : (4:K) ≠ 0 := by rw [show (4:K)=2*2 by ring]; exact mul_ne_zero h2 h2
  let E := (Equiv.mulLeft₀ (2*c) hu).trans (Equiv.addRight (b*x))
  have fiber (t : K) : ((univ.filter (fun y => Row.form a b c x y=t)).card:ℝ) =
      roots ((d*x)^2+(4*c)*t) := by
    have cond (y : K) : ((E y)^2=(d*x)^2+4*c*t) ↔ Row.form a b c x y=t := by
      change (2*c*y+b*x)^2=_ ↔ _
      have eqn : (2*c*y+b*x)^2 - ((d*x)^2+4*c*t) = 4*c*(Row.form a b c x y-t) := by
        rw [mul_pow d x,disc]; unfold Row.form; ring
      rw [←sub_eq_zero,eqn, mul_eq_zero, or_iff_right (mul_ne_zero four hc),sub_eq_zero]
    have mv := Equiv.sum_comp E (fun z => if z^2=(d*x)^2+(4*c)*t then (1:ℝ) else 0)
    simpa only [cond,roots,Finset.sum_boole] using mv
  have total := sum_card_fiberwise_eq_card_filter univ T (Row.form a b c x)
  rw [rowDegree,←total,Nat.cast_sum]
  simp only [fiber,sum_sub_distrib,sum_const, nsmul_eq_mul,mul_one]

/-- Arithmetic moments of the actual row degrees. -/
private theorem row_moments (h2 : (2:K) ≠ 0) (a b c d : K) (hc : c ≠ 0) (hd : d ≠ 0)
    (disc : d^2=b^2-4*a*c) (T : Finset K) (hT : 0∉T) :
    (∑ x : K, (rowDegree a b c T x - T.card)) = -(T.card:ℝ) ∧
    (∑ x : K, (rowDegree a b c T x - T.card)^2) ≤ 2*T.card*(Fintype.card K-T.card) := by
  let u := 4*c
  have hu : u ≠ 0 := by
    dsimp [u]
    rw [show (4:K)=2*2 by ring]
    exact mul_ne_zero (mul_ne_zero h2 h2) hc
  let g (z : K) := ∑ t ∈ T, (roots (z+u*t)-1)
  have signed : ∑ x : K, g (x^2) = -(T.card:ℝ) := by
    dsimp [g]; rw [sum_comm]
    calc
      _ = ∑ _t ∈ T, (-1:ℝ) := by
        apply sum_congr rfl; intro t ht
        exact square_shift h2 (mul_ne_zero hu (fun h => hT (h ▸ ht)))
      _ = _ := by simp
  simp_rw [degree_eq h2 a b c d hc disc T]
  refine ⟨(Equiv.sum_comp (Equiv.mulLeft₀ d hd) (fun x => g (x^2))).trans signed,?_⟩
  change ∑ x : K, (g ((d*x)^2))^2 ≤ _
  rw [show (∑ x : K, (g ((d*x)^2))^2) = ∑ x : K, (g (x^2))^2 from
    Equiv.sum_comp (Equiv.mulLeft₀ d hd) (fun x => (g (x^2))^2),square_weight (fun z => (g z)^2)]
  calc
    _ ≤ ∑ z : K, 2*(g z)^2 :=
      sum_le_sum fun z _ => mul_le_mul_of_nonneg_right (roots_le_two z) (sq_nonneg _)
    _ = _ := by rw [←mul_sum,show (∑ z : K, (g z)^2) = _ from shifted_energy h2 T u hu]; ring

/-- Paper Lemma 3, both signed sums and both squared-deviation bounds. The two
degrees count the original labeled rows and columns of F⁻¹(T) separately. -/
theorem separate_degree_moments (h2 : (2:K) ≠ 0) (a b c d : K)
    (ha : a ≠ 0) (hc : c ≠ 0) (hd : d ≠ 0) (disc : d^2=b^2-4*a*c)
    (T : Finset K) (hT : 0∉T) :
    let row (x : K) := ((univ.filter fun y => Row.form a b c x y ∈ T).card:ℝ)
    let col (y : K) := ((univ.filter fun x => Row.form a b c x y ∈ T).card:ℝ)
    let m : ℝ := T.card
    let q : ℝ := Fintype.card K
    (∑ x, (row x-m)) = -m ∧ (∑ y, (col y-m)) = -m ∧
      (∑ x, (row x-m)^2) ≤ 2*m*(q-m) ∧ (∑ y, (col y-m)^2) ≤ 2*m*(q-m) := by
  have rows := row_moments h2 a b c d hc hd disc T hT
  have cols := row_moments h2 c b a d ha hd (disc.trans (by ring)) T hT
  have swap (y x : K) : Row.form c b a y x = Row.form a b c x y := by unfold Row.form; ring
  simp only [rowDegree,swap] at cols
  exact ⟨rows.1,cols.1,rows.2,cols.2⟩

end SplitRigidity.FieldMoments
