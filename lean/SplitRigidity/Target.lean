import SplitRigidity.Image
import SplitRigidity.DVR

namespace SplitRigidity

/-- Data of a single covered quadratic. The mixed coefficient is unrestricted. -/
structure Factor (O : Type*) [CommRing O] [IsDomain O] [IsDiscreteValuationRing O] where
  depth : ℕ
  positive : 0 < depth
  oddOrder : Odd (residueOrder O)
  largeOrder : 19 ≤ residueOrder O
  a : DVRQuot O depth
  b : DVRQuot O depth
  c : DVRQuot O depth
  unitA : IsUnit a
  unitC : IsUnit c
  split : ∃ d : O ⧸ IsLocalRing.maximalIdeal O, d ≠ 0 ∧ d^2 =
    Ideal.Quotient.factor (Ideal.pow_le_self (Nat.ne_of_gt positive)) (b^2 - 4*a*c)

def quadratic {A : Type*} [CommRing A] (a b c x y : A) : A := a*x^2 + b*x*y + c*y^2

variable {r : ℕ} {O : Fin r → Type*} [∀ i, CommRing (O i)] [∀ i, IsDomain (O i)]
    [∀ i, IsDiscreteValuationRing (O i)] (F : ∀ i, Factor (O i))

abbrev TotalRing := ∀ i, DVRQuot (O i) (F i).depth

noncomputable instance (i : Fin r) : Fintype (DVRQuot (O i) (F i).depth) :=
  @Fintype.ofFinite _ (finite_dvrQuot (lt_of_lt_of_le (by decide : 0 < 19) (F i).largeOrder) _)

def fullForm (x y : TotalRing F) : TotalRing F :=
  fun i => quadratic (F i).a (F i).b (F i).c (x i) (y i)

def idealSet (s : Fin r → ℕ) : Set (TotalRing F) := {x | ∀ i, x i ∈ dvrIdeal (O i) (F i).depth (s i)}

def allowedIdeals : Set (Set (TotalRing F)) :=
  {I | ∃ s : Fin r → ℕ, (∀ i, 2*s i ≤ (F i).depth) ∧ I = idealSet F s}

/-- Frozen conclusion of the one-uniform estimate for both input orders and its set
expansion. A definition of the target proposition carries no claim of a proof. -/
noncomputable def AnchoredTarget : Prop :=
  0 < r → ∀ (s : Fin r → ℕ), (∀ i, 2*s i ≤ (F i).depth) →
    let I := idealSet F s
    let L := idealSet F (fun i => 2*s i)
    (∀ α : Law (TotalRing F),
      jointDistance (allowedIdeals F) α.weight (uniformOn I) = l1 α.weight (uniformOn I) ∧
      l1 α.weight (uniformOn I) ≤ min 2 (2 * deficit (fullForm F) α.weight (uniformOn I)) ∧
      jointDistance (allowedIdeals F) (uniformOn I) α.weight = l1 (uniformOn I) α.weight ∧
      l1 (uniformOn I) α.weight ≤ min 2 (2 * deficit (fullForm F) (uniformOn I) α.weight)) ∧
    (∀ S : Set (TotalRing F), S ⊆ I →
      1 - (1 - (Nat.card S : ℝ) / Nat.card I)^2 ≤
        (Nat.card (Set.image2 (fullForm F) S I) : ℝ) / Nat.card L)

end SplitRigidity
