import SplitRigidity.UROPRelativeCovolume
import SplitRigidity.UROPEisensteinReturns
import Mathlib.NumberTheory.NumberField.InfinitePlace.TotallyRealComplex
import Mathlib.NumberTheory.NumberField.InfinitePlace.Ramification

open Finset NumberField NumberField.InfinitePlace Complex
open scoped Classical BigOperators ComplexConjugate
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits.EisensteinField
variable {K : Type*} [Field K]

/-- The field K(ω), in its basis 1,ω. The real embedding of K excludes a root
of X²+X+1 and makes its quadratic algebra a field. -/
abbrev Ext (K : Type*) [Field K] := EisOrder K

private def realMap (σ : K→+*ℝ) : Ext K→+*EisOrder ℝ where
  toFun z := ⟨σ z.re,σ z.im⟩
  map_one' := by apply QuadraticAlgebra.ext <;> simp [QuadraticAlgebra.re_one,QuadraticAlgebra.im_one]
  map_zero' := by apply QuadraticAlgebra.ext <;> simp
  map_add' _ _ := by apply QuadraticAlgebra.ext <;> simp
  map_mul' _ _ := by apply QuadraticAlgebra.ext <;> simp

scoped instance instField [Fact (Nonempty (K→+*ℝ))] : Field (Ext K) :=
  letI : IsDomain (EisOrder ℝ) := domain_of_ordered
  let σ := Classical.choice (Fact.out (p:=Nonempty (K→+*ℝ)))
  letI : IsDomain (Ext K) := Function.Injective.isDomain (realMap σ) (fun _ _ h =>
    QuadraticAlgebra.ext (σ.injective (congrArg QuadraticAlgebra.re h)) (σ.injective (congrArg QuadraticAlgebra.im h)))
  fieldOfFiniteDimensional K (Ext K)

variable [Fact (Nonempty (K→+*ℝ))]
open scoped EisensteinField

scoped instance instCharZero [CharZero K] : CharZero (Ext K) :=
  ⟨fun a b h => by
    have eq : (a:K)=b := congrArg QuadraticAlgebra.re h
    exact_mod_cast eq⟩

scoped instance instNumberField [NumberField K] : NumberField (Ext K) where
  to_charZero := inferInstance
  to_finiteDimensional := by
    convert Module.Finite.trans (R:=ℚ) K (Ext K)
    exact Subsingleton.elim _ _

def theta : Ext K := ⟨0,1⟩

private theorem theta_eq : (theta : Ext K)^2+theta+1=0 := by
  apply QuadraticAlgebra.ext <;> simp [theta,pow_two,QuadraticAlgebra.re_one,QuadraticAlgebra.im_one]

private theorem theta_int : IsIntegral ℤ (theta : Ext K) := by
  refine ⟨Polynomial.X^2+Polynomial.X+1,?_,?_⟩
  · monicity!
  · simpa using (theta_eq (K:=K))

private abbrev ζ := Balanced.omega
private theorem complex_root : ζ^2+ζ+1=0 := by
  apply Complex.ext <;> simp [Balanced.omega,pow_two,Complex.mul_re,Complex.mul_im] <;>
    nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ)≤3)]

private theorem sum_zeta : ζ+conj ζ= -1 := by apply Complex.ext <;> norm_num [Balanced.omega]

private theorem zeta_distinct : ζ≠conj ζ := by
  intro he
  have eq := congrArg Complex.im he
  simp [Balanced.omega] at eq
  nlinarith [Real.sqrt_pos.mpr (by norm_num : 0<(3:ℝ))]

def plus (w : InfinitePlace K) : Ext K→+*ℂ where
  toFun z := w.embedding z.re+ζ*w.embedding z.im
  map_one' := by simp [QuadraticAlgebra.re_one,QuadraticAlgebra.im_one]
  map_zero' := by simp
  map_add' x y := by simp;ring
  map_mul' x y := by
    simp
    linear_combination -(w.embedding x.im*w.embedding y.im)*complex_root

