import SplitRigidity.UROPBalanced
import Mathlib.NumberTheory.Cyclotomic.PrimitiveRoots
import Mathlib.RingTheory.Polynomial.Cyclotomic.Roots

open Finset Complex Polynomial IntermediateField
open scoped ComplexConjugate BigOperators Classical IntermediateField
noncomputable section
namespace SplitRigidity.UROP.Balanced

def omega : ℂ := ⟨-1/2,Real.sqrt 3/2⟩

private theorem omega_square : omega^2=conj omega := by
  apply Complex.ext <;> simp [omega,pow_two,Complex.mul_re,Complex.mul_im] <;> nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ)≤3)]

theorem omega_primitive : IsPrimitiveRoot omega 3 := by
  apply (IsPrimitiveRoot.iff (by decide : 0<3)).mpr
  constructor
  · rw [pow_succ,omega_square]
    apply Complex.ext <;> simp [omega,Complex.mul_re,Complex.mul_im] <;> nlinarith [Real.sq_sqrt (by norm_num : (0:ℝ)≤3)]
  · intro n hn hb
    interval_cases n
    · intro he
      have := congrArg Complex.re he
      norm_num [omega] at this
    · intro he
      rw [omega_square] at he
      have := congrArg Complex.re he
      norm_num [omega] at this

/-- The two real coordinates agree with the source's complex quotient formula. -/
theorem coordinate_equation (v : ℂ) :
    (1+2*omega)*(scalar v : ℂ)=omega*conj v-omega^2*v := by
  rw [omega_square]
  apply Complex.ext <;> simp [omega,scalar,Complex.add_re,Complex.sub_re,Complex.mul_re,Complex.add_im,Complex.sub_im,Complex.mul_im] <;>
    ring_nf <;> norm_num [Real.sq_sqrt]
  ring

private theorem omega_not_mem (r : ℕ) : omega∉ℚ⟮phase r⟯ := by
  let q : ℕ := 7^r
  have hp : 0<q := by dsimp [q];positivity
  have ξ : IsPrimitiveRoot (phase r) q := Complex.isPrimitiveRoot_exp q hp.ne'
  have cop : Nat.Coprime 3 q := (show Nat.Coprime 3 7 by decide).pow_right _
  have v : IsPrimitiveRoot (omega*phase r) (3*q) := by
    have hh := (Commute.all omega (phase r)).orderOf_mul_eq_mul_orderOf_of_coprime (by rw [←omega_primitive.eq_orderOf,←ξ.eq_orderOf];exact cop)
    rw [←omega_primitive.eq_orderOf,←ξ.eq_orderOf] at hh
    exact hh ▸ IsPrimitiveRoot.orderOf _
  let H := ℚ⟮phase r⟯
  have hh : IsIntegral ℚ (phase r) := (ξ.isIntegral hp).tower_top
  letI : FiniteDimensional ℚ H := IntermediateField.adjoin.finiteDimensional hh
  haveI : NeZero (q:ℚ) := ⟨by exact_mod_cast hp.ne'⟩
  haveI : NeZero ((3*q:ℕ):ℚ) := ⟨by positivity⟩
  have hdeg : Module.finrank ℚ H=q.totient := by
    rw [IntermediateField.adjoin.finrank hh,←ξ.minpoly_eq_cyclotomic_of_irreducible (cyclotomic.irreducible_rat hp),natDegree_cyclotomic]
  intro mem
  let y : H := ⟨omega*phase r,H.mul_mem mem (mem_adjoin_simple_self ℚ (phase r))⟩
  have hy : IsPrimitiveRoot y (3*q) := v.of_map_of_injective (f:=H.val) Subtype.val_injective
  have hi := minpoly.natDegree_le (K:=ℚ) y
  rw [←hy.minpoly_eq_cyclotomic_of_irreducible (cyclotomic.irreducible_rat (by positivity)),natDegree_cyclotomic,hdeg,Nat.totient_mul cop,
    show Nat.totient 3=2 by decide] at hi
  have := Nat.totient_pos.mpr hp
  omega

