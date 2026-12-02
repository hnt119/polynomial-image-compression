import SplitRigidity.DigitalCubes
import Mathlib.RingTheory.Coprime.Lemmas
open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.Digital

/-- The same difference and the same cleared output determine an ordered pair. -/
private theorem pair_unique (n : ℕ) (np : 0<n) {a b : ℕ×ℕ}
    (dif : (a.1:ℤ)-a.2=(b.1:ℤ)-b.2)
    (eqn : cleared n a.1 a.2=cleared n b.1 b.2) : a=b := by
  simp only [cleared,dif,add_right_inj] at eqn
  have nn : (n:ℤ)^2≠0 := by positivity
  have sum := mul_left_cancel₀ nn eqn
  exact Prod.ext (by omega) (by omega)

/-- CRT and spacing on the whole interval: record one local class per prime
and the quotient of the translated difference by their product modulus. -/
theorem fiber_from_classes (S : Finset ℕ) (pr : ∀ p∈S,p.Prime) (n : ℕ) (np : 0<n)
    (E : Finset ℕ) (digits : E⊆range n) (x y : ℕ)
    (j : S→ℕ) (U : S→Finset ℤ) (count : ∀ p,(U p).card≤3)
    (R : ℕ) (width : n≤R*∏ p:S, (p:ℕ)^(j p))
    (cover : ∀ a∈E,∀ b∈E,cleared n a b=cleared n x y →
       ∀ p:S,∃ r∈U p,(a:ℤ)-b ≡ r [ZMOD (p:ℤ)^(j p)]) :
    ((E×ˢE).filter fun z => cleared n z.1 z.2=cleared n x y).card≤3^S.card*(2*R+1) := by
  let F := (E×ˢE).filter fun z => cleared n z.1 z.2=cleared n x y
  let M : ℤ := ∏ p:S,(p:ℤ)^j p
  have mpos : 0<M := prod_pos (fun i _ => pow_pos (by exact_mod_cast (pr i i.2).pos) _)
  have cap : (n:ℤ)≤R*M := by dsimp [M];exact_mod_cast width
  let d := fun z:F => ((z.val.1:ℤ)-z.val.2)
  have data (z:F) := mem_filter.mp z.2
  have parts (z:F) := mem_product.mp (data z).1
  have bounds (z:F) : 0≤d z+n ∧ d z+n<2*n := by
    have hx := mem_range.mp (digits (parts z).1)
    have hy := mem_range.mp (digits (parts z).2)
    dsimp [d];omega
  have localData (z:F) (p:S) := cover _ (parts z).1 _ (parts z).2 (data z).2 p
  let c (z:F) (p:S) : U p := ⟨(localData z p).choose,(localData z p).choose_spec.1⟩
  have modc (z:F) (p:S) : d z ≡ (c z p:ℤ) [ZMOD (p:ℤ)^j p] := (localData z p).choose_spec.2
  let q (z:F) := (d z+n)/M
  have qpos (z:F) : 0≤q z := Int.ediv_nonneg (bounds z).1 mpos.le
  have qlt (z:F) : q z<(2*R+1:ℤ) := (Int.ediv_lt_iff_lt_mul mpos).mpr (by nlinarith only [(bounds z).2,cap,mpos])
  let key (z:F) : (∀ i:S,U i) × Fin (2*R+1) := (c z,⟨(q z).toNat,by have := qlt z;omega⟩)
  have inj : Function.Injective key := by
    intro z w e
    have eqc := congrArg Prod.fst e
    have eqq : (q z).toNat=(q w).toNat := congrArg (fun u : (∀ i:S,U i) × Fin (2*R+1) => u.2.val) e
    have quot : q z=q w := by have := qpos z;have := qpos w;omega
    have pm (p:S) : (p:ℤ)^j p ∣ d w-d z := by
      have eqr : (c z p:ℤ)=(c w p:ℤ) := congrArg Subtype.val (congrFun eqc p)
      exact Int.modEq_iff_dvd.mp ((modc z p).trans (eqr ▸ (modc w p).symm))
    have dm : d z ≡ d w [ZMOD M] := by
      apply Int.modEq_iff_dvd.mpr
      apply Fintype.prod_dvd_of_coprime _ pm
      intro p b pb
      apply IsCoprime.pow
      rw [Int.isCoprime_iff_nat_coprime,Int.natAbs_natCast,Int.natAbs_natCast]
      exact (Nat.coprime_primes (pr p p.2) (pr b b.2)).mpr (fun he => pb (Subtype.ext he))
    have rem : (d z+n)%M=(d w+n)%M := dm.add_right n
    have dif : d z=d w := by
      have a := Int.emod_add_mul_ediv (d z+n) M
      have b := Int.emod_add_mul_ediv (d w+n) M
      change (d z+n)/M=(d w+n)/M at quot
      rw [rem,quot] at a
      omega
    exact Subtype.ext (pair_unique n np dif ((data z).2.trans (data w).2.symm))
  have size := Fintype.card_le_of_injective key inj
  rw [Fintype.card_prod,Fintype.card_fin,Fintype.card_pi] at size
  have limited : (∏ p:S,Fintype.card (U p))≤3^S.card := by
    calc
      _ ≤ ∏ _p:S, (3:ℕ) := prod_le_prod (fun _ _ => Nat.zero_le _) (fun p _ => by simpa using count p)
      _ = _ := by simp
  exact (show F.card≤_ by simpa using size).trans (Nat.mul_le_mul_right _ limited)

end SplitRigidity.UROP.Digital
