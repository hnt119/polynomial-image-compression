import SplitRigidity.Reduction
import SplitRigidity.Coarea

/-! Finite maximum and mass comparisons for the central residue block. -/
open Finset
open scoped BigOperators Classical
namespace SplitRigidity
noncomputable section

theorem fiberMax_le_of_forall {X : Type*} [Fintype X] (F : X→X→X) (a b : X→ℝ)
    (t : X) {c : ℝ} (hc : 0≤c) (bound : ∀ x y, F x y=t → a x*b y≤c) :
    fiberMax F a b t ≤ c := by
  calc
    _ ≤ (Real.toNNReal c : ℝ) := NNReal.coe_le_coe.mpr (Finset.sup_le fun (p : X×X) hp =>
      Real.toNNReal_mono (bound p.1 p.2 (mem_filter.mp hp).2))
    _ = _ := Real.coe_toNNReal _ hc

/-- Maximum of a nonnegative weight on each fiber of a finite map. -/
def fiberWeight {X Y : Type*} [Fintype X] (r : X→Y) (a : X→ℝ) (y : Y) : ℝ :=
  rowMax (fun x t => r x=t) a y

theorem le_fiberWeight {X Y : Type*} [Fintype X] (r : X→Y) (a : X→ℝ) (x : X) :
    a x ≤ fiberWeight r a (r x) :=
  (Real.le_coe_toNNReal _).trans (NNReal.coe_le_coe.mpr (Finset.le_sup (s:=univ.filter (fun z => r z=r x)) (f:=fun z => Real.toNNReal (a z)) (mem_filter.mpr ⟨mem_univ x,rfl⟩)))

theorem fiberWeight_attained {X Y : Type*} [Fintype X] (r : X→Y) (sur : Function.Surjective r)
    (a : X→ℝ) (ha : ∀ x, 0≤a x) (y : Y) : ∃ x, r x=y ∧ fiberWeight r a y=a x := by
  obtain ⟨x,hx⟩ := sur y
  obtain ⟨z,hz,h⟩ := exists_mem_eq_sup (univ.filter (fun x => r x=y))
    ⟨x,mem_filter.mpr ⟨mem_univ _,hx⟩⟩ (fun x => Real.toNNReal (a x))
  exact ⟨z,(mem_filter.mp hz).2,(congrArg NNReal.toReal h).trans (Real.coe_toNNReal _ (ha _))⟩

theorem sum_le_fiberWeight {X Y : Type*} [Fintype X] [Fintype Y] (r : X→Y)
    (n : ℕ) (size : ∀ y, Nat.card {x // r x=y}=n) (a : X→ℝ) :
    ∑ x,a x ≤ n*∑ y,fiberWeight r a y := by
  classical
  have pull := sum_fiberwise_of_maps_to (s:=univ) (t:=univ) (g:=r) (fun _ _ => mem_univ _) a
  rw [←pull,mul_sum]
  apply sum_le_sum
  intro y _
  have sz : (univ.filter fun x => r x=y).card=n := by
    rw [←Fintype.card_subtype,←Nat.card_eq_fintype_card]
    exact size _
  calc
    _ ≤ ∑ _x∈univ.filter (fun x => r x=y),fiberWeight r a y := by
      apply sum_le_sum
      intro x hx
      exact (mem_filter.mp hx).2 ▸ le_fiberWeight r a x
    _ = _ := by simp [sz]

/-- Independence of the two discarded digits gives a single pair of original
witnesses for each reduced pair of maximum weights. -/
theorem fiberMax_reduced_le {X B Y : Type*} [Fintype X] [Fintype B] [Fintype Y]
    (r : B→Y) (sur : Function.Surjective r) (inc : B→X) (e : Y→X)
    (F : X→X→X) (f : Y→Y→Y) (compat : ∀ x y, F (inc x) (inc y)=e (f (r x) (r y)))
    (a b : X→ℝ) (ha : ∀ x,0≤a x) (hb : ∀ y,0≤b y) (t : Y) :
    fiberMax f (fiberWeight r (a ∘ inc)) (fiberWeight r (b ∘ inc)) t ≤ fiberMax F a b (e t) := by
  apply fiberMax_le_of_forall _ _ _ _ (NNReal.coe_nonneg _)
  intro x y h
  obtain ⟨u,hu,au⟩ := fiberWeight_attained r sur (a ∘ inc) (fun z => ha _) x
  obtain ⟨v,hv,bv⟩ := fiberWeight_attained r sur (b ∘ inc) (fun z => hb _) y
  have eq : F (inc u) (inc v)=e t := by rw [compat,hu,hv,h]
  rw [au,bv,←eq]
  exact selected_le_fiberMax F a b _ _

variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]

/-- The actual central fiber comparison at k=n+2, including n=0. -/
theorem central_max_bound (π : O) (hπ : Irreducible π) (n : ℕ)
    [Fintype (DVRQuot O (1+(1+n)))] [Fintype (DVRQuot O n)]
    (a b c : DVRQuot O (1+(1+n))) (α β : DVRQuot O (1+(1+n)) → ℝ)
    (hα : ∀ x,0≤α x) (hβ : ∀ y,0≤β y) (t : DVRQuot O n) :
    let r := rowReduction π hπ 1 n
    let red := Ideal.Quotient.factorPow (IsLocalRing.maximalIdeal O) (show n≤1+(1+n) by omega)
    fiberMax (formEval (red a) (red b) (red c)) (fiberWeight r (fun x => α x.val))
      (fiberWeight r (fun y => β y.val)) t ≤ fiberMax (formEval a b c) α β (outputEmbedding π hπ 1 n t) := by
  apply fiberMax_reduced_le (rowReduction π hπ 1 n) (rowReduction_surjective π hπ 1 n)
    Subtype.val (outputEmbedding π hπ 1 n) _ _ _ α β hα hβ t
  exact reduced_form π hπ 1 n a b c

end
end SplitRigidity
