import SplitRigidity.UROPArithmeticCutoff
import SplitRigidity.UROPUnitCover

open Finset NumberField NumberField.InfinitePlace NumberField.mixedEmbedding MeasureTheory
open scoped Classical BigOperators ENNReal NNReal
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits

abbrev RelativePlaces (d : ℕ) := Fin d ⊕ (Fin d ⊕ Fin d)

def displacement {d : ℕ} (x : Fin d→ℝ) : RelativePlaces d→ℝ :=
  Sum.elim (fun _ => 0) (Sum.elim x (fun i => -x i))

private theorem displacement_sum {d : ℕ} (x : Fin d→ℝ) : ∑ i,displacement x i=0 := by
  simp [displacement,Fintype.sum_sum_type]

theorem radius_product {E : Type*} [Field E] [NumberField E] {d : ℕ}
    (places : RelativePlaces d ≃ InfinitePlace E)
    (B : ℝ) (x : Fin d→ℝ) :
    ∏ w : InfinitePlace E, (B*Real.exp (displacement x (places.symm w)))=B^(3*d) := by
  rw [prod_mul_distrib,prod_const,←Real.exp_sum,←places.sum_comp]
  simp [displacement,Fintype.sum_sum_type,show card (univ:Finset (InfinitePlace E))=3*d by
    rw [card_univ,←Fintype.card_congr places];simp [RelativePlaces,Fintype.card_sum];omega]

