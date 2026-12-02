import SplitRigidity.UROPRelativePopulation
import SplitRigidity.UROPCoverCovolume

open Finset NumberField
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits
variable {K E : Type*} [Field K] [NumberField K] [Field E] [NumberField E] {d : ℕ}

/-- Apply the lattice covolume argument to actual relative-unit projections.
Finiteness comes from all conjugates, and full rank from the finite covering. -/
private theorem group_covolume (P : RelativePairing K E d) (hd : 0<d)
    (G : Subgroup (𝓞 E)ˣ) (gn : G≤normOneGroup P.conjugation)
    (C : Finset (Fin d→ℝ)) (g J : ℝ) (hg : 0<g) (hJ : 0≤J)
    (card : (C.card:ℝ)≤J^d)
    (cover : ∀x : Fin d→ℝ,∃c∈C,∃v∈logsOfGroup P.places G,logSize (x-(c+v))≤3*d*g) :
    ZLattice.covolume (logsOfGroup P.places G).toIntSubmodule ≤ (J*6*Real.exp 1*g)^d := by
  let L := (logsOfGroup P.places G).toIntSubmodule
  have finite := (unit_window_finite P G gn 1).image (fun u => relativeProjection P.places u.val)
  have bounded : {v : L | logSize v.val<1}.Finite := by
    refine (finite.preimage (f:=fun v:L => v.val) Subtype.val_injective.injOn).subset ?_
    rintro v hv
    obtain ⟨u,hu,eq⟩ := v.property
    exact ⟨u,⟨hu,eq.symm ▸ hv.le⟩,eq⟩
  letI : DiscreteTopology L := discrete_logs L bounded
  letI : IsZLattice ℝ L := full_span_of_cover L C (by positivity : 0≤3*(d:ℝ)*g) cover
  exact covolume_bound hd L C hg hJ card cover

/-- Both regulator bounds use Euclidean-coordinate volume on the chosen
relative logarithms. The index loss 27^d enters only the order bound. -/
theorem relative_covolumes {P : RelativePairing K E d} (hd : 0<d) (A : RelativeEisenstein P)
    (B : ℝ) (hB : 1<B)
    (disc : (2:ℝ)^(3*d)*Real.sqrt |(discr E:ℝ)| < Real.pi^(3*d)*B^(6*d)) :
    let J := 64*B^12*(2*B^2+1)^3
    ZLattice.covolume (maximalLogs P.places P.conjugation).toIntSubmodule ≤ (J*6*Real.exp 1*Real.log B)^d ∧
    ZLattice.covolume (logsOfGroup P.places A.group).toIntSubmodule ≤ ((27*J)*6*Real.exp 1*Real.log B)^d := by
  dsimp only
  let J := 64*B^12*(2*B^2+1)^3
  have bp := zero_lt_one.trans hB
  have g := Real.log_pos hB
  obtain ⟨C,cs,cover⟩ := maximal_order_cover P B bp disc
  refine ⟨group_covolume P hd _ le_rfl C _ J g (by dsimp [J];positivity) cs cover,?_⟩
  obtain ⟨D,ds,dc⟩ := order_cosets A
  obtain ⟨F,fs,fc⟩ := refine_cover (maximalLogs P.places P.conjugation) (logsOfGroup P.places A.group) C D _ cover dc
  have count : (F.card:ℝ)≤(27*J)^d := by
    have da : (D.card:ℝ)≤(27:ℝ)^d := by exact_mod_cast ds
    have nn : (0:ℝ)≤J^d := by dsimp [J];positivity
    calc
      _ ≤ (C.card:ℝ)*D.card := by exact_mod_cast fs
      _ ≤ J^d*27^d := mul_le_mul cs da (Nat.cast_nonneg _) nn
      _ = _ := by rw [←mul_pow,mul_comm]
  exact group_covolume P hd _ inf_le_left F _ (27*J) g (by dsimp [J];positivity) count fc

end SplitRigidity.UROP.UnitOrbits
