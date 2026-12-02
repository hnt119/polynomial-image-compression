import SplitRigidity.DigitalFibers
import SplitRigidity.DigitalClasses
open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.Digital

private theorem smooth_product {n : ℕ} (np : 0<n) (S : Finset ℕ) (smooth : n.primeFactors⊆S) :
    (∏ p∈S,p^(n.factorization p))=n := by
  calc
    _ = ∏ p∈n.factorization.support,p^(n.factorization p) := (prod_subset smooth (by
      intro p _ hp
      have zero : n.factorization p=0 := Finsupp.notMem_support_iff.mp (show p∉n.factorization.support from hp)
      simp [zero])).symm
    _ = n := Nat.factorization_prod_pow_eq_self np.ne'

theorem cube_fiber_certificate (S : Finset ℕ) (pr : ∀ p∈S,p.Prime)
    (n : ℕ) (np : 0<n) (sm : n.primeFactors⊆S) (E : Finset ℕ) (digits : E⊆range n) :
    ∃ h : ℕ→ℕ→ℕ→ℕ,
      (∀ p∈S,∀ x∈E,∀ y∈E,p^(h p x y)∣n) ∧
      (∀ p∈S,∀ x∈E,∀ y∈E,x ≡ y [MOD p^(h p x y)]) ∧
      (∀ x∈E,∀ y∈E,(∏ p∈S,p^(h p x y))^2≤n →
        ((E×ˢE).filter (fun z => cleared n z.1 z.2=cleared n x y)).card≤3^S.card*(2*(∏ p∈S,p)+1)) := by
  have cover (p:S) (x y:ℕ) := local_cube_cover p (pr p p.2) (2*n.factorization p) ((x:ℤ)-y)
  choose hs js small divides loss U card cover using cover
  let h (p x y : ℕ) := if hp:p∈S then hs ⟨p,hp⟩ x y else 0
  refine ⟨h,?_,?_,?_⟩
  · intro p hp x _ y _
    apply ((pr p hp).pow_dvd_iff_le_factorization np.ne').mpr
    simp only [h,dif_pos hp]
    have : 3*hs ⟨p,hp⟩ x y≤2*n.factorization p := small ⟨p,hp⟩ x y
    omega
  · intro p hp x _ y _
    apply Int.natCast_modEq_iff.mp
    simp only [h,dif_pos hp,Nat.cast_pow,Int.modEq_iff_dvd]
    rw [←neg_sub (x:ℤ) (y:ℤ),dvd_neg]
    exact divides ⟨p,hp⟩ x y
  · intro x _ y _ light
    let M := ∏ p:S,(p:ℕ)^(js p x y)
    let H := ∏ p:S,(p:ℕ)^(hs p x y)
    let R := ∏ p∈S,p
    have light' : H^2≤n := by
      have same : H=∏ p∈S,p^(h p x y) := by
        rw [←prod_attach S (fun p => p^(h p x y))]
        apply prod_congr rfl
        intro p _
        simp [h,p.property]
      rwa [same]
    have product_n : (∏ p:S,(p:ℕ)^(n.factorization p))=n :=
      (prod_attach S _).trans (smooth_product np S sm)
    have prod_R : (∏ p:S,(p:ℕ))=R := prod_attach S (fun p => p)
    have estimate : n^2≤M*H^2*R := by
      rw [←product_n,←prod_pow]
      calc
        _ ≤ ∏ p:S, ((p:ℕ)^(js p x y)*((p:ℕ)^(hs p x y))^2*(p:ℕ)) := by
          apply prod_le_prod (fun _ _ => Nat.zero_le _)
          intro p _
          rw [←pow_mul,←pow_mul,←pow_add,←pow_succ]
          apply Nat.pow_le_pow_right (pr p p.2).pos
          have := loss p x y
          omega
        _ = M*H^2*R := by rw [prod_mul_distrib,prod_mul_distrib,prod_pow,prod_R]
    have width : n≤R*M := by
      have e : n*n≤(R*M)*n := by
        calc
          _ = n^2 := (sq n).symm
          _ ≤ M*H^2*R := estimate
          _ = (R*M)*H^2 := by ring
          _ ≤ _ := Nat.mul_le_mul_left _ light'
      exact Nat.le_of_mul_le_mul_right e np
    apply fiber_from_classes S pr n np E digits x y (fun p => js p x y) (fun p => U p x y) (fun p => card p x y) R width
    intro a _ b _ ez p
    apply cover p x y
    have cube : ((a:ℤ)-b)^3 ≡ ((x:ℤ)-y)^3 [ZMOD (n:ℤ)^2] := by
      apply Int.modEq_iff_dvd.mpr
      refine ⟨(a:ℤ)+b-(x+y),?_⟩
      dsimp [cleared] at ez
      linarith only [ez]
    have dp := ((pr p p.2).pow_dvd_iff_le_factorization np.ne').mpr (le_refl (n.factorization p))
    have cast : (p:ℤ)^n.factorization p∣(n:ℤ) := by exact_mod_cast dp
    apply cube.of_dvd
    rw [Nat.mul_comm 2, pow_mul]
    exact pow_dvd_pow_of_dvd cast 2

/-- The fixed-prime dense-digit obstruction for the actual real plus-sign cubic. -/
theorem dense_digit_obstruction (S : Finset ℕ) (non : S.Nonempty) (pr : ∀ p∈S,p.Prime)
    (α : ℝ) (T : ℕ) (gap : (1-1/(2*S.card:ℝ))^T<α) :
    ∃ N₀ : ℕ, ∀ N≥N₀,N.primeFactors⊆S → ∀ D : Finset ℕ,D⊆range N →
      (N:ℝ)^α≤D.card →
      let A := D.image (fun x : ℕ => (x:ℝ)/N)
      A.card=D.card ∧ (A.card:ℝ)^2≤
        2*(3^S.card*(2*(∏ p∈S,p)+1):ℕ)*(2*S.card:ℝ)^(2*T)*
          (image₂ (fun x y : ℝ => (x-y)^3+x+y) A A).card := by
  let L := 3^S.card*(2*(∏ p∈S,p)+1)
  obtain ⟨k,hk⟩ := dense_of_fibers S non L (by dsimp [L];positivity) (cube_fiber_certificate S pr) α T gap
  refine ⟨max k 1,?_⟩
  intro N large smooth D digits pop
  have card := real_image_card N (by omega) D
  dsimp only at card ⊢
  rw [card.1,card.2]
  exact ⟨rfl,hk N (by omega) smooth D digits pop⟩

/-- Choosing the depth cutoff once gives a fixed positive image proportion
for all sufficiently large moduli supported on S. -/
theorem fixed_prime_digits (S : Finset ℕ) (non : S.Nonempty) (pr : ∀ p∈S,p.Prime)
    {α : ℝ} (apos : 0<α) :
    ∃ η : ℝ, 0<η ∧ ∃ N₀ : ℕ, ∀ N≥N₀,N.primeFactors⊆S → ∀ D : Finset ℕ,D⊆range N →
      (N:ℝ)^α≤D.card →
      let A := D.image (fun x : ℕ => (x:ℝ)/N)
      A.card=D.card ∧ η*(A.card:ℝ)^2≤(image₂ (fun x y : ℝ => (x-y)^3+x+y) A A).card := by
  let β : ℝ := 1-1/(2*S.card:ℝ)
  have sp : (0:ℝ)<S.card := by exact_mod_cast card_pos.mpr non
  have bp : β<1 := by dsimp [β]; linarith only [one_div_pos.mpr (show 0<(2*S.card:ℝ) by positivity)]
  obtain ⟨T,ht⟩ := exists_pow_lt_of_lt_one apos bp
  obtain ⟨k,hk⟩ := dense_digit_obstruction S non pr α T ht
  let C : ℝ := 2*(3^S.card*(2*(∏ p∈S,p)+1):ℕ)*(2*S.card:ℝ)^(2*T)
  have cp : 0<C := by dsimp [C];positivity
  refine ⟨C⁻¹,inv_pos.mpr cp,k,?_⟩
  intro N large sm D dig pop
  have hc := hk N large sm D dig pop
  dsimp only at hc ⊢
  refine ⟨hc.1,?_⟩
  rw [←div_eq_inv_mul]
  apply (div_le_iff₀ cp).mpr
  rw [mul_comm _ C]
  exact hc.2

end SplitRigidity.UROP.Digital