/-- For the 3d complex places and the balanced opposite dilations, Minkowski
produces a genuine nonzero algebraic integer in the anisotropic window. -/
theorem relative_approximation {E : Type*} [Field E] [NumberField E] {d : ℕ}
    (places : RelativePlaces d ≃ InfinitePlace E) (imag : ∀w : InfinitePlace E, IsComplex w)
    (nr : nrComplexPlaces E=3*d) (nr₀ : nrRealPlaces E=0)
    (B : ℝ) (hB : 0<B)
    (disc : (2:ℝ)^(3*d)*Real.sqrt |(discr E:ℝ)| < Real.pi^(3*d)*B^(6*d))
    (x : Fin d→ℝ) :
    ∃ a : 𝓞 E, a≠0 ∧
      (∀ i, places i (a:E)<B*Real.exp (displacement x i)) ∧
      (∑ i,|(Real.log (places (.inr (.inl i)) (a:E))-
              Real.log (places (.inr (.inr i)) (a:E)))/2-x i|) ≤ 3*d*Real.log B := by
  let f (w : InfinitePlace E) : ℝ≥0 := ⟨B*Real.exp (displacement x (places.symm w)),by positivity⟩
  have mult₂ (w : InfinitePlace E) : mult w=2 := by simp [mult,not_isReal_iff_isComplex.mpr (imag w)]
  have rk : Module.finrank ℚ E=6*d := by have := card_add_two_mul_card_eq_rank (K:=E);omega
  have vol : (volume (convexBodyLT E f)).toReal=Real.pi^(3*d)*B^(6*d) := by
    rw [convexBodyLT_volume,ENNReal.toReal_mul]
    have fac : (convexBodyLTFactor E:ℝ)=Real.pi^(3*d) := by simp [convexBodyLTFactor,nr₀,nr]
    rw [ENNReal.coe_toReal,fac,ENNReal.coe_toReal]
    congr 1
    simp only [mult₂,NNReal.coe_prod,NNReal.coe_pow,prod_pow]
    change (∏ w : InfinitePlace E, B*Real.exp (displacement x (places.symm w)))^2=_
    rw [radius_product places B,←pow_mul]
    congr 1;omega
  have mv : (minkowskiBound E 1).toReal=(2:ℝ)^(3*d)*Real.sqrt |(discr E:ℝ)| := by
    rw [minkowskiBound,volume_fundamentalDomain_fractionalIdealLatticeBasis,volume_fundamentalDomain_latticeBasis]
    simp only [Units.val_one,map_one,Rat.cast_one,ENNReal.ofReal_one,one_mul,mixedEmbedding.finrank,rk,
      ENNReal.toReal_mul,ENNReal.toReal_pow,ENNReal.toReal_inv,ENNReal.toReal_ofNat,ENNReal.coe_toReal,
      Real.coe_sqrt,coe_nnnorm,Int.norm_eq_abs,nr]
    rw [show 6*d=3*d+3*d by omega,pow_add]
    rw [inv_pow]
    have h : (2:ℝ)^(3*d)≠0 := by positivity
    field_simp
  have size : minkowskiBound E 1 < volume (convexBodyLT E f) := by
    by_contra! bad
    have cmp := ENNReal.toReal_mono (minkowskiBound_lt_top E _).ne bad
    rw [mv,vol] at cmp
    linarith
  obtain ⟨a,an,abox⟩ := exists_ne_zero_mem_ringOfIntegers_lt E size
  have bd (i : RelativePlaces d) : places i (a:E)<B*Real.exp (displacement x i) := by
    simpa [f] using abox (places i)
  refine ⟨a,an,bd,?_⟩
  let e (i : RelativePlaces d) := Real.log (places i (a:E))-displacement x i
  have pos (w : InfinitePlace E) : 0<w (a:E) := w.pos_iff.mpr ((Subalgebra.coe_eq_zero _).not.mpr an)
  have upper (i) : e i≤Real.log B := by
    have h := Real.log_le_log (pos _) (bd i).le
    rw [Real.log_mul hB.ne' (Real.exp_pos _).ne',Real.log_exp] at h
    dsimp [e];linarith
  have norm : (1:ℝ) ≤ |Algebra.norm ℚ (a:E)| := by
    rw [←Algebra.coe_norm_int,←Int.cast_one,←Int.cast_abs,Rat.cast_intCast,Int.cast_le]
    exact Int.one_le_abs (Algebra.norm_ne_zero_iff.mpr an)
  have total : 0≤∑ i,e i := by
    have good := Real.log_nonneg norm
    rw [←prod_eq_abs_norm,Real.log_prod _ _ (fun w _ => pow_ne_zero _ (pos w).ne')] at good
    simp only [mult₂,Real.log_pow,Nat.cast_ofNat,←mul_sum] at good
    rw [←places.sum_comp (fun w => Real.log (w (a:E)))] at good
    simp only [e,sum_sub_distrib,displacement_sum,sub_zero]
    linarith
  have logB : 0≤Real.log B := by
    by_contra! bad
    have all := sum_le_sum (s:=univ) (fun i _ => upper i)
    simp only [sum_const,card_univ,nsmul_eq_mul] at all
    letI : Nonempty (RelativePlaces d) := ⟨places.symm (Classical.choice inferInstance)⟩
    have cardpos : (0:ℝ)<Fintype.card (RelativePlaces d) := by exact_mod_cast Fintype.card_pos
    nlinarith [mul_neg_of_pos_of_neg cardpos bad]
  have absbd (i) : |e i|≤2*Real.log B-e i := by
    rw [abs_le];constructor <;> linarith [upper i]
  have full := sum_le_sum (s:=univ) (fun i _ => absbd i)
  rw [sum_sub_distrib,sum_const,card_univ,nsmul_eq_mul] at full
  have sizeplaces : Fintype.card (RelativePlaces d)=3*d := by simp [RelativePlaces,Fintype.card_sum];omega
  rw [sizeplaces,Nat.cast_mul,Nat.cast_ofNat] at full
  have parts (i : Fin d) :
      |(Real.log (places (.inr (.inl i)) (a:E)) - Real.log (places (.inr (.inr i)) (a:E)))/2-x i|
      ≤ (|e (.inr (.inl i))|+|e (.inr (.inr i))|)/2 := by
    have id : (Real.log (places (.inr (.inl i)) (a:E))-Real.log (places (.inr (.inr i)) (a:E)))/2-x i
      =(e (.inr (.inl i))-e (.inr (.inr i)))/2 := by simp [e,displacement];ring
    rw [id,abs_div,abs_of_nonneg (by norm_num : (0:ℝ)≤2)]
    exact div_le_div_of_nonneg_right (abs_sub ..) (by norm_num)
  have bound := sum_le_sum (s:=univ) (fun i _ => parts i)
  simp only [div_eq_mul_inv,←sum_mul,sum_add_distrib] at bound
  simp only [Fintype.sum_sum_type] at full
  have first : 0≤∑ i : Fin d,|e (Sum.inl i)| := sum_nonneg fun _ _ => abs_nonneg _
  simp only [Fintype.sum_sum_type] at total
  simp only [div_eq_mul_inv]
  linarith

end SplitRigidity.UROP.UnitOrbits
