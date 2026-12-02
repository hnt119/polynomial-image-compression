import SplitRigidity.UROPRichCubic
import SplitRigidity.UROPLattice
import SplitRigidity.PrimeCRT
import SplitRigidity.Counting

/-! The transfer test for the minus-sign cubic, report §4.4 and Appendix C.5. -/
open Finset NumberField NumberField.InfinitePlace
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.CubicTransfer

def cleared {R : Type*} [CommRing R] (q : ℕ) (a b : R) := (a-b)^3-3*(q:R)^2*(a+b)

private theorem cube_injective (p : ℕ) (prime : Nat.Prime p) (res : p%12=5) :
    Function.Injective (fun x : ZMod p => x^3) := by
  letI : Fact (Nat.Prime p) := ⟨prime⟩
  have cp : (Nat.card (ZMod p)ˣ).Coprime 3 := by
    rw [Nat.card_eq_fintype_card,ZMod.card_units]
    apply Nat.Coprime.symm
    apply Nat.prime_three.coprime_iff_not_dvd.mpr
    omega
  intro x y eq
  by_cases hx : x=0
  · rw [hx] at eq ⊢
    by_contra nz
    exact pow_ne_zero 3 (Ne.symm nz) (by simpa using eq.symm)
  by_cases hy : y=0
  · rw [hy] at eq ⊢
    exact (pow_ne_zero 3 hx (by simpa using eq)).elim
  let u := Units.mk0 x hx
  let v := Units.mk0 y hy
  have h : u^3=v^3 := Units.ext eq
  exact congrArg Units.val ((powCoprime cp).injective h)

