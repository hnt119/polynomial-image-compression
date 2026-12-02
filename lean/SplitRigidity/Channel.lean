import SplitRigidity.SpectrumAssemble
import SplitRigidity.IdealExpansion

open scoped BigOperators Classical
open Finset IsLocalRing
noncomputable section
namespace SplitRigidity.Spectrum
open LocalCriterion

variable {S : Type*} [CommRing S] [Fintype S] [IsLocalRing S] [Fintype (ResidueField S)]
local notation "φ" => residue S
local notation "q" => (Fintype.card (ResidueField S) : ℝ)
local notation "m" => (Finset.card (resFiber (0:ResidueField S)) : ℝ)
private def unitsSet (S : Type*) [CommRing S] [Fintype S] [IsLocalRing S] : Finset S :=
  univ.filter (fun w => residue S w ≠ 0)
local notation "U" => unitsSet S
local notation "D" => (Finset.card (unitsSet S) : ℝ)

private theorem units_card : D = (q-1)*m := by
  have eqsum : D = ∑ w:S, if φ w ≠ 0 then (1:ℝ) else 0 := by
    simp only [←Finset.sum_filter,sum_const,nsmul_eq_mul,mul_one,unitsSet]
  rw [eqsum,sum_residue_pullback (fun u => if u≠0 then (1:ℝ) else 0)]
  rw [←Finset.sum_filter,sum_const,nsmul_eq_mul,mul_one]
  have eqs : univ.filter (fun v:ResidueField S => v≠0) = univ.erase 0 := by ext; simp
  rw [eqs,card_erase_of_mem (mem_univ _),card_univ,Nat.cast_sub (Fintype.card_pos),Nat.cast_one,mul_comm]

omit [Fintype (ResidueField S)] in
private theorem shift_sum (f : S→ℝ) (x:S) :
    ringOp f x = ∑ w ∈ U, f (2*w*x+w^2) := by
  unfold ringOp unitsSet
  rw [sum_filter, ←Equiv.sum_comp (Equiv.addRight x) (fun y:S => if φ y=φ x then (0:ℝ) else f (y^2-x^2))]
  apply sum_congr rfl
  intro w _
  change (if φ (w+x)=φ x then 0 else f ((w+x)^2-x^2)) = _
  rw [map_add,add_eq_right]
  by_cases hw : φ w=0
  · simp [hw]
  · rw [if_neg hw,if_pos hw]
    congr 1
    ring

