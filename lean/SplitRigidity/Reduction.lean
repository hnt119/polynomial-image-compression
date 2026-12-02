import SplitRigidity.DVR
import SplitRigidity.Selector

open IsLocalRing
namespace SplitRigidity

variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
local notation "P" => maximalIdeal O

/-- Two scalings embed the target at depth n into the original quotient at depth 2s+n. -/
def outputEmbedding (π : O) (hπ : Irreducible π) (s n : ℕ) :
    DVRQuot O n → DVRQuot O (s+(s+n)) := fun z => scaleDVR π hπ s _ (scaleDVR π hπ s _ z)

theorem outputEmbedding_injective (π : O) (hπ : Irreducible π) (s n : ℕ) :
    Function.Injective (outputEmbedding π hπ s n) :=
  (scaleDVR_injective π hπ s _).comp (scaleDVR_injective π hπ s _)

theorem outputEmbedding_range (π : O) (hπ : Irreducible π) (s n : ℕ) :
    Set.range (outputEmbedding π hπ s n) = (dvrIdeal O (s+(s+n)) (s+s) : Set _) := by
  ext x
  constructor
  · rintro ⟨z,rfl⟩
    obtain ⟨z,rfl⟩ := Ideal.Quotient.mk_surjective z
    apply Ideal.mem_map_of_mem
    rw [hπ.maximalIdeal_eq, Ideal.span_singleton_pow, Ideal.mem_span_singleton, pow_add]
    exact ⟨z,(mul_assoc _ _ _).symm⟩
  · intro hx
    obtain ⟨z,hz,rfl⟩ := (Ideal.mem_map_iff_of_surjective _ Ideal.Quotient.mk_surjective).mp hx
    rw [hπ.maximalIdeal_eq, Ideal.span_singleton_pow, Ideal.mem_span_singleton, pow_add] at hz
    obtain ⟨w,rfl⟩ := hz
    exact ⟨Ideal.Quotient.mk _ w, congrArg (Ideal.Quotient.mk _) (mul_assoc _ _ _).symm⟩

noncomputable def rowReduction (π : O) (hπ : Irreducible π) (s n : ℕ)
    (x : dvrIdeal O (s+(s+n)) s) : DVRQuot O n :=
  Ideal.Quotient.factorPow P (Nat.le_add_left n s) ((scaleIdealEquiv π hπ s (s+n)).symm x)

theorem rowReduction_surjective (π : O) (hπ : Irreducible π) (s n : ℕ) :
    Function.Surjective (rowReduction π hπ s n) :=
  (Ideal.Quotient.factor_surjective (Ideal.pow_le_pow_right (I:=P) (Nat.le_add_left n s))).comp
    (scaleIdealEquiv π hπ s (s+n)).symm.surjective