private theorem same_diff_pair {R : Type*} [CommRing R] [IsDomain R] [CharZero R]
    {q : ℕ} (hq : 0<q) (p z : R×R) (d : p.1-p.2=z.1-z.2)
    (hit : cleared q p.1 p.2=cleared q z.1 z.2) : p=z := by
  unfold cleared at hit
  rw [d] at hit
  have v := mul_left_cancel₀ (mul_ne_zero (by norm_num : (3:R)≠0) (pow_ne_zero 2 (Nat.cast_ne_zero.mpr hq.ne'))) (sub_right_inj.mp hit)
  apply Prod.ext
  · apply (mul_left_cancel₀ (by norm_num : (2:R)≠0)); linear_combination d+v
  · apply (mul_left_cancel₀ (by norm_num : (2:R)≠0)); linear_combination v-d

/-- On the split-prime witness box, equality of cubic outputs implies equality
of both inputs when every prime is 5 modulo 12. -/
theorem box_injective (K : Type*) [Field K] [NumberField K] [IsTotallyReal K]
    (P : Finset ℕ) (prime : ∀ p∈P,Nat.Prime p) (split : ∀ p∈P,SplitsCompletelyAt K p)
    (res : ∀ p∈P,p%12=5) :
    let q := ∏ p∈P,p
    let B := inputBox K ((q:ℝ)/8)
    Set.InjOn (fun p : (𝓞 K)×(𝓞 K) => cleared q p.1 p.2) (↑(B×ˢB) : Set _) := by
  classical
  dsimp only
  let q := ∏ p∈P,p
  let B := inputBox K ((q:ℝ)/8)
  have hq : 0<q := prod_pos fun p hp => (prime p hp).pos
  let J := Ideal.span ({(q:𝓞 K)} : Set (𝓞 K))
  let proj := Ideal.Quotient.mk J
  obtain ⟨e⟩ := splitPrimesCRT K P prime split
  have proj_q : proj (q:𝓞 K)=0 := Ideal.Quotient.eq_zero_iff_mem.mpr (Ideal.subset_span (Set.mem_singleton _))
  intro x hx y hy hit
  change cleared q x.1 x.2=cleared q y.1 y.2 at hit
  apply same_diff_pair hq x y _ hit
  have md := congrArg proj hit
  have cubes : (proj (x.1-x.2))^3=(proj (y.1-y.2))^3 := by
    have send (a b : 𝓞 K) : proj (cleared q a b)=(proj (a-b))^3 := by
      have vanish : proj (3*(q:𝓞 K)^2*(a+b))=0 := by
        rw [map_mul,map_mul,map_pow,proj_q];ring
      change proj (a-b)^3-proj (3*(q:𝓞 K)^2*(a+b))=(proj (a-b))^3
      rw [vanish,sub_zero]
    simpa only [send] using md
  have mod : proj (x.1-x.2)=proj (y.1-y.2) := by
    apply e.injective
    funext i j
    apply cube_injective i (prime i i.property) (res i i.property)
    have test := congrArg (fun v => e v i j) cubes
    have power (z : 𝓞 K ⧸ J) : (e (z^3)) i j=(e z i j)^3 := congrFun (congrFun (map_pow e z 3) i) j
    simpa only [power] using test
  have div : (q:𝓞 K)∣(x.1-x.2)-(y.1-y.2) := Ideal.mem_span_singleton.mp (Ideal.Quotient.eq.mp mod)
  by_contra ne
  obtain ⟨w,big⟩ := integer_separation q _ _ ne div
  let σ := embedding_of_isReal (IsTotallyReal.isReal w)
  have small (z : 𝓞 K) (hz : z∈B) : |σ (z:K)|≤(q:ℝ)/8 := by
    rw [←Real.norm_eq_abs,norm_embedding_of_isReal];exact (mem_inputBox.mp hz) w
  obtain ⟨x1,x2⟩ := mem_product.mp hx
  obtain ⟨y1,y2⟩ := mem_product.mp hy
  change (q:ℝ)≤|σ _-σ _| at big
  simp only [map_sub] at big
  have first := abs_sub (σ (x.1:K)) (σ (x.2:K))
  have second := abs_sub (σ (y.1:K)) (σ (y.2:K))
  have last := abs_sub (σ (x.1:K)-σ (x.2:K)) (σ (y.1:K)-σ (y.2:K))
  have qr : 0<(q:ℝ) := by exact_mod_cast hq
  linarith only [big,small _ x1,small _ x2,small _ y1,small _ y2,first,second,last,qr]

/-- Cauchy–Schwarz in terms of the number of ordered collisions. -/
private theorem image_collision {X Y : Type*} [DecidableEq Y] (A : Finset X) (f : X→Y) :
    A.card^2≤(A.image f).card*((A×ˢA).filter (fun w => f w.1=f w.2)).card := by
  classical
  let C := (A×ˢA).filter (fun w => f w.1=f w.2)
  have maps : Set.MapsTo (fun w : X×X => f w.1) C (A.image f) :=
    fun w hw => mem_image_of_mem f (mem_product.mp (mem_filter.mp hw).1).1
  have layer (t : Y) : C.filter (fun w => f w.1=t)=
      (A.filter (fun x => f x=t))×ˢ(A.filter (fun x => f x=t)) := by
    ext w
    simp only [C,mem_filter,mem_product]
    aesop
  change _≤_*C.card
  rw [card_eq_sum_card_fiberwise maps]
  simp_rw [layer,card_product,←sq]
  exact fiber_energy A f

/-- Once the two distinct differences in a collision are fixed, only one
original input entry remains to be chosen. The diagonal contributes n². -/
theorem collision_reduction {R : Type*} [CommRing R] [IsDomain R] [CharZero R]
    [DecidableEq R] (q : ℕ) (hq : 0<q) (B : Finset R) (D : Finset (R×R))
    (covers : ∀ p∈B×ˢB, ∀ w∈B×ˢB, cleared q p.1 p.2=cleared q w.1 w.2 →
      p.1-p.2≠w.1-w.2 → (p.1-p.2,w.1-w.2)∈D) :
    B.card^4≤((B×ˢB).image (fun z => cleared q z.1 z.2)).card*(B.card^2+B.card*D.card) := by
  classical
  let P := B×ˢB
  let f := fun p : R×R => cleared q p.1 p.2
  let d := fun p : R×R => p.1-p.2
  let C := (P×ˢP).filter (fun w => f w.1=f w.2)
  let tag := fun w : (R×R)×(R×R) => if w.1=w.2 then Sum.inl w.1 else Sum.inr (w.1.1,d w.1,d w.2)
  have count : C.card ≤ (P.disjSum (B×ˢD)).card := by
    apply card_le_card_of_injOn tag
    · intro w hw
      obtain ⟨pw,eq⟩ := mem_filter.mp hw
      obtain ⟨x1,x2⟩ := mem_product.mp pw
      by_cases h : w.1=w.2
      · simpa [tag,h] using x1
      · have ne : d w.1≠d w.2 := fun e => h (same_diff_pair hq _ _ e eq)
        have inD := covers _ x1 _ x2 eq ne
        simpa [tag,h,d] using And.intro (mem_product.mp x1).1 inD
    · intro x hx y hy h
      have xx := (mem_filter.mp hx).2
      have yy := (mem_filter.mp hy).2
      by_cases dx : x.1=x.2 <;> by_cases dy : y.1=y.2 <;> simp only [tag,dx,dy,if_true,if_false,Sum.inl.injEq,Sum.inr.injEq,reduceCtorEq] at h
      · exact Prod.ext (dx.trans (h.trans dy.symm)) h
      · have p : x.1=y.1 := by
          have fst : x.1.1=y.1.1 := congrArg (fun z : R×R×R => z.1) h
          apply Prod.ext fst
          have e := congrArg (fun z : R×R×R => z.2.1) h
          change x.1.1-x.1.2=y.1.1-y.1.2 at e
          rw [fst] at e
          exact sub_right_inj.mp e
        apply Prod.ext p (same_diff_pair hq _ _ (congrArg (fun z : R×R×R => z.2.2) h) _)
        exact xx.symm.trans ((congrArg f p).trans yy)
  have bound := (image_collision P f).trans (Nat.mul_le_mul_left _ count)
  simpa [P,f,card_product,pow_two,show B.card^4=(B.card*B.card)*(B.card*B.card) by ring] using bound

/-- The full image of the scaled real inputs and the cleared output set have equal cardinality. -/
theorem scale_image {R : Type*} [CommRing R] [DecidableEq R] (ι : R→+*ℝ)
    (hi : Function.Injective ι) (q : ℕ) (hq : 0<q) (B : Finset R) :
    let A := B.image (fun x => ι x/(q:ℝ))
    A.card=B.card ∧ (image₂ RichCubic.cubic A A).card=(image₂ (cleared q) B B).card := by
  dsimp only
  have pos : (q:ℝ)≠0 := by exact_mod_cast hq.ne'
  have inject (z : ℝ) (hz : z≠0) : Function.Injective (fun x => ι x/z) := fun _ _ e => hi ((div_left_inj' hz).mp e)
  have scale (x y : R) : ι (cleared q x y)/(q:ℝ)^3=RichCubic.cubic (ι x/(q:ℝ)) (ι y/(q:ℝ)) := by
    simp only [cleared,RichCubic.cubic,map_sub,map_pow,map_mul,map_add,map_ofNat,map_natCast]
    field_simp
  have images := (image_image₂_distrib (s:=B) (t:=B) (f:=cleared q) (g:=fun t => ι t/(q:ℝ)^3)
    (f':=RichCubic.cubic) (g₁:=fun x => ι x/(q:ℝ)) (g₂:=fun x => ι x/(q:ℝ)) scale).symm
  exact ⟨card_image_of_injective _ (inject _ pos),images ▸ card_image_of_injective _ (inject _ (pow_ne_zero 3 pos))⟩

/-- Exact ordered-pair image on the report's actual real witness in the 5 mod 12 case. -/
theorem transfer_five (K : Type*) [Field K] [NumberField K] [IsTotallyReal K] (ι : K→+*ℝ)
    (P : Finset ℕ) (prime : ∀ p∈P,Nat.Prime p) (split : ∀ p∈P,SplitsCompletelyAt K p)
    (res : ∀ p∈P,p%12=5) :
    let q := ∏ p∈P,p
    let B := inputBox K ((q:ℝ)/8)
    let A := B.image (fun z : 𝓞 K => ι (z:K)/(q:ℝ))
    (image₂ RichCubic.cubic A A).card = A.card^2 := by
  dsimp only
  let q := ∏ p∈P,p
  let B := inputBox K ((q:ℝ)/8)
  let emb := ι.comp (algebraMap (𝓞 K) K)
  have hi : Function.Injective emb := ι.injective.comp Subtype.val_injective
  obtain ⟨sz,im⟩ := scale_image emb hi q (prod_pos fun p hp => (prime p hp).pos) B
  rw [show (B.image fun z : 𝓞 K => ι (z:K)/(q:ℝ))=B.image (fun z=>emb z/(q:ℝ)) from rfl,sz,im]
  change ((B×ˢB).image (fun p => cleared q p.1 p.2)).card=B.card^2
  rw [card_image_of_injOn (box_injective K P prime split res),card_product,pow_two]

/-- Off-diagonal cubic-congruent differences in the larger box, including nonunits. -/
def differencePairs (K : Type*) [Field K] [NumberField K] (q : ℕ) : Finset ((𝓞 K)×(𝓞 K)) :=
  let D := inputBox K ((q:ℝ)/4)
  (D×ˢD).filter (fun p => p.1≠p.2 ∧ (q:𝓞 K)^2∣p.1^3-p.2^3)

/-- The true ordered-pair energy comparison in both congruence regimes, with
all cube-congruent differences from the arithmetic estimate retained. -/
theorem complementary_energy (K : Type*) [Field K] [NumberField K] [IsTotallyReal K]
    (ι : K→+*ℝ) (q : ℕ) (hq : 0<q) :
    let B := inputBox K ((q:ℝ)/8)
    let A := B.image (fun z : 𝓞 K => ι (z:K)/(q:ℝ))
    A.card^4≤(image₂ RichCubic.cubic A A).card*(A.card^2+A.card*(differencePairs K q).card) := by
  let B := inputBox K ((q:ℝ)/8)
  let emb := ι.comp (algebraMap (𝓞 K) K)
  obtain ⟨sz,im⟩ := scale_image emb (ι.injective.comp Subtype.val_injective) q hq B
  dsimp only
  rw [show (B.image fun z : 𝓞 K => ι (z:K)/(q:ℝ))=B.image (fun z=>emb z/(q:ℝ)) from rfl,sz,im]
  apply collision_reduction q hq B (differencePairs K q)
  intro p hp w hw hit ne
  apply mem_filter.mpr
  have diff (z : 𝓞 K×𝓞 K) (hz : z∈B×ˢB) : z.1-z.2∈inputBox K ((q:ℝ)/4) := by
    rw [mem_inputBox]
    intro place
    let f := embedding_of_isReal (IsTotallyReal.isReal place)
    have box (a : 𝓞 K) (hh : a∈B) : |f (a:K)|≤(q:ℝ)/8 := by
      rw [←Real.norm_eq_abs,norm_embedding_of_isReal];exact (mem_inputBox.mp hh) _
    rw [←norm_embedding_of_isReal (IsTotallyReal.isReal place),Real.norm_eq_abs]
    change |f ((z.1:K)-(z.2:K))|≤_
    rw [map_sub]
    linarith only [abs_sub (f (z.1:K)) (f (z.2:K)),box _ (mem_product.mp hz).1,box _ (mem_product.mp hz).2]
  refine ⟨mem_product.mpr ⟨diff p hp,diff w hw⟩,ne,3*((p.1+p.2)-(w.1+w.2)),?_⟩
  dsimp [cleared] at hit
  linear_combination hit

/-- The energy estimate yields the relative-error image bound as soon as the
explicit arithmetic bound D.1 and the input box count are supplied. -/
theorem complementary_from_counts {N M D : ℕ} (pn : 0<N) (d : ℕ) (L W : ℝ)
    (pl : 0<L) (pw : 0≤W) (pop : L^d≤N) (bound : (D:ℝ)≤W^d)
    (energy : N^4≤M*(N^2+N*D)) :
    (N:ℝ)^2/(1+(W/L)^d)≤M := by
  have nn : 0<(N:ℝ) := by exact_mod_cast pn
  have prod : W^d=(W/L)^d*L^d := by rw [div_pow,div_mul_cancel₀ _ (pow_ne_zero _ pl.ne')]
  have count := bound.trans (prod ▸ mul_le_mul_of_nonneg_left pop (pow_nonneg (div_nonneg pw pl.le) d))
  have positive : 0<1+(W/L)^d := by positivity
  apply (div_le_iff₀ positive).mpr
  apply le_of_mul_le_mul_left _ (sq_pos_of_pos nn)
  have re : (N:ℝ)^4≤(M:ℝ)*((N:ℝ)^2+N*D) := by exact_mod_cast energy
  nlinarith only [re,mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left count nn.le) (Nat.cast_nonneg M)]

end SplitRigidity.UROP.CubicTransfer
