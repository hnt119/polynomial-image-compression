import Mathlib.Algebra.QuadraticAlgebra
import Mathlib.Algebra.Field.IsField
import Mathlib.Tactic

noncomputable section
namespace SplitRigidity.UROP.NormTrace
variable {K : Type*} [Field K]

/-- Coordinates 1,t with t²=Δ. -/
abbrev Algebra2 (Δ : K) := QuadraticAlgebra K Δ 0

def conj {Δ : K} (z : Algebra2 Δ) : Algebra2 Δ := ⟨z.re,-z.im⟩
def norm {Δ : K} (z : Algebra2 Δ) := z.re^2-Δ*z.im^2
def trace {Δ : K} (z : Algebra2 Δ) := 2*z.re

theorem conj_involution {Δ : K} (z : Algebra2 Δ) : conj (conj z)=z := by
  ext <;> simp [conj]

theorem norm_eq_product {Δ : K} (z : Algebra2 Δ) : z*conj z = (algebraMap K (Algebra2 Δ) (norm z)) := by
  ext <;> simp [conj,norm,QuadraticAlgebra.algebraMap_eq] <;> ring

theorem trace_eq_sum {Δ : K} (z : Algebra2 Δ) : z+conj z = (algebraMap K (Algebra2 Δ) (trace z)) := by
  ext <;> simp [conj,trace,QuadraticAlgebra.algebraMap_eq]
  ring

/-- Evaluating t at the two distinct roots gives the split product algebra. -/
def splitEquiv [CharZero K] {Δ s : K} (hs : s≠0) (sq : s^2=Δ) : Algebra2 Δ ≃ₐ[K] K×K where
  toFun z := (z.re+s*z.im,z.re-s*z.im)
  invFun p := ⟨(p.1+p.2)/2,(p.1-p.2)/(2*s)⟩
  left_inv z := by ext <;> dsimp <;> field_simp <;> ring
  right_inv p := by ext <;> dsimp <;> field_simp <;> ring
  map_add' z w := by ext <;> simp <;> ring
  map_mul' z w := by ext <;> simp [←sq] <;> ring
  commutes' x := by ext <;> simp [QuadraticAlgebra.algebraMap_eq]

/-- If Δ has no square root, conjugation divided by the norm inverts each nonzero element. -/
theorem nonsquare_isField {Δ : K} (ns : ∀ s : K,s^2≠Δ) : IsField (Algebra2 Δ) := by
  refine ⟨⟨0,1,zero_ne_one⟩,mul_comm,?_⟩
  intro z hz
  have nn : norm z≠0 := by
    intro h
    by_cases hi : z.im=0
    · have re : z.re=0 := by simpa [norm,hi] using h
      exact hz (by ext <;> simp [hi,re])
    · apply ns (z.re/z.im)
      rw [div_pow]
      exact (div_eq_iff (pow_ne_zero _ hi)).mpr (sub_eq_zero.mp h)
  refine ⟨(norm z)⁻¹ • conj z,?_⟩
  rw [mul_smul_comm,norm_eq_product]
  ext <;> simp [QuadraticAlgebra.re_one,QuadraticAlgebra.im_one,QuadraticAlgebra.algebraMap_eq,nn]

/-- Algebraic norm completion, for any inputs in the rank-two algebra. -/
theorem complete {Δ : K} (a r : K) (ha : a≠0) (z β : Algebra2 Δ) :
    a*norm z+trace (β*z)+r = a*norm (z+a⁻¹ • conj β)+r-norm β/a := by
  simp [trace,norm,conj]
  field_simp
  ring

/-- The report's coordinate map, including its affine trace witness. -/
theorem coordinates [CharZero K] {a b c : K} (ha : a≠0) (hΔ : b^2-4*a*c≠0) (d e r x y : K) :
    let Δ := b^2-4*a*c
    let α : Algebra2 Δ := ⟨-b/(2*a),1/(2*a)⟩
    let β : Algebra2 Δ := ⟨d/2,(b*d-2*a*e)/(2*Δ)⟩
    let z := (x : Algebra2 Δ) - α*(y : Algebra2 Δ)
    α+conj α = ((-b/a : K) : Algebra2 Δ) ∧ norm α=c/a ∧
    a*norm z=a*x^2+b*x*y+c*y^2 ∧ trace (β*z)=d*x+e*y ∧
    a*x^2+b*x*y+c*y^2+d*x+e*y+r = a*norm (z+a⁻¹ • conj β)+r-norm β/a := by
  dsimp only
  let Δ := b^2-4*a*c
  let α : Algebra2 Δ := ⟨-b/(2*a),1/(2*a)⟩
  let β : Algebra2 Δ := ⟨d/2,(b*d-2*a*e)/(2*Δ)⟩
  let z := (x : Algebra2 Δ)-α*(y : Algebra2 Δ)
  have n : a*norm z=a*x^2+b*x*y+c*y^2 := by simp [norm,z,α,Δ]; field_simp; ring
  have t : trace (β*z)=d*x+e*y := by
    simp [trace,β,z,α]
    field_simp [show Δ≠0 from hΔ]
    ring
  refine ⟨?_,?_,n,t,?_⟩
  · ext <;> simp [conj]
    field_simp
    ring
  · simp [norm];field_simp;ring
  · convert complete a r ha z β using 1
    rw [n,t];ring

/-- If a=0, the nondegenerate homogeneous form has b≠0. Use the product
algebra with trace u+v and norm uv on the actual pair z=(y,bx+cy). -/
theorem split_coordinates {b : K} (hb : b≠0) (c d e r x y : K) :
    let z := (y,b*x+c*y)
    let β := (e-c*d/b,d/b)
    z.1*z.2=b*x*y+c*y^2 ∧ β.1*z.1+β.2*z.2=d*x+e*y ∧
    b*x*y+c*y^2+d*x+e*y+r = (z.1+β.2)*(z.2+β.1)+r-β.1*β.2 := by
  dsimp only
  constructor
  · ring
  constructor <;> field_simp <;> ring

end SplitRigidity.UROP.NormTrace
