import SplitRigidity.Alignment
import SplitRigidity.Selector
import SplitRigidity.FiberBounds

open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity

/-- Exact change of variables under an equal-fiber surjection. -/
theorem sum_equal_fibers {X S : Type*} [Fintype X] [Fintype S] (r : X→S) (m : ℕ)
    (size : ∀ t,Nat.card {x // r x=t}=m) (g : S→ℝ) : ∑ x,g (r x) = m*∑ y,g y := by
  apply le_antisymm (balanced_sum r m size _ _ (fun _ => le_rfl))
  have neg := balanced_sum r m size (fun x => -g (r x)) (fun y => -g y) (fun _ => le_rfl)
  simpa only [sum_neg_distrib,mul_neg,neg_le_neg_iff] using neg

section
variable {X S : Type*} [Fintype X] [CommRing S] [Fintype S]
def unitEdges (r : X→S) (u : Sˣ) (x : X) : Finset X :=
  univ.filter (fun y => IsUnit (r x-u*r y))

def unitCount (S : Type*) [CommRing S] [Fintype S] :=
  (univ.filter (fun x : S => IsUnit x)).card

private def unitRow (u : Sˣ) (x : S) : S ≃ S :=
  ((Equiv.ofBijective (fun y:S => (u:S)*y) (IsUnit.isUnit_iff_mulLeft_bijective.mp u.isUnit)).trans
    (Equiv.neg S)).trans (Equiv.addLeft x)

theorem unitEdges_regular (r : X→S) (u : Sˣ) (m : ℕ) (size : ∀ y,Nat.card {x // r x=y}=m) :
    (∀ x,(unitEdges r u x).card=m*unitCount S) ∧
    (∀ y,(univ.filter fun x => y ∈ unitEdges r u x).card=m*unitCount S) := by
  classical
  have count (f : S ≃ S) :
      (univ.filter fun x => IsUnit (f (r x))).card=m*unitCount S := by
    have h := sum_equal_fibers r m size (fun z => if IsUnit (f z) then (1:ℝ) else 0)
    have rep := f.sum_comp (fun z => if IsUnit z then (1:ℝ) else 0)
    rw [rep] at h
    simpa only [sum_boole,unitCount, Nat.cast_inj,←Nat.cast_mul] using h
  constructor
  · intro x
    simpa [unitEdges,unitRow,sub_eq_add_neg] using count (unitRow u (r x))
  · intro y
    simpa [unitEdges,sub_eq_add_neg] using count (Equiv.addRight (-((u:S)*r y)))

/-- Averaging over edges fills each reduced target equally often. The unit
difference is selected in the reduced quotient, including the singleton case. -/
theorem unitEdges_outputs (r : X→S) (m : ℕ) (size : ∀ y,Nat.card {x // r x=y}=m)
    (a u v : Sˣ) (diff : IsUnit ((u:S)-v)) (H : S→ℝ) :
    (∑ x,∑ y∈unitEdges r u x, H ((a:S)*(r x-u*r y)*(r x-v*r y))) =
      (m:ℝ)^2 * unitCount S * ∑ t,H t := by
  classical
  let V := univ.filter (fun w : S => IsUnit w)
  let g (x y : S) := if IsUnit (x-(u:S)*y) then H ((a:S)*(x-u*y)*(x-v*y)) else 0
  have inner (x) : (∑ y∈unitEdges r u x,H ((a:S)*(r x-u*r y)*(r x-v*r y))) =
      m*∑ y,g (r x) y := by
    rw [unitEdges,sum_filter]
    exact sum_equal_fibers r m size (g (r x))
  simp_rw [inner]
  rw [←mul_sum,sum_equal_fibers r m size (fun z => ∑ y,g z y)]
  let coeff := 1-(v:S)*↑u⁻¹
  have U : IsUnit coeff := by
    have eq : coeff = ((u:S)-v)*↑u⁻¹ := by dsimp [coeff]; rw [sub_mul,Units.mul_inv]
    rw [eq];exact diff.mul (u⁻¹).isUnit
  let P (x w : S) := (a:S)*w*(coeff*x+(v:S)*↑u⁻¹*w)
  have one (x : S) : (∑ y,g x y)= ∑ w∈V,H (P x w) := by
    rw [show (∑ w∈V,H (P x w))=∑ w,if IsUnit w then H (P x w) else 0 by rw [←sum_filter]]
    rw [←(unitRow u x).sum_comp (fun w => if IsUnit w then H (P x w) else 0)]
    apply sum_congr rfl
    intro y _
    have val : unitRow u x y=x-u*y := by simp [unitRow,sub_eq_add_neg]
    rw [val]
    dsimp only [g]
    split_ifs
    · congr 1
      dsimp [P,coeff]
      have uu := Units.inv_mul u
      linear_combination (a:S)*(x-(u:S)*y)*(v:S)*y*uu
    · rfl
  simp_rw [one]
  rw [sum_comm]
  have column (w : S) (hw : w∈V) : (∑ x,H (P x w))=∑ t,H t := by
    have slope := (a.isUnit.mul (mem_filter.mp hw).2).mul U
    let e := (Equiv.ofBijective (fun x=>((a:S)*w*coeff)*x)
      (IsUnit.isUnit_iff_mulLeft_bijective.mp slope)).trans (Equiv.addRight ((a:S)*w*((v:S)*↑u⁻¹*w)))
    have eq : ∀ x,P x w=e x := by intro x;dsimp [P,e];ring
    simp_rw [eq];exact e.sum_comp H
  rw [sum_congr rfl column,sum_const,nsmul_eq_mul]
  change _ = _^2*(V.card:ℝ)*_
  ring

end
end SplitRigidity
