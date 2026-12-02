import Mathlib.NumberTheory.NumberField.InfinitePlace.TotallyRealComplex
import Mathlib.Algebra.Polynomial.SpecificDegree
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.Tactic

open NumberField NumberField.InfinitePlace Polynomial Complex
open scoped Polynomial Classical
noncomputable section
namespace SplitRigidity.UROP.CubicField

def poly (R : Type*) [CommRing R] : R[X] := X^3+X+1

theorem deg (K : Type*) [Field K] : (poly K).natDegree=3 := by
  unfold poly;compute_degree!

theorem root_rel {K : Type*} [Field K] :
    (AdjoinRoot.root (poly K))^3+AdjoinRoot.root (poly K)+1=0 := by
  simpa [poly] using AdjoinRoot.eval₂_root (poly K)

theorem rational_irreducible : Irreducible (poly ℚ) := by
  apply Polynomial.irreducible_of_degree_le_three_of_not_isRoot (by simp [deg])
  intro x hx
  have eq : x^3+x+1=0 := by simpa [IsRoot,poly] using hx
  have intg : IsIntegral ℤ x := ⟨poly ℤ,by unfold poly;monicity!,by simpa [poly] using eq⟩
  obtain ⟨a,ha⟩ := IsIntegrallyClosed.algebraMap_eq_of_integral intg
  change (a:ℚ)=x at ha
  subst x
  have eq' : a^3+a+1=0 := by exact_mod_cast eq
  rcases le_or_gt 0 a with pos|neg
  · nlinarith [pow_nonneg pos 3]
  · have h : 0≤(-a)^3 := pow_nonneg (by omega) 3
    by_cases h' : a = -1
    · subst a;norm_num at eq'
    · nlinarith [show a≤ -2 by omega]