theorem phase_mem_conj (r : ℕ) {z : ℂ} (hz : z∈ℚ⟮phase r⟯) : conj z∈ℚ⟮phase r⟯ := by
  let H := ℚ⟮phase r⟯
  let σ := (Complex.conjAe.restrictScalars ℚ).toAlgHom
  have stable : H≤H.comap σ := by
    apply adjoin_le_iff.mpr
    intro x hx
    obtain rfl := Set.mem_singleton_iff.mp hx
    change conj (phase r) ∈ H
    have pi : IsPrimitiveRoot (phase r) (7^r) := Complex.isPrimitiveRoot_exp (7^r) (by positivity)
    rw [←Complex.inv_eq_conj (pi.norm'_eq_one (by positivity))]
    exact H.inv_mem (mem_adjoin_simple_self ℚ (phase r))
  exact stable hz

theorem scale_separates (r : ℕ) : Set.InjOn scalar (ℚ⟮phase r⟯ : IntermediateField ℚ ℂ) := by
  intro x hx y hy hxy
  by_contra he
  let H := ℚ⟮phase r⟯
  let z := x-y
  have nz : z≠0 := sub_ne_zero.mpr he
  have hz : z∈H := H.sub_mem hx hy
  have sc : scalar z=0 := by simp [z,scalar] at hxy ⊢; linarith
  have eq := coordinate_equation z
  rw [sc] at eq
  have om : omega≠0 := by intro h;have t := congrArg Complex.re h;norm_num [omega] at t
  have root : conj z/z=omega := by
    apply (div_eq_iff nz).mpr
    apply mul_left_cancel₀ om
    push_cast at eq
    linear_combination -eq
  exact omega_not_mem r (root ▸ H.div_mem (phase_mem_conj r hz) hz)

theorem keys_separate (r : ℕ) : Set.InjOn scalar (((blocks r ×ˢ blocks r).image key):Set ℂ) := by
  let H := ℚ⟮phase r⟯
  have ξ : phase r∈H := mem_adjoin_simple_self ℚ (phase r)
  have power (j : ℤ) : (phase r)^j∈H := by
    cases j with
    | ofNat k => simpa only [zpow_natCast] using H.pow_mem ξ k
    | negSucc k => simpa only [zpow_negSucc] using H.inv_mem (H.pow_mem ξ (k+1))
  have rot (z : ℂ) (hz : z∈rotated r) : z∈H := by
    obtain ⟨p,_,rfl⟩ := mem_image.mp hz
    refine H.mul_mem (H.mul_mem ?_ ?_) ?_
    · exact H.natCast_mem _
    · exact H.prod_mem (fun i _ => H.sub_mem (H.natCast_mem 2) (power _))
    · exact H.pow_mem ξ p.2.val
  have carrier (z : ℂ) (hz : z∈blocks r) : z∈H := by
    rcases mem_union.mp hz with first|last
    · rcases mem_union.mp first with a|b
      · exact rot z a
      · obtain ⟨x,hx,rfl⟩ := mem_image.mp b;exact H.neg_mem (rot x hx)
    · obtain ⟨x,hx,rfl⟩ := mem_image.mp last;exact H.sub_mem (phase_mem_conj r (rot x hx)) (rot x hx)
  have bm (x y : ℂ) (hx : x∈H) (hy : y∈H) : bilinear x y∈H := by
    exact H.sub_mem (H.add_mem (H.add_mem (H.mul_mem (H.mul_mem (H.natCast_mem 2) hx) hy)
      (H.mul_mem hx (phase_mem_conj r hy))) (H.mul_mem (phase_mem_conj r hx) hy))
      (H.mul_mem (phase_mem_conj r hx) (phase_mem_conj r hy))
  apply (scale_separates r).mono
  intro t ht
  obtain ⟨p,hp,rfl⟩ := mem_image.mp ht
  have x := carrier _ (mem_product.mp hp).1
  have y := carrier _ (mem_product.mp hp).2
  exact H.add_mem (H.add_mem (bm _ _ x x) (bm _ _ x y)) (bm _ _ y y)

/-- The only remaining family-specific input is a count of sources with few
full V² targets. All real-coordinate and cardinality transfers are proved. -/
theorem full_fiber_image (r M : ℕ)
    (many : 32*(7^r)^4 ≤ ((rotated r ×ˢ rotated r).filter
      (fun p => ((blocks r ×ˢ blocks r).filter (fun z => key z=key p)).card≤M)).card) :
    (input r).card^2 ≤ 18*M*(image₂ Q (input r) (input r)).card :=
  full_fiber_image_lower r M (keys_separate r) many

end SplitRigidity.UROP.Balanced
