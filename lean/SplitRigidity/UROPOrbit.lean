import SplitRigidity.Counting
import Mathlib.RingTheory.Ideal.Span

open Finset
open scoped Classical
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits
variable {R : Type*} [CommRing R] [IsDomain R]

def relNorm (τ : R ≃+* R) (z : R) := z*τ z

def label (τ : R ≃+* R) (z : R) := (Ideal.span ({z} : Set R),relNorm τ z)

theorem label_eq_iff (τ : R ≃+* R) {x y : R} (hx : x≠0) :
    label τ x=label τ y ↔ ∃ u : Rˣ, relNorm τ u.val=1 ∧ x*u.val=y := by
  constructor
  · intro he
    have ideal : Ideal.span ({x}:Set R)=Ideal.span ({y}:Set R) := congrArg Prod.fst he
    obtain ⟨u,rfl⟩ := Ideal.span_singleton_eq_span_singleton.mp ideal
    refine ⟨u,?_,rfl⟩
    have norms : x*τ x = x*u.val*τ (x*u.val) := congrArg Prod.snd he
    rw [map_mul] at norms
    apply mul_left_cancel₀ (mul_ne_zero hx (fun h => hx (τ.injective (h.trans (map_zero τ).symm))))
    unfold relNorm
    calc
      _ = x*u.val*(τ x*τ u.val) := by ring
      _ = _ := by rw [←norms,mul_one]
  · rintro ⟨u,hn,rfl⟩
    apply Prod.ext (Ideal.span_singleton_eq_span_singleton.mpr ⟨u,rfl⟩)
    change x*τ x=x*u.val*τ (x*u.val)
    rw [map_mul]
    change u.val*τ u.val=1 at hn
    linear_combination -x*τ x*hn

/-- Distinct targets in the input set, under a finite set of candidate units. -/
def targets (S : Finset R) (U : Finset Rˣ) (x : R) := (U.image (fun u => x*u.val))∩S

/-- Include any finite set of norm-one candidates that exhausts actual returns.
The conclusion counts each occupied nonzero orbit once and bounds the entire norm image. -/
theorem reciprocal_returns (τ : R ≃+* R) (S : Finset R) (U : Finset Rˣ)
    (normOne : ∀ u∈U,relNorm τ u.val=1)
    (exhausts : ∀ x∈S, x≠0 → ∀ u : Rˣ, relNorm τ u.val=1 → x*u.val∈S → u∈U) :
    let S' := S.erase 0
    let o := (S'.image (label τ)).card
    (∑ x∈S',(1:ℝ)/(targets S U x).card)=(o:ℝ) ∧ (S.image (relNorm τ)).card≤1+o := by
  let S' := S.erase 0
  let labels := S'.image (label τ)
  have same (x : R) (hx : x∈S') : targets S U x = S'.filter (fun y => label τ y=label τ x) := by
    have nx := (mem_erase.mp hx).1
    have mx := (mem_erase.mp hx).2
    ext y
    constructor
    · intro hy
      obtain ⟨⟨u,hu,rfl⟩,inside⟩ := (mem_image.mp (mem_inter.mp hy).1), (mem_inter.mp hy).2
      exact mem_filter.mpr ⟨mem_erase.mpr ⟨mul_ne_zero nx u.ne_zero,inside⟩,
        ((label_eq_iff τ nx).mpr ⟨u,normOne _ hu,rfl⟩).symm⟩
    · intro hy
      obtain ⟨inside,he⟩ := mem_filter.mp hy
      obtain ⟨u,hn,rfl⟩ := (label_eq_iff τ nx).mp he.symm
      have m := (mem_erase.mp inside).2
      exact mem_inter.mpr ⟨mem_image.mpr ⟨u,exhausts x mx nx u hn m,rfl⟩,m⟩
  constructor
  · exact (sum_congr rfl (fun x hx => by rw [same x hx])).trans (reciprocal_fibers S' (label τ))
  · change (S.image (relNorm τ)).card ≤ 1+labels.card
    have sub : S.image (relNorm τ) ⊆ insert 0 (labels.image Prod.snd) := by
      rintro v hv
      obtain ⟨x,hx,rfl⟩ := mem_image.mp hv
      by_cases hz : x=0
      · simp [hz,relNorm]
      · exact mem_insert_of_mem (mem_image.mpr ⟨label τ x,mem_image_of_mem _ (mem_erase.mpr ⟨hz,hx⟩),rfl⟩)
    have upper := (card_le_card sub).trans (card_insert_le ..)
    have last : (labels.image Prod.snd).card≤labels.card := card_image_le
    omega

end SplitRigidity.UROP.UnitOrbits
