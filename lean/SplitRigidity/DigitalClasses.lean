import SplitRigidity.DigitalDescent

/-! Heavy pairs in the fixed-prime digit descent, UROP §4.4.
Cover the pairs by a prime and a first digit. The largest such row yields
a single residue class containing the required number of digits. -/
open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.Digital

theorem digit_step (S : Finset ℕ) (non : S.Nonempty) (n : ℕ) (np : 0<n)
    (E : Finset ℕ) (digits : E⊆range n) (h : ℕ→ℕ→ℕ→ℕ)
    (divides : ∀ p∈S,∀ x∈E,∀ y∈E,p^(h p x y)∣n)
    (congruent : ∀ p∈S,∀ x∈E,∀ y∈E,x ≡ y [MOD p^(h p x y)])
    (L : ℕ) (rare : ∀ x∈E,∀ y∈E,(∏ p∈S,p^(h p x y))^2≤n →
      ((E×ˢE).filter (fun z => cleared n z.1 z.2=cleared n x y)).card≤L) :
    (E.card:ℝ)^2≤2*(L:ℝ)*(image n E).card ∨
      ∃ k,0<k ∧ k∣n ∧ (k:ℝ)≤(n:ℝ)^(1-1/(2*S.card:ℝ)) ∧
        ∃ E' : Finset ℕ,E'⊆range k ∧ (E.card:ℝ)≤(2*S.card:ℝ)*E'.card ∧
          (image k E').card≤(image n E).card := by
  let box := E×ˢE
  let f := fun z : ℕ×ℕ => cleared n z.1 z.2
  let light := box.filter fun z => (∏ p∈S,p^(h p z.1 z.2))^2≤n
  have sub : light⊆box := filter_subset _ _
  by_cases many : E.card^2≤2*light.card
  · left
    have bound := card_le_mul_card_image (f:=f) light L (by
      intro b hb
      obtain ⟨⟨x,y⟩,hz,rfl⟩ := mem_image.mp hb
      obtain ⟨hp,hsmall⟩ := mem_filter.mp hz
      have row := rare x (mem_product.mp hp).1 y (mem_product.mp hp).2 hsmall
      exact (card_le_card (filter_subset_filter _ sub)).trans row)
    have img : light.image f⊆image n E := by
      rintro z hz
      obtain ⟨⟨x,y⟩,hxy,rfl⟩ := mem_image.mp hz
      exact mem_image₂_of_mem (mem_product.mp (sub hxy)).1 (mem_product.mp (sub hxy)).2
    have b := bound.trans (Nat.mul_le_mul_left L (card_le_card img))
    have final : E.card^2 ≤ 2*L*(image n E).card := by simpa only [Nat.mul_assoc] using many.trans (Nat.mul_le_mul_left 2 b)
    exact_mod_cast final
  · right
    let heavy := box \ light
    have total : box.card=E.card^2 := by simp [box,pow_two]
    have count : E.card^2<2*heavy.card := by
      dsimp [heavy]
      rw [card_sdiff_of_subset sub,total]
      omega
    have Enon : E.Nonempty := card_pos.mp (Nat.pos_of_ne_zero (fun z => many (by simp [z])))
    let θ : ℝ := (n:ℝ)^(1/(2*S.card:ℝ))
    have sp := card_pos.mpr non
    have θsq : (θ^S.card)^2=(n:ℝ) := by
      rw [←pow_mul,←Real.rpow_natCast]
      dsimp [θ]
      rw [←Real.rpow_mul (Nat.cast_nonneg n)]
      have sp' : (S.card:ℝ)≠0 := by exact_mod_cast sp.ne'
      rw [show (1/(2*S.card:ℝ))*((S.card*2:ℕ):ℝ)=1 by push_cast;field_simp,Real.rpow_one]
    let M (p:ℕ) := if ex : ∃ j:ℕ,θ<(p:ℝ)^j then p^(Nat.find ex) else 1
    let good (p:ℕ) := M p∣n ∧ θ<(M p:ℝ)
    let classes (p x:ℕ) := E.filter (fun y => x ≡ y [MOD M p])
    let row (w:ℕ×ℕ) := if good w.1 then (classes w.1 w.2).image (Prod.mk w.2) else ∅
    have cover : heavy⊆(S×ˢE).biUnion row := by
      intro z hz
      obtain ⟨bz,no⟩ := mem_sdiff.mp hz
      have large : n<(∏ p∈S,p^(h p z.1 z.2))^2 := lt_of_not_ge (fun le => no (mem_filter.mpr ⟨bz,le⟩))
      have choose : ∃ p∈S,θ<(p:ℝ)^(h p z.1 z.2) := by
        by_contra! small
        have b := prod_le_prod (fun p (_ : p∈S) => pow_nonneg (Nat.cast_nonneg p) _) small
        rw [prod_const] at b
        have bb := pow_le_pow_left₀ (Finset.prod_nonneg (by intros;positivity)) b 2
        rw [θsq] at bb
        exact (not_lt_of_ge (by exact_mod_cast bb)) large
      obtain ⟨p,hp,big⟩ := choose
      have ex : ∃ j:ℕ,θ<(p:ℝ)^j := ⟨_,big⟩
      have dv : M p ∣ p^(h p z.1 z.2) := by
        dsimp only [M];rw [dif_pos ex]
        exact pow_dvd_pow p (Nat.find_min' ex big)
      have hpz := mem_product.mp bz
      have ok : good p := ⟨dv.trans (divides p hp _ hpz.1 _ hpz.2),by
        dsimp only [M];rw [dif_pos ex,Nat.cast_pow];exact Nat.find_spec ex⟩
      apply mem_biUnion.mpr
      refine ⟨(p,z.1),mem_product.mpr ⟨hp,hpz.1⟩,?_⟩
      simp only [row,if_pos ok]
      exact mem_image.mpr ⟨z.2,mem_filter.mpr ⟨hpz.2,Nat.ModEq.of_dvd dv (congruent p hp _ hpz.1 _ hpz.2)⟩,rfl⟩
    obtain ⟨⟨p,x⟩,hw,maximum⟩ := (S×ˢE).exists_max_image (fun w => (row w).card) (non.product Enon)
    have bound := (card_le_card cover).trans (card_biUnion_le_card_mul _ _ _ maximum)
    rw [card_product] at bound
    have ok : good p := by
      by_contra bad
      simp only [row,if_neg bad,card_empty,mul_zero] at bound
      omega
    let A := classes p x
    have bound' : E.card^2<2*(S.card*E.card*A.card) := by
      rw [show row (p,x)=A.image (Prod.mk x) by simp [row,ok,A],card_image_of_injective _ (fun _ _ e=>congrArg Prod.snd e)] at bound
      omega
    have keep : E.card≤2*S.card*A.card := by
      rw [pow_two] at bound'
      by_contra! bad
      have cmp := Nat.mul_le_mul_left E.card bad.le
      nlinarith only [bound',cmp]
    let m := M p
    have div : m∣n := ok.1
    have mp : 0<m := Nat.pos_of_dvd_of_pos div np
    let k := n/m
    have eq : m*k=n := Nat.mul_div_cancel' div
    have kp : 0<k := Nat.div_pos (Nat.le_of_dvd np div) mp
    have kdiv : k∣n := ⟨m,by rw [←eq,mul_comm]⟩
    let E' := A.image (fun y => y/m)
    have lift (y:ℕ) (hy:y∈A) : x%m+m*(y/m)=y := by
      have cong : x%m=y%m := (mem_filter.mp hy).2
      rw [cong];exact Nat.mod_add_div _ _
    have same : E'.card=A.card := by
      apply card_image_of_injOn
      intro y hy z hz eqn
      simpa only [lift y hy,lift z hz] using congrArg (fun a=>x%m+m*a) eqn
    have inside (v:ℕ) (hv:v∈E') : x%m+m*v∈E := by
      obtain ⟨y,hy,rfl⟩ := mem_image.mp hv
      rw [lift y hy];exact (mem_filter.mp hy).1
    refine ⟨k,kp,kdiv,?_,E',?_,?_,?_⟩
    · have θpos : 0<θ := Real.rpow_pos_of_pos (by exact_mod_cast np) _
      have kr : (m:ℝ)*k=n := by exact_mod_cast eq
      rw [Real.rpow_sub (by exact_mod_cast np),Real.rpow_one]
      apply (le_div_iff₀ θpos).mpr
      nlinarith only [kr,mul_le_mul_of_nonneg_right ok.2.le (Nat.cast_nonneg k)]
    · intro v hv
      apply mem_range.mpr
      have upper := mem_range.mp (digits (inside v hv))
      rw [←eq] at upper
      exact Nat.lt_of_mul_lt_mul_left (by omega : m*v<m*k)
    · rw [same];exact_mod_cast keep
    · have le := image_rescale_le m k (x%m) mp E' E inside
      rwa [eq] at le

/-- A full-fiber estimate for the clipped exponents supplies the only
local input to the global density theorem. The constant is explicit for
every descent depth with β^T < α. -/
theorem dense_of_fibers (S : Finset ℕ) (non : S.Nonempty) (L : ℕ) (Lp : 0<L)
    (cert : ∀ n,0<n → n.primeFactors⊆S → ∀ E : Finset ℕ,E⊆range n →
      ∃ h : ℕ→ℕ→ℕ→ℕ,
        (∀ p∈S,∀ x∈E,∀ y∈E,p^(h p x y)∣n) ∧
        (∀ p∈S,∀ x∈E,∀ y∈E,x ≡ y [MOD p^(h p x y)]) ∧
        (∀ x∈E,∀ y∈E,(∏ p∈S,p^(h p x y))^2≤n →
          ((E×ˢE).filter (fun z => cleared n z.1 z.2=cleared n x y)).card≤L))
    (α : ℝ) (T : ℕ) (gap : (1-1/(2*S.card:ℝ))^T<α) :
    ∃ N₀ : ℕ, ∀ N≥N₀,N.primeFactors⊆S → ∀ D : Finset ℕ,D⊆range N →
      (N:ℝ)^α≤D.card → (D.card:ℝ)^2≤2*L*(2*S.card:ℝ)^(2*T)*(image N D).card := by
  let K : ℝ := 2*S.card
  let β : ℝ := 1-1/K
  have sp : (1:ℝ)≤S.card := by exact_mod_cast card_pos.mpr non
  have Kge : 1<K := by dsimp [K];linarith
  have βpos : 0<β := by dsimp [β];rw [sub_pos,div_lt_one (by linarith)];exact Kge
  have expo : 0<α-β^T := sub_pos.mpr gap
  obtain ⟨N₀,hN₀⟩ := exists_nat_gt ((K^T)^(1/(α-β^T)))
  refine ⟨max 1 N₀,?_⟩
  intro N late smooth D digits many
  have np : 0<N := (le_max_left ..).trans late
  have base : (K^T)^(1/(α-β^T))<(N:ℝ) := hN₀.trans_le (by exact_mod_cast (le_max_right 1 N₀).trans late)
  have large := Real.rpow_lt_rpow (by positivity) base expo
  rw [←Real.rpow_mul (by positivity),one_div_mul_cancel (ne_of_gt expo),Real.rpow_one,
    Real.rpow_sub (by exact_mod_cast np)] at large
  have pop := ((lt_div_iff₀ (Real.rpow_pos_of_pos (by exact_mod_cast np : 0<(N:ℝ)) _)).mp large).trans_le many
  apply bounded_descent (fun n=>n.primeFactors⊆S) L K (by exact_mod_cast Lp) Kge.le β βpos _ N T np smooth D digits pop
  intro n pos hn E he
  obtain ⟨h,divides,cong,rare⟩ := cert n pos hn E he
  rcases digit_step S non n pos E he h divides cong L rare with bound|desc
  · exact Or.inl bound
  · obtain ⟨k,kp,dv,small,E',dig,keep,sub⟩ := desc
    exact Or.inr ⟨k,kp,(Nat.primeFactors_mono dv pos.ne').trans hn,small,E',dig,keep,sub⟩

/-- Normalizing integer digits by N preserves their population and the
cardinality of their entire ordered-pair cubic image. -/
theorem real_image_card (N : ℕ) (pos : 0<N) (D : Finset ℕ) :
    let A := D.image (fun x : ℕ => (x:ℝ)/N)
    A.card=D.card ∧ (image₂ (fun x y : ℝ => (x-y)^3+x+y) A A).card=(image N D).card := by
  let g := fun x : ℕ => (x:ℝ)/N
  let f := fun z : ℤ => (z:ℝ)/(N:ℝ)^3
  have np : (N:ℝ)≠0 := by exact_mod_cast pos.ne'
  have ig : Function.Injective g := by intro x y h;exact_mod_cast (div_left_inj' np).mp h
  have inject : Function.Injective f := by intro x y h;exact_mod_cast (div_left_inj' (pow_ne_zero 3 np)).mp h
  have identity (x y : ℕ) : f (cleared N x y)=(g x-g y)^3+g x+g y := by
    apply (div_eq_iff (pow_ne_zero 3 np)).mpr
    dsimp [g]
    linear_combination -(scale_real N x y pos)
  dsimp only
  refine ⟨card_image_of_injective _ ig,?_⟩
  rw [←card_image_of_injective (image N D) inject]
  congr 1
  ext z
  constructor
  · intro hz
    obtain ⟨a,ha,b,hb,e⟩ := mem_image₂.mp hz
    obtain ⟨x,hx,ex⟩ := mem_image.mp ha
    obtain ⟨y,hy,ey⟩ := mem_image.mp hb
    exact mem_image.mpr ⟨_,mem_image₂_of_mem hx hy,(identity x y).trans (by rw [show g x=a from ex,show g y=b from ey];exact e)⟩
  · intro hz
    obtain ⟨w,hw,rfl⟩ := mem_image.mp hz
    obtain ⟨x,hx,y,hy,rfl⟩ := mem_image₂.mp hw
    exact mem_image₂.mpr ⟨_,mem_image_of_mem g hx,_,mem_image_of_mem g hy,(identity x y).symm⟩

end SplitRigidity.UROP.Digital
