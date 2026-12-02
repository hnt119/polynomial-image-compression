import SplitRigidity.UROPRelativeCovolume
import Mathlib.GroupTheory.Torsion

open Finset MeasureTheory NumberField
open scoped Classical BigOperators ENNReal
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits
variable {K E : Type*} [Field K] [NumberField K] [Field E] [NumberField E] {d : ℕ}

/-- Actual order units in the zero logarithm window. -/
def RelativeEisenstein.torsionUnits {P : RelativePairing K E d} (A : RelativeEisenstein P) :=
  (order_inventory_finite A 0).toFinset

private theorem zero_window {v : Fin d→ℝ} : logSize v≤0 ↔ v=0 := by
  constructor
  · intro h
    funext i
    exact abs_nonpos_iff.mp ((single_le_sum (fun j _ => abs_nonneg (v j)) (mem_univ i)).trans h)
  · rintro rfl
    simp [logSize]

private theorem mem_torsionUnits {P : RelativePairing K E d} (A : RelativeEisenstein P) (u : (𝓞 E)ˣ) :
    u∈A.torsionUnits ↔ u∈A.group ∧ relativeProjection P.places u.val=0 := by
  rw [RelativeEisenstein.torsionUnits,Set.Finite.mem_toFinset]
  exact and_congr_right (fun _ => zero_window)

private def unitLog (P : RelativePairing K E d) : (𝓞 E)ˣ →* Multiplicative (Fin d→ℝ) where
  toFun u := Multiplicative.ofAdd (relativeProjection P.places u.val)
  map_one' := congrArg Multiplicative.ofAdd (by ext;simp [relativeProjection])
  map_mul' u v := congrArg Multiplicative.ofAdd (projection_mul P.places u.ne_zero v.ne_zero)