private theorem real_root : ∃! x : ℝ,x^3+x+1=0 := by
  let f := fun x : ℝ=>x^3+x+1
  have h := intermediate_value_Icc (show (-1:ℝ)≤0 by norm_num) (f:=f) (by fun_prop)
  obtain ⟨r,_,hr⟩ := h (show 0∈Set.Icc (f (-1)) (f 0) by norm_num [f])
  refine ⟨r,hr,?_⟩
  intro z hz
  change r^3+r+1=0 at hr
  have : (z-r)*(z^2+z*r+r^2+1)=0 := by linear_combination hz-hr
  have hp : 0<z^2+z*r+r^2+1 := by nlinarith [sq_nonneg (z+r),sq_nonneg z,sq_nonneg r]
  exact sub_eq_zero.mp ((mul_eq_zero.mp this).resolve_right hp.ne')

private def realPlaceEquiv (K : Type*) [Field K] :
    {w : InfinitePlace K // IsReal w} ≃ (K→+*ℝ) :=
  (mkReal (K:=K)).symm.trans
    { toFun := fun a => a.property.embedding
      invFun := fun b => ⟨Complex.ofRealHom.comp b,by ext x;simp⟩
      left_inv := fun a => Subtype.ext (RingHom.ext (fun x => a.property.coe_embedding_apply x))
      right_inv := fun _ => RingHom.ext (fun _=>rfl) }

private def extensionEquiv (K : Type*) [Field K] :
    (AdjoinRoot (poly K)→+*ℝ) ≃ (K→+*ℝ) := by
  let r := real_root.exists.choose
  have hr : r^3+r+1=0 := real_root.exists.choose_spec
  let lift (f : K→+*ℝ) := AdjoinRoot.lift f r (show (poly K).eval₂ f r=0 by simpa [poly] using hr)
  refine ⟨fun φ => φ.comp (AdjoinRoot.of _), lift,?_,fun f=>AdjoinRoot.lift_comp_of _⟩
  intro φ
  let ψ := φ.comp (AdjoinRoot.of (poly K))
  have val : φ (AdjoinRoot.root (poly K))=r := real_root.unique (by simpa using congrArg φ (root_rel (K:=K))) hr
  apply RingHom.ext
  intro a
  induction a using AdjoinRoot.induction_on with
  | ih p =>
    change AdjoinRoot.lift ψ r _ (AdjoinRoot.mk _ p)=φ (AdjoinRoot.mk _ p)
    rw [AdjoinRoot.lift_mk,← AdjoinRoot.aeval_eq]
    change _=φ (p.eval₂ (AdjoinRoot.of _) (AdjoinRoot.root _))
    rw [Polynomial.hom_eval₂,val]

theorem signature_basic (K : Type*) [Field K] [NumberField K] [Fact (Irreducible (poly K))]
    [NumberField (AdjoinRoot (poly K))] :
    nrRealPlaces (AdjoinRoot (poly K))=nrRealPlaces K := by
  exact Fintype.card_congr (((realPlaceEquiv _).trans (extensionEquiv K)).trans (realPlaceEquiv K).symm)

theorem degree_three (K : Type*) [Field K] : Module.finrank K (AdjoinRoot (poly K))=3 :=
  finrank_quotient_span_eq_natDegree.trans (deg K)

/-- Over a totally real field, a root would embed the rational cubic field
in a totally real field. Its unique real place contradicts its degree three. -/
theorem irreducible (K : Type*) [Field K] [NumberField K] [IsTotallyReal K] :
    Irreducible (poly K) := by
  letI : Fact (Irreducible (poly ℚ)) := ⟨rational_irreducible⟩
  apply Polynomial.irreducible_of_degree_le_three_of_not_isRoot (by simp [deg])
  intro x hx
  let φ : AdjoinRoot (poly ℚ) →+* K := AdjoinRoot.lift (algebraMap ℚ K) x
    (by simpa [poly,IsRoot] using hx)
  letI := φ.toAlgebra
  letI := IsTotallyReal.of_algebra (AdjoinRoot (poly ℚ)) K
  have eq := (IsTotallyReal.finrank (K:=AdjoinRoot (poly ℚ)))
  rw [signature_basic,← IsTotallyReal.finrank (K:=ℚ),Module.finrank_self,degree_three] at eq
  omega

section
variable (K : Type*) [Field K] [NumberField K] [IsTotallyReal K]

scoped instance irreducibleFact : Fact (Irreducible (poly K)) := ⟨irreducible K⟩

abbrev Extension := AdjoinRoot (poly K)

scoped instance cubicNumberField : NumberField (Extension K) where
  to_charZero := charZero_of_injective_algebraMap (algebraMap K _).injective
  to_finiteDimensional := by
    letI : Module.Finite K (Extension K) := (AdjoinRoot.powerBasis (irreducible K).ne_zero).finite
    convert Module.Finite.trans (R:=ℚ) K (Extension K)

/-- Each real place of the base has one real and one conjugate pair of extensions. -/
theorem signature :
    nrRealPlaces (Extension K)=Module.finrank ℚ K ∧
    nrComplexPlaces (Extension K)=Module.finrank ℚ K := by
  have real := (signature_basic K).trans (IsTotallyReal.finrank (K:=K)).symm
  have tower := Module.finrank_mul_finrank ℚ K (Extension K)
  have pl := card_add_two_mul_card_eq_rank (K:=Extension K)
  rw [show Module.finrank K (Extension K)=3 from degree_three K] at tower
  change nrRealPlaces (Extension K)=_ at real
  exact ⟨real,by omega⟩

theorem real_embedding : Nonempty (Extension K→+*ℝ) := by
  have pos : 0<nrRealPlaces (Extension K) := (signature K).1.symm ▸ Module.finrank_pos
  obtain ⟨w⟩ := Fintype.card_pos_iff.mp pos
  exact ⟨w.val.embedding_of_isReal w.property⟩

end
end SplitRigidity.UROP.CubicField