def minus (w : InfinitePlace K) : Ext K→+*ℂ := (plus w).comp conjugate.toRingHom

omit [Fact (Nonempty (K→+*ℝ))] in
private theorem minus_formula (w : InfinitePlace K) (z : Ext K) :
    minus w z=w.embedding z.re+conj ζ*w.embedding z.im := by
  change w.embedding (z.re-z.im)+ζ*w.embedding (-z.im)=_
  rw [map_sub,map_neg]
  linear_combination -(w.embedding z.im)*sum_zeta

private theorem base_plus (w : InfinitePlace K) : (plus w).comp (algebraMap K (Ext K))=w.embedding := by
  ext x;change w.embedding x+ζ*w.embedding 0=_;simp
private theorem base_minus (w : InfinitePlace K) : (minus w).comp (algebraMap K (Ext K))=w.embedding := by
  ext x;change minus w (algebraMap K (Ext K) x)=_;rw [minus_formula,QuadraticAlgebra.algebraMap_eq];simp

omit [Fact (Nonempty (K→+*ℝ))] in
private theorem root_plus (w : InfinitePlace K) : plus w theta=ζ := by change w.embedding 0+ζ*w.embedding 1=_;simp
omit [Fact (Nonempty (K→+*ℝ))] in
private theorem root_minus (w : InfinitePlace K) : minus w theta=conj ζ := by rw [minus_formula];simp [theta]

omit [Fact (Nonempty (K→+*ℝ))] in
private theorem conjugate_plus_on_real (w : InfinitePlace K) (hr : IsReal w) (z : Ext K) :
    plus w (conjugate z)=conj (plus w z) := by
  have h (a:K) : conj (w.embedding a)=w.embedding a :=
    (congrArg conj (embedding_of_isReal_apply hr a).symm).trans
      ((Complex.conj_ofReal _).trans (embedding_of_isReal_apply hr _))
  change minus w z=conj (w.embedding z.re+ζ*w.embedding z.im)
  rw [minus_formula,map_add,map_mul,h,h]

private theorem scalar_decomposition (z : Ext K) : algebraMap K (Ext K) z.re + theta*algebraMap K (Ext K) z.im=z := by
  apply QuadraticAlgebra.ext <;> simp [theta,QuadraticAlgebra.algebraMap_eq]

private theorem split_roots (φ : Ext K→+*ℂ) : φ theta=ζ ∨ φ theta=conj ζ := by
  have h := congrArg φ (theta_eq (K:=K))
  simp only [map_add,map_pow,map_one,map_zero] at h
  have prod : ζ*conj ζ=1 := by linear_combination ζ*sum_zeta-complex_root
  have zero : (φ theta-ζ)*(φ theta-conj ζ)=0 := by linear_combination h-(φ theta)*sum_zeta+prod
  exact (mul_eq_zero.mp zero).imp sub_eq_zero.mp sub_eq_zero.mp

/-- The quadratic extension has no real embeddings. -/
scoped instance instImag [NumberField K] : IsTotallyComplex (Ext K) where
  isComplex w := isComplex_iff.mpr (by
    intro real
    have sees := congrArg (fun f : Ext K→+*ℂ => f theta) (ComplexEmbedding.isReal_iff.mp real)
    change conj (w.embedding theta)=w.embedding theta at sees
    rcases split_roots w.embedding with h|h
    · rw [h] at sees;exact zeta_distinct sees.symm
    · rw [h] at sees;simp only [Complex.conj_conj] at sees;exact zeta_distinct sees)

def degree_two : Module.finrank K (Ext K)=2 := by
  rw [Module.finrank_eq_card_basis (QuadraticAlgebra.basis (-1:K) (-1))];simp

