import SplitRigidity.UROPMixedTower
import SplitRigidity.UROPRealReturns
import SplitRigidity.UROPMixedBox
import SplitRigidity.Transfer

/-! The two compulsory sign returns and the conditional compression criterion. -/
open Finset NumberField NumberField.InfinitePlace Filter
open scoped BigOperators Classical NNReal
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits

attribute [local instance] instDecidableEqEisOrderRingOfIntegers

/-- Both sign units belong to the cutoff inventory at a nonzero source, and
they give two different actual targets in the same symmetric square. -/
theorem two_signs {K : Type*} [Field K] [NumberField K] {d : ℕ} (hd : 0<d)
    (realPlaces : Fin d ≃ {w : InfinitePlace K // IsReal w})
    (complexPlaces : Fin d ≃ {w : InfinitePlace K // IsComplex w}) {T : ℝ} (hT : 0<T) :
    let C := inputBox K T
    let S := image₂ encode C C
    let U := (inventory_finite complexPlaces (d*cutoff T)).toFinset
    ∀ z∈S.erase 0, (1∈U ∧ -1∈U) ∧ z∈targets S U z ∧ -z∈targets S U z ∧ z≠-z ∧ 2≤(targets S U z).card := by
  dsimp only
  let C := inputBox K T
  let S := image₂ encode C C
  let U := (inventory_finite complexPlaces (d*cutoff T)).toFinset
  intro z hz
  have nz := (mem_erase.mp hz).1
  have source : z∈S := (mem_erase.mp hz).2
  have symm (a : 𝓞 K) (ha : a∈C) : -a∈C := by
    apply mem_inputBox.mpr
    intro w
    change w.1 ((algebraMap (𝓞 K) K) (-a)) ≤ T
    rw [map_neg,w.1.map_neg]
    exact mem_inputBox.mp ha w
  have opposite : -z∈S := by
    obtain ⟨a,ha,b,hb,rfl⟩ := mem_image₂.mp source
    exact mem_image₂.mpr ⟨-a,symm _ ha,-b,symm _ hb,by ext <;> simp [encode]⟩
  have candidate (u : (EisOrder (𝓞 K))ˣ) (norm : relNorm conjugate u.val=1) (ret : z*u.val∈S) : u∈U :=
    (inventory_finite complexPlaces _).mem_toFinset.mpr ⟨norm,order_return_cutoff hd realPlaces complexPlaces hT z nz u norm source ret⟩
  have one : (1:(EisOrder (𝓞 K))ˣ)∈U := candidate 1 (by simp [relNorm]) (by simpa using source)
  have minus : (-1:(EisOrder (𝓞 K))ˣ)∈U := candidate (-1) (by simp [relNorm]) (by simpa using opposite)
  have pos : z∈targets S U z := mem_inter.mpr ⟨mem_image.mpr ⟨1,one,by simp⟩,source⟩
  have neg : -z∈targets S U z := mem_inter.mpr ⟨mem_image.mpr ⟨-1,minus,by simp⟩,opposite⟩
  have different : z≠-z := by
    intro eq
    apply nz
    apply QuadraticAlgebra.ext
    · exact CharZero.neg_eq_self_iff.mp (congrArg QuadraticAlgebra.re eq.symm)
    · exact CharZero.neg_eq_self_iff.mp (congrArg QuadraticAlgebra.im eq.symm)
  refine ⟨⟨one,minus⟩,pos,neg,different,?_⟩
  have sub : ({z,-z} : Finset _)⊆targets S U z := insert_subset pos (singleton_subset_iff.mpr neg)
  simpa [different] using card_le_card sub

/-- Convert a degree-exponential orbit saving, including the separate origin,
into a cardinality saving with constants independent of the level. -/
private theorem orbit_degree_saving {L U C γ : ℝ} (lo : 1<L) (up : 1<U) (cp : 0<C) (gp : 0<γ) :
    ∃ ε : ℝ, 0<ε ∧ ∃ d₀ : ℕ,∀ d≥d₀, ∀ n o y : ℝ,
      L^d≤n → n≤U^d → o≤C*(n^2-1)*Real.exp (-γ*d) → y≤1+o → y≤n^(2-ε) := by
  let a := min (Real.log L) γ
  have ap : 0<a := lt_min (Real.log_pos lo) gp
  let θ := Real.exp (-a/2)
  have tp : 0<θ := Real.exp_pos _
  have tu : θ<1 := Real.exp_lt_one_iff.mpr (by linarith)
  obtain ⟨d₀,h₀⟩ := exists_nat_ge (2*Real.log (C+1)/a)
  refine ⟨-Real.log θ/Real.log U,div_pos (neg_pos.mpr (Real.log_neg tp tu)) (Real.log_pos up),d₀,?_⟩
  intro d hd n o y nl nu orbit image
  have dr : 0≤(d:ℝ) := Nat.cast_nonneg _
  have n1 : 1≤n := (one_le_pow₀ lo.le).trans nl
  have np : 0<n := zero_lt_one.trans_le n1
  have small : Real.exp (a*d)≤n := by
    have b := Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_right (min_le_left (Real.log L) γ) dr)
    apply le_trans b
    rw [mul_comm,Real.exp_nat_mul,Real.exp_log (zero_lt_one.trans lo)]
    exact nl
  have oe : 1≤Real.exp (-(a*d))*n^2 := by
    have cap := small.trans (show n≤n^2 by nlinarith [mul_nonneg np.le (sub_nonneg.mpr n1)])
    calc
      1 = Real.exp (-(a*d))*Real.exp (a*d) := by rw [←Real.exp_add,neg_add_cancel,Real.exp_zero]
      _ ≤ _ := mul_le_mul_of_nonneg_left cap (Real.exp_pos _).le
  have saving : Real.exp (-γ*d)≤Real.exp (-(a*d)) := by
    rw [Real.exp_le_exp];have b := mul_le_mul_of_nonneg_right (min_le_right (Real.log L) γ) dr
    dsimp only [a];linarith
  have absorb : C+1≤Real.exp (a*d/2) := by
    rw [←Real.exp_log (show 0<C+1 by linarith),Real.exp_le_exp]
    have dd : 2*Real.log (C+1)/a≤(d:ℝ) := h₀.trans (by exact_mod_cast hd)
    have := (div_le_iff₀ ap).mp dd;linarith
  apply (degree_saving d up tp tu np nu ?_).2
  have orbit' : o≤C*n^2*Real.exp (-(a*d)) := by
    apply orbit.trans
    calc
      _ ≤ C*n^2*Real.exp (-γ*d) := by gcongr; linarith
      _ ≤ _ := mul_le_mul_of_nonneg_left saving (by positivity)
  calc
    y ≤ 1+o := image
    _ ≤ (C+1)*Real.exp (-(a*d))*n^2 := by linarith only [oe,orbit']
    _ ≤ Real.exp (a*d/2)*Real.exp (-(a*d))*n^2 := by gcongr
    _ = θ^d*n^2 := by dsimp only [θ];rw [←Real.exp_add,←Real.exp_nat_mul];congr 2;ring

def realInput {K : Type*} [Field K] [NumberField K] (ι : K→+*ℝ) (T : ℝ) : Finset ℝ :=
  (inputBox K T).image (fun a : 𝓞 K=>ι (a:K))

def occupied (K : Type*) [Field K] [NumberField K] (T : ℝ) : ℕ :=
  (((image₂ encode (inputBox K T) (inputBox K T)).erase 0).image (label conjugate)).card

/-- For a family of mixed-signature layers of growing degree, the orbit
hypothesis implies a fixed positive power saving on these actual real inputs. -/
theorem compression_of_orbit_gain (K : ℕ→Type*) [∀ j,Field (K j)] [∀ j,NumberField (K j)]
    (d : ℕ→ℕ) (dp : ∀ j,0<d j) (grows : Tendsto d atTop atTop)
    (reals : ∀ j,Fin (d j)≃{w : InfinitePlace (K j) // IsReal w})
    (complexes : ∀ j,Fin (d j)≃{w : InfinitePlace (K j) // IsComplex w})
    (ι : ∀ j,K j→+*ℝ) (T : ℝ≥0) (tp : 0<(T:ℝ)) {H C γ : ℝ} (hp : 0<H)
    (disc : ∀ j,Real.sqrt |(discr (K j):ℝ)|≤H^(d j)) (large : 1<(Real.pi/2)*(T:ℝ)^3/H)
    (cp : 0<C) (gp : 0<γ)
    (orbit : ∀ᶠ j in atTop,(occupied (K j) T:ℝ)≤C*(((inputBox (K j) T).card:ℝ)^2-1)*Real.exp (-γ*(d j))) :
    let A := fun j=>realInput (ι j) T
    Tendsto (fun j=>(A j).card) atTop atTop ∧ ∃ ε : ℝ, 0<ε ∧ ∀ᶠ j in atTop,
      ((image₂ (fun x y=>x^2+x*y+y^2) (A j) (A j)).card:ℝ)≤((A j).card:ℝ)^(2-ε) := by
  dsimp only
  let L := (Real.pi/2)*(T:ℝ)^3/H
  let upper := (2*(T:ℝ)+1)^3
  have up : 1<upper := one_lt_pow₀ (by linarith) (by decide : (3:ℕ)≠0)
  have size (j : ℕ) : (realInput (ι j) T).card=(inputBox (K j) T).card :=
    card_image_of_injective _ (fun a b e => Subtype.ext ((ι j).injective e))
  have bounds (j : ℕ) : L^(d j)≤((realInput (ι j) T).card:ℝ) ∧ ((realInput (ι j) T).card:ℝ)≤upper^(d j) := by
    rw [size]
    have real := (Fintype.card_congr (reals j)).symm
    have comp := (Fintype.card_congr (complexes j)).symm
    simp only [Fintype.card_fin] at real comp
    obtain ⟨a,b⟩ := mixed_signature_population (K j) (d j) real comp T hp (disc j)
    exact ⟨a,by simpa only [upper,←pow_mul] using b⟩
  constructor
  · apply tendsto_atTop.mpr
    intro N
    have lim := (tendsto_pow_atTop_atTop_of_one_lt large).comp grows
    filter_upwards [tendsto_atTop.mp lim (N:ℝ)] with j hj
    exact_mod_cast hj.trans (bounds j).1
  · obtain ⟨ε,ep,d₀,rate⟩ := orbit_degree_saving large up cp gp
    refine ⟨ε,ep,?_⟩
    filter_upwards [orbit,tendsto_atTop.mp grows d₀] with j h late
    rw [←size] at h
    have image := (real_mixed_signature_return_identity (dp j) (reals j) (complexes j) (ι j) tp).2
    exact rate (d j) late _ (occupied (K j) T) _ (bounds j).1 (bounds j).2 h (by exact_mod_cast image)

open MixedField EisensteinField
open scoped CubicField

/-- For the report's concrete cubic extensions of a totally real tower, the
only additional quantitative hypothesis is the bound on occupied orbits. -/
theorem cubic_tower_compression_of_orbit_gain
    (F : ℕ→Type*) [∀ j,Field (F j)] [∀ j,NumberField (F j)] [∀ j,IsTotallyReal (F j)]
    (grows : Tendsto (fun j=>Module.finrank ℚ (F j)) atTop atTop)
    (D : ℝ) (one : 1≤D) (disc : ∀ j,|(discr (F j):ℝ)|≤D^(Module.finrank ℚ (F j)))
    (ι : ∀ j,CubicField.Extension (F j)→+*ℝ) (C γ : ℝ) (cp : 0<C) (gp : 0<γ)
    (orbit : let T := fixedRadius (cubicBound D) (quadraticBound D)
      ∀ᶠ j in atTop,(occupied (CubicField.Extension (F j)) T:ℝ)≤
        C*(((inputBox (CubicField.Extension (F j)) T).card:ℝ)^2-1)*Real.exp (-γ*(Module.finrank ℚ (F j)))) :
    let T := fixedRadius (cubicBound D) (quadraticBound D)
    let A := fun j=>realInput (ι j) T
    Tendsto (fun j=>(A j).card) atTop atTop ∧ ∃ ε : ℝ, 0<ε ∧ ∀ᶠ j in atTop,
      ((image₂ (fun x y=>x^2+x*y+y^2) (A j) (A j)).card:ℝ)≤((A j).card:ℝ)^(2-ε) := by
  let L (j : ℕ) := CubicField.Extension (F j)
  let T := fixedRadius (cubicBound D) (quadraticBound D)
  let X := Real.sqrt (cubicBound D)
  have xp : 0<X := Real.sqrt_pos.mpr (zero_lt_one.trans_le (threshold_ge_one one).1)
  have window : 2*X≤T := le_max_left ..
  have tp : 0<T := (mul_pos (by norm_num : (0:ℝ)<2) xp).trans_le window
  have hp : 0<Real.sqrt ((cubicBound D)^3) :=
    Real.sqrt_pos.mpr (pow_pos (zero_lt_one.trans_le (threshold_ge_one one).1) _)
  exact compression_of_orbit_gain L _ (fun j=>Module.finrank_pos (R:=ℚ) (M:=F j)) grows
    (fun j=>MixedField.realPlaces (F j)) (fun j=>MixedField.complexPlaces (F j)) ι
    (⟨T,tp.le⟩:ℝ≥0) tp hp (fun j=>(level_radii (F j) D one (disc j)).1)
    (lower_population_base one window) cp gp orbit

end SplitRigidity.UROP.UnitOrbits
