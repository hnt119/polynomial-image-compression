import SplitRigidity.DigitalDescent
import Mathlib.RingTheory.ZMod.UnitsCyclic
import Mathlib.Data.ZMod.Coprime
open Finset
open scoped Classical
noncomputable section
namespace SplitRigidity.UROP.Digital

/-- At any positive prime-power depth, a unit cube has at most three unit
roots. Odd prime powers have cyclic unit groups. At 2 the unit group has
order a power of two, so cubing is a bijection. -/
theorem unit_cube_count (p : ℕ) [NeZero p] (hp : p.Prime) (m : ℕ)
    (d : (ZMod (p^(m+1)))ˣ) :
    (univ.filter fun x : (ZMod (p^(m+1)))ˣ => x^3=d^3).card≤3 := by
  by_cases two : p=2
  · subst p
    have hc : (Nat.card (ZMod (2^(m+1)))ˣ).Coprime 3 := by
      rw [Nat.card_eq_fintype_card,ZMod.card_units_eq_totient,Nat.totient_prime_pow_succ Nat.prime_two]
      simpa using (show Nat.Coprime 2 3 by decide).pow_left m
    have small : (univ.filter fun x : (ZMod (2^(m+1)))ˣ => x^3=d^3)⊆{d} := by
      intro x hx
      exact mem_singleton.mpr ((powCoprime hc).injective (mem_filter.mp hx).2)
    simpa using (card_le_card small).trans (show ({d}:Finset _).card≤3 by simp)
  · letI := ZMod.isCyclic_units_of_prime_pow p hp two (m+1)
    let D := univ.filter fun x : (ZMod (p^(m+1)))ˣ => x^3=d^3
    have sub : D.image (·/d) ⊆ univ.filter (fun x => x^3=1) := by
      intro u hu
      obtain ⟨x,hx,rfl⟩ := mem_image.mp hu
      exact mem_filter.mpr ⟨mem_univ _,by rw [div_pow,(mem_filter.mp hx).2];simp⟩
    have b := (card_le_card sub).trans (IsCyclic.card_pow_eq_one_le (α:=(ZMod (p^(m+1)))ˣ) (by decide : 0<3))
    rwa [card_image_of_injective _ (fun _ _ h => (div_left_inj).mp h)] at b

private theorem units_cover (p : ℕ) (hp : p.Prime) (m : ℕ) (d : ℤ) (unit : ¬(p:ℤ)∣d) :
    ∃ U : Finset ℤ, U.card≤3 ∧ ∀ x : ℤ, x^3 ≡ d^3 [ZMOD (p:ℤ)^(m+1)] →
      ∃ r∈U,x ≡ r [ZMOD (p:ℤ)^(m+1)] := by
  letI : NeZero p := ⟨hp.ne_zero⟩
  let M := p^(m+1)
  have cop : p.Coprime d.natAbs := hp.coprime_iff_not_dvd.mpr (by
    intro h
    exact unit ((Int.natCast_dvd.mpr h)))
  have ud : IsUnit (d:ZMod M) := (ZMod.coe_int_isUnit_iff_isCoprime _ _).mpr (by
    rw [Int.isCoprime_iff_nat_coprime,Int.natAbs_natCast]
    exact cop.pow_left _)
  let D := univ.filter fun u : (ZMod M)ˣ => u^3=ud.unit^3
  let repr := fun u : (ZMod M)ˣ => ((u : ZMod M).val:ℤ)
  refine ⟨D.image repr,card_image_le.trans (unit_cube_count p hp m _),?_⟩
  intro x hx
  have eqn : (x:ZMod M)^3=(d:ZMod M)^3 := by
    rw [←Int.cast_pow,←Int.cast_pow,ZMod.intCast_eq_intCast_iff]
    simpa [M] using hx
  have ux : IsUnit (x:ZMod M) := (isUnit_pow_iff (n:=3) (by decide)).mp (by rw [eqn];exact ud.pow _ )
  have ueq : ux.unit^3=ud.unit^3 := Units.ext (by simpa using eqn)
  refine ⟨_,mem_image_of_mem repr (mem_filter.mpr ⟨mem_univ _,ueq⟩),?_⟩
  have ok : (x:ZMod M)=(repr ux.unit:ZMod M) := by simp [repr]
  simpa [M] using (ZMod.intCast_eq_intCast_iff _ _ M).mp ok

