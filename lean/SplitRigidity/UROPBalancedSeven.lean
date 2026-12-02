import SplitRigidity.UROPBalancedField

/-! The seven cyclotomic coordinates over the preceding level, including the seed. -/
open Finset Complex Polynomial IntermediateField
open scoped ComplexConjugate BigOperators Classical IntermediateField
noncomputable section
namespace SplitRigidity.UROP.Balanced.Seven

abbrev base (j : ℕ) := ℚ⟮phase j⟯
abbrev composite (j : ℕ) : IntermediateField ℚ ℂ := ℚ⟮omega⟯ ⊔ base j

theorem phase_step (j : ℕ) : phase (j+1)^(7:ℕ)=phase j := by
  unfold phase
  rw [←Complex.exp_nat_mul]
  congr 1
  push_cast
  rw [pow_succ]
  field_simp

theorem primitive (j : ℕ) : IsPrimitiveRoot (phase j) (7^j) :=
  Complex.isPrimitiveRoot_exp _ (by positivity)

private theorem deg_of_root {n : ℕ} (hn : 0<n) {z : ℂ} (hz : IsPrimitiveRoot z n) :
    Module.finrank ℚ ℚ⟮z⟯=n.totient := by
  haveI : NeZero (n:ℚ) := ⟨by exact_mod_cast hn.ne'⟩
  rw [adjoin.finrank (hz.isIntegral hn).tower_top,
    ←hz.minpoly_eq_cyclotomic_of_irreducible (cyclotomic.irreducible_rat hn),natDegree_cyclotomic]

theorem degree_base (j : ℕ) : Module.finrank ℚ (base j)=(7^j).totient :=
  deg_of_root (by positivity) (primitive j)

theorem degree_composite (j : ℕ) : Module.finrank ℚ (composite j)=2*(7^j).totient := by
  let q := 7^j
  have hq : 0<q := by dsimp [q];positivity
  have cop : Nat.Coprime 3 q := (show Nat.Coprime 3 7 by decide).pow_right _
  have hi := primitive j
  haveI : FiniteDimensional ℚ ℚ⟮omega⟯ := adjoin.finiteDimensional (omega_primitive.isIntegral (by decide)).tower_top
  haveI : FiniteDimensional ℚ (base j) := adjoin.finiteDimensional (hi.isIntegral hq).tower_top
  have upper := IntermediateField.finrank_sup_le ℚ⟮omega⟯ (base j)
  rw [deg_of_root (by decide) omega_primitive,degree_base,show Nat.totient 3=2 by decide] at upper
  apply le_antisymm upper
  have ord := (Commute.all omega (phase j)).orderOf_mul_eq_mul_orderOf_of_coprime
    (by rw [←omega_primitive.eq_orderOf,←hi.eq_orderOf];exact cop)
  rw [←omega_primitive.eq_orderOf,←hi.eq_orderOf] at ord
  let w : composite j := ⟨omega*phase j,(composite j).mul_mem
    ((show ℚ⟮omega⟯≤composite j from le_sup_left) (mem_adjoin_simple_self ℚ omega))
    ((show base j≤composite j from le_sup_right) (mem_adjoin_simple_self ℚ (phase j)))⟩
  have pv : IsPrimitiveRoot (omega*phase j) (3*q) := ord ▸ IsPrimitiveRoot.orderOf _
  have pw : IsPrimitiveRoot w (3*q) := pv.of_map_of_injective (f:=(composite j).val) Subtype.val_injective
  haveI : NeZero ((3*q:ℕ):ℚ) := ⟨by positivity⟩
  have b := minpoly.natDegree_le (K:=ℚ) w
  rw [←pw.minpoly_eq_cyclotomic_of_irreducible (cyclotomic.irreducible_rat (by positivity)),
    natDegree_cyclotomic,Nat.totient_mul cop,show Nat.totient 3=2 by decide] at b
  exact b

private theorem increasing (j : ℕ) : base j≤base (j+1) := by
  apply adjoin_simple_le_iff.mpr
  exact (phase_step j) ▸ (base (j+1)).pow_mem (mem_adjoin_simple_self ℚ (phase (j+1))) (7:ℕ)

private theorem rel_degree (B : ℕ→IntermediateField ℚ ℂ) (C : ℕ) (hc : 0<C)
    (hdeg : ∀ j,Module.finrank ℚ (B j)=C*(7^j).totient)
    (step : ∀ j,B j ⊔ base (j+1)=B (j+1)) (j : ℕ) :
    (minpoly (B j) (phase (j+1))).natDegree=if j=0 then 6 else 7 := by
  let K := B j
  let E := K⟮phase (j+1)⟯
  have R : E.restrictScalars ℚ=B (j+1) := (restrictScalars_adjoin_eq_sup ..).trans (step j)
  have deg : Module.finrank ℚ E = C*(7^(j+1)).totient := by
    change Module.finrank ℚ (E.restrictScalars ℚ) = _
    rw [R,hdeg]
  have ht : IsIntegral K (phase (j+1)) := ((primitive (j+1)).isIntegral (by positivity)).tower_top
  letI : FiniteDimensional K E := adjoin.finiteDimensional ht
  have hm := Module.finrank_mul_finrank ℚ K E
  rw [deg,adjoin.finrank ht,hdeg] at hm
  cases j with
  | zero =>
    simp only [pow_zero,Nat.totient_one,mul_one,zero_add,pow_one,show Nat.totient 7=6 by decide] at hm
    exact Nat.eq_of_mul_eq_mul_left hc hm
  | succ j =>
    simp only [Nat.succ_ne_zero,if_false]
    rw [Nat.totient_prime_pow_succ (by decide : Nat.Prime 7),
      Nat.totient_prime_pow_succ (by decide : Nat.Prime 7)] at hm
    have pos : 0<C*(7^j*(7-1)) := by positivity
    apply Nat.eq_of_mul_eq_mul_left pos
    calc _ = C*(7^(j+1)*(7-1)) := hm
         _ = _ := by ring

