import SplitRigidity.IdealExpansion

open Finset IsLocalRing
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity
variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
local notation "P" => maximalIdeal O

/-- Lift equal shares of each lower-depth entry to its q central preimages. -/
def centralLift (π : O) (hπ : Irreducible π) (n : ℕ) (f : DVRQuot O n → ℝ)
    (x : DVRQuot O (1+(1+n))) : ℝ :=
  if hx : x∈dvrIdeal O _ 1 then f (rowReduction π hπ 1 n ⟨x,hx⟩)/(residueOrder O : ℝ) else 0

theorem centralLift_apply_mem (π : O) (hπ : Irreducible π) (n : ℕ) (f : DVRQuot O n → ℝ)
    (x : dvrIdeal O (1+(1+n)) 1) :
    centralLift π hπ n f x = f (rowReduction π hπ 1 n x)/(residueOrder O : ℝ) := by
  simp [centralLift,x.property]

theorem centralLift_apply_notMem (π : O) (hπ : Irreducible π) (n : ℕ) (f : DVRQuot O n → ℝ)
    {x : DVRQuot O (1+(1+n))} (hx : x∉dvrIdeal O _ 1) : centralLift π hπ n f x = 0 := by
  simp [centralLift,hx]

private theorem mk_mem_power {j k : ℕ} (hj : j≤k) (x : O) :
    Ideal.Quotient.mk (P^k) x ∈ dvrIdeal O k j ↔ x∈P^j := by
  simp [dvrIdeal, sup_eq_left.mpr (Ideal.pow_le_pow_right (I:=P) hj)]

/-- On central inputs the reduced ideal exponent decreases by one. -/
theorem rowReduction_mem_ideal (π : O) (hπ : Irreducible π) (n j : ℕ) (hj : j≤n)
    (x : dvrIdeal O (1+(1+n)) 1) :
    rowReduction π hπ 1 n x ∈ dvrIdeal O n j ↔ x.val ∈ dvrIdeal O (1+(1+n)) (j+1) := by
  let e := scaleIdealEquiv π hπ 1 (1+n)
  obtain ⟨u,rfl⟩ := e.surjective x
  obtain ⟨z,rfl⟩ := Ideal.Quotient.mk_surjective u
  simp only [rowReduction,show scaleIdealEquiv π hπ 1 (1+n) = e from rfl,Equiv.symm_apply_apply,
    Ideal.Quotient.factorPow,Ideal.Quotient.factor_mk]
  change Ideal.Quotient.mk (P^n) z ∈ dvrIdeal O n j ↔
    Ideal.Quotient.mk (P^(1+(1+n))) (π^1*z) ∈ dvrIdeal O (1+(1+n)) (j+1)
  rw [mk_mem_power hj,mk_mem_power (by omega),hπ.maximalIdeal_eq,Ideal.span_singleton_pow,
    Ideal.span_singleton_pow,Ideal.mem_span_singleton,Ideal.mem_span_singleton,pow_one,pow_succ']
  exact (mul_dvd_mul_iff_left hπ.ne_zero).symm

/-- The lift preserves unnormalized counting ℓ¹, including for signed functions. -/
theorem centralLift_l1 (π : O) (hπ : Irreducible π) (n : ℕ) (hq : 0<residueOrder O)
    [Fintype (DVRQuot O (1+(1+n)))] [Fintype (DVRQuot O n)] (f g : DVRQuot O n → ℝ) :
    l1 (centralLift π hπ n f) (centralLift π hπ n g) = l1 f g := by
  classical
  let J := dvrIdeal O (1+(1+n)) 1
  let r := rowReduction π hπ 1 n
  let q : ℝ := residueOrder O
  have qpos : 0<q := by dsimp [q]; exact_mod_cast hq
  let L (x : DVRQuot O (1+(1+n))) := |centralLift π hπ n f x-centralLift π hπ n g x|
  have center (x : J) : L x=|f (r x)-g (r x)|/q := by
    simp [L,centralLift,x.property,←sub_div,abs_div,q,abs_of_nonneg qpos.le,r,J]
  change (∑ x,L x)=∑ t,|f t-g t|
  calc
    _ = ∑ x : J,L x := by
      rw [←sum_subtype (univ.filter (fun x => x∈J)) (by simp) L]
      apply (sum_subset (filter_subset ..) ?_).symm
      intro x _ hx
      have ne : x∉J := by simpa using hx
      simp [L,centralLift,show x∉dvrIdeal O _ 1 from ne]
    _ = ∑ x : J, |f (r x)-g (r x)|/q := sum_congr rfl fun x _ => center x
    _ = _ := by
      rw [←sum_fiberwise_of_maps_to (s:=univ) (t:=univ) (g:=r) (fun _ _ => mem_univ _)]
      apply sum_congr rfl
      intro t _
      have count : (univ.filter (fun x => r x=t)).card=residueOrder O := by
        rw [←Fintype.card_subtype,←Nat.card_eq_fintype_card]
        simpa [r] using rowReduction_fibers π hπ 1 n t
      calc
        _ = ∑ _x∈univ.filter (fun x => r x=t), |f t-g t|/q :=
          sum_congr rfl fun x hx => by rw [(mem_filter.mp hx).2]
        _ = _ := by simp [count,q]; field_simp [qpos.ne']

private theorem ideal_card_general {k j : ℕ} (hj : j ≤ k) :
    Nat.card (dvrIdeal O k j) = residueOrder O ^ (k-j) := by
  obtain ⟨n,rfl⟩ := Nat.exists_eq_add_of_le hj
  simpa using dvrIdeal_card (O:=O) j n

/-- The lift of the uniform measure on πʲ is uniform on πʲ⁺¹ in the larger quotient. -/
theorem centralLift_uniformOn (π : O) (hπ : Irreducible π) (n j : ℕ) (hj : j≤n)
    [Fintype (DVRQuot O (1+(1+n)))] [Fintype (DVRQuot O n)] :
    centralLift π hπ n (uniformOn (dvrIdeal O n j)) = uniformOn (dvrIdeal O (1+(1+n)) (j+1)) := by
  classical
  funext x
  by_cases hx : x∈dvrIdeal O (1+(1+n)) 1
  · rw [centralLift,dif_pos hx]
    have iff := rowReduction_mem_ideal π hπ n j hj ⟨x,hx⟩
    by_cases hr : rowReduction π hπ 1 n ⟨x,hx⟩ ∈ dvrIdeal O n j
    · rw [uniformOn_of_mem hr,uniformOn_of_mem (iff.mp hr),setSize_eq_natCard,setSize_eq_natCard]
      change ((Nat.card (dvrIdeal O n j) : ℝ)⁻¹ / (residueOrder O : ℝ)) =
        (Nat.card (dvrIdeal O (1+(1+n)) (j+1)) : ℝ)⁻¹
      rw [ideal_card_general (O:=O) hj,ideal_card_general (O:=O) (show j+1≤1+(1+n) by omega)]
      have de : 1+(1+n)-(j+1)=(n-j)+1 := by omega
      rw [de,pow_succ,Nat.cast_mul,mul_inv_rev,div_eq_mul_inv,mul_comm]
    · rw [uniformOn_of_notMem hr,uniformOn_of_notMem (mt iff.mpr hr),zero_div]
  · have hsub : dvrIdeal O (1+(1+n)) (j+1) ≤ dvrIdeal O _ 1 :=
      Ideal.map_mono (Ideal.pow_le_pow_right (I:=P) (by omega))
    rw [centralLift,dif_neg hx,uniformOn_of_notMem (fun h => hx (hsub h))]

end SplitRigidity