private theorem divisible_of_cube_congruence {p n : ℕ} (hp : p.Prime) (pos : 0<n)
    {x d : ℤ} (hd : (p:ℤ)∣d) (eqn : x^3 ≡ d^3 [ZMOD (p:ℤ)^n]) : (p:ℤ)∣x := by
  have small := eqn.of_dvd (dvd_pow_self (p:ℤ) pos.ne')
  have zero : d^3 ≡ 0 [ZMOD (p:ℤ)] := (hd.trans (dvd_pow_self d (by decide : 3≠0))).modEq_zero_int
  exact (Nat.prime_iff_prime_int.mp hp).dvd_of_dvd_pow (Int.modEq_zero_iff_dvd.mp (small.trans zero))

/-- Cubing congruences at one prime power occupy at most three classes
after removing a common power of p. The single lost digit allows a uniform
statement through the saturated depths, including d = 0. -/
theorem local_cube_cover (p : ℕ) (hp : p.Prime) (n : ℕ) (d : ℤ) :
    ∃ h j : ℕ, 3*h≤n ∧ (p:ℤ)^h∣d ∧ n≤j+2*h+1 ∧
      ∃ U : Finset ℤ, U.card≤3 ∧ ∀ x : ℤ, x^3 ≡ d^3 [ZMOD (p:ℤ)^n] →
          ∃ r∈U,x ≡ r [ZMOD (p:ℤ)^j] := by
  induction n using Nat.strong_induction_on generalizing d with
  | h n ih =>
    rcases n with _|n
    · exact ⟨0,0,by decide,by simp,by decide,{0},by simp,fun x _ => ⟨0,by simp,by simp [Int.ModEq]⟩⟩
    by_cases hd : (p:ℤ)∣d
    · by_cases low : n+1<3
      · refine ⟨0,1,by omega,by simp,by omega,{0},by simp,?_⟩
        intro x hx
        exact ⟨0,by simp,by simpa using (divisible_of_cube_congruence hp (Nat.succ_pos n) hd hx).modEq_zero_int⟩
      · obtain ⟨m,hm⟩ : ∃ m,n+1=m+3 := ⟨n-2,by omega⟩
        obtain ⟨d',deq⟩ := hd
        obtain ⟨h,j,hs,hd',loss,U,card,cover⟩ := ih m (by omega) d'
        refine ⟨h+1,j+1,by omega,?_,by omega,U.image ((p:ℤ)*·),card_image_le.trans card,?_⟩
        · rw [deq,pow_succ,mul_comm ((p:ℤ)^h)]
          exact mul_dvd_mul_left _ hd'
        · intro x hx
          obtain ⟨y,rfl⟩ := divisible_of_cube_congruence hp (Nat.succ_pos n) ⟨_,deq⟩ hx
          rw [hm,deq,mul_pow,mul_pow,show (p:ℤ)^(m+3)=(p:ℤ)^3*p^m by ring] at hx
          have hp0 : (p:ℤ)≠0 := by exact_mod_cast hp.ne_zero
          obtain ⟨r,hr,yr⟩ := cover y (Int.ModEq.mul_left_cancel' (pow_ne_zero 3 hp0) hx)
          refine ⟨_,mem_image_of_mem _ hr,?_⟩
          simpa only [pow_succ',mul_comm] using (yr.mul_left' (c:=(p:ℤ)))
    · exact ⟨0,n+1,by omega,by simp,by omega,units_cover p hp n d hd⟩

end SplitRigidity.UROP.Digital
