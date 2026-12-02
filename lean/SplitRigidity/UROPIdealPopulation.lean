import Mathlib.NumberTheory.NumberField.ClassNumber
import Mathlib.Analysis.PSeries
import Mathlib.Tactic

open Finset NumberField Ideal UniqueFactorizationMonoid
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits
variable {K : Type*} [Field K] [NumberField K]

private abbrev primeIdeals (K : Type*) [Field K] [NumberField K] := {P : Ideal (𝓞 K) // Prime P}

private def above (K : Type*) [Field K] [NumberField K] (p : ℕ) :=
  primesOverFinset (span ({(p:ℤ)}:Set ℤ)) (𝓞 K)

private theorem above_card (p : ℕ) (hp : p.Prime) : (above K p).card≤Module.finrank ℚ K := by
  let I : Ideal ℤ := span {(p:ℤ)}
  have bot : I≠⊥ := by simp [I,hp.ne_zero]
  letI : I.IsMaximal := (isPrime_of_prime (prime_span_singleton_iff.mpr (Nat.prime_iff_prime_int.mp hp))).isMaximal bot
  have s := sum_ramification_inertia (𝓞 K) ℚ K bot
  have b : ∑ _P∈above K p,1 ≤ ∑ P∈above K p,ramificationIdx (algebraMap ℤ (𝓞 K)) I P * inertiaDeg I P := by
    apply sum_le_sum
    intro P h
    let Q : primesOverFinset I (𝓞 K) := ⟨P,h⟩
    letI : Q.val.LiesOver I := Factors.liesOver I Q
    exact Nat.one_le_iff_ne_zero.mpr (mul_ne_zero (Factors.ramificationIdx_ne_zero I Q) (inertiaDeg_pos I Q.val).ne')
  exact (by simpa only [sum_const,smul_eq_mul,mul_one] using b : (above K p).card≤_).trans_eq s

private theorem prime_below (P : primeIdeals K) : ∃ p : ℕ, p.Prime ∧ P.val∈above K p ∧ p≤absNorm P.val := by
  have pp := isPrime_of_prime P.property
  obtain ⟨z,hz⟩ := IsPrincipalIdealRing.principal (under ℤ P.val)
  have z0 : z≠0 := by
    intro h
    exact P.property.ne_zero (eq_bot_of_comap_eq_bot (R:=ℤ) (by simp only [hz,submodule_span_eq,h,span_singleton_eq_bot]))
  have prime : Prime z := (span_singleton_prime z0).mp (by simpa only [←submodule_span_eq,←hz] using pp.under ℤ)
  have hp := Int.prime_iff_natAbs_prime.mp prime
  let I : Ideal ℤ := span {(z.natAbs:ℤ)}
  have eq : I=span {z} := by rcases abs_choice z with h|h <;> simp [I,h]
  have base : I=under ℤ P.val := by rw [eq,hz];rfl
  letI : P.val.LiesOver I := ⟨base⟩
  have ib : I≠⊥ := by simpa [I] using z0
  letI : I.IsMaximal := (isPrime_of_prime (prime_span_singleton_iff.mpr (Nat.prime_iff_prime_int.mp hp))).isMaximal ib
  have mem : P.val∈primesOverFinset I (𝓞 K) := by
    change P.val∈(primesOverFinset I (𝓞 K) : Set (Ideal (𝓞 K)))
    rw [coe_primesOverFinset ib]
    exact ⟨pp,inferInstance⟩
  refine ⟨z.natAbs,hp,mem,?_⟩
  have e := absNorm_eq_pow_inertiaDeg (p:=(z.natAbs:ℤ)) P.val (Nat.prime_iff_prime_int.mp hp)
  rw [e,Int.natAbs_natCast]
  simpa only [pow_one] using Nat.pow_le_pow_right hp.pos (inertiaDeg_pos I P.val)

private def rationalPrime (P : primeIdeals K) := (prime_below P).choose

private theorem prime_data (P : primeIdeals K) :
    (rationalPrime P).Prime ∧ P.val∈above K (rationalPrime P) ∧ rationalPrime P≤absNorm P.val :=
  (prime_below P).choose_spec

private def slots (p : ℕ) (hp : p.Prime) : above K p ↪ Fin (Module.finrank ℚ K) :=
  (Fintype.equivFin _).toEmbedding.trans (Fin.castLEEmb (by simpa using above_card (K:=K) p hp))

private def slot (P : primeIdeals K) : Fin (Module.finrank ℚ K) :=
  slots (rationalPrime P) (prime_data P).1 ⟨P.val,(prime_data P).2.1⟩

private theorem labels_injective : Function.Injective (fun P : primeIdeals K => (slot P,rationalPrime P)) := by
  intro P Q h
  have pe : rationalPrime P=rationalPrime Q := congrArg Prod.snd h
  have sl := congrArg Prod.fst h
  change slots (rationalPrime P) _ _=slots (rationalPrime Q) _ _ at sl
  have key {p q : ℕ} (eq : p=q) {hp : p.Prime} {hq : q.Prime}
      {a b : Ideal (𝓞 K)} {ha : a∈above K p} {hb : b∈above K q}
      (h : slots p hp ⟨a,ha⟩=slots q hq ⟨b,hb⟩) : a=b := by
    subst q
    exact congrArg (fun v : above K p => v.val) ((slots p hp).injective h)
  exact Subtype.ext (key pe sl)

private def factorList (I : Ideal (𝓞 K)) : Multiset (primeIdeals K) :=
  (normalizedFactors I).pmap (fun P h => ⟨P,h⟩) (fun _ h => prime_of_normalized_factor _ h)

private theorem factorList_values (I : Ideal (𝓞 K)) :
    (factorList I).map Subtype.val=normalizedFactors I := by
  rw [factorList,Multiset.map_pmap,Multiset.pmap_eq_map]
  simp

private def row (s : Multiset (primeIdeals K)) (i : Fin (Module.finrank ℚ K)) :=
  (s.filter (fun P => slot P=i)).map rationalPrime

private def code (s : Multiset (primeIdeals K)) (i : Fin (Module.finrank ℚ K)) := (row s i).prod

private theorem row_prime (s : Multiset (primeIdeals K)) (i : Fin (Module.finrank ℚ K)) :
    normalizedFactors (code s i)=row s i := by
  apply normalizedFactors_prod_of_prime
  intro r hr
  obtain ⟨P,_,rfl⟩ := Multiset.mem_map.mp hr
  exact Nat.prime_iff.mp (prime_data P).1

private theorem code_injective : Function.Injective (code (K:=K)) := by
  intro s t eq
  have atRow (i : Fin (Module.finrank ℚ K)) := (row_prime s i).symm.trans
    ((congrArg normalizedFactors (congrFun eq i)).trans (row_prime t i))
  have recovers (z : Multiset (primeIdeals K)) (i : Fin (Module.finrank ℚ K)) :
      (row z i).map (Prod.mk i)=(z.filter (fun P => slot P=i)).map (fun P => (slot P,rationalPrime P)) := by
    rw [row,Multiset.map_map]
    exact Multiset.map_congr rfl fun P h => by simp [(Multiset.mem_filter.mp h).2]
  have same (i : Fin (Module.finrank ℚ K)) :=
    Multiset.map_injective (labels_injective (K:=K)) ((recovers s i).symm.trans
      ((congrArg (Multiset.map (Prod.mk i)) (atRow i)).trans (recovers t i)))
  apply Multiset.ext.mpr
  intro P
  simpa using congrArg (Multiset.count P) (same (slot P))

private theorem code_product (s : Multiset (primeIdeals K)) : ∏ i,code s i=(s.map rationalPrime).prod := by
  induction s using Multiset.induction with
  | empty => simp [code,row]
  | cons P s ih =>
    have term (i) : code (P::ₘs) i=(if i=slot P then rationalPrime P else 1)*code s i := by
      by_cases h : i=slot P <;> simp [code,row,h,eq_comm]
    simp only [term,prod_mul_distrib,prod_ite_eq',mem_univ,if_true,ih,Multiset.map_cons,Multiset.prod_cons]

private theorem code_pos (s : Multiset (primeIdeals K)) (i) : 0<code s i := by
  apply Nat.pos_iff_ne_zero.mpr
  apply Multiset.prod_ne_zero
  intro h
  obtain ⟨P,_,eq⟩ := Multiset.mem_map.mp h
  exact (prime_data P).1.ne_zero eq

private theorem code_norm {I : Ideal (𝓞 K)} (hi : I≠⊥) : ∏ i,code (factorList I) i ≤ absNorm I := by
  rw [code_product]
  have bound := Multiset.prod_map_le_prod_map rationalPrime (fun P : primeIdeals K => absNorm P.val)
    (s:=factorList I) (fun P _ => (prime_data P).2.2)
  apply bound.trans_eq
  calc
    _ = absNorm ((factorList I).map Subtype.val).prod := by rw [map_multiset_prod,Multiset.map_map];rfl
    _ = _ := by rw [factorList_values,prod_normalizedFactors_eq_self hi]

/-- A finite nonzero ideal population of norm at most Y in a number field of
degree n is bounded by Y²2ⁿ. The proof encodes each prime ideal by its underlying
rational prime and one of at most n places above that prime. -/
theorem ideal_population (A : Finset (Ideal (𝓞 K))) (Y : ℝ)
    (valid : ∀I∈A,I≠⊥ ∧ (absNorm I:ℝ)≤Y) :
    (A.card:ℝ) ≤ Y^2*2^(Module.finrank ℚ K) := by
  let enc (I : Ideal (𝓞 K)) := code (factorList I)
  have inj : Set.InjOn enc A := by
    intro I hI J hJ eq
    have factors := (factorList_values I).symm.trans
      ((congrArg (Multiset.map Subtype.val) (code_injective eq)).trans (factorList_values J))
    have id := congrArg Multiset.prod factors
    rwa [prod_normalizedFactors_eq_self (valid _ hI).1,prod_normalizedFactors_eq_self (valid _ hJ).1] at id
  let C := A.image enc
  let D := Ioo 0 (Nat.ceil Y+1)
  let W (a : Fin (Module.finrank ℚ K)→ℕ) := ∏ i,((a i:ℝ)^2)⁻¹
  have bounds (I) (hi : I∈A) := (show (∏ i,enc I i:ℕ)≤absNorm I from code_norm (valid _ hi).1)
  have sub : C ⊆ Fintype.piFinset (fun _ => D) := by
    intro f hf
    obtain ⟨I,hi,rfl⟩ := mem_image.mp hf
    apply Fintype.mem_piFinset.mpr
    intro i
    have part : enc I i≤∏ j,enc I j := single_le_prod' (fun j _ => code_pos _ j) (mem_univ i)
    have top : absNorm I≤Nat.ceil Y := by exact_mod_cast (valid I hi).2.trans (Nat.le_ceil Y)
    exact mem_Ioo.mpr ⟨code_pos _ _,by have := (part.trans (bounds I hi)).trans top;omega⟩
  have total : ∑ a∈C,W a≤2^(Module.finrank ℚ K) := by
    apply (sum_le_sum_of_subset_of_nonneg sub (fun i _ _ => by dsimp [W];positivity)).trans
    change (∑ a∈Fintype.piFinset (fun _ : Fin (Module.finrank ℚ K) => D),∏ i,((a i:ℝ)^2)⁻¹) ≤ _
    rw [sum_prod_piFinset D (fun _ i => ((i:ℝ)^2)⁻¹),prod_const,card_univ,Fintype.card_fin]
    apply pow_le_pow_left₀ (sum_nonneg (fun i _ => by positivity))
    simpa [D] using sum_Ioo_inv_sq_le (α:=ℝ) 0 (Nat.ceil Y+1)
  have each (a : Fin (Module.finrank ℚ K)→ℕ) (ha:a∈C) : 1≤Y^2*W a := by
    obtain ⟨I,hi,rfl⟩ := mem_image.mp ha
    have pp : 0<(∏ i,enc I i:ℕ) := prod_pos (fun i _ => code_pos _ i)
    have num : ((∏ i,enc I i:ℕ):ℝ)≤Y := (by exact_mod_cast bounds I hi : (((∏ i,enc I i):ℕ):ℝ)≤absNorm I).trans (valid _ hi).2
    have ee : W (enc I)=((((∏ i,enc I i):ℕ):ℝ)^2)⁻¹ := by simp [W,prod_inv_distrib,prod_pow]
    rw [ee,←div_eq_mul_inv]
    exact (one_le_div (sq_pos_of_pos (by exact_mod_cast pp))).mpr (pow_le_pow_left₀ (by positivity) num 2)
  calc
    (A.card:ℝ) = (C.card:ℝ) := by rw [show C.card=A.card from card_image_of_injOn inj]
    _ = ∑ _a∈C, (1:ℝ) := by simp
    _ ≤ ∑ a∈C,Y^2*W a := sum_le_sum each
    _ = Y^2*∑ a∈C,W a := (mul_sum ..).symm
    _ ≤ _ := mul_le_mul_of_nonneg_left total (sq_nonneg _)

def idealsBelow (K : Type*) [Field K] [NumberField K] (Y : ℝ) : Finset (Ideal (𝓞 K)) :=
  ((Ideal.finite_setOf_absNorm_le (S:=𝓞 K) (Nat.floor Y)).toFinset).erase ⊥

theorem mem_idealsBelow {I : Ideal (𝓞 K)} {Y : ℝ} (hY : 0≤Y) :
    I∈idealsBelow K Y ↔ I≠⊥ ∧ (Ideal.absNorm I:ℝ) ≤ Y := by
  simp only [idealsBelow,mem_erase,Set.Finite.mem_toFinset,Set.mem_setOf_eq]
  rw [Nat.le_floor_iff hY]

theorem idealsBelow_card {Y : ℝ} (hY : 0≤Y) :
    ((idealsBelow K Y).card:ℝ)≤ Y^2*2^(Module.finrank ℚ K) :=
  ideal_population _ Y (fun _ hi => (mem_idealsBelow hY).mp hi)

end SplitRigidity.UROP.UnitOrbits
