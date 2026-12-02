import SplitRigidity.Shell
import SplitRigidity.RowDVR

open IsLocalRing
namespace SplitRigidity
variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
local notation "P" => maximalIdeal O

/-- Membership in the two successive powers is the valuation of a nonzero
quotient element, without a choice of representative. -/
def exactOrder (k v : ℕ) (x : DVRQuot O k) : Prop :=
  x ∈ dvrIdeal O k v ∧ x ∉ dvrIdeal O k (v+1)

theorem ideal_antitone {k s n : ℕ} (h : s ≤ n) :
    dvrIdeal O k n ≤ dvrIdeal O k s := Ideal.map_mono (Ideal.pow_le_pow_right h)

theorem exists_order_of_outside {k s : ℕ} {x : DVRQuot O k}
    (h : x ∉ dvrIdeal O k s) : ∃ v < s, exactOrder k v x := by
  induction s with
  | zero =>
    exact False.elim (h (by simp [dvrIdeal, Ideal.map_top]))
  | succ s ih =>
    by_cases hs : x ∈ dvrIdeal O k s
    · exact ⟨s,Nat.lt_succ_self s,hs,h⟩
    · obtain ⟨v,hv,hx⟩ := ih hs
      exact ⟨v,by omega,hx⟩

theorem exactOrder_unique {k v w : ℕ} {x : DVRQuot O k}
    (hv : exactOrder k v x) (hw : exactOrder k w x) : v=w := by
  by_contra hn
  rcases lt_or_gt_of_ne hn with h|h
  · exact hv.2 (ideal_antitone h hw.1)
  · exact hw.2 (ideal_antitone h hv.1)

/-- Each nonzero valuation stratum consists precisely of uniformizer powers
times units. The representative unit here is taken upstairs in the DVR. -/
theorem exactOrder_iff_lift (π : O) (hπ : Irreducible π) {k v : ℕ} (hv : v < k)
    (x : DVRQuot O k) : exactOrder k v x ↔
    ∃ u : Oˣ, x = Ideal.Quotient.mk (P^k) (π^v*(u:O)) := by
  have powmem (d : ℕ) (z : O) : z ∈ P^d ↔ π^d ∣ z := by
    rw [hπ.maximalIdeal_eq,Ideal.span_singleton_pow,Ideal.mem_span_singleton]
  constructor
  · rintro ⟨hx,hn⟩
    obtain ⟨z,hz,rfl⟩ := (Ideal.mem_map_iff_of_surjective _ Ideal.Quotient.mk_surjective).mp hx
    obtain ⟨u,rfl⟩ := (powmem _ _).mp hz
    have hu : IsUnit u := by
      by_contra h
      apply hn
      apply Ideal.mem_map_of_mem
      have div : π ∣ u := by
        have mem : u ∈ P := h
        simpa [hπ.maximalIdeal_eq,Ideal.mem_span_singleton] using mem
      obtain ⟨w,rfl⟩ := div
      exact (powmem _ _).mpr ⟨w,by rw [pow_succ,mul_assoc]⟩
    exact ⟨hu.unit,by rw [hu.unit_spec]⟩
  · rintro ⟨u,rfl⟩
    constructor
    · exact Ideal.mem_map_of_mem _ ((powmem _ _).mpr (dvd_mul_right _ _))
    · intro h
      have h' := (Ideal.mem_quotient_iff_mem (Ideal.pow_le_pow_right hv)).mp h
      rw [Ideal.mul_unit_mem_iff_mem _ u.isUnit] at h'
      have impossible := (pow_dvd_pow_iff hπ.ne_zero hπ.not_isUnit).mp ((powmem _ _).mp h')
      omega

theorem mul_mem_ideal_power {k i j : ℕ} {x y : DVRQuot O k}
    (hx : x ∈ dvrIdeal O k i) (hy : y ∈ dvrIdeal O k j) : x*y ∈ dvrIdeal O k (i+j) := by
  unfold dvrIdeal at hx hy ⊢
  rw [pow_add,Ideal.map_mul]
  exact Ideal.mul_mem_mul hx hy

/-- Every opposite input in the allowed ideal has the same output valuation
2v at a bad coordinate. This separates different shells and the interior. -/
theorem quadratic_order {k v s : ℕ} (hs : 2*s ≤ k) (hv : v<s) (a b c x y : DVRQuot O k)
    (ha : IsUnit a) (hx : exactOrder k v x) (hy : y ∈ dvrIdeal O k s) :
    exactOrder k (v+v) (quadratic a b c x y) := by
  obtain ⟨π,hπ⟩ := IsDiscreteValuationRing.exists_irreducible O
  have hvk : v<k := by omega
  obtain ⟨u,hu⟩ := (exactOrder_iff_lift π hπ hvk x).mp hx
  have sq : exactOrder k (v+v) (x^2) := by
    apply (exactOrder_iff_lift π hπ (by omega) _).mpr
    refine ⟨u^2,?_⟩
    rw [hu,←map_pow]
    apply congrArg (Ideal.Quotient.mk _)
    simp [pow_add,pow_two]; ring
  let j := v+v+1
  have hy' : y ∈ dvrIdeal O k (v+1) := ideal_antitone hv hy
  have yv : y ∈ dvrIdeal O k v := ideal_antitone hv.le hy
  have hrest : y*(b*x+c*y) ∈ dvrIdeal O k j := by
    have xy := mul_mem_ideal_power ((dvrIdeal O k v).add_mem
      ((dvrIdeal O k v).mul_mem_left b hx.1) ((dvrIdeal O k v).mul_mem_left c yv)) hy'
    simpa [j,Nat.add_assoc,mul_comm] using xy
  have eqn : quadratic a b c x y = a*x^2+y*(b*x+c*y) := by unfold quadratic; ring
  rw [eqn]
  constructor
  · exact (dvrIdeal O k (v+v)).add_mem ((dvrIdeal O k _).mul_mem_left _ sq.1)
      (ideal_antitone (by dsimp [j]; omega) hrest)
  · intro bad
    have mem := (dvrIdeal O k j).sub_mem bad hrest
    simp only [add_sub_cancel_right] at mem
    exact sq.2 ((Ideal.unit_mul_mem_iff_mem _ ha).mp mem)

end SplitRigidity
