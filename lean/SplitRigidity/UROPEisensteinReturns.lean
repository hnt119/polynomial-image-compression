import SplitRigidity.UROPEisensteinOrder
import SplitRigidity.UROPArithmeticCutoff
import SplitRigidity.UROPBalancedField

open Finset NumberField NumberField.InfinitePlace Complex
open scoped ComplexConjugate Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits
variable {K : Type*} [Field K] [NumberField K]

local instance : DecidableEq (EisOrder (𝓞 K)) := Classical.decEq _

private abbrev ζ := Balanced.omega

private theorem zeta_eq : ζ^2+ζ+1=0 := by
  apply Complex.ext <;> simp [Balanced.omega,pow_two,Complex.mul_re,Complex.mul_im] <;>
    nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ)≤3)]

private theorem zeta_sum : ζ+conj ζ = -1 := by
  apply Complex.ext <;> norm_num [Balanced.omega]

private theorem zeta_norm : ‖ζ‖=1 := by
  have ns := Complex.sq_norm ζ
  rw [Complex.normSq_apply] at ns
  change ‖ζ‖^2=(-1/2)*(-1/2)+(Real.sqrt 3/2)*(Real.sqrt 3/2) at ns
  nlinarith [norm_nonneg ζ,Real.sq_sqrt (by norm_num : (0:ℝ)≤3)]

private abbrev placeMap (w : InfinitePlace K) := w.embedding.comp (algebraMap (𝓞 K) K)

omit [NumberField K] in
private theorem placeMap_norm (w : InfinitePlace K) (a : 𝓞 K) : ‖placeMap w a‖=w (a:K) :=
  norm_embedding_eq _ _

private def ev (w : InfinitePlace K) : EisOrder (𝓞 K) →+* ℂ where
  toFun z := placeMap w z.re+ζ*placeMap w z.im
  map_one' := by simp only [QuadraticAlgebra.re_one,QuadraticAlgebra.im_one,map_one,map_zero,mul_zero,add_zero]
  map_zero' := by simp
  map_add' x y := by simp;ring
  map_mul' x y := by
    simp [QuadraticAlgebra.re_mul,QuadraticAlgebra.im_mul]
    linear_combination -(w.embedding ((algebraMap (𝓞 K) K) x.im)*w.embedding ((algebraMap (𝓞 K) K) y.im))*zeta_eq

private def ev' (w : InfinitePlace K) : EisOrder (𝓞 K) →+* ℂ := (ev w).comp conjugate.toRingHom

private theorem ev'_formula (w : InfinitePlace K) (z : EisOrder (𝓞 K)) :
    ev' w z=placeMap w z.re+conj ζ*placeMap w z.im := by
  change placeMap w (z.re-z.im)+ζ*placeMap w (-z.im)=_
  simp only [map_sub,map_neg]
  linear_combination -(placeMap w z.im)*zeta_sum

private def scalarNorm (z : EisOrder (𝓞 K)) := z.re^2-z.re*z.im+z.im^2

omit [NumberField K] in
private theorem relNorm_scalar (z : EisOrder (𝓞 K)) :
    relNorm conjugate z=algebraMap (𝓞 K) (EisOrder (𝓞 K)) (scalarNorm z) := by
  ext <;> simp [relNorm,conjugate,scalarNorm,QuadraticAlgebra.algebraMap_eq] <;> ring

private theorem evaluations_product (w : InfinitePlace K) (z : EisOrder (𝓞 K)) :
    ev w z * ev' w z = placeMap w (scalarNorm z) := by
  change ev w z*ev w (conjugate z)=_
  rw [←map_mul,←show relNorm conjugate z=z*conjugate z from rfl,relNorm_scalar]
  simp [ev,QuadraticAlgebra.algebraMap_eq]

