import SplitRigidity.UROPUnitCover
import SplitRigidity.UROPLattice
import Mathlib.Algebra.Module.ZLattice.Covolume

open MeasureTheory Finset
open scoped Classical BigOperators ENNReal Topology
noncomputable section
namespace SplitRigidity.UROP.UnitOrbits

theorem continuous_logSize {d : ℕ} : Continuous (logSize (d:=d)) := by
  unfold logSize
  fun_prop

/-- A subgroup whose bounded log windows are finite is discrete. -/
theorem discrete_logs {d : ℕ} (L : Submodule ℤ (Fin d→ℝ))
    (bounded : {x : L | logSize x.val<1}.Finite) : DiscreteTopology L := by
  apply discreteTopology_of_isOpen_singleton_zero
  apply isOpen_singleton_of_finite_mem_nhds 0 _ bounded
  exact (isOpen_lt (continuous_logSize.comp continuous_subtype_val) continuous_const).mem_nhds
    (by simp [logSize])

/-- A finite cover by translates of a bounded lattice neighborhood forces
the real linear span of the subgroup to be the entire logarithm space. -/
theorem full_span_of_cover {d : ℕ} (L : Submodule ℤ (Fin d→ℝ)) [DiscreteTopology L]
    (C : Finset (Fin d→ℝ)) {s : ℝ} (hs : 0≤s)
    (cover : ∀x : Fin d→ℝ,∃c∈C,∃u∈L,logSize (x-(c+u))≤s) : IsZLattice ℝ L := by
  let V := Submodule.span ℝ (L : Set (Fin d→ℝ))
  have bounded (x : Fin d→ℝ) : ∃u∈L, ‖x-u‖≤(∑c∈C,‖c‖)+s := by
    obtain ⟨c,hc,u,hu,h⟩ := cover x
    have norm_log (v : Fin d→ℝ) : ‖v‖≤logSize v := by
      apply (pi_norm_le_iff_of_nonneg (sum_nonneg (fun i _ => abs_nonneg (v i)))).mpr
      intro i
      exact single_le_sum (fun j _ => abs_nonneg (v j)) (mem_univ i)
    refine ⟨u,hu,?_⟩
    calc
      ‖x-u‖ = ‖c+(x-(c+u))‖ := by congr 1;abel
      _ ≤ ‖c‖+‖x-(c+u)‖ := norm_add_le ..
      _ ≤ _ := add_le_add (single_le_sum (fun z _ => norm_nonneg z) hc) ((norm_log _).trans h)
  refine ⟨eq_top_iff.mpr ?_⟩
  intro x _
  change x∈V
  apply V.closed_of_finiteDimensional.closure_eq ▸ Metric.mem_closure_iff.mpr
  intro ε hε
  let M := (∑c∈C,‖c‖)+s
  have M0 : 0≤M := add_nonneg (sum_nonneg (fun _ _ => norm_nonneg _)) hs
  let t := (M+1)/ε
  have positive : 0<t := div_pos (by linarith) hε
  obtain ⟨u,hu,close⟩ := bounded (t • x)
  refine ⟨t⁻¹ • u,V.smul_mem _ (Submodule.subset_span hu),?_⟩
  rw [dist_eq_norm,show x-t⁻¹ • u=t⁻¹ • (t • x-u) by
    rw [smul_sub,smul_smul,inv_mul_cancel₀ positive.ne',one_smul],norm_smul,Real.norm_eq_abs,abs_of_pos (inv_pos.mpr positive)]
  rw [inv_mul_lt_iff₀ positive]
  change ‖t • x-u‖ < ((M+1)/ε)*ε
  rw [div_mul_cancel₀ _ hε.ne']
  exact close.trans_lt (lt_add_one M)

/-- Averaging the translated covering balls on a genuine fundamental domain. -/
theorem covolume_of_cover {d : ℕ} (hd : 0<d) (L : Submodule ℤ (Fin d→ℝ))
    [DiscreteTopology L] [IsZLattice ℝ L] (C : Finset (Fin d→ℝ)) {s : ℝ} (hs : 0≤s)
    (cover : ∀x : Fin d→ℝ,∃c∈C,∃u∈L,logSize (x-(c+u))≤s) :
    ZLattice.covolume L ≤ C.card*(s^d*(2^d/(d.factorial:ℝ))) := by
  letI : Nonempty (Fin d) := ⟨⟨0,hd⟩⟩
  let B (c : Fin d→ℝ) : Set (Fin d→ℝ) := (fun x => x-c) ⁻¹' logBall d s
  let S := ⋃ c∈C,B c
  have measB (c) : MeasurableSet (B c) := (measurableSet_le continuous_logSize.measurable measurable_const).preimage
    (measurable_id.sub_const _)
  have meas : MeasurableSet S := Finset.measurableSet_biUnion _ (fun c _ => measB c)
  let b := Module.Free.chooseBasis ℤ L
  let F := ZSpan.fundamentalDomain (b.ofZLatticeBasis ℝ)
  have fund : IsAddFundamentalDomain L F volume := ZLattice.isAddFundamentalDomain b volume
  let f := S.indicator (fun _ => (1:ℝ≥0∞))
  have hf : Measurable f := measurable_const.indicator meas
  have lower (x : Fin d→ℝ) : 1 ≤ ∑' l:L, f (l +ᵥ x) := by
    obtain ⟨c,hc,u,hu,h⟩ := cover x
    let l : L := ⟨-u,L.neg_mem hu⟩
    have mem : l +ᵥ x∈S := Set.mem_iUnion₂.mpr ⟨c,hc,by
      change logSize (-u+x-c)≤s
      rwa [show -u+x-c=x-(c+u) by abel]⟩
    exact (by simp [f,mem] : (1:ℝ≥0∞)=f (l+ᵥx)).trans_le (ENNReal.le_tsum l)
  letI : MeasurableVAdd L (Fin d→ℝ) := inferInstanceAs (MeasurableVAdd L.toAddSubgroup _)
  letI : VAddInvariantMeasure L (Fin d→ℝ) volume := inferInstanceAs (VAddInvariantMeasure L.toAddSubgroup _ volume)
  have below : volume F ≤ volume S := by
    calc
      _ = ∫⁻ _x in F, (1:ℝ≥0∞) := by simp
      _ ≤ ∫⁻ x in F, ∑' l:L, f (l+ᵥx) := lintegral_mono lower
      _ = ∑' l:L, ∫⁻ x in F, f (l+ᵥx) :=
        lintegral_tsum (fun g => (hf.comp (measurable_const_vadd g)).aemeasurable)
      _ = ∫⁻ x, f x := (fund.lintegral_eq_tsum'' f).symm
      _ = _ := by simp [f,lintegral_indicator meas]
  have volB (c) : volume (B c)=volume (logBall d s) := by simp [B,sub_eq_add_neg]
  have hi : volume S ≤ C.card*volume (logBall d s) := (measure_biUnion_finset_le C B).trans_eq (by simp [volB])
  have eq := ENNReal.toReal_mono (ENNReal.mul_ne_top (by finiteness) (logBall_finite _)) (below.trans hi)
  rw [ZLattice.covolume_eq_measure_fundamentalDomain _ _ fund]
  simpa [measureReal_def,ENNReal.toReal_mul,logBall_volume s hs] using eq

/-- The factorial cost at radius 3dg produces the exact fixed constant 6eg. -/
theorem covolume_bound {d : ℕ} (hd : 0<d) (L : Submodule ℤ (Fin d→ℝ))
    [DiscreteTopology L] [IsZLattice ℝ L] (C : Finset (Fin d→ℝ)) {g J : ℝ} (hg : 0<g) (hJ : 0≤J)
    (card : (C.card:ℝ) ≤ J^d) (cover : ∀x : Fin d→ℝ,∃c∈C,∃u∈L,logSize (x-(c+u))≤3*d*g) :
    ZLattice.covolume L ≤ (J*6*Real.exp 1*g)^d := by
  have h := covolume_of_cover hd L C (by positivity : 0≤3*(d:ℝ)*g) cover
  have fact := Real.pow_div_factorial_le_exp (d:ℝ) (Nat.cast_nonneg d) d
  rw [show (d:ℝ)=(d:ℝ)*1 from (mul_one _).symm,Real.exp_nat_mul] at fact
  simp only [mul_one] at fact
  apply (h.trans (mul_le_mul_of_nonneg_right card (by positivity))).trans
  calc
    _ = (J*6*g)^d*((d:ℝ)^d/(d.factorial:ℝ)) := by rw [mul_pow,mul_pow,mul_pow,mul_pow,show (6:ℝ)=3*2 by norm_num,mul_pow];ring
    _ ≤ (J*6*g)^d*(Real.exp 1)^d := mul_le_mul_of_nonneg_left fact (by positivity)
    _ = _ := by rw [←mul_pow];ring

end SplitRigidity.UROP.UnitOrbits