/-- For order units the kernel of the relative logarithm consists exactly of
units of finite order. Finiteness follows from the bounded-window theorem. -/
theorem torsionUnits_iff {P : RelativePairing K E d} (A : RelativeEisenstein P) (u : (𝓞 E)ˣ) :
    u∈A.torsionUnits ↔ u∈A.group ∧ IsOfFinOrder u := by
  rw [mem_torsionUnits]
  apply and_congr_right
  intro hu
  let f := unitLog P
  let G := A.group ⊓ f.ker
  have eq : (G:Set (𝓞 E)ˣ)=(A.torsionUnits:Set (𝓞 E)ˣ) := by
    ext v
    exact (mem_torsionUnits A v).symm
  letI : Finite G := (eq.symm ▸ A.torsionUnits.finite_toSet).to_subtype
  constructor
  · intro zero
    have inG : u∈G := ⟨hu,zero⟩
    obtain ⟨n,pos,unit⟩ := (isOfFinOrder_of_finite (⟨u,inG⟩:G)).exists_pow_eq_one
    exact isOfFinOrder_iff_pow_eq_one.mpr ⟨n,pos,congrArg Subtype.val unit⟩
  · rintro fin
    obtain ⟨n,pos,eqn⟩ := fin.exists_pow_eq_one
    have logZero := congrArg f eqn
    rw [map_pow,map_one] at logZero
    have v : n • relativeProjection P.places u.val=0 := congrArg Multiplicative.toAdd logZero
    funext i
    have coord := congrFun v i
    simp only [Pi.smul_apply,nsmul_eq_mul,Pi.zero_apply,mul_eq_zero] at coord
    exact coord.resolve_left (by exact_mod_cast pos.ne')

/-- Multiplication by any chosen representative identifies its entire
logarithm fiber with the torsion kernel. -/
theorem order_log_fiber {P : RelativePairing K E d} (A : RelativeEisenstein P) (R : ℝ)
    (u : (𝓞 E)ˣ) (hu : u∈A.inventory R) :
    ((order_inventory_finite A R).toFinset.filter
      (fun v => relativeProjection P.places v.val=relativeProjection P.places u.val)) =
        A.torsionUnits.image (fun w=>w*u) := by
  let f := unitLog P
  ext v
  constructor
  · intro h
    obtain ⟨hv,he⟩ := mem_filter.mp h
    obtain ⟨vg,_⟩ := (order_inventory_finite A R).mem_toFinset.mp hv
    refine mem_image.mpr ⟨v/u,(mem_torsionUnits A _).mpr ⟨A.group.div_mem vg hu.1,?_⟩,div_mul_cancel ..⟩
    change f (v/u)=1
    have e : f v=f u := he
    rw [map_div,e,div_self']
  · intro h
    obtain ⟨w,hw,rfl⟩ := mem_image.mp h
    obtain ⟨wg,z⟩ := (mem_torsionUnits A _).mp hw
    have e : relativeProjection P.places (w*u).val=relativeProjection P.places u.val := by
      rw [Units.val_mul,projection_mul _ w.ne_zero u.ne_zero,z,zero_add]
    exact mem_filter.mpr ⟨(order_inventory_finite A R).mem_toFinset.mpr
      ⟨A.group.mul_mem wg hu.1,e.symm ▸ hu.2⟩,e⟩

private theorem inventory_card {P : RelativePairing K E d} (A : RelativeEisenstein P) (R : ℝ) :
    let U := (order_inventory_finite A R).toFinset
    U.card=A.torsionUnits.card*(U.image (fun u=>relativeProjection P.places u.val)).card := by
  let U := (order_inventory_finite A R).toFinset
  let f (u : (𝓞 E)ˣ) := relativeProjection P.places u.val
  let V := U.image f
  have fibers (t) (ht:t∈V) : (U.filter (fun u=>f u=t)).card=A.torsionUnits.card := by
    obtain ⟨u,hu,rfl⟩ := mem_image.mp ht
    rw [show U.filter (fun v=>f v=f u)=_ from order_log_fiber A R u ((order_inventory_finite A R).mem_toFinset.mp hu)]
    exact card_image_of_injective _ (mul_left_injective u)
  have eqn := card_eq_sum_card_fiberwise (s:=U) (t:=V) (f:=f) (fun _ h=>mem_image_of_mem _ h)
  rw [sum_congr rfl fibers,sum_const,nsmul_eq_mul,Nat.mul_comm] at eqn
  exact eqn

/-- Averaging translates of the ball of half the target radius gives the
centered lattice count, with its exact factorial. -/
private theorem centered_logs {d : ℕ} (hd : 0<d) (L : Submodule ℤ (Fin d→ℝ))
    [DiscreteTopology L] [IsZLattice ℝ L] (R : ℝ) (hr : 0≤R)
    (V : Finset (Fin d→ℝ)) (all : ∀ l:L,logSize l.val≤R → l.val∈V) :
    R^d/(d.factorial:ℝ) ≤ V.card*ZLattice.covolume L := by
  letI : Nonempty (Fin d) := ⟨⟨0,hd⟩⟩
  let b := Module.Free.chooseBasis ℤ L
  let F := ZSpan.fundamentalDomain (b.ofZLatticeBasis ℝ)
  have fund : IsAddFundamentalDomain L F volume := ZLattice.isAddFundamentalDomain b volume
  letI : MeasurableVAdd L (Fin d→ℝ) := inferInstanceAs (MeasurableVAdd L.toAddSubgroup _)
  letI : VAddInvariantMeasure L (Fin d→ℝ) volume := inferInstanceAs (VAddInvariantMeasure L.toAddSubgroup _ volume)
  let S := logBall d (R/2)
  have measurable : MeasurableSet S := measurableSet_le continuous_logSize.measurable measurable_const
  let B := V.subtype fun v=>v∈L
  have estimate := lattice_average fund measurable B (by
    intro g h x hg hh
    apply mem_subtype.mpr
    apply all (g-h)
    have bound : logSize ((g.val+x)-(h.val+x))≤logSize (g.val+x)+logSize (h.val+x) := by
      unfold logSize
      rw [←sum_add_distrib]
      exact sum_le_sum fun i _=>abs_sub _ _
    change logSize (g.val+x)≤R/2 at hg
    change logSize (h.val+x)≤R/2 at hh
    change logSize (g.val-h.val)≤R
    rw [show (g.val+x)-(h.val+x)=g.val-h.val by abel] at bound
    linarith)
  have finite : volume F≠⊤ := (Bornology.IsBounded.measure_lt_top (ZSpan.fundamentalDomain_isBounded _)).ne
  have realBound := ENNReal.toReal_mono (ENNReal.mul_ne_top (by finiteness) finite) estimate
  have size : B.card≤V.card := (card_subtype _ _).trans_le (card_filter_le ..)
  rw [ENNReal.toReal_mul,ENNReal.toReal_natCast] at realBound
  change (volume S).toReal ≤ (B.card:ℝ)*volume.real F at realBound
  rw [←ZLattice.covolume_eq_measure_fundamentalDomain _ _ fund] at realBound
  change (volume (logBall d (R/2))).toReal≤_ at realBound
  rw [logBall_volume _ (by linarith),div_pow] at realBound
  calc
    _ = R^d/2^d*(2^d/(d.factorial:ℝ)) := by field_simp
    _ ≤ _ := realBound.trans (mul_le_mul_of_nonneg_right (by exact_mod_cast size) (ZLattice.covolume_pos L).le)

/-- Appendix C.2. The finite inventory counts all torsion representatives
over each lattice vector. The radius here is per base degree. -/
theorem relative_order_population_with_torsion {P : RelativePairing K E d} (hd : 0<d) (A : RelativeEisenstein P)
    (B : ℝ) (hB : 1<B) (disc : (2:ℝ)^(3*d)*Real.sqrt |(discr E:ℝ)| < Real.pi^(3*d)*B^(6*d))
    (H : ℝ) (hH : 0≤H) :
    let J := 64*B^12*(2*B^2+1)^3
    let k := (27*J)*6*Real.exp 1*Real.log B
    (A.torsionUnits.card:ℝ)*((d:ℝ)*H)^d/((d.factorial:ℝ)*k^d) ≤
      ((order_inventory_finite A (d*H)).toFinset.card:ℝ) := by
  let L := (logsOfGroup P.places A.group).toIntSubmodule
  let J := 64*B^12*(2*B^2+1)^3
  let k := (27*J)*6*Real.exp 1*Real.log B
  let R := (d:ℝ)*H
  let U := (order_inventory_finite A R).toFinset
  let V := U.image (fun u=>relativeProjection P.places u.val)
  have g := Real.log_pos hB
  have kp : 0<k := by dsimp [k,J];positivity
  have rv : 0≤R := mul_nonneg (Nat.cast_nonneg _) hH
  have bounded : {x : L | logSize x.val<1}.Finite := by
    let W := ((order_inventory_finite A 1).image (fun u=>relativeProjection P.places u.val))
    apply (W.preimage (f:=fun x:L => x.val) Subtype.val_injective.injOn).subset
    rintro l hl
    obtain ⟨u,hu,eq⟩ := l.property
    exact ⟨u,⟨hu,eq.symm ▸ hl.le⟩,eq⟩
  letI : DiscreteTopology L := discrete_logs L bounded
  obtain ⟨C,_,cover⟩ := maximal_order_cover P B (zero_lt_one.trans hB) disc
  obtain ⟨D,_,cd⟩ := order_cosets A
  obtain ⟨F,_,fc⟩ := refine_cover (maximalLogs P.places P.conjugation) (logsOfGroup P.places A.group) C D _ cover cd
  letI : IsZLattice ℝ L := full_span_of_cover L F (by positivity : 0≤3*(d:ℝ)*Real.log B) fc
  have cov : ZLattice.covolume L≤k^d := (relative_covolumes hd A B hB disc).2
  have vol := centered_logs hd L R rv V (by
    rintro ⟨l,u,hu,rfl⟩ small
    exact mem_image.mpr ⟨u,(order_inventory_finite A R).mem_toFinset.mpr ⟨hu,small⟩,rfl⟩)
  have n := vol.trans (mul_le_mul_of_nonneg_left cov (Nat.cast_nonneg _))
  have exactCount : (U.card:ℝ)=A.torsionUnits.card*(V.card:ℝ) := by exact_mod_cast inventory_card A R
  change (A.torsionUnits.card:ℝ)*R^d/((d.factorial:ℝ)*k^d)≤U.card
  rw [exactCount,div_le_iff₀ (mul_pos (by positivity) (pow_pos kp _))]
  have scaled := mul_le_mul_of_nonneg_left ((div_le_iff₀ (by positivity : 0<(d.factorial:ℝ))).mp n) (Nat.cast_nonneg A.torsionUnits.card)
  linarith only [scaled]

/-- The entire three-term population comparison at the report's cutoff,
with every constant independent of the growing base degree. -/
theorem relative_order_cutoff_chain {P : RelativePairing K E d} (hd : 0<d) (A : RelativeEisenstein P)
    (B : ℝ) (hB : 1<B) (disc : (2:ℝ)^(3*d)*Real.sqrt |(discr E:ℝ)| < Real.pi^(3*d)*B^(6*d))
    (T : ℝ) (large : Real.exp (2*((27*(64*B^12*(2*B^2+1)^3))*6*Real.exp 1*Real.log B)/3)≤T) :
    let k := (27*(64*B^12*(2*B^2+1)^3))*6*Real.exp 1*Real.log B
    let H := cutoff T
    let w : ℝ := A.torsionUnits.card
    let N : ℝ := (order_inventory_finite A (d*H)).toFinset.card
    w*((d:ℝ)*H)^d/((d.factorial:ℝ)*k^d)≤N ∧
      w*(H/k)^d≤w*((d:ℝ)*H)^d/((d.factorial:ℝ)*k^d) ∧ (2:ℝ)^d≤w*(H/k)^d := by
  let k := (27*(64*B^12*(2*B^2+1)^3))*6*Real.exp 1*Real.log B
  let H := cutoff T
  let w : ℝ := A.torsionUnits.card
  have g := Real.log_pos hB
  have kp : 0<k := by dsimp [k];positivity
  have big : 2*k≤H := cutoff_ge T large
  have hp : 0≤H := by linarith
  have one : (1:(𝓞 E)ˣ)∈A.torsionUnits := (torsionUnits_iff A _).mpr ⟨A.group.one_mem,isOfFinOrder_iff_pow_eq_one.mpr ⟨1,by decide,one_pow _⟩⟩
  have wpos : 1≤w := by
    change (1:ℝ)≤A.torsionUnits.card
    exact_mod_cast Nat.one_le_iff_ne_zero.mpr (card_ne_zero.mpr ⟨_,one⟩)
  refine ⟨relative_order_population_with_torsion hd A B hB disc H hp,?_,?_⟩
  · have fact : (d.factorial:ℝ)≤(d:ℝ)^d := by exact_mod_cast d.factorial_le_pow
    change w*(H/k)^d≤w*((d:ℝ)*H)^d/((d.factorial:ℝ)*k^d)
    rw [div_pow,mul_pow (d:ℝ) H,le_div_iff₀ (mul_pos (by positivity) (pow_pos kp _))]
    have eq : w*(H^d/k^d)*((d.factorial:ℝ)*k^d)=(d.factorial:ℝ)*(w*H^d) := by field_simp
    rw [eq]
    nlinarith only [mul_le_mul_of_nonneg_right fact (mul_nonneg (zero_le_one.trans wpos) (pow_nonneg hp d))]
  · change (2:ℝ)^d≤w*(H/k)^d
    have low : 2≤H/k := (le_div_iff₀ kp).mpr big
    exact (pow_le_pow_left₀ (by norm_num) low d).trans (le_mul_of_one_le_left (pow_nonneg (div_nonneg hp kp.le) d) wpos)

end SplitRigidity.UROP.UnitOrbits
