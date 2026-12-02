import SplitRigidity.UROPEisensteinReturns

open Finset NumberField NumberField.InfinitePlace
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits

attribute [local instance] instDecidableEqEisOrderRingOfIntegers

/-- The occupied-orbit identity with the full quadratic image on the real
copy of the same algebraic-integer box, for any chosen real embedding. -/
theorem real_mixed_signature_return_identity {K : Type*} [Field K] [NumberField K]
    {d : ℕ} (hd : 0<d) (realPlaces : Fin d ≃ {w : InfinitePlace K // IsReal w})
    (complexPlaces : Fin d ≃ {w : InfinitePlace K // IsComplex w})
    (ι : K →+* ℝ) {T : ℝ} (hT : 0<T) :
    let C := inputBox K T
    let A := C.image (fun a : 𝓞 K => ι (a:K))
    let S := image₂ encode C C
    let U := (inventory_finite complexPlaces (d*cutoff T)).toFinset
    let o := ((S.erase 0).image (label conjugate)).card
    (∑ z∈S.erase 0,(1:ℝ)/(targets S U z).card)=(o:ℝ) ∧
      (image₂ (fun x y => x^2+x*y+y^2) A A).card ≤1+o := by
  obtain ⟨orbit,full⟩ := mixed_signature_return_identity hd realPlaces complexPlaces hT
  refine ⟨orbit,?_⟩
  let f := ι.comp (algebraMap (𝓞 K) K)
  let C := inputBox K T
  have image : (image₂ (fun x y=>x^2+x*y+y^2) C C).image f =
      image₂ (fun x y=>x^2+x*y+y^2) (C.image f) (C.image f) :=
    image_image₂_distrib (fun x y => by simp)
  have inj : Function.Injective f := ι.injective.comp (FaithfulSMul.algebraMap_injective (𝓞 K) K)
  change (image₂ (fun x y=>x^2+x*y+y^2) (C.image f) (C.image f)).card≤_
  rw [←image,card_image_of_injective _ inj]
  exact full

end SplitRigidity.UROP.UnitOrbits