theorem rowReduction_fibers (π : O) (hπ : Irreducible π) (s n : ℕ) (t : DVRQuot O n) :
    Nat.card {x // rowReduction π hπ s n x = t} = residueOrder O ^ s := by
  let e := (scaleIdealEquiv π hπ s (s+n)).symm
  let red := Ideal.Quotient.factorPow P (Nat.le_add_left n s)
  have eqcard : Nat.card {x // rowReduction π hπ s n x = t} = Nat.card {z // red z = t} :=
    Nat.card_congr (e.subtypeEquiv (fun _ => Iff.rfl))
  rw [eqcard]
  dsimp only [red]
  have general (k : ℕ) (hk : k=n+s) (hle : n ≤ k) :
      Nat.card {z : DVRQuot O k // Ideal.Quotient.factorPow P hle z = t} = residueOrder O^s := by
    subst k
    exact reduction_fibers n s t
  exact general _ (Nat.add_comm _ _) _

abbrev formEval {A : Type*} [CommRing A] (a b c x y : A) : A := a*x^2 + b*x*y + c*y^2

theorem reduced_form (π : O) (hπ : Irreducible π) (s n : ℕ)
    (a b c : DVRQuot O (s+(s+n))) (x y : dvrIdeal O (s+(s+n)) s) :
    let red := Ideal.Quotient.factorPow P (show n ≤ s+(s+n) by omega)
    formEval a b c (x : DVRQuot O _) y = outputEmbedding π hπ s n
      (formEval (red a) (red b) (red c) (rowReduction π hπ s n x) (rowReduction π hπ s n y)) := by
  obtain ⟨a,rfl⟩ := Ideal.Quotient.mk_surjective a
  obtain ⟨b,rfl⟩ := Ideal.Quotient.mk_surjective b
  obtain ⟨c,rfl⟩ := Ideal.Quotient.mk_surjective c
  obtain ⟨x,rfl⟩ := (scaleIdealEquiv π hπ s (s+n)).surjective x
  obtain ⟨y,rfl⟩ := (scaleIdealEquiv π hπ s (s+n)).surjective y
  obtain ⟨x,rfl⟩ := Ideal.Quotient.mk_surjective x
  obtain ⟨y,rfl⟩ := Ideal.Quotient.mk_surjective y
  simp only [rowReduction, Equiv.symm_apply_apply, Ideal.Quotient.factorPow, Ideal.Quotient.factor_mk]
  change formEval _ _ _ (Ideal.Quotient.mk _ (π^s*x)) (Ideal.Quotient.mk _ (π^s*y)) =
    outputEmbedding π hπ s n (formEval (Ideal.Quotient.mk _ a) (Ideal.Quotient.mk _ b)
      (Ideal.Quotient.mk _ c) (Ideal.Quotient.mk _ x) (Ideal.Quotient.mk _ y))
  simp only [formEval, ← map_add, ← map_mul, ← map_pow, outputEmbedding, scaleDVR_mk]
  apply congrArg (Ideal.Quotient.mk _)
  ring

/-- Conditional on the split factorization in the reduced quotient, choose w=1
there and lift its opposite input to the original allowed ideal for each actual row. -/
theorem lifted_balanced_selector (π : O) (hπ : Irreducible π) (s n : ℕ)
    (a b c : DVRQuot O (s+(s+n))) (a' u v : (DVRQuot O n)ˣ)
    (huv : IsUnit ((u : DVRQuot O n) - v))
    (split : let red := Ideal.Quotient.factorPow P (show n ≤ s+(s+n) by omega)
             ∀ x y, formEval (red a) (red b) (red c) x y = (a' : DVRQuot O n)*(x-u*y)*(x-v*y)) :
    ∃ sel : dvrIdeal O (s+(s+n)) s → DVRQuot O n,
      (∀ t, Nat.card {x // sel x = t} = residueOrder O^s) ∧
      ∀ x : dvrIdeal O (s+(s+n)) s, ∃ y : dvrIdeal O (s+(s+n)) s,
        formEval a b c x y = outputEmbedding π hπ s n (sel x) := by
  let row := rowReduction π hπ s n
  let f := fun x : DVRQuot O n => (a' : DVRQuot O n)*(1-(v : DVRQuot O n)*↑u⁻¹)*x+
    (a' : DVRQuot O n)*v*↑u⁻¹
  obtain ⟨_,_,bij,witness⟩ := affine_selector a' u v huv
  let e := Equiv.ofBijective f bij
  refine ⟨fun x => e (row x), ?_, ?_⟩
  · intro t
    have c : Nat.card {x // e (row x) = t} = Nat.card {x // row x = e.symm t} :=
      Nat.card_congr (Equiv.subtypeEquivRight (fun _ => e.apply_eq_iff_eq_symm_apply))
    exact c.trans (rowReduction_fibers π hπ s n (e.symm t))
  · intro x
    obtain ⟨z,_,hz⟩ := witness (row x)
    obtain ⟨y,hy⟩ := rowReduction_surjective π hπ s n z
    refine ⟨y,?_⟩
    rw [reduced_form π hπ, hy, split]
    exact congrArg _ hz

end SplitRigidity
