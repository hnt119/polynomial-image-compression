import SplitRigidity.Row
import SplitRigidity.Target
import Mathlib.FieldTheory.Finite.Basic

open IsLocalRing

namespace SplitRigidity.Row

variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]

/-- Lemma 19 with precisely the manuscript factor data and the residue order of the
original DVR. No finiteness, lifting, or compatibility hypotheses are added. -/
private theorem factor_rows_and_split (f : Factor O) (t : DVRQuot O f.depth) :
    (((residueOrder O : ℝ)-3)/(2*residueOrder O) ≤
      (Nat.card {x : DVRQuot O f.depth // ∃ y, quadratic f.a f.b f.c x y = t} : ℝ) /
        Nat.card (DVRQuot O f.depth)) ∧
    (∃ u v : (DVRQuot O f.depth)ˣ, IsUnit ((u:DVRQuot O f.depth)-v) ∧
      ∀ x y, quadratic f.a f.b f.c x y = f.a*(x-u*y)*(x-v*y)) := by
  classical
  let S := DVRQuot O f.depth
  let K := ResidueField O
  let q := residueOrder O
  have hq : 0 < q := lt_of_lt_of_le (by decide : 0 < 19) f.largeOrder
  letI : Finite S := finite_dvrQuot hq _
  letI : Fintype S := Fintype.ofFinite S
  letI : Finite K := Nat.finite_of_card_ne_zero hq.ne'
  letI : Fintype K := Fintype.ofFinite K
  let hle := Ideal.pow_le_self (I := maximalIdeal O) f.positive.ne'
  let φ : S →+* K := Ideal.Quotient.factor hle
  have hφ : Function.Surjective φ := Ideal.Quotient.factor_surjective hle
  letI : Nontrivial S := hφ.nontrivial
  letI : IsLocalRing S := IsLocalRing.of_surjective' (Ideal.Quotient.mk _) Ideal.Quotient.mk_surjective
  let e : ResidueField S ≃+* K :=
    (Ideal.quotEquivOfEq (ker_eq_maximalIdeal φ hφ).symm).trans (φ.quotientKerEquivOfSurjective hφ)
  have he (x : S) : e (residue S x) = φ x := by
    change φ.quotientKerEquivOfSurjective hφ
      (Ideal.quotEquivOfEq (ker_eq_maximalIdeal φ hφ).symm (Ideal.Quotient.mk (maximalIdeal S) x)) = φ x
    rw [Ideal.quotEquivOfEq_mk, RingHom.quotientKerEquivOfSurjective_apply_mk]
  letI : Fintype (ResidueField S) := Fintype.ofEquiv K e.symm.toEquiv
  have hcard : Fintype.card (ResidueField S) = q :=
    (Fintype.card_congr e.toEquiv).trans Nat.card_eq_fintype_card.symm
  have h2 : (2 : ResidueField S) ≠ 0 := by
    apply Ring.two_ne_zero
    intro hchar
    have heven := FiniteField.even_card_of_char_two hchar
    rw [hcard] at heven
    obtain ⟨n, hn⟩ := f.oddOrder
    change q = _ at hn
    omega
  obtain ⟨d,hd,hdisc⟩ := f.split
  have hc : residue S f.c ≠ 0 := (residue_ne_zero_iff_isUnit _).mpr f.unitC
  have hd' : e.symm d ≠ 0 := by simpa using hd
  have hdisc' : (e.symm d)^2 = (residue S f.b)^2 - 4*residue S f.a*residue S f.c := by
    apply e.injective
    simp only [map_pow, e.apply_symm_apply, map_sub, map_mul, map_ofNat, he]
    simpa [φ] using hdisc
  have hr := row_density f.a f.b f.c t (e.symm d) h2 hc hd' hdisc'
  rw [hcard] at hr
  constructor
  · simpa only [Nat.card_eq_fintype_card, Fintype.card_subtype, representedRows, form, quadratic] using hr
  · exact split_units f.a f.b f.c f.unitA f.unitC (e.symm d) h2 hd' hdisc'

/-- The manuscript's bound with the originally specified DVR residue order and ring depth. -/
theorem factor_row_density (f : Factor O) (t : DVRQuot O f.depth) :
    ((residueOrder O : ℝ)-3)/(2*residueOrder O) ≤
      (Nat.card {x : DVRQuot O f.depth // ∃ y, quadratic f.a f.b f.c x y = t} : ℝ) /
        Nat.card (DVRQuot O f.depth) := (factor_rows_and_split f t).1

theorem factor_split_units (f : Factor O) :
    ∃ u v : (DVRQuot O f.depth)ˣ, IsUnit ((u:DVRQuot O f.depth)-v) ∧
      ∀ x y, quadratic f.a f.b f.c x y = f.a*(x-u*y)*(x-v*y) :=
  (factor_rows_and_split f 0).2

/-- The same unit-factor identity after a drop in depth, including the zero quotient. -/
theorem factor_split_at_reduction (f : Factor O) (n : ℕ) (hn : n ≤ f.depth) :
    let red := Ideal.Quotient.factorPow (maximalIdeal O) hn
    ∃ a' u v : (DVRQuot O n)ˣ, IsUnit ((u : DVRQuot O n)-v) ∧
      ∀ x y, quadratic (red f.a) (red f.b) (red f.c) x y =
        (a' : DVRQuot O n)*(x-u*y)*(x-v*y) := by
  let red := Ideal.Quotient.factorPow (maximalIdeal O) hn
  obtain ⟨u,v,hU,hF⟩ := factor_split_units f
  refine ⟨Units.map red.toMonoidHom f.unitA.unit, Units.map red.toMonoidHom u,
    Units.map red.toMonoidHom v, ?_, ?_⟩
  · simpa using hU.map red
  · intro x y
    obtain ⟨x,rfl⟩ := Ideal.Quotient.factor_surjective (Ideal.pow_le_pow_right (I:=maximalIdeal O) hn) x
    obtain ⟨y,rfl⟩ := Ideal.Quotient.factor_surjective (Ideal.pow_le_pow_right (I:=maximalIdeal O) hn) y
    simpa [quadratic,red,Ideal.Quotient.factorPow] using congrArg red (hF x y)

end SplitRigidity.Row