theorem minpoly_base (j : ℕ) :
    (minpoly (base j) (phase (j+1))).natDegree=if j=0 then 6 else 7 :=
  rel_degree base 1 (by decide) (by simp [degree_base]) (fun i=>sup_eq_right.mpr (increasing i)) j

theorem minpoly_composite (j : ℕ) :
    (minpoly (composite j) (phase (j+1))).natDegree=if j=0 then 6 else 7 :=
  rel_degree composite 2 (by decide) degree_composite
    (fun i=>by simp only [composite,sup_assoc,sup_eq_right.mpr (increasing i)]) j

private theorem independent_of_degree (K : IntermediateField ℚ ℂ) (z : ℂ) (n : ℕ)
    (deg : (minpoly K z).natDegree=n) : LinearIndependent K (fun i : Fin n => z^i.val) := by
  subst n
  exact linearIndependent_pow z

theorem linearIndependent (j : ℕ) (hj : 0<j) :
    LinearIndependent (base j) (fun i : Fin 7 => phase (j+1)^i.val) :=
  independent_of_degree _ _ _ (by simpa [hj.ne'] using minpoly_base j)

theorem linearIndependent_composite (j : ℕ) (hj : 0<j) :
    LinearIndependent (composite j) (fun i : Fin 7 => phase (j+1)^i.val) :=
  independent_of_degree _ _ _ (by simpa [hj.ne'] using minpoly_composite j)

private theorem sparse (B : ℕ→IntermediateField ℚ ℂ)
    (deg : ∀ j,(minpoly (B j) (phase (j+1))).natDegree=if j=0 then 6 else 7)
    (j : ℕ) (c : Fin 7→B j) (blank : ∃ i,c i=0)
    (rel : ∑ i,(c i:ℂ)*phase (j+1)^i.val=0) : ∀ i,c i=0 := by
  by_cases hj : j=0
  · subst j
    have six := independent_of_degree (B 0) (phase 1) 6 (by simpa using deg 0)
    have z : ∑ i : Fin 7,phase 1^i.val=0 := by
      rw [Fin.sum_univ_eq_sum_range]
      exact (primitive 1).geom_sum_eq_zero (by norm_num)
    have shifted : ∑ i : Fin 6,(c i.castSucc-c (Fin.last 6)) • (phase 1)^i.val=0 := by
      rw [Fin.sum_univ_castSucc] at z rel
      simp only [Algebra.smul_def,map_sub,sub_mul,sum_sub_distrib,←mul_sum]
      change ∑ i : Fin 6,(c i.castSucc:ℂ)*phase 1^i.val-(c (Fin.last 6):ℂ)*∑ i : Fin 6,phase 1^i.val = 0
      change (∑ i : Fin 6,(c i.castSucc:ℂ)*phase 1^i.val)+(c (Fin.last 6):ℂ)*phase 1^6=0 at rel
      change (∑ i : Fin 6,phase 1^i.val)+phase 1^6=0 at z
      linear_combination rel-(c (Fin.last 6):ℂ)*z
    have const (i : Fin 7) : c i=c (Fin.last 6) := by
      induction i using Fin.lastCases with
      | last => rfl
      | cast i => exact sub_eq_zero.mp (Fintype.linearIndependent_iff.mp six _ shifted i)
    obtain ⟨i,hi⟩ := blank
    exact fun k => (const k).trans ((const i).symm.trans hi)
  · have seven := independent_of_degree (B j) (phase (j+1)) 7 (by simpa [hj] using deg j)
    exact Fintype.linearIndependent_iff.mp seven c rel

theorem sparse_independent (j : ℕ) (c : Fin 7→base j) (blank : ∃ i,c i=0)
    (rel : ∑ i,(c i:ℂ)*phase (j+1)^i.val=0) : ∀ i,c i=0 := sparse base minpoly_base j c blank rel

theorem sparse_independent_composite (j : ℕ) (c : Fin 7→composite j) (blank : ∃ i,c i=0)
    (rel : ∑ i,(c i:ℂ)*phase (j+1)^i.val=0) : ∀ i,c i=0 := sparse composite minpoly_composite j c blank rel

end SplitRigidity.UROP.Balanced.Seven
