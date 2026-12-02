import SplitRigidity.Reduction
import Mathlib.RingTheory.LocalRing.Basic
import Mathlib.Tactic

namespace SplitRigidity

/-- An attained unit square in a local ring of odd residue characteristic
has exactly its two signed roots. This does not require the quotient to be a domain. -/
theorem square_eq_iff_signed {A : Type*} [CommRing A] [IsLocalRing A]
    (h2 : IsUnit (2:A)) {z : A} (hz : IsUnit z) (x : A) :
    x^2=z^2 ↔ x=z ∨ x= -z := by
  constructor
  · intro h
    have prod : (x-z)*(x+z) = 0 := by linear_combination (norm := ring) h
    have unit : IsUnit ((x+z) + -(x-z)) := by
      convert h2.mul hz using 1; ring
    rcases IsLocalRing.isUnit_or_isUnit_of_isUnit_add unit with hu|hu
    · left
      apply sub_eq_zero.mp
      exact hu.mul_left_inj.mp (by simpa using prod)
    · right
      have un := hu.neg
      rw [neg_neg] at un
      have hp : x+z=0 := un.mul_right_inj.mp (by simpa using prod)
      exact eq_neg_of_add_eq_zero_left hp
  · rintro (rfl|rfl) <;> ring

theorem square_fiber_two {A : Type*} [CommRing A] [IsLocalRing A] (h2 : IsUnit (2:A))
    (z : A) (hz : IsUnit z) : Nat.card {x : A // x^2=z^2} = 2 := by
  classical
  have hdiff : z ≠ -z := by
    intro h
    have zero : (2:A) * z = 0 := by linear_combination (norm := ring) (sub_eq_zero.mpr h)
    exact (h2.mul hz).ne_zero zero
  let e : {x : A // x^2=z^2} ≃ ({z,-z} : Finset A) :=
    { toFun := fun x => ⟨x.1, by simpa using (square_eq_iff_signed h2 hz x.1).mp x.2⟩
      invFun := fun x => ⟨x.1, (square_eq_iff_signed h2 hz x.1).mpr (by simpa only [Finset.mem_insert,Finset.mem_singleton] using x.2)⟩
      left_inv := fun _ => rfl
      right_inv := fun _ => rfl }
  rw [Nat.card_congr e,Nat.card_eq_fintype_card, Fintype.card_coe, Finset.card_pair hdiff]

/-- A balanced quotient followed by a unit-square test, counted at any attained square. -/
theorem balanced_square_fiber {X A : Type*} [Finite X] [CommRing A] [IsLocalRing A] [Finite A]
    (h2 : IsUnit (2:A)) (r : X → A) (m : ℕ) (bal : ∀ t, Nat.card {x // r x=t}=m)
    (z : A) (hz : IsUnit z) : Nat.card {x : X // (r x)^2=z^2} = 2*m := by
  classical
  letI : Fintype A := Fintype.ofFinite _
  let e : {x : X // (r x)^2=z^2} ≃ Σ t : {w : A // w^2=z^2}, {x // r x = t.val} :=
    { toFun := fun x => ⟨⟨r x.1,x.2⟩,x.1,rfl⟩
      invFun := fun u => ⟨u.2.1, by rw [u.2.2]; exact u.1.2⟩
      left_inv := fun _ => rfl
      right_inv := by
        rintro ⟨⟨w,hw⟩,⟨x,hx⟩⟩
        change r x = w at hx
        subst w
        rfl }
  rw [Nat.card_congr e, Nat.card_sigma]
  simp only [bal, Finset.sum_const, Finset.card_univ, nsmul_eq_mul, ←Nat.card_eq_fintype_card,
    square_fiber_two h2 z hz]
  norm_num

/-- Bad-coordinate multiplicity before the other coordinates and their weights
are introduced. The displayed output is embedded at the original depth. -/
theorem shell_square_fibers {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
    (π : O) (hπ : Irreducible π) (v n : ℕ) (hp : 0 < residueOrder O)
    [IsLocalRing (DVRQuot O n)] (h2 : IsUnit (2 : DVRQuot O n))
    (a z : DVRQuot O n) (ha : IsUnit a) (hz : IsUnit z) :
    Nat.card {x : dvrIdeal O (v+(v+n)) v //
      outputEmbedding π hπ v n (a*(rowReduction π hπ v n x)^2) =
      outputEmbedding π hπ v n (a*z^2)} = 2*residueOrder O^v := by
  haveI : Finite (DVRQuot O n) := finite_dvrQuot hp n
  haveI : Finite (DVRQuot O (v+(v+n))) := finite_dvrQuot hp _
  let e := Equiv.subtypeEquivRight (fun x : dvrIdeal O (v+(v+n)) v =>
    (outputEmbedding_injective π hπ v n).eq_iff.trans (ha.mul_right_inj (b := (rowReduction π hπ v n x)^2) (c := z^2)))
  exact (Nat.card_congr e).trans (balanced_square_fiber h2 _ _ (rowReduction_fibers π hπ v n) z hz)

end SplitRigidity
