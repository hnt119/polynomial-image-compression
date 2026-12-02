import SplitRigidity.UROPRelativeApproximation
import SplitRigidity.UROPIdealPopulation
import SplitRigidity.UROPOrbit

open Finset NumberField NumberField.InfinitePlace
open scoped Classical BigOperators NNReal
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits
variable {K E : Type*} [Field K] [NumberField K] [Field E] [NumberField E] {d : ℕ}

def relativeProjection (v : RelativePlaces d≃InfinitePlace E) (a : 𝓞 E) (i : Fin d) :=
  (Real.log (v (.inr (.inl i)) (a:E))-Real.log (v (.inr (.inr i)) (a:E)))/2

omit [NumberField E] in
theorem projection_mul (v : RelativePlaces d≃InfinitePlace E) {a b : 𝓞 E}
    (ha : a≠0) (hb : b≠0) : relativeProjection v (a*b)=relativeProjection v a+relativeProjection v b := by
  funext i
  have pn (w : InfinitePlace E) (z : 𝓞 E) (hz : z≠0) :
      w (z:E)≠0 := (w.pos_iff.mpr ((Subalgebra.coe_eq_zero _).not.mpr hz)).ne'
  simp only [relativeProjection,map_mul,Real.log_mul (pn _ _ ha) (pn _ _ hb),Pi.add_apply]
  ring

def normOneGroup (τ : 𝓞 E ≃+* 𝓞 E) : Subgroup (𝓞 E)ˣ :=
  (MonoidHom.id (𝓞 E)ˣ * Units.map τ.toMonoidHom).ker

omit [NumberField E] in
theorem mem_normOneGroup (τ : 𝓞 E ≃+* 𝓞 E) (u : (𝓞 E)ˣ) :
    u∈normOneGroup τ ↔ relNorm τ u.val=1 := by
  change u*Units.map τ.toMonoidHom u=1 ↔ _
  exact ⟨fun h => congrArg Units.val h,fun h => Units.ext h⟩

/-- The additive subgroup consists exactly of projections of the chosen units. -/
def logsOfGroup (v : RelativePlaces d≃InfinitePlace E) (G : Subgroup (𝓞 E)ˣ) :
    AddSubgroup (Fin d→ℝ) where
  carrier := {x | ∃u∈G,relativeProjection v u.val=x}
  zero_mem' := ⟨1,Subgroup.one_mem _,by ext;simp [relativeProjection]⟩
  add_mem' := by
    rintro x y ⟨u,hu,rfl⟩ ⟨w,hw,rfl⟩
    exact ⟨u*w,Subgroup.mul_mem _ hu hw,projection_mul v u.ne_zero w.ne_zero⟩
  neg_mem' := by
    rintro x ⟨u,hu,rfl⟩
    refine ⟨u⁻¹,Subgroup.inv_mem _ hu,?_⟩
    have sum := projection_mul v u.ne_zero u⁻¹.ne_zero
    rw [Units.mul_inv] at sum
    have z : relativeProjection v 1=0 := by ext;simp [relativeProjection]
    rw [z] at sum
    exact eq_neg_of_add_eq_zero_right sum.symm

abbrev maximalLogs (v : RelativePlaces d≃InfinitePlace E) (τ : 𝓞 E ≃+* 𝓞 E) :=
  logsOfGroup v (normOneGroup τ)

