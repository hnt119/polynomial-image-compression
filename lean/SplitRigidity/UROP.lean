import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.NAry
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Real.Basic
import Mathlib.NumberTheory.NumberField.InfinitePlace.TotallyRealComplex
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

/-! Arithmetic steps in the UROP report, Theorem 1 (inventory U04). -/
open scoped BigOperators
open Finset

namespace SplitRigidity.UROP

/-- The report's auxiliary integral polynomial. The fixed polynomial is the case R = 1. -/
def auxiliary {A : Type*} [CommRing A] (a b c e : ℤ) (R x y : A) : A :=
  (a*x + b*y)^2 + R*(c*x + e*y)

/-- Common scaling preserves the input and full image cardinalities, including for
the empty input. The map iota may be the chosen real embedding restricted to
the ring of integers. Report, equations quadratic-scaling and quadratic-full-image. -/
theorem same_set_scaling {A : Type*} [CommRing A] [DecidableEq A]
    (iota : A →+* ℝ) (hi : Function.Injective iota)
    (a b c e : ℤ) (R : A) (hR : iota R ≠ 0) (B : Finset A) :
    let A' := B.image (fun x => iota x / iota R)
    let outputs := image₂ (auxiliary a b c e R) B B
    A'.card = B.card ∧
      image₂ (auxiliary a b c e (1 : ℝ)) A' A' =
        outputs.image (fun t => iota t / (iota R)^2) ∧
      (image₂ (auxiliary a b c e (1 : ℝ)) A' A').card = outputs.card := by
  classical
  dsimp only
  have div_inj (z : ℝ) (hz : z ≠ 0) : Function.Injective (fun x => iota x / z) :=
    fun _ _ h => hi ((div_left_inj' hz).mp h)
  have scale (x y : A) : iota (auxiliary a b c e R x y) / (iota R)^2 =
      auxiliary a b c e (1 : ℝ) (iota x / iota R) (iota y / iota R) := by
    simp only [auxiliary, map_add, map_mul, map_pow, map_intCast, one_mul]
    field_simp
  have images := (image_image₂_distrib (s := B) (t := B) (f := auxiliary a b c e R)
    (g := fun t => iota t / (iota R)^2) (f' := auxiliary a b c e (1:ℝ))
    (g₁ := fun x => iota x / iota R) (g₂ := fun y => iota y / iota R) scale).symm
  exact ⟨card_image_of_injective _ (div_inj _ hR), images,
    images ▸ card_image_of_injective _ (div_inj _ (pow_ne_zero 2 hR))⟩

noncomputable def squares (K : Type*) [Field K] [Fintype K] : Finset K := by
  classical
  exact univ.image fun z : K => z^2

/-- In odd characteristic, zero has one square root and each other attained
square has two. Report, section 3.4. -/
theorem card_squares (K : Type*) [Field K] [Fintype K] (h2 : (2:K) ≠ 0) :
    (squares K).card = (Fintype.card K + 1) / 2 := by
  classical
  let S := squares K
  let n (t : K) := (univ.filter fun x : K => x^2=t).card
  have hzero : (0:K) ∈ S := mem_image.mpr ⟨0,mem_univ _,by simp⟩
  have nzero : n 0 = 1 := by
    have sing : (univ.filter fun x : K => x^2=0) = {0} := by ext; simp
    change (univ.filter fun x : K => x^2=0).card = 1
    rw [sing,card_singleton]
  have pair {t : K} (ht : t ∈ S.erase 0) : n t = 2 := by
    obtain ⟨ht0,htS⟩ := mem_erase.mp ht
    obtain ⟨w,_,rfl⟩ := mem_image.mp htS
    have hw : w ≠ -w := by
      intro h
      have hz : (2:K)*w=0 := by rw [two_mul]; exact eq_neg_iff_add_eq_zero.mp h
      exact ht0 (by simp [(mul_eq_zero.mp hz).resolve_left h2])
    have fib : (univ.filter fun x : K => x^2=w^2) = {w,-w} := by
      ext x
      simp [sq_eq_sq_iff_eq_or_eq_neg]
    simp [n, fib, hw]
  have total : Fintype.card K = ∑ t ∈ S, n t := by
    simpa [n,S,squares] using card_eq_sum_card_image (fun x : K => x^2) univ
  rw [← sum_erase_add _ _ hzero,nzero] at total
  have nonzero : (∑ t ∈ S.erase 0, n t) = (S.erase 0).card*2 := by
    calc
      _ = ∑ _t ∈ S.erase 0, 2 := sum_congr rfl fun _ h => pair h
      _ = _ := by simp
  rw [nonzero,card_erase_of_mem hzero] at total
  have pos := card_pos.mpr ⟨0,hzero⟩
  change S.card = _
  omega

/-- The full auxiliary image occupies at most the report's product of square
counts, for any finite input box B. A Chinese remainder presentation of the
residue ring supplies red; only the indicated characteristics are used here.
The bound also covers primes dividing both leading coefficients. -/
theorem residue_class_budget {A : Type*} [CommRing A] [DecidableEq A]
    {ι : Type*} [Fintype ι] (K : ι → Type*) [∀ i, Field (K i)] [∀ i, Fintype (K i)]
    [∀ i, DecidableEq (K i)] (h2 : ∀ i, (2 : K i) ≠ 0)
    (d : ℕ) (red : A →+* (∀ i, Fin d → K i))
    (a b c e : ℤ) (R : A) (vanish : red R = 0) (B : Finset A) :
    ((image₂ (auxiliary a b c e R) B B).image red).card ≤
      ∏ i, ((Fintype.card (K i)+1)/2)^d := by
  classical
  let S := (image₂ (auxiliary a b c e R) B B).image red
  have isSq (t : S) (i : ι) (j : Fin d) : t.1 i j ∈ squares (K i) := by
    obtain ⟨v,hv,ht⟩ := mem_image.mp t.2
    obtain ⟨x,_,y,_,rfl⟩ := mem_image₂.mp hv
    rw [← ht]
    simp only [squares,mem_image,mem_univ,true_and]
    refine ⟨red (a*x+b*y) i j, ?_⟩
    simp only [auxiliary,map_add,map_mul,map_pow,vanish,zero_mul,add_zero]
    rfl
  let lift (t : S) (i : ι) (j : Fin d) : squares (K i) := ⟨t.1 i j,isSq t i j⟩
  have inj : Function.Injective lift := by
    intro x y h
    apply Subtype.ext
    funext i j
    exact congrArg Subtype.val (congrFun (congrFun h i) j)
  have size := Fintype.card_le_of_injective lift inj
  rw [Fintype.card_coe] at size
  change S.card ≤ _
  simpa only [Fintype.card_pi,Fintype.card_coe,card_squares _ (h2 _),Finset.prod_const,
    Finset.card_univ,Fintype.card_fin] using size

/-- Points R apart in the maximum norm occupy different cells of a grid of
side R. This gives the report's packing bound including endpoints and H = 0. -/
theorem box_packing {X ι : Type*} [Fintype ι] (S : Finset X) (v : X → ι → ℝ)
    (H R : ℝ) (hH : 0 ≤ H) (hR : 0 < R)
    (box : ∀ x ∈ S, ∀ i, |v x i| ≤ H)
    (sep : ∀ x ∈ S, ∀ y ∈ S, x ≠ y → ∃ i, R ≤ |v x i-v y i|) :
    (S.card : ℝ) ≤ (2*H/R+1)^Fintype.card ι := by
  classical
  let u (x : X) (i : ι) := (v x i+H)/R
  have bounds (x : S) (i : ι) : 0 ≤ u x i ∧ u x i ≤ 2*H/R := by
    obtain ⟨lo,hi⟩ := abs_le.mp (box x x.2 i)
    exact ⟨div_nonneg (by linarith) hR.le, (div_le_div_iff_of_pos_right hR).mpr (by linarith)⟩
  let cell (x : S) (i : ι) : Fin (⌊2*H/R⌋₊+1) :=
    ⟨⌊u x i⌋₊, Nat.lt_succ_of_le (Nat.floor_mono (bounds x i).2)⟩
  have inj : Function.Injective cell := by
    intro x y h
    by_contra hne
    obtain ⟨i,far⟩ := sep x x.2 y y.2 (fun e => hne (Subtype.ext e))
    have eqfl : ⌊u x i⌋₊ = ⌊u y i⌋₊ := congrArg Fin.val (congrFun h i)
    have hx := Nat.floor_le (bounds x i).1
    have hy := Nat.floor_le (bounds y i).1
    have hx' := Nat.lt_floor_add_one (u x i)
    have hy' := Nat.lt_floor_add_one (u y i)
    rw [eqfl] at hx hx'
    have hxy : u x i-u y i < 1 := by linarith
    have hyx : u y i-u x i < 1 := by linarith
    simp only [u,←sub_div,div_lt_iff₀ hR,one_mul] at hxy hyx
    exact (not_lt_of_ge far) (abs_lt.mpr ⟨by linarith,by linarith⟩)
  have cap := Fintype.card_le_of_injective cell inj
  simp only [Fintype.card_coe,Fintype.card_fun,Fintype.card_fin] at cap
  calc
    _ ≤ ((⌊2*H/R⌋₊:ℝ)+1)^Fintype.card ι := by exact_mod_cast cap
    _ ≤ _ := by
      apply pow_le_pow_left₀ (by positivity)
      linarith only [Nat.floor_le (show 0 ≤ 2*H/R by positivity)]

open NumberField NumberField.InfinitePlace

/-- Embedding vectors of distinct algebraic integers in one residue class
modulo R are at least R apart in a real coordinate. -/
theorem integer_separation {K : Type*} [Field K] [NumberField K] [IsTotallyReal K]
    (R : ℕ) (x y : 𝓞 K) (hne : x ≠ y) (hcong : (R : 𝓞 K) ∣ x-y) :
    ∃ w : InfinitePlace K, (R : ℝ) ≤
      |embedding_of_isReal (IsTotallyReal.isReal w) (x:K) -
       embedding_of_isReal (IsTotallyReal.isReal w) (y:K)| := by
  classical
  obtain ⟨z,hz⟩ := hcong
  have hn : z ≠ 0 := by rintro rfl; exact hne (sub_eq_zero.mp (by simpa using hz))
  obtain ⟨w,hw⟩ : ∃ w : InfinitePlace K, 1 ≤ w (z:K) := by
    by_contra! h
    let w : InfinitePlace K := Classical.choice inferInstance
    exact (not_lt_of_ge (one_le_of_lt_one (w:=w) hn (fun v _ => h v))) (h w)
  refine ⟨w,?_⟩
  let σ := embedding_of_isReal (IsTotallyReal.isReal w)
  have hz' : (x:K)-(y:K) = (R:K)*(z:K) := congrArg (fun a : 𝓞 K => (a:K)) hz
  change (R:ℝ) ≤ |σ (x:K)-σ (y:K)|
  rw [←map_sub,hz',map_mul,map_natCast,abs_mul,abs_of_nonneg (Nat.cast_nonneg R)]
  have hnorm : 1 ≤ |σ (z:K)| := by
    rw [←Real.norm_eq_abs,norm_embedding_of_isReal]
    exact hw
  exact le_mul_of_one_le_right (Nat.cast_nonneg R) hnorm

/-- The exact same-class packing bound used in report section 3.4. Taking
R = 1 gives the upper bound for the input count in section 3.3. -/
theorem integer_class_packing {K : Type*} [Field K] [NumberField K] [IsTotallyReal K]
    (S : Finset (𝓞 K)) (H : ℝ) (R : ℕ) (hH : 0 ≤ H) (hR : 0 < R)
    (box : ∀ x ∈ S, ∀ w : InfinitePlace K, w (x:K) ≤ H)
    (oneClass : ∀ x ∈ S, ∀ y ∈ S, (R : 𝓞 K) ∣ x-y) :
    (S.card : ℝ) ≤ (2*H/(R:ℝ)+1)^(Module.finrank ℚ K) := by
  have card : Fintype.card (InfinitePlace K) = Module.finrank ℚ K := by
    rw [card_eq_nrRealPlaces_add_nrComplexPlaces,IsTotallyReal.nrComplexPlaces_eq_zero,
      add_zero,IsTotallyReal.finrank]
  rw [←card]
  apply box_packing S
    (fun x w => embedding_of_isReal (IsTotallyReal.isReal w) (x:K)) H R hH
    (by exact_mod_cast hR)
  · intro x hx w
    rw [←Real.norm_eq_abs,norm_embedding_of_isReal]
    exact box x hx w
  · exact fun x hx y hy hn => integer_separation R x y hn (oneClass x hx y hy)

/-- Coefficient bound for the auxiliary output at a real place. -/
theorem auxiliary_box (a b c e : ℤ) {R X x y : ℝ} (hR : |R| ≤ X)
    (hx : |x|≤X) (hy : |y|≤X) :
    |auxiliary a b c e R x y| ≤
      ((|(a:ℝ)|+|(b:ℝ)|)^2+|(c:ℝ)|+|(e:ℝ)|)*X^2 := by
  have lin (p q : ℝ) : |p*x+q*y| ≤ (|p|+|q|)*X := by
    calc
      _ ≤ |p*x|+|q*y| := abs_add_le ..
      _ ≤ _ := by
        rw [abs_mul,abs_mul,add_mul]
        exact add_le_add (mul_le_mul_of_nonneg_left hx (abs_nonneg _))
          (mul_le_mul_of_nonneg_left hy (abs_nonneg _))
  unfold auxiliary
  calc
    _ ≤ |((a:ℝ)*x+b*y)^2|+|R*(c*x+e*y)| := abs_add_le ..
    _ ≤ ((|(a:ℝ)|+|(b:ℝ)|)*X)^2 + X*((|(c:ℝ)|+|(e:ℝ)|)*X) := by
      rw [abs_pow,abs_mul]
      exact add_le_add (pow_le_pow_left₀ (abs_nonneg _) (lin a b) _)
        (mul_le_mul hR (lin c e) (abs_nonneg _) ((abs_nonneg R).trans hR))
    _ = _ := by ring

/-- Report Theorem 1, the first inequality of quadratic-full-image. Given the
split residue presentation of a single totally real layer, this bounds the
entire actual image of the integral input box. -/
theorem layer_image_bound {K : Type*} [Field K] [NumberField K] [IsTotallyReal K]
    [DecidableEq (𝓞 K)] {ι : Type*} [Fintype ι] (k : ι → Type*)
    [∀ i, Field (k i)] [∀ i, Fintype (k i)] [∀ i, DecidableEq (k i)]
    (h2 : ∀ i, (2:k i) ≠ 0) (a b c e : ℤ) (R : ℕ) (hR : 0<R)
    (crt : (𝓞 K ⧸ Ideal.span {(R:𝓞 K)}) ≃+* (∀ i, Fin (Module.finrank ℚ K) → k i))
    (B : Finset (𝓞 K)) (X : ℝ) (hX : (R:ℝ)≤X)
    (box : ∀ x ∈ B, ∀ w : InfinitePlace K, w (x:K) ≤ X) :
    let d := Module.finrank ℚ K
    let H := ((|(a:ℝ)|+|(b:ℝ)|)^2+|(c:ℝ)|+|(e:ℝ)|)*X^2
    ((image₂ (auxiliary a b c e (R:𝓞 K)) B B).card : ℝ) ≤
      (∏ i, ((((Fintype.card (k i)+1)/2 : ℕ):ℝ))^d) * (2*H/(R:ℝ)+1)^d := by
  classical
  dsimp only
  let d := Module.finrank ℚ K
  let H := ((|(a:ℝ)|+|(b:ℝ)|)^2+|(c:ℝ)|+|(e:ℝ)|)*X^2
  let J := Ideal.span {(R:𝓞 K)}
  let red := crt.toRingHom.comp (Ideal.Quotient.mk J)
  let S := image₂ (auxiliary a b c e (R:𝓞 K)) B B
  let T := S.image red
  have vR : red (R:𝓞 K) = 0 := by
    change crt (Ideal.Quotient.mk J _) = 0
    rw [←map_zero crt]
    congr 1
    exact Ideal.Quotient.eq_zero_iff_mem.mpr (Ideal.subset_span (Set.mem_singleton _))
  have residue : T.card ≤ ∏ i, ((Fintype.card (k i)+1)/2)^d :=
    residue_class_budget k h2 d red a b c e _ vR B
  have outBox (t : 𝓞 K) (ht : t∈S) (w : InfinitePlace K) : w (t:K) ≤ H := by
    obtain ⟨x,hx,y,hy,rfl⟩ := mem_image₂.mp ht
    let σ := embedding_of_isReal (IsTotallyReal.isReal w)
    have hu (z : 𝓞 K) (hz : z∈B) : |σ (z:K)| ≤ X := by
      rw [←Real.norm_eq_abs,norm_embedding_of_isReal]
      exact box z hz w
    rw [←norm_embedding_of_isReal (IsTotallyReal.isReal w),Real.norm_eq_abs]
    convert auxiliary_box a b c e (R:=(R:ℝ)) (by simpa using hX) (hu x hx) (hu y hy) using 1
    simp [auxiliary,σ]
  let cap := (2*H/(R:ℝ)+1)^d
  have pack (t) : ((S.filter (fun z => red z=t)).card:ℝ) ≤ cap := by
    apply integer_class_packing _ H R (by dsimp [H]; positivity) hR
    · intro z hz
      exact outBox z (mem_filter.mp hz).1
    · intro x hx y hy
      apply Ideal.mem_span_singleton.mp
      apply Ideal.Quotient.eq.mp
      apply crt.injective
      exact (mem_filter.mp hx).2.trans (mem_filter.mp hy).2.symm
  have total : (S.card:ℝ) = ∑ t ∈ T, ((S.filter (fun z => red z=t)).card:ℝ) := by
    exact_mod_cast card_eq_sum_card_image red S
  calc
    (S.card:ℝ) ≤ ∑ _t ∈ T, cap := total.trans_le (sum_le_sum fun t _ => pack t)
    _ = T.card*cap := by simp
    _ ≤ _ := by
      apply mul_le_mul_of_nonneg_right _ (by dsimp [cap,H]; positivity)
      exact_mod_cast residue

end SplitRigidity.UROP