private theorem real_eval (w : InfinitePlace K) (hr : IsReal w) (z : EisOrder (𝓞 K)) :
    ev' w z = conj (ev w z) := by
  have fixed (a : 𝓞 K) : conj (placeMap w a)=placeMap w a := by
    change conj (w.embedding (a:K))=w.embedding (a:K)
    exact (congrArg conj (embedding_of_isReal_apply hr (a:K)).symm).trans
      ((Complex.conj_ofReal _).trans (embedding_of_isReal_apply hr _))
  rw [ev'_formula]
  change _=conj (placeMap w z.re+ζ*placeMap w z.im)
  rw [map_add,map_mul,fixed,fixed]

private theorem real_eval_injective (w : InfinitePlace K) (hr : IsReal w) : Function.Injective (ev w) := by
  apply (injective_iff_map_eq_zero _).mpr
  intro z hz
  have hm : ev' w z=0 := by rw [real_eval w hr,hz,map_zero]
  rw [ev'_formula] at hm
  change placeMap w z.re+ζ*placeMap w z.im=0 at hz
  have di : ζ≠conj ζ := by
    intro he
    have eq := congrArg Complex.im he
    simp [Balanced.omega] at eq
    nlinarith [Real.sqrt_pos.mpr (by norm_num : 0<(3:ℝ))]
  have eq : (ζ-conj ζ)*placeMap w z.im=0 := by linear_combination hz-hm
  have im := (mul_eq_zero.mp eq).resolve_left (sub_ne_zero.mpr di)
  rw [im,mul_zero,add_zero] at hz
  have inj : Function.Injective (placeMap w) := w.embedding.injective.comp (FaithfulSMul.algebraMap_injective (𝓞 K) K)
  apply QuadraticAlgebra.ext
  · exact inj (hz.trans (map_zero _).symm)
  · exact inj (im.trans (map_zero _).symm)

private theorem domain_at_real (w : InfinitePlace K) (hr : IsReal w) : IsDomain (EisOrder (𝓞 K)) :=
  (real_eval_injective w hr).isDomain (ev w)

private theorem endpoint_bound {T : ℝ} (w : InfinitePlace K) {z : EisOrder (𝓞 K)}
    (inside : z∈image₂ encode (inputBox K T) (inputBox K T)) :
    ‖ev w z‖≤2*T ∧ ‖ev' w z‖≤2*T := by
  obtain ⟨x,hx,y,hy,rfl⟩ := mem_image₂.mp inside
  have nx := mem_inputBox.mp hx w
  have ny := mem_inputBox.mp hy w
  have f (a : ℂ) (h : ‖a‖=1) : ‖placeMap w x+a*placeMap w (-y)‖≤2*T := by
    refine (norm_add_le ..).trans ?_
    rw [norm_mul,h,one_mul,map_neg,norm_neg,placeMap_norm,placeMap_norm]
    linarith
  exact ⟨f _ zeta_norm, by rw [ev'_formula]; exact f _ (by rw [Complex.norm_conj,zeta_norm])⟩

private theorem real_endpoint_bound {T : ℝ} (w : InfinitePlace K) {z : EisOrder (𝓞 K)}
    (inside : z∈image₂ encode (inputBox K T) (inputBox K T)) :
    w ((scalarNorm z:𝓞 K):K) ≤ 3*T^2 := by
  obtain ⟨x,hx,y,hy,rfl⟩ := mem_image₂.mp inside
  have nx := mem_inputBox.mp hx w
  have ny := mem_inputBox.mp hy w
  have ee : ((scalarNorm (encode x y):𝓞 K):K)=(x:K)^2+(x:K)*(y:K)+(y:K)^2 := by
    simp [scalarNorm,encode]
  rw [ee]
  apply (w.val.add_le ..).trans
  apply (add_le_add_right (w.val.add_le ..) _).trans
  change w ((x:K)^2)+w ((x:K)*(y:K))+w ((y:K)^2) ≤ _
  simp only [map_pow,map_mul]
  nlinarith [mul_le_mul nx nx (apply_nonneg w _) (le_trans (apply_nonneg w _) nx),
    mul_le_mul nx ny (apply_nonneg w _) (le_trans (apply_nonneg w _) nx),
    mul_le_mul ny ny (apply_nonneg w _) (le_trans (apply_nonneg w _) ny)]

/-- Logarithms of the explicitly chosen plus extensions above the nonreal places. -/
def unitLogs {d : ℕ} (complexPlaces : Fin d ≃ {w : InfinitePlace K // IsComplex w})
    (u : (EisOrder (𝓞 K))ˣ) (i : Fin d) := Real.log ‖ev (complexPlaces i).val u.val‖

/-- The return condition itself forces the cutoff for the actual quadratic order;
the norm/product and coordinate-window bounds are derived from the same-set square. -/
theorem order_return_cutoff {d : ℕ} (hd : 0<d)
    (realPlaces : Fin d ≃ {w : InfinitePlace K // IsReal w})
    (complexPlaces : Fin d ≃ {w : InfinitePlace K // IsComplex w})
    {T : ℝ} (hT : 0<T) (z : EisOrder (𝓞 K)) (nz : z≠0) (u : (EisOrder (𝓞 K))ˣ)
    (normOne : relNorm conjugate u.val=1)
    (source : z∈image₂ encode (inputBox K T) (inputBox K T))
    (target : (z*u.val)∈image₂ encode (inputBox K T) (inputBox K T)) :
    ∑ i,|unitLogs complexPlaces u i|≤d*cutoff T := by
  let w₀ := realPlaces ⟨0,hd⟩
  letI : IsDomain (EisOrder (𝓞 K)) := domain_at_real w₀.val w₀.property
  have n : scalarNorm z ≠ 0 := by
    intro hz
    have eq := relNorm_scalar z
    rw [hz,map_zero] at eq
    exact mul_ne_zero nz ((map_ne_zero_iff conjugate conjugate.injective).mpr nz) eq
  have product (w : InfinitePlace K) : ‖ev w z‖*‖ev' w z‖=w ((scalarNorm z:𝓞 K):K) := by
    rw [←norm_mul,evaluations_product,placeMap_norm]
  have un (w : InfinitePlace K) : ev w u.val*ev' w u.val=1 := by
    change ev w u.val*ev w (conjugate u.val)=1
    rw [←map_mul,←show relNorm conjugate u.val=u.val*conjugate u.val from rfl,normOne,map_one]
  have up (w : InfinitePlace K) : 0<‖ev w u.val‖ := norm_pos_iff.mpr (left_ne_zero_of_mul (by rw [un];norm_num))
  let p (i : Fin d) := ‖ev (complexPlaces i).val z‖
  let m (i : Fin d) := ‖ev' (complexPlaces i).val z‖
  have pos (w : InfinitePlace K) := w.pos_iff.mpr ((Subalgebra.coe_eq_zero _).not.mpr n)
  apply integer_return_cutoff realPlaces complexPlaces (scalarNorm z) n hT p m (unitLogs complexPlaces u)
    (fun i => pos_of_mul_pos_left ((product _).symm ▸ pos (complexPlaces i).val) (norm_nonneg _))
    (fun i => pos_of_mul_pos_right ((product _).symm ▸ pos (complexPlaces i).val) (norm_nonneg _))
    (fun _ => (product _).symm)
  intro i
  let w := (complexPlaces i).val
  have a := endpoint_bound w source
  have b := endpoint_bound w target
  rw [map_mul,map_mul,norm_mul,norm_mul] at b
  have inv : ‖ev' w u.val‖=‖ev w u.val‖⁻¹ := by
    rw [←one_div]
    apply (eq_div_iff (up w).ne').mpr
    rw [mul_comm,←norm_mul,un,norm_one]
  refine ⟨real_endpoint_bound _ source,a.1,a.2,?_,?_⟩
  · simpa only [p,w,unitLogs,Real.exp_log (up _)] using b.1
  · simpa only [m,w,unitLogs,Real.exp_neg,Real.exp_log (up _),←inv] using b.2


/-- The report's literal norm-one unit inventory, with the chosen plus sign at
each complex place. -/
def inventory {d : ℕ} (places : Fin d ≃ {w : InfinitePlace K // IsComplex w}) (H : ℝ) :
    Set (EisOrder (𝓞 K))ˣ := {u | relNorm conjugate u.val=1 ∧ ∑ i,|unitLogs places u i|≤H}

private theorem zeta_gap : 0<‖ζ-conj ζ‖ := by
  apply norm_pos_iff.mpr
  intro he
  have eq := congrArg Complex.im (sub_eq_zero.mp he)
  simp [Balanced.omega] at eq
  nlinarith [Real.sqrt_pos.mpr (by norm_num : 0<(3:ℝ))]

private theorem bound_coeff (w : InfinitePlace K) (z : EisOrder (𝓞 K)) {M : ℝ}
    (hM : 0≤M) (p : ‖ev w z‖≤M) (m : ‖ev' w z‖≤M) :
    let S := M+2*M/‖ζ-conj ζ‖
    w (z.re:K) ≤ S ∧ w (z.im:K) ≤ S := by
  have diff : ev w z-ev' w z=(ζ-conj ζ)*placeMap w z.im := by
    rw [ev'_formula];change (placeMap w z.re+ζ*placeMap w z.im)-_=_;ring
  have im : ‖placeMap w z.im‖≤2*M/‖ζ-conj ζ‖ := by
    apply (le_div_iff₀ zeta_gap).mpr
    rw [mul_comm,←norm_mul,←diff]
    exact (norm_sub_le ..).trans (by linarith)
  have re : placeMap w z.re=ev w z-ζ*placeMap w z.im := by change placeMap w z.re=(placeMap w z.re+ζ*placeMap w z.im)-ζ*placeMap w z.im;ring
  dsimp only
  rw [←placeMap_norm,←placeMap_norm]
  constructor
  · rw [re]
    exact (norm_sub_le ..).trans (by rw [norm_mul,zeta_norm,one_mul];linarith)
  · linarith

/-- Finiteness follows in the actual ring of integers by bounding both of the
order coordinates at every place. It does not depend on a regulator bound. -/
theorem inventory_finite {d : ℕ} (places : Fin d ≃ {w : InfinitePlace K // IsComplex w}) (H : ℝ) :
    (inventory places H).Finite := by
  let M := max 1 (Real.exp H)
  let S := M+2*M/‖ζ-conj ζ‖
  let coords (u : (EisOrder (𝓞 K))ˣ) := (u.val.re,u.val.im)
  have inj : Function.Injective coords := by
    intro u v he
    apply Units.ext
    exact QuadraticAlgebra.ext (congrArg Prod.fst he) (congrArg Prod.snd he)
  have finite := ((inputBox K S ×ˢ inputBox K S).finite_toSet).preimage (f:=coords) inj.injOn
  apply finite.subset
  intro u hu
  obtain ⟨hn,small⟩ := hu
  have one (w : InfinitePlace K) : ‖ev w u.val‖*‖ev' w u.val‖=1 := by
    rw [←norm_mul]
    change ‖ev w u.val * ev w (conjugate u.val)‖=1
    rw [←map_mul,←show relNorm conjugate u.val=u.val*conjugate u.val from rfl,hn,map_one,norm_one]
  have eb (w : InfinitePlace K) : ‖ev w u.val‖≤M ∧ ‖ev' w u.val‖≤M := by
    by_cases h : IsReal w
    · have both := one w
      rw [real_eval w h,Complex.norm_conj] at both ⊢
      have eq : ‖ev w u.val‖=1 := by nlinarith [norm_nonneg (ev w u.val)]
      rw [eq]
      exact ⟨le_max_left ..,le_max_left ..⟩
    · let i := places.symm ⟨w,not_isReal_iff_isComplex.mp h⟩
      have index : (places i).val=w := congrArg Subtype.val (places.apply_symm_apply _)
      have single := (single_le_sum (fun j _ => abs_nonneg (unitLogs places u j)) (mem_univ i)).trans small
      simp only [unitLogs,index] at single
      have pp := (norm_nonneg (ev w u.val)).lt_of_ne (by intro eq;have hh := one w;rw [←eq,zero_mul] at hh;norm_num at hh)
      obtain ⟨lo,hi⟩ := abs_le.mp single
      have plus : ‖ev w u.val‖≤Real.exp H := by
        simpa only [Real.exp_log pp] using Real.exp_le_exp.mpr hi
      have minus : ‖ev' w u.val‖=(‖ev w u.val‖)⁻¹ := by
        rw [←one_div];apply (eq_div_iff pp.ne').mpr;rw [mul_comm];exact one w
      refine ⟨plus.trans (le_max_right ..),le_trans ?_ (le_max_right ..)⟩
      rw [minus,←Real.exp_log pp,←Real.exp_neg]
      exact Real.exp_le_exp.mpr (by linarith)
  have bds (w : InfinitePlace K) := bound_coeff w u.val (le_trans zero_le_one (le_max_left ..)) (eb w).1 (eb w).2
  exact mem_product.mpr ⟨mem_inputBox.mpr (fun w => (bds w).1),mem_inputBox.mpr (fun w => (bds w).2)⟩

set_option maxHeartbeats 800000 in
/-- For the entire input window at the paper's cutoff, the reciprocal count
uses exactly the bounded norm-one order units and bounds the entire Q-image. -/
theorem mixed_signature_return_identity {d : ℕ} (hd : 0<d)
    (realPlaces : Fin d ≃ {w : InfinitePlace K // IsReal w})
    (complexPlaces : Fin d ≃ {w : InfinitePlace K // IsComplex w}) {T : ℝ} (hT : 0<T) :
    let C := inputBox K T
    let S := image₂ encode C C
    let U := (inventory_finite complexPlaces (d*cutoff T)).toFinset
    let o := ((S.erase 0).image (label conjugate)).card
    (∑ z∈S.erase 0,(1:ℝ)/(targets S U z).card)=(o:ℝ) ∧
      (image₂ (fun x y => x^2+x*y+y^2) C C).card ≤1+o := by
  let w := realPlaces ⟨0,hd⟩
  letI : IsDomain (EisOrder (𝓞 K)) := domain_at_real w.val w.property
  dsimp only
  apply quadratic_orbit_count (inputBox K T) ((inventory_finite complexPlaces (d*cutoff T)).toFinset)
  · intro u hu
    exact ((inventory_finite complexPlaces (d*cutoff T)).mem_toFinset.mp hu).1
  · dsimp only
    intro z source nz u hn target
    exact (inventory_finite complexPlaces (d*cutoff T)).mem_toFinset.mpr ⟨hn,order_return_cutoff hd realPlaces complexPlaces hT z nz u hn source target⟩

end SplitRigidity.UROP.UnitOrbits