/-- The labeling of the infinite places in a quadratic relative extension,
together with the descent of integral relative norms to the base ring. -/
structure RelativePairing (K E : Type*) [Field K] [NumberField K] [Field E] [NumberField E]
    (d : ℕ) where
  realPlaces : Fin d≃{w : InfinitePlace K // IsReal w}
  complexPlaces : Fin d≃{w : InfinitePlace K // IsComplex w}
  places : RelativePlaces d≃InfinitePlace E
  imag : ∀w : InfinitePlace E, IsComplex w
  complexCount : nrComplexPlaces E=3*d
  realCount : nrRealPlaces E=0
  conjugation : 𝓞 E ≃+* 𝓞 E
  inclusion : 𝓞 K →+* 𝓞 E
  norm_descends : ∀a,∃b : 𝓞 K,inclusion b=relNorm conjugation a
  base_real : ∀i b, places (.inl i) (inclusion b:E)=(realPlaces i).val (b:K)
  base_complex : ∀i b, places (.inr (.inl i)) (inclusion b:E)=(complexPlaces i).val (b:K)
  over_real : ∀i a, places (.inl i) (conjugation a:E)=places (.inl i) (a:E)
  over_complex : ∀i a, places (.inr (.inl i)) (conjugation a:E)=places (.inr (.inr i)) (a:E)

theorem projection_is_log (P : RelativePairing K E d) (u : (𝓞 E)ˣ) (hn : u∈normOneGroup P.conjugation) :
    relativeProjection P.places u.val=fun i => Real.log (P.places (.inr (.inl i)) (u.val:E)) := by
  funext i
  let w := P.places (.inr (.inl i))
  have hn' := congrArg (fun a : 𝓞 E => w (a:E)) ((mem_normOneGroup _ u).mp hn)
  change w ((u.val:E)*(P.conjugation u.val:E))=w 1 at hn'
  rw [map_mul,map_one,P.over_complex] at hn'
  have nz (s : InfinitePlace E) : s (u.val:E)≠0 :=
    (s.pos_iff.mpr ((Subalgebra.coe_eq_zero _).not.mpr u.ne_zero)).ne'
  have re := congrArg Real.log hn'
  rw [Real.log_mul (nz _) (nz _),Real.log_one] at re
  dsimp [relativeProjection,w] at *
  linarith

private theorem ideal_size (P : RelativePairing K E d) (a : 𝓞 E) (B : ℝ) (x : Fin d→ℝ)
    (coords : ∀ i,P.places i (a:E)<B*Real.exp (displacement x i)) :
    (Ideal.absNorm (Ideal.span {a}):ℝ) ≤ B^(6*d) := by
  have nrm : (Ideal.absNorm (Ideal.span {a}):ℝ) = |Algebra.norm ℚ (a:E)| := by
    rw [Ideal.absNorm_span_singleton,←Algebra.coe_norm_int,Rat.cast_abs,Rat.cast_intCast]
    change _=|(Int.cast ((Algebra.norm ℤ) a):ℝ)|
    norm_cast
    rw [←Int.natCast_natAbs,Int.cast_natCast]
  rw [nrm,←prod_eq_abs_norm]
  have ml (w : InfinitePlace E) : mult w=2 := by simp [mult,not_isReal_iff_isComplex.mpr (P.imag w)]
  simp only [ml,prod_pow]
  have bound := prod_le_prod (s:=univ) (fun w _ => apply_nonneg w (a:E))
    (fun w _ => (by simpa using (coords (P.places.symm w)).le : w (a:E)≤B*Real.exp (displacement x (P.places.symm w))))
  rw [radius_product] at bound
  simpa only [←pow_mul,show 3*d*2=6*d by omega] using pow_le_pow_left₀ (prod_nonneg (fun _ _ => apply_nonneg _ _)) bound 2

private theorem integral_norm_label (P : RelativePairing K E d) (a : 𝓞 E) (B : ℝ) (hb : 0<B) (x : Fin d→ℝ)
    (coords : ∀i,P.places i (a:E)<B*Real.exp (displacement x i)) :
    ∃ b∈inputBox K (B^2),P.inclusion b=relNorm P.conjugation a := by
  obtain ⟨b,eq⟩ := P.norm_descends a
  refine ⟨b,mem_inputBox.mpr ?_,eq⟩
  intro w
  by_cases hr : IsReal w
  · let i := P.realPlaces.symm ⟨w,hr⟩
    have same : (P.realPlaces i).val=w := congrArg Subtype.val (P.realPlaces.apply_symm_apply _)
    have bound : P.places (.inl i) (a:E)≤B := by simpa [displacement] using (coords (.inl i)).le
    rw [←same,←P.base_real,eq]
    change P.places (.inl i) ((a:E)*(P.conjugation a:E))≤_
    rw [map_mul,P.over_real,←pow_two]
    exact pow_le_pow_left₀ (apply_nonneg _ _) bound 2
  · let i := P.complexPlaces.symm ⟨w,not_isReal_iff_isComplex.mp hr⟩
    have same : (P.complexPlaces i).val=w := congrArg Subtype.val (P.complexPlaces.apply_symm_apply _)
    rw [←same,←P.base_complex,eq]
    change P.places (.inr (.inl i)) ((a:E)*(P.conjugation a:E))≤_
    rw [map_mul,P.over_complex]
    have v := mul_le_mul (coords (.inr (.inl i))).le (coords (.inr (.inr i))).le
      (apply_nonneg _ _) (by positivity)
    simpa [displacement,Real.exp_neg,mul_mul_mul_comm,Real.exp_ne_zero,pow_two] using v

/-- Maximal-order covering at the exact Appendix C.2 class budget. -/
theorem maximal_order_cover (P : RelativePairing K E d) (B : ℝ) (hB : 0<B)
    (disc : (2:ℝ)^(3*d)*Real.sqrt |(discr E:ℝ)| < Real.pi^(3*d)*B^(6*d)) :
    ∃ C : Finset (Fin d→ℝ),
      (C.card:ℝ)≤(64*B^12*(2*B^2+1)^3)^d ∧
      ∀x : Fin d→ℝ,∃c∈C,∃u∈maximalLogs P.places P.conjugation,logSize (x-(c+u))≤3*d*Real.log B := by
  let I := idealsBelow E (B^(6*d))
  let N := inputBox K (B^2)
  let L := I×ˢN
  let rep (t : Ideal (𝓞 E) × 𝓞 K) := if h : ∃a : 𝓞 E, a≠0 ∧ label P.conjugation a=(t.1,P.inclusion t.2)
      then h.choose else 0
  let C := L.image (fun t => relativeProjection P.places (rep t))
  refine ⟨C,?_,?_⟩
  · have ri : Module.finrank ℚ E=6*d := by
      have h := card_add_two_mul_card_eq_rank (K:=E);rw [P.realCount,P.complexCount] at h;omega
    have rk : Module.finrank ℚ K=3*d := by
      have r : nrRealPlaces K=d := by simpa using (Fintype.card_congr P.realPlaces).symm
      have c : nrComplexPlaces K=d := by simpa using (Fintype.card_congr P.complexPlaces).symm
      have h := card_add_two_mul_card_eq_rank (K:=K);omega
    have ca : (C.card:ℝ) ≤ (I.card:ℝ)*N.card := by
      exact_mod_cast (card_image_le (s:=L)).trans (le_of_eq (card_product ..))
    have ib := idealsBelow_card (K:=E) (Y:=B^(6*d)) (by positivity)
    have nb := mixed_box_upper K (⟨B^2,by positivity⟩:ℝ≥0)
    rw [ri] at ib
    rw [rk] at nb
    apply (ca.trans (mul_le_mul ib nb (Nat.cast_nonneg _) (by positivity))).trans_eq
    change (B^(6*d))^2*2^(6*d)*(2*B^2+1)^(3*d)=(64*B^12*(2*B^2+1)^3)^d
    rw [mul_pow,mul_pow,←pow_mul,←pow_mul,←pow_mul,show 6*d*2=12*d by omega,
      show (64:ℝ)=(2:ℝ)^6 by norm_num,←pow_mul]
    ring
  · intro x
    obtain ⟨a,ha,ab,near⟩ := relative_approximation P.places P.imag P.complexCount P.realCount B hB disc x
    obtain ⟨b,hb,hn⟩ := integral_norm_label P a B hB x ab
    let t := (Ideal.span {a},b)
    have it : t∈L := mem_product.mpr ⟨(mem_idealsBelow (by positivity)).mpr
      ⟨by change Ideal.span {a}≠⊥;simpa using ha,ideal_size P a B x ab⟩,hb⟩
    have ex : ∃z : 𝓞 E,z≠0 ∧ label P.conjugation z=(t.1,P.inclusion t.2) := ⟨a,ha,Prod.ext rfl hn.symm⟩
    have spec : rep t≠0 ∧ label P.conjugation (rep t)=(t.1,P.inclusion t.2) := by simpa [rep,ex] using ex.choose_spec
    obtain ⟨u,un,eq⟩ := (label_eq_iff P.conjugation spec.1).mp (spec.2.trans (Prod.ext rfl hn))
    refine ⟨_,mem_image_of_mem _ it,_,⟨u,(mem_normOneGroup _ u).mpr un,rfl⟩,?_⟩
    rw [←projection_mul _ spec.1 u.ne_zero,eq]
    simpa only [logSize,Pi.sub_apply,relativeProjection,abs_sub_comm (x _)] using near

end SplitRigidity.UROP.UnitOrbits
