import Mathlib.Analysis.Calculus.Deriv.Polynomial
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Tactic

noncomputable section
namespace SplitRigidity.UROP

/-- The two real-polynomial forms in the UROP report, §1.2. -/
def Exceptional (P : ℝ → ℝ → ℝ) : Prop :=
  ∃ h f g : Polynomial ℝ,
    (∀ x y, P x y = h.eval (f.eval x + g.eval y)) ∨
    (∀ x y, P x y = h.eval (f.eval x * g.eval y))

private def dx (P : ℝ → ℝ → ℝ) (x y : ℝ) := deriv (fun z => P z y) x
private def dy (P : ℝ → ℝ → ℝ) (x y : ℝ) := deriv (P x) y

/-- Either exceptional form satisfies this polynomial identity among derivatives at
four corners. Its proof uses no division by a derivative. -/
private theorem exceptional_grid {P : ℝ → ℝ → ℝ} (special : Exceptional P)
    (x₀ x₁ y₀ y₁ : ℝ) :
    dx P x₀ y₀ * dy P x₀ y₁ * dy P x₁ y₀ * dx P x₁ y₁ =
    dy P x₀ y₀ * dx P x₀ y₁ * dx P x₁ y₀ * dy P x₁ y₁ := by
  obtain ⟨h,f,g,rep | rep⟩ := special
  · have rx (x y : ℝ) : dx P x y = h.derivative.eval (f.eval x + g.eval y) * f.derivative.eval x := by
      unfold dx
      simp_rw [rep]
      exact ((h.hasDerivAt _).comp x ((f.hasDerivAt x).add_const (g.eval y))).deriv
    have ry (x y : ℝ) : dy P x y = h.derivative.eval (f.eval x + g.eval y) * g.derivative.eval y := by
      unfold dy
      rw [show P x = fun z => h.eval (f.eval x + g.eval z) from funext (rep x)]
      exact ((h.hasDerivAt _).comp y ((g.hasDerivAt y).const_add (f.eval x))).deriv
    simp_rw [rx, ry]
    ring
  · have rx (x y : ℝ) : dx P x y = h.derivative.eval (f.eval x * g.eval y) * (f.derivative.eval x * g.eval y) := by
      unfold dx
      simp_rw [rep]
      exact ((h.hasDerivAt _).comp x ((f.hasDerivAt x).mul_const (g.eval y))).deriv
    have ry (x y : ℝ) : dy P x y = h.derivative.eval (f.eval x * g.eval y) * (f.eval x * g.derivative.eval y) := by
      unfold dy
      rw [show P x = fun z => h.eval (f.eval x * g.eval z) from funext (rep x)]
      exact ((h.hasDerivAt _).comp y ((g.hasDerivAt y).const_mul (f.eval x))).deriv
    simp_rw [rx, ry]
    ring

private def sqLinear (a b c e x y : ℝ) := (a*x+b*y)^2+c*x+e*y

private lemma partial_x (a b c e x y : ℝ) :
    dx (sqLinear a b c e) x y = 2*a*(a*x+b*y)+c := by
  unfold dx sqLinear
  convert (((((hasDerivAt_id x).const_mul a).add_const (b*y)).pow 2).add
    ((hasDerivAt_id x).const_mul c)).add_const (e*y) |>.deriv using 1
  simp only [id_eq]
  ring

private lemma partial_y (a b c e x y : ℝ) :
    dy (sqLinear a b c e) x y = 2*b*(a*x+b*y)+e := by
  unfold dy sqLinear
  convert ((((((hasDerivAt_id y).const_mul b).const_add (a*x)).pow 2).add_const (c*x)).add
    ((hasDerivAt_id y).const_mul e)).deriv using 1
  simp only [id_eq]
  ring

/-- UROP §3.6. Independent linear forms, with both square coordinates present,
exclude both univariate real polynomial exceptional representations. -/
theorem nonspecial_square_plus_linear (a b c e : ℝ) (nonzero : a*b*(a*e-b*c) ≠ 0) :
    ¬ Exceptional (fun x y : ℝ => (a*x+b*y)^2+c*x+e*y) := by
  intro special
  have ⟨hab,hdet⟩ := mul_ne_zero_iff.mp nonzero
  have ⟨ha,hb⟩ := mul_ne_zero_iff.mp hab
  let x := -c/(2*a^2)
  let v := (a*e-b*c)/a
  have hv : v ≠ 0 := div_ne_zero hdet ha
  have corner := exceptional_grid (P:=sqLinear a b c e) special x (x+b) 0 (-a)
  simp_rw [partial_x, partial_y] at corner
  have xzero : 2*a*(a*x+b*0)+c = 0 := by dsimp [x]; field_simp; ring
  have yz : 2*b*(a*x+b*0)+e = v := by dsimp [x,v]; field_simp; ring
  have yd : 2*b*(a*(x+b)+b*(-a))+e = v := by rw [← yz]; ring
  have xu : 2*a*(a*x+b*(-a))+c = -(2*a^2*b) := by linear_combination xzero
  have xl : 2*a*(a*(x+b)+b*0)+c = 2*a^2*b := by linear_combination xzero
  rw [xzero,yz,yd,xu,xl] at corner
  have cross : 2*a^2*b ≠ 0 := by positivity
  exact (mul_ne_zero (mul_ne_zero (mul_ne_zero hv (neg_ne_zero.mpr cross)) cross) hv)
    (by simpa using corner.symm)

/-- If a square coordinate vanishes or the two linear forms are dependent,
the square-plus-linear polynomial is already of additive exceptional form. -/
theorem exceptional_square_plus_linear_iff (a b c e : ℝ) :
    Exceptional (fun x y : ℝ => (a*x+b*y)^2+c*x+e*y) ↔ a*b*(a*e-b*c) = 0 := by
  constructor
  · exact fun special => by_contra fun hn => nonspecial_square_plus_linear a b c e hn special
  intro hz
  rcases mul_eq_zero.mp hz with hab | det
  · rcases mul_eq_zero.mp hab with ha | hb
    · subst a
      refine ⟨Polynomial.X, Polynomial.C c * .X, (Polynomial.C b * .X)^2 + Polynomial.C e * .X, Or.inl ?_⟩
      intro x y
      simp
      ring
    · subst b
      refine ⟨Polynomial.X, (Polynomial.C a * .X)^2 + Polynomial.C c * .X, Polynomial.C e * .X, Or.inl ?_⟩
      intro x y
      simp
  · by_cases ha : a = 0
    · subst a
      refine ⟨Polynomial.X, Polynomial.C c * .X, (Polynomial.C b * .X)^2 + Polynomial.C e * .X, Or.inl ?_⟩
      intro x y
      simp
      ring
    · refine ⟨Polynomial.X^2 + Polynomial.C (c/a) * .X, Polynomial.C a * .X, Polynomial.C b * .X, Or.inl ?_⟩
      intro x y
      simp
      field_simp
      linear_combination y * det

end SplitRigidity.UROP
