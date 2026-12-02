import SplitRigidity.UROPRelativeOrder

open Finset NumberField NumberField.InfinitePlace
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits
variable {K E : Type*} [Field K] [NumberField K] [Field E] [NumberField E] {d : ℕ}

def RelativeEisenstein.inventory {P : RelativePairing K E d} (A : RelativeEisenstein P) (H : ℝ) :
    Set (𝓞 E)ˣ := {u | u∈A.group ∧ logSize (relativeProjection P.places u.val) ≤ H}

/-- A bounded relative-log window is finite. The real extensions have
unit modulus and the two nonreal extensions have reciprocal moduli. -/
theorem unit_window_finite (P : RelativePairing K E d) (G : Subgroup (𝓞 E)ˣ)
    (inside : G≤normOneGroup P.conjugation) (H : ℝ) :
    {u∈G | logSize (relativeProjection P.places u.val) ≤ H}.Finite := by
  let M := max 1 (Real.exp H)
  apply (inputBox E M).finite_toSet.preimage (f:=Units.val) Units.val_injective.injOn |>.subset
  intro u hu
  obtain ⟨hg,small⟩ := hu
  have gnorm := inside hg
  have hn := (mem_normOneGroup _ _).mp gnorm
  have pos (w : InfinitePlace E) : 0<w (u.val:E) :=
    w.pos_iff.mpr ((Subalgebra.coe_eq_zero _).not.mpr u.ne_zero)
  have normOne (w : InfinitePlace E) : w (u.val:E) * w (P.conjugation u.val:E)=1 := by
    rw [←map_mul,←show ((relNorm P.conjugation u.val:𝓞 E):E)=(u.val:E)*(P.conjugation u.val:E) from rfl,hn]
    simp
  have gb (i : Fin d) : |Real.log (P.places (.inr (.inl i)) (u.val:E))|≤H := by
    change ∑ i,|relativeProjection P.places u.val i|≤H at small
    rw [projection_is_log P u gnorm] at small
    exact (single_le_sum (fun j _ => abs_nonneg (Real.log (P.places (.inr (.inl j)) (u.val:E)))) (mem_univ i)).trans small
  apply mem_inputBox.mpr
  intro w
  obtain ⟨i,rfl⟩ := P.places.surjective w
  rcases i with i | i|i
  · have norm := normOne (P.places (.inl i))
    rw [P.over_real] at norm
    have eq : P.places (.inl i) (u.val:E)=1 := by nlinarith [pos (P.places (.inl i))]
    exact eq.trans_le (le_max_left ..)
  · apply le_trans _ (le_max_right ..)
    simpa only [Real.exp_log (pos _)] using Real.exp_le_exp.mpr (abs_le.mp (gb i)).2
  · have norm := normOne (P.places (.inr (.inl i)))
    rw [P.over_complex] at norm
    have logs := congrArg Real.log norm
    rw [Real.log_mul (pos _).ne' (pos _).ne',Real.log_one] at logs
    apply le_trans _ (le_max_right ..)
    have bound : Real.log (P.places (.inr (.inr i)) (u.val:E))≤H := by linarith [(abs_le.mp (gb i)).1]
    simpa only [Real.exp_log (pos _)] using Real.exp_le_exp.mpr bound

theorem order_inventory_finite {P : RelativePairing K E d} (A : RelativeEisenstein P) (H : ℝ) :
    (A.inventory H).Finite := unit_window_finite P A.group inf_le_left H

