import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.Pigeonhole
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Finset.NAry
import Mathlib.Tactic

open Finset
open scoped BigOperators Classical
namespace SplitRigidity.UROP
noncomputable section

/-- U04, the final conversion from degree saving to cardinality saving.
The output and population inequalities are explicit inputs to this numerical step. -/
theorem degree_saving {L θ n y : ℝ} (d : ℕ) (hL : 1<L) (ht : 0<θ) (ht' : θ<1)
    (hn : 0<n) (population : n≤L^d) (outputs : y≤θ^d*n^2) :
    0 < -Real.log θ/Real.log L ∧ y ≤ n^(2-(-Real.log θ/Real.log L)) := by
  have lL := Real.log_pos hL
  have lt := Real.log_neg ht ht'
  have bound := Real.log_le_log hn population
  rw [Real.log_pow] at bound
  have gain : (d:ℝ)*Real.log θ ≤ Real.log n*(Real.log θ/Real.log L) := by
    rw [←mul_div_assoc]
    apply (le_div_iff₀ lL).mpr
    nlinarith only [mul_le_mul_of_nonpos_right bound lt.le]
  constructor
  · exact div_pos (neg_pos.mpr lt) lL
  · apply outputs.trans
    rw [← Real.rpow_natCast θ d, Real.rpow_def_of_pos ht, ←Real.rpow_natCast n 2,
      Real.rpow_def_of_pos hn,←Real.exp_add,Real.rpow_def_of_pos hn,Real.exp_le_exp]
    push_cast
    rw [neg_div,sub_neg_eq_add,mul_add,mul_comm (Real.log θ) (d:ℝ),add_comm]
    exact add_le_add_left gain _

/-- U06, a nonzero difference with a sufficiently large intersection.
All ordered pairs of unequal inputs are counted once. -/
theorem shift_overlap (C : Finset ℝ) (hN : 2≤C.card) :
    ∃ h : ℝ, h≠0 ∧
      C.card*(C.card-1) ≤ (image₂ (·-·) C C).card * (C.filter (fun x => x+h ∈ C)).card := by
  let f (p : ℝ×ℝ) := p.1-p.2
  let D := C.offDiag.image f
  have pos : 0<C.offDiag.card := by
    rw [offDiag_card]
    have hh := Nat.mul_le_mul_right C.card hN
    omega
  have ne : D.Nonempty := (card_pos.mp pos).image f
  let fiber (h:ℝ) := C.offDiag.filter (fun p => f p=h)
  obtain ⟨h,hh,largest⟩ := D.exists_max_image (fun d => (fiber d).card) ne
  obtain ⟨p,hp,hval⟩ := mem_image.mp hh
  have hn : h ≠ 0 := by rw [←hval];exact sub_ne_zero.mpr (mem_offDiag.mp hp).2.2
  refine ⟨h,hn,?_⟩
  have sumcard : C.offDiag.card = ∑ d ∈ D, (fiber d).card := card_eq_sum_card_image f C.offDiag
  have cap : (fiber h).card ≤ (C.filter (fun x => x+h∈C)).card := by
    apply card_le_card_of_injOn Prod.snd
    · intro p hp
      obtain ⟨hC,hph⟩ := mem_filter.mp hp
      have eqn : p.1-p.2=h := hph
      exact mem_filter.mpr ⟨(mem_offDiag.mp hC).2.1,(show p.2+h=p.1 by linarith) ▸ (mem_offDiag.mp hC).1⟩
    · intro p hp p' hp' he
      have e1 : p.1-p.2=h := (mem_filter.mp hp).2
      have e2 : p'.1-p'.2=h := (mem_filter.mp hp').2
      exact Prod.ext (by linarith) he
  have sub : D ⊆ image₂ (·-·) C C := by
    rintro d hd
    obtain ⟨p,hp,rfl⟩ := mem_image.mp hd
    exact mem_image₂.mpr ⟨p.1,(mem_offDiag.mp hp).1,p.2,(mem_offDiag.mp hp).2.1,rfl⟩
  calc
    _ = C.offDiag.card := by rw [offDiag_card,Nat.mul_sub,Nat.mul_one]
    _ = _ := sumcard
    _ ≤ ∑ _d ∈ D,(fiber h).card := sum_le_sum (fun d hd => largest d hd)
    _ = D.card * (fiber h).card := by simp
    _ ≤ _ := Nat.mul_le_mul (card_le_card sub) cap

def eisenstein (x y:ℝ) : ℝ := x^2+x*y+y^2

/-- The input shifts hit two numerators in C. Consequently every value on
the new Cartesian square belongs to a single affine copy of the old image. -/
theorem transfer_image (C : Finset ℝ) {h:ℝ} (hh : h≠0) :
    let B := C.filter (fun x => x+h∈C)
    let A := B.image (fun b => b/h+1/3)
    A.card=B.card ∧ (image₂ (fun x y => eisenstein x y+x) A A).card ≤ (image₂ eisenstein C C).card := by
  classical
  dsimp only
  constructor
  · apply card_image_of_injective
    intro x y eqn
    exact (div_left_inj' hh).mp (add_right_cancel eqn)
  · let g (z:ℝ) := z/h^2-1/3
    apply le_trans _ (card_image_le (f:=g) (s:=image₂ eisenstein C C))
    apply card_le_card
    rintro t ht
    obtain ⟨x,hx,y,hy,rfl⟩ := mem_image₂.mp ht
    obtain ⟨b,hb,rfl⟩ := mem_image.mp hx
    obtain ⟨v,hv,rfl⟩ := mem_image.mp hy
    refine mem_image.mpr ⟨eisenstein (b+h) v, mem_image₂.mpr ⟨_,(mem_filter.mp hb).2,_,(mem_filter.mp hv).1,rfl⟩,?_⟩
    dsimp [g,eisenstein]; field_simp; ring

/-- U06, the same-set transfer for Q(x,y)+x. Both premises concern this same
finite set C. The existence of growing sets meeting them is a separate question. -/
theorem real_shift_transfer (C : Finset ℝ) (hc : 2≤C.card) {K D c η : ℝ}
    (hK : 0<K) (hD : 0<D) (_hc0 : 0<c) (hc1 : c≤1) (_hη : 0≤η) (hηc : η<c/2)
    (small : ((image₂ eisenstein C C).card:ℝ) ≤ K*(C.card:ℝ)^(2-c))
    (diff : ((image₂ (·-·) C C).card:ℝ) ≤ D*(C.card:ℝ)^(1+η)) :
    let c' := (c-2*η)/(1-η)
    0<c' ∧ ∃ A : Finset ℝ, (C.card:ℝ)^(1-η)/(2*D) ≤ A.card ∧
      ((image₂ (fun x y => eisenstein x y+x) A A).card:ℝ) ≤ K*(2*D)^(2-c')*(A.card:ℝ)^(2-c') := by
  let N : ℝ := C.card
  have hN : 2 ≤ N := by dsimp [N]; exact_mod_cast hc
  have pos : 0<N := by linarith
  have eta : 0<1-η := by linarith
  let c' := (c-2*η)/(1-η)
  have expid : (1-η)*(2-c')=2-c := by dsimp [c']; field_simp;ring
  have hexp : 0≤2-c' := by
    by_contra! neg
    have := mul_neg_of_pos_of_neg eta neg
    rw [expid] at this
    linarith
  refine ⟨div_pos (by linarith) eta,?_⟩
  obtain ⟨h,hh,hcount⟩ := shift_overlap C hc
  let B := C.filter (fun x => x+h∈C)
  let A := B.image (fun x => x/h+1/3)
  obtain ⟨hsize,himage⟩ := transfer_image C hh
  change A.card=B.card at hsize
  change (image₂ _ A A).card ≤ _ at himage
  have hcnt : N*(N-1) ≤ ((image₂ (·-·) C C).card:ℝ)*(A.card:ℝ) := by
    rw [hsize]
    dsimp [N]
    rw [←Nat.cast_one (R:=ℝ),←Nat.cast_sub (show 1≤C.card by omega)]
    exact_mod_cast hcount
  have hb := hcnt.trans (mul_le_mul_of_nonneg_right diff (Nat.cast_nonneg A.card))
  have half : N^2 ≤ 2*(D*N^(1+η)*A.card) := by nlinarith only [hb, mul_nonneg pos.le (sub_nonneg.mpr hN)]
  have prod : N^(1-η)*N^(1+η)=N^2 := by
    rw [←Real.rpow_add pos,show 1-η+(1+η)=(2:ℝ) by ring,Real.rpow_two]
  have input : N^(1-η) ≤ (2*D)*(A.card:ℝ) := by
    apply le_of_mul_le_mul_right _ (Real.rpow_pos_of_pos pos (1+η))
    rw [prod]
    linarith only [half]
  refine ⟨A,(div_le_iff₀ (by positivity)).mpr (by simpa [N,mul_comm] using input),?_⟩
  have raised := Real.rpow_le_rpow (Real.rpow_nonneg pos.le _) input hexp
  rw [←Real.rpow_mul pos.le,expid,Real.mul_rpow (by positivity) (Nat.cast_nonneg _)] at raised
  have im : ((image₂ (fun x y => eisenstein x y+x) A A).card:ℝ) ≤ (image₂ eisenstein C C).card :=
    by exact_mod_cast himage
  exact (im.trans small).trans (by simpa only [mul_assoc] using mul_le_mul_of_nonneg_left raised hK.le)

end
end SplitRigidity.UROP