omit [Fintype (ResidueField S)] in
private theorem sum_shift_output (h2 : (2:ResidueField S)≠0) (f : S→ℝ) :
    ∑ x,ringOp f x = D*∑ t,f t := by
  simp_rw [shift_sum]
  rw [sum_comm]
  calc
    _ = ∑ _w ∈ U,∑ t, f t := by
      apply sum_congr rfl
      intro w hw
      have hw' : IsUnit w := (residue_ne_zero_iff_isUnit _).mp (mem_filter.mp hw).2
      have htwo : IsUnit (2:S) := (residue_ne_zero_iff_isUnit _).mp (by rw [map_ofNat]; exact h2)
      let e := (Units.mulLeft (htwo.mul hw').unit).trans (Equiv.addRight (w^2))
      exact e.sum_comp f
    _ = _ := by rw [sum_const,nsmul_eq_mul]

omit [Fintype (ResidueField S)] in
private theorem degree_pos : 0 < D := by
  exact_mod_cast card_pos.mpr ⟨1,by simp [unitsSet]⟩

def diffRows (x t:S) : Prop := ∃ y:S, y^2-x^2=t

private def entry (x t:S) : ℝ := D⁻¹ * ringOp (fun u => if u=t then 1 else 0) x

omit [Fintype (ResidueField S)] in
private theorem entry_apply (f:S→ℝ) (x:S) : ∑ t,entry x t * f t = D⁻¹ * ringOp f x := by
  simp only [entry, mul_assoc, ←mul_sum, shift_sum]
  congr 1
  simp_rw [sum_mul]
  rw [sum_comm]
  apply sum_congr rfl
  intro w _
  simp [ite_mul]

def squareKernel (h2 : (2:ResidueField S)≠0) :
    Kernel diffRows (countingLaw S) (countingLaw S) where
  transition := entry
  nonneg x t := mul_nonneg (inv_nonneg.mpr (Nat.cast_nonneg _)) (sum_nonneg fun y _ => by
    dsimp only; split_ifs <;> norm_num)
  stochastic x := by
    simpa [shift_sum,degree_pos.ne',mul_comm] using (entry_apply (fun _ : S => (1:ℝ)) x)
  marginal t := by
    simp only [countingLaw_weight,entry,←mul_sum,sum_shift_output h2,
      Finset.sum_ite_eq',Finset.mem_univ,if_true,mul_one]
    field_simp [degree_pos.ne']
  supported x t _ hr := by
    have h (y:S) : y^2-x^2≠t := fun hy => hr ⟨y,hy⟩
    simp [entry,ringOp,h]

theorem squareKernel_centered_of_field (h2 : (2:ResidueField S)≠0) (hq : 19≤q)
    (field : ∀ (g : ResidueField S → ℝ), (∑ u, g u)=0 →
      ∑ x,(fieldOp g x)^2 ≤ 2*q*∑ u,(g u)^2) :
    CenteredContraction (squareKernel h2) := by
  intro f hf
  have npos : (0:ℝ)< Nat.card S := by exact_mod_cast Nat.card_pos
  change (∑ x,(countingLaw S).weight x * f x) = 0 at hf
  simp only [countingLaw_weight,← mul_sum,mul_eq_zero,inv_eq_zero,npos.ne',false_or] at hf
  have raw := ringOp_centered_sq_of_field h2 field f hf
  change ∑ x,(countingLaw S).weight x * (∑ t,entry x t*f t)^2 ≤
    1/4 * ∑ t,(countingLaw S).weight t * (f t)^2
  simp only [countingLaw_weight,entry_apply,mul_pow,←mul_sum]
  have mp : 0<m := by exact_mod_cast card_pos.mpr ⟨0,by simp [resFiber]⟩
  have dpos := degree_pos (S:=S)
  have coeff : 2*q*m^2 ≤ D^2/4 := by
    rw [units_card]
    have hc : 8*q ≤ (q-1)^2 := by nlinarith [sq_nonneg (q-19)]
    nlinarith only [mul_le_mul_of_nonneg_right hc (sq_nonneg m)]
  have bound := raw.trans (mul_le_mul_of_nonneg_right coeff (sum_nonneg (s:=univ) fun i _ => sq_nonneg (f i)))
  have hsmall : D⁻¹^2*(∑ x,(ringOp f x)^2) ≤ (1/4:ℝ)*∑ t,(f t)^2 := by
    field_simp [dpos.ne']
    nlinarith only [bound]
  nlinarith only [mul_le_mul_of_nonneg_left hsmall (inv_pos.mpr npos).le]

/-- The actual normalized relation on every manuscript factor, with both
inputs carrying the counting probability law and arbitrary target sets. -/
theorem factor_diff_invBound {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
    (f : Factor O) [Fintype (DVRQuot O f.depth)] :
    InvBound (fun x t : DVRQuot O f.depth => ∃ y,y^2-x^2=t) (countingLaw _) (countingLaw _) := by
  let R := DVRQuot O f.depth
  letI : Nontrivial R := (Ideal.Quotient.factor_surjective (Ideal.pow_le_self (I:=maximalIdeal O) f.positive.ne')).nontrivial
  letI : IsLocalRing R := IsLocalRing.of_surjective' _ (Ideal.Quotient.mk_surjective (I:=(maximalIdeal O)^f.depth))
  letI : Fintype R := inferInstanceAs (Fintype (DVRQuot O f.depth))
  letI : Finite (ResidueField R) := Finite.of_surjective (residue R) Ideal.Quotient.mk_surjective
  letI : Fintype (ResidueField R) := Fintype.ofFinite _
  obtain ⟨_,h2,hq⟩ := factor_residue_facts f
  exact invBound_of_local_criterion (squareKernel h2)
    (squareKernel_centered_of_field h2 (by exact_mod_cast hq) (fun _ hc => fieldOp_centered_sq h2 hc))
    (factor_normalized_singleton f)

/-- Uniform average over units for the arithmetic map of Lemma 18. -/
def quadraticChannel (A B : Sˣ) (f : S→ℝ) (x:S) : ℝ :=
  (Fintype.card Sˣ : ℝ)⁻¹ * ∑ w : Sˣ,f ((A:S)*w*x+(B:S)*w^2)

omit [Fintype (ResidueField S)] in
private def unitEquiv : Sˣ ≃ U :=
  { toFun := fun w => ⟨w, mem_filter.mpr ⟨mem_univ _,(residue_ne_zero_iff_isUnit _).mpr w.isUnit⟩⟩
    invFun := fun w => ((residue_ne_zero_iff_isUnit _).mp (mem_filter.mp w.2).2).unit
    left_inv := fun _ => Units.ext rfl
    right_inv := fun _ => rfl }

omit [Fintype (ResidueField S)] in
private theorem unit_average_relabel (A B : Sˣ) (h2 : (2:ResidueField S)≠0) :
    ∃ E : S≃S, ∀ (f:S→ℝ) (x:S),
      quadraticChannel A B f x = D⁻¹ * ringOp (fun t => f ((B:S)*t)) (E x) := by
  have htwo : IsUnit (2:S) := (residue_ne_zero_iff_isUnit _).mp (by rw [map_ofNat];exact h2)
  let c := A*(htwo.unit*B)⁻¹
  refine ⟨Units.mulLeft c,?_⟩
  intro f x
  have cval : (2:S)*B*(c:S) = A := by
    calc
      _ = (A:S)*(↑(htwo.unit*B) * (↑(htwo.unit*B)⁻¹:S)) := by
        change (2:S)*B*((A:S)*↑(htwo.unit*B)⁻¹) = (A:S)*((2*B)*↑(htwo.unit*B)⁻¹)
        ring
      _ = _ := by rw [Units.mul_inv,mul_one]
  have card : (Fintype.card Sˣ:ℝ)=D := by exact_mod_cast (Fintype.card_congr (unitEquiv (S:=S))).trans (Fintype.card_coe U)
  rw [quadraticChannel,card,shift_sum]
  congr 1
  let k (w:S) := f ((B:S)*(2*w*((c:S)*x)+w^2))
  calc
    _ = ∑ w:Sˣ,k w := by
      apply sum_congr rfl
      intro w _
      apply congrArg f
      change (A:S)*(w:S)*x+(B:S)*(w:S)^2 = (B:S)*(2*(w:S)*((c:S)*x)+(w:S)^2)
      linear_combination (norm := ring) -((w:S)*x)*cval
    _ = ∑ w:U,k w := Equiv.sum_comp (unitEquiv (S:=S)) (fun w => k w.val)
    _ = _ := Finset.sum_coe_sort U k

/-- Squared norm upper bound, with the mean-zero condition on the full target
quotient and the unit parameter sampled uniformly. Uniform L² norms divide
both sums by the same positive ring cardinality. -/
theorem quadraticChannel_upper (A B : Sˣ) (h2 : (2:ResidueField S)≠0)
    (f:S→ℝ) (hf : ∑ t,f t=0) :
    ∑ x,(quadraticChannel A B f x)^2 ≤ (2*q/(q-1)^2)*∑ t,(f t)^2 := by
  obtain ⟨e,he⟩ := unit_average_relabel A B h2
  let g (t:S) := f ((B:S)*t)
  have hg : ∑ t,g t=0 := (Equiv.sum_comp (Units.mulLeft B) f).trans hf
  have norm : ∑ t,(g t)^2=∑ t,(f t)^2 := Equiv.sum_comp (Units.mulLeft B) (fun t => (f t)^2)
  have raw := ringOp_centered_sq_of_field h2 (fun _ hc => fieldOp_centered_sq h2 hc) g hg
  rw [norm] at raw
  have deg := units_card (S:=S)
  have dpos := degree_pos (S:=S)
  have mp : 0<m := by exact_mod_cast card_pos.mpr ⟨0,by simp [resFiber]⟩
  have qp : q-1≠0 := by intro bad; rw [bad,zero_mul] at deg; linarith
  have scale : D⁻¹^2*(2*q*m^2) = 2*q/(q-1)^2 := by
    rw [deg]
    field_simp [qp,mp.ne']
  calc
    _ = D⁻¹^2 * ∑ x,(ringOp g x)^2 := by
      simp_rw [he,mul_pow]
      rw [←mul_sum,Equiv.sum_comp e (fun x => (ringOp g x)^2)]
    _ ≤ _ := by rw [←scale,mul_assoc]; exact mul_le_mul_of_nonneg_left raw (sq_nonneg _)

/-- A nonzero centered test attaining the normalized bound for the same
uniform-unit channel, for every choice of unit coefficients. -/
theorem quadraticChannel_attains (A B : Sˣ) (h2 : (2:ResidueField S)≠0)
    (hq : 3<Fintype.card (ResidueField S)) :
    ∃ f:S→ℝ, (∑ x,f x)=0 ∧ (0<∑ x,(f x)^2) ∧
      (∑ x,(quadraticChannel A B f x)^2) = (2*q/(q-1)^2)*∑ x,(f x)^2 := by
  obtain ⟨g,hg,hp,eqg⟩ := ringOp_attains h2 hq
  let eB := Units.mulLeft B
  let f (t:S) := g (eB.symm t)
  have comp : (fun t:S => f ((B:S)*t)) = g := by
    funext t
    exact congrArg g (eB.symm_apply_apply t)
  have sumf : (∑ t, f t) = ∑ t,g t := Equiv.sum_comp eB.symm g
  have norm : (∑ t,(f t)^2) = ∑ t,(g t)^2 := Equiv.sum_comp eB.symm (fun t => (g t)^2)
  refine ⟨f,sumf.trans hg,norm ▸ hp,?_⟩
  obtain ⟨e,he⟩ := unit_average_relabel A B h2
  have deg := units_card (S:=S)
  have dpos := degree_pos (S:=S)
  have mp : 0<m := by exact_mod_cast card_pos.mpr ⟨0,by simp [resFiber]⟩
  have qp : q-1≠0 := by intro bad; rw [bad,zero_mul] at deg; linarith
  simp_rw [he,comp,mul_pow]
  rw [←mul_sum,Equiv.sum_comp e (fun x => (ringOp g x)^2),eqg,norm,deg]
  field_simp [qp,mp.ne']

end SplitRigidity.Spectrum