/-- The reported 2^d bound on the number of genuine order units at the original
radius. Its inputs are the quadratic extension data, signature and discriminant
bound. The lattice counting, ideal census and order-index costs are conclusions. -/
theorem relative_order_population {P : RelativePairing K E d} (hd : 0<d) (A : RelativeEisenstein P)
    (B : ℝ) (hB : 1<B)
    (disc : (2:ℝ)^(3*d)*Real.sqrt |(discr E:ℝ)| < Real.pi^(3*d)*B^(6*d))
    (T : ℝ) (large : Real.exp (2*(6*Real.exp 1*(27*(64*B^12*(2*B^2+1)^3))*Real.log B)/3)≤T) :
    2^d ≤ ((order_inventory_finite A (d*cutoff T)).toFinset).card := by
  let C₀ := 64*B^12*(2*B^2+1)^3
  let W := 27*C₀
  let H := (d:ℝ)*cutoff T
  let U := (order_inventory_finite A H).toFinset
  let im := U.image (fun u => relativeProjection P.places u.val)
  have bp := zero_lt_one.trans hB
  have g := Real.log_pos hB
  have cge : 1≤C₀ := by
    dsimp [C₀]
    have x : 1≤B^12 := one_le_pow₀ hB.le
    have y : 1≤(2*B^2+1)^3 := one_le_pow₀ (by nlinarith [sq_nonneg B])
    nlinarith [mul_le_mul x y (by norm_num : (0:ℝ)≤1) (by positivity)]
  have wc : 1≤W := by dsimp [W];linarith
  obtain ⟨C,csize,ccover⟩ := maximal_order_cover P B bp disc
  obtain ⟨D,dsize,dcover⟩ := order_cosets A
  obtain ⟨F,fs,fc⟩ := refine_cover (maximalLogs P.places P.conjugation) (logsOfGroup P.places A.group) C D _ ccover dcover
  have count : (F.card:ℝ)≤W^d := by
    have da : (D.card:ℝ) ≤ (27:ℝ)^d := by exact_mod_cast dsize
    calc
      _ ≤ (C.card:ℝ)*D.card := by exact_mod_cast fs
      _ ≤ C₀^d*27^d := mul_le_mul csize da (Nat.cast_nonneg _) (by positivity)
      _ = W^d := by rw [←mul_pow];simp [W,mul_comm]
  have bound : 2^d ≤ im.card := by
    apply candidate_population_of_cover hd wc g (logsOfGroup P.places A.group) F im count fc _ large
    rintro v ⟨u,hu,rfl⟩ small
    exact mem_image.mpr ⟨u,(order_inventory_finite A H).mem_toFinset.mpr ⟨hu,small⟩,rfl⟩
  exact bound.trans card_image_le

/-- The fixed parameter B=2√D_E satisfies the strict Minkowski inequality
at every level with root discriminant at most D_E. -/
theorem radius_from_discriminant {E : Type*} [Field E] [NumberField E] {d : ℕ} (hd : 0<d)
    (D : ℝ) (hD : 1≤D) (bound : Real.sqrt |(discr E:ℝ)|≤D^(3*d)) :
    1<2*Real.sqrt D ∧ (2:ℝ)^(3*d)*Real.sqrt |(discr E:ℝ)|<Real.pi^(3*d)*(2*Real.sqrt D)^(6*d) := by
  have one : 1≤Real.sqrt D := (Real.one_le_sqrt.mpr hD)
  refine ⟨by linarith,?_⟩
  have bp : (2*Real.sqrt D)^2=4*D := by nlinarith [Real.sq_sqrt (zero_le_one.trans hD)]
  have small : 2*D < Real.pi*(2*Real.sqrt D)^2 := by
    rw [bp];nlinarith [Real.two_le_pi,mul_le_mul_of_nonneg_right Real.two_le_pi (zero_le_one.trans hD)]
  apply (mul_le_mul_of_nonneg_left bound (by positivity)).trans_lt
  calc
    _ = (2*D)^(3*d) := (mul_pow _ _ _).symm
    _ < (Real.pi*(2*Real.sqrt D)^2)^(3*d) := pow_lt_pow_left₀ small (by positivity) (by omega)
    _ = _ := by rw [mul_pow,←pow_mul,show 2*(3*d)=6*d by omega]

end SplitRigidity.UROP.UnitOrbits
