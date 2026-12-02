import SplitRigidity.BalancedLabels
import Mathlib.Algebra.MvPolynomial.Degrees
open Finset Complex MvPolynomial
open scoped Classical BigOperators ComplexConjugate IntermediateField
noncomputable section
namespace SplitRigidity.UROP.Balanced

def firstScalar : ℂ := -omega^2/(1+2*omega)
def secondScalar : ℂ := omega/(1+2*omega)
private theorem delta_nonzero : 1+2*omega≠0 := by
  intro z
  have h := congrArg Complex.im z
  simp [omega] at h

theorem scalar_coordinates (v : ℂ) : (scalar v:ℂ)=firstScalar*v+secondScalar*conj v := by
  calc
    _ = (omega*conj v-omega^2*v)/(1+2*omega) := (eq_div_iff delta_nonzero).mpr (by rw [mul_comm];exact coordinate_equation v)
    _ = _ := by unfold firstScalar secondScalar;ring

theorem const_nonzero : firstScalar≠0 ∧ secondScalar≠0 := by
  have nz := omega_primitive.ne_zero (by decide)
  exact ⟨div_ne_zero (neg_ne_zero.mpr (pow_ne_zero _ nz)) delta_nonzero,div_ne_zero nz delta_nonzero⟩

private theorem const_mem (j : ℕ) : firstScalar∈Seven.composite j ∧ secondScalar∈Seven.composite j := by
  let K := Seven.composite j
  have w : omega∈K := (show ℚ⟮omega⟯≤K from le_sup_left) (IntermediateField.mem_adjoin_simple_self ℚ omega)
  have de : 1+2*omega∈K := K.add_mem K.one_mem (K.mul_mem (K.natCast_mem 2) w)
  exact ⟨K.div_mem (K.neg_mem (K.pow_mem w 2)) de,K.div_mem w de⟩

def sourceParams (b c : ℂ) : Fin 4→ℂ :=
  ![firstScalar*b, secondScalar*conj b, firstScalar*c,secondScalar*conj c]

theorem witness_params (j : ℕ) (b : ℂ) (hb : b∈rotated j) :
    ∃ u v : Seven.composite j,
      (u:ℂ)=firstScalar*b ∧ (v:ℂ)=secondScalar*conj b := by
  let K := Seven.composite j
  have left : b∈K := (show Seven.base j≤K from le_sup_right) (rotated_mem_base hb)
  have right : conj b∈K := (show Seven.base j≤K from le_sup_right) (phase_mem_conj j (rotated_mem_base hb))
  exact ⟨⟨_,K.mul_mem (const_mem j).1 left⟩,⟨_,K.mul_mem (const_mem j).2 right⟩,rfl,rfl⟩

theorem block_mem_base {j : ℕ} {z : ℂ} (hz : z∈blocks j) : z∈Seven.base j := by
  rcases mem_union.mp hz with first|third
  · rcases mem_union.mp first with pos|neg
    · exact rotated_mem_base pos
    · obtain ⟨b,hb,rfl⟩ := mem_image.mp neg
      exact (Seven.base j).neg_mem (rotated_mem_base hb)
  · obtain ⟨b,hb,rfl⟩ := mem_image.mp third
    exact (Seven.base j).sub_mem (phase_mem_conj j (rotated_mem_base hb)) (rotated_mem_base hb)

/-- Every target in all three blocks has two parameter coordinates in
the predecessor field. Their combination determines its real scalar. -/
theorem scalar_target_cover (j : ℕ) {s : ℝ} (hs : s∈input (j+1)) :
    ∃ l : Fin 7×Fin 7, ∃ u v : Seven.composite j,
      (s:ℂ)=localMultiplier j l*(u:ℂ)+conj (localMultiplier j l)*(v:ℂ) := by
  have rotate {b : ℂ} (hb : b∈rotated (j+1)) :
      ∃ l,∃ w∈rotated j,b=localMultiplier j l*w := by
    rw [rotated_succ] at hb
    obtain ⟨l,_,z⟩ := mem_biUnion.mp hb
    obtain ⟨w,hw,hw'⟩ := mem_image.mp z
    exact ⟨_,_,hw,hw'.symm⟩
  obtain ⟨b,bmem,rfl⟩ := mem_image.mp hs
  rcases mem_union.mp bmem with base|third
  · rcases mem_union.mp base with pos|neg
    · obtain ⟨l,w,hw,rfl⟩ := rotate pos
      obtain ⟨u,v,hu,hv⟩ := witness_params j w hw
      exact ⟨l,u,v,by rw [scalar_coordinates,hu,hv,map_mul];ring⟩
    · obtain ⟨b,hb,rfl⟩ := mem_image.mp neg
      obtain ⟨l,w,hw,rfl⟩ := rotate hb
      obtain ⟨u,v,hu,hv⟩ := witness_params j w hw
      exact ⟨l,-u,-v,by
        change (scalar (-(localMultiplier j l*w)):ℂ)=localMultiplier j l*((-u:Seven.composite j):ℂ)+conj (localMultiplier j l)*((-v:Seven.composite j):ℂ)
        simp only [scalar_coordinates,map_neg,NegMemClass.coe_neg,map_mul,hu,hv];ring⟩
  · obtain ⟨b,hb,rfl⟩ := mem_image.mp third
    obtain ⟨l,w,hw,rfl⟩ := rotate hb
    let K := Seven.composite j
    have u : w∈K := (show Seven.base j≤K from le_sup_right) (rotated_mem_base hw)
    have v : conj w∈K := (show Seven.base j≤K from le_sup_right) (phase_mem_conj j (rotated_mem_base hw))
    let a := firstScalar
    let c := secondScalar
    refine ⟨l,⟨(c-a)*w,K.mul_mem (K.sub_mem (const_mem j).2 (const_mem j).1) u⟩,
      ⟨(a-c)*conj w,K.mul_mem (K.sub_mem (const_mem j).1 (const_mem j).2) v⟩,?_⟩
    simp only [scalar_coordinates,map_sub,map_mul,starRingEnd_self_apply,map_sub, a,c]
    ring

end SplitRigidity.UROP.Balanced
