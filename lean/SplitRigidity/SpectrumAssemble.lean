import SplitRigidity.SpectrumLift
import SplitRigidity.LocalCriterion

open scoped BigOperators Classical
open Finset IsLocalRing

noncomputable section
namespace SplitRigidity.Spectrum
variable {S : Type*} [CommRing S] [Fintype S] [IsLocalRing S] [Fintype (ResidueField S)]
local notation "φ" => residue S
local notation "m" => (Finset.card (resFiber (0:ResidueField S)) : ℝ)
local notation "q" => (Fintype.card (ResidueField S) : ℝ)

private theorem sum_residue_mul (g : ResidueField S → ℝ) (f : S → ℝ) :
    ∑ x, g (φ x) * f x = ∑ u, g u * ∑ x ∈ resFiber u, f x := by
  rw [sum_residue_classes (fun x => g (φ x)*f x)]
  apply sum_congr rfl
  intro u _
  rw [mul_sum]
  exact sum_congr rfl (fun _ hx => by rw [(mem_filter.mp hx).2])

private theorem square_split (g : ResidueField S → ℝ) {h : S → ℝ} (hh : fiberCentered h) :
    ∑ x,(g (φ x)+h x)^2 = m*(∑ u,(g u)^2) + ∑ x,(h x)^2 := by
  have cross := sum_residue_mul g h
  unfold fiberCentered at hh
  simp only [hh, mul_zero, sum_const_zero] at cross
  calc
    _ = ∑ x, ((g (φ x))^2 + (h x)^2 + 2*(g (φ x)*h x)) :=
      sum_congr rfl (fun _ _ => by ring)
    _ = _ := by rw [sum_add_distrib,sum_add_distrib,←mul_sum,cross,sum_residue_pullback (fun u => (g u)^2)];ring

/-- Lift the field spectral bound by orthogonally splitting off the mean on
each residue. The remaining part is bounded by nonsingular row cancellation. -/
theorem ringOp_centered_sq_of_field (h2 : (2:ResidueField S)≠0)
    (field : ∀ (g : ResidueField S → ℝ), (∑ u, g u)=0 →
      ∑ x,(fieldOp g x)^2 ≤ 2*q*∑ u,(g u)^2)
    (f : S → ℝ) (hf : ∑ x,f x = 0) :
    ∑ x,(ringOp f x)^2 ≤ (2*q*m^2) * ∑ t,(f t)^2 := by
  classical
  have mpos : 0 < m := by
    exact_mod_cast card_pos.mpr ⟨0, by simp [resFiber]⟩
  have hq : 1 ≤ q := by exact_mod_cast (Fintype.card_pos (α := ResidueField S))
  let g (u : ResidueField S) := (∑ x ∈ resFiber u, f x)/m
  let h (x : S) := f x-g (φ x)
  have vert : fiberCentered h := by
    intro u
    unfold h
    rw [sum_sub_distrib]
    have eqs : (∑ x ∈ resFiber u,g (φ x)) = m*g u := by
      calc
        _ = ∑ _x ∈ resFiber u,g u := sum_congr rfl (fun _ hx => by rw [(mem_filter.mp hx).2])
        _ = _ := by rw [sum_const,nsmul_eq_mul, resFiber_card]
    rw [eqs]; dsimp [g]; field_simp; ring
  have hg : ∑ u,g u = 0 := by
    dsimp [g]
    simp only [div_eq_mul_inv,←Finset.sum_mul,←sum_residue_classes,hf,zero_mul]
  have dec (x:S) : f x = g (φ x)+h x := by dsimp [h];ring
  have normF : (∑ x,(f x)^2) = m*∑ u,(g u)^2 + ∑ x,(h x)^2 := by
    conv_lhs => arg 2; intro x; rw [dec x]
    exact square_split g vert
  have decK (x:S) : ringOp f x = m*fieldOp g (φ x)+ringOp h x := by
    rw [←ringOp_pullback g]
    unfold ringOp
    rw [←sum_add_distrib]
    apply sum_congr rfl
    intro y _
    by_cases hy : φ y=φ x
    · simp [hy]
    · simp only [hy,if_false];exact dec _
  have normK : (∑ x,(ringOp f x)^2) =
      m*(m^2 * ∑ u,(fieldOp g u)^2) + ∑ x,(ringOp h x)^2 := by
    calc
      _ = ∑ x, (m*fieldOp g (φ x)+ringOp h x)^2 := sum_congr rfl (fun x _ => by rw [decK])
      _ = _ := by
        rw [square_split (fun u => m*fieldOp g u) (ringOp_preserves_fiberCentered h2 vert)]
        simp only [mul_pow,Finset.mul_sum]
  rw [normK,normF]
  have A := mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left (field g hg) (sq_nonneg m)) mpos.le
  have B := ringOp_fiberCentered_sq h2 vert
  have C := mul_nonneg (sub_nonneg.mpr hq) (mul_nonneg (sq_nonneg m) (sum_nonneg (s:=univ) (fun x _ => sq_nonneg (h x))))
  linarith only [A,B,C]

end SplitRigidity.Spectrum