private theorem plus_ne_minus {w : InfinitePlace K} (hc : IsComplex w) :
    InfinitePlace.mk (plus w)≠InfinitePlace.mk (minus w) := by
  intro eq
  rcases mk_eq_iff.mp eq with same|same
  · exact zeta_distinct (by simpa only [root_plus,root_minus] using congrArg (fun f:Ext K→+*ℂ => f theta) same)
  · apply (isComplex_iff.mp hc) (ComplexEmbedding.isReal_iff.mpr ?_)
    ext z
    have r := congrArg (fun f : Ext K→+*ℂ => f (algebraMap K (Ext K) z)) same
    change conj (plus w (algebraMap K (Ext K) z))=minus w (algebraMap K (Ext K) z) at r
    change conj (((plus w).comp (algebraMap K (Ext K))) z)=((minus w).comp (algebraMap K (Ext K))) z at r
    rwa [base_plus,base_minus] at r

private def location {d : ℕ} (r : Fin d≃{w : InfinitePlace K // IsReal w})
    (c : Fin d≃{w : InfinitePlace K // IsComplex w}) : RelativePlaces d→InfinitePlace (Ext K) :=
  Sum.elim (fun i => InfinitePlace.mk (plus (r i).val))
    (Sum.elim (fun i => InfinitePlace.mk (plus (c i).val)) (fun i => InfinitePlace.mk (minus (c i).val)))

private theorem location_injective {d : ℕ} (r : Fin d≃{w : InfinitePlace K // IsReal w})
    (c : Fin d≃{w : InfinitePlace K // IsComplex w}) : Function.Injective (location r c) := by
  intro a b eq
  have base := congrArg (fun w : InfinitePlace (Ext K) => w.comap (algebraMap K (Ext K))) eq
  have mixed (i j : Fin d) : (r i).val≠(c j).val :=
    fun h => (not_isReal_iff_isComplex.mpr (c j).property) (h ▸ (r i).property)
  have ri {i j : Fin d} (h : (r i).val=(r j).val) := r.injective (Subtype.ext h)
  have ci {i j : Fin d} (h : (c i).val=(c j).val) := c.injective (Subtype.ext h)
  rcases a with i|i|i <;> rcases b with j|j|j <;>
    simp only [location,Sum.elim_inl,Sum.elim_inr,comap_mk,base_plus,base_minus,mk_embedding] at base eq
  · rw [ri base]
  · exact (mixed _ _ base).elim
  · exact (mixed _ _ base).elim
  · exact (mixed _ _ base.symm).elim
  · rw [ci base]
  · rw [ci base] at eq
    exact (plus_ne_minus (c j).property eq).elim
  · exact (mixed _ _ base.symm).elim
  · rw [ci base] at eq
    exact (plus_ne_minus (c j).property eq.symm).elim
  · rw [ci base]

private theorem complex_count [NumberField K] {d : ℕ} (r : Fin d≃{w : InfinitePlace K // IsReal w})
    (c : Fin d≃{w : InfinitePlace K // IsComplex w}) : nrComplexPlaces (Ext K)=3*d := by
  have nr : nrRealPlaces K=d := by simpa using (Fintype.card_congr r).symm
  have nc : nrComplexPlaces K=d := by simpa using (Fintype.card_congr c).symm
  have rk := card_add_two_mul_card_eq_rank (K:=K)
  have tower := Module.finrank_mul_finrank ℚ K (Ext K)
  have dim := IsTotallyComplex.finrank (Ext K)
  rw [degree_two] at tower
  have rkE : Module.finrank ℚ (Ext K)=2*nrComplexPlaces (Ext K) := by
    convert dim using 1
    congr 1; exact Subsingleton.elim _ _
  rw [rkE] at tower
  omega

private def locations [NumberField K] {d : ℕ} (r : Fin d≃{w : InfinitePlace K // IsReal w})
    (c : Fin d≃{w : InfinitePlace K // IsComplex w}) : RelativePlaces d ≃ InfinitePlace (Ext K) :=
  Equiv.ofBijective (location r c) ((Fintype.bijective_iff_injective_and_card _).mpr
    ⟨location_injective r c,by simp [RelativePlaces,card_eq_nrRealPlaces_add_nrComplexPlaces,complex_count r c];omega⟩)

private theorem fixed_scalar (z : Ext K) (hz : conjugate z=z) :
    algebraMap K (Ext K) z.re=z := by
  have i : z.re-z.im=z.re := congrArg QuadraticAlgebra.re hz
  have nul : z.im=0 := by linear_combination -i
  apply QuadraticAlgebra.ext
  · rfl
  · exact nul.symm

private theorem ints_fixed [NumberField K] (a : 𝓞 (Ext K))
    (he : RingOfIntegers.mapRingEquiv conjugate a=a) :
    ∃b : 𝓞 K, RingOfIntegers.mapRingHom (algebraMap K (Ext K)) b=a := by
  have eq : conjugate (a:Ext K)=a := congrArg Subtype.val he
  have scalar := fixed_scalar _ eq
  have integral : IsIntegral ℤ (a.val.re) := (isIntegral_algebraMap_iff (algebraMap K (Ext K)).injective).mp (scalar.symm ▸ a.property)
  exact ⟨⟨a.val.re,integral⟩,Subtype.ext scalar⟩

def pairing [NumberField K] {d : ℕ} (r : Fin d≃{w : InfinitePlace K // IsReal w})
    (c : Fin d≃{w : InfinitePlace K // IsComplex w}) : RelativePairing K (Ext K) d where
  realPlaces := r
  complexPlaces := c
  places := locations r c
  imag := IsTotallyComplex.isComplex
  complexCount := complex_count r c
  realCount := IsTotallyComplex.nrRealPlaces_eq_zero (Ext K)
  conjugation := RingOfIntegers.mapRingEquiv conjugate
  inclusion := RingOfIntegers.mapRingHom (algebraMap K (Ext K))
  norm_descends a := ints_fixed _ (by
    apply Subtype.ext
    change conjugate ((a:Ext K)*conjugate (a:Ext K))=(a:Ext K)*conjugate (a:Ext K)
    rw [map_mul,show conjugate (conjugate (a:Ext K))=a by apply QuadraticAlgebra.ext <;> simp [conjugate],mul_comm])
  base_real i b := by
    change ‖((plus (r i).val).comp (algebraMap K (Ext K))) (b:K)‖=_
    rw [base_plus,norm_embedding_eq]
  base_complex i b := by
    change ‖((plus (c i).val).comp (algebraMap K (Ext K))) (b:K)‖=_
    rw [base_plus,norm_embedding_eq]
  over_real i a := by
    change ‖plus (r i).val (conjugate (a:Ext K))‖=‖plus (r i).val (a:Ext K)‖
    rw [conjugate_plus_on_real _ (r i).property,Complex.norm_conj]
  over_complex _ _ := rfl

def eisenstein [NumberField K] {d : ℕ} (r : Fin d≃{w : InfinitePlace K // IsReal w})
    (c : Fin d≃{w : InfinitePlace K // IsComplex w}) : RelativeEisenstein (pairing r c) where
  root := ⟨theta,theta_int⟩
  root_eq := Subtype.ext theta_eq
  conjugate_root := by
    apply Subtype.ext
    change conjugate (theta : Ext K)= -1-theta
    apply QuadraticAlgebra.ext <;> simp [theta,conjugate,QuadraticAlgebra.re_one,QuadraticAlgebra.im_one]
  involution a := by
    apply Subtype.ext
    change conjugate (conjugate (a:Ext K))=a
    apply QuadraticAlgebra.ext <;> simp [conjugate]
  fixed_descends := ints_fixed

end SplitRigidity.UROP.UnitOrbits.EisensteinField
