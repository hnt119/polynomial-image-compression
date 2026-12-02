import SplitRigidity.BalancedParameters
import SplitRigidity.BalancedSlotMinor

/-! Encode each ordered target once; its seven slot values are then forced
by its actual key. -/
open Finset Complex
open scoped BigOperators Classical ComplexConjugate
noncomputable section
namespace SplitRigidity.UROP.Balanced

private def slotVector (j : ℕ) (l k : Rank.Label) (y : Fin 4→Seven.composite j) (r : Fin 7) :=
  MvPolynomial.eval y (Rank.slots (Rank.towerEval j) (Rank.label l.1 l.2) (Rank.label k.1 k.2) r)

private theorem equal_slots (j : ℕ) (hj : 0<j) (a b l k : Rank.Label) (p s : ℂ × ℂ)
    (y x : Fin 4→Seven.composite j)
    (p₁ : (scalar p.1:ℂ)=y 0 • localMultiplier j a+y 1 • conj (localMultiplier j a))
    (p₂ : (scalar p.2:ℂ)=y 2 • localMultiplier j b+y 3 • conj (localMultiplier j b))
    (s₁ : (scalar s.1:ℂ)=x 0 • localMultiplier j l+x 1 • conj (localMultiplier j l))
    (s₂ : (scalar s.2:ℂ)=x 2 • localMultiplier j k+x 3 • conj (localMultiplier j k))
    (eq : key p=key s) : ∀ r,slotVector j a b y r=slotVector j l k x r := by
  have e := congrArg scalar eq
  rw [scalar_key,scalar_key] at e
  have q : Q (scalar p.1) (scalar p.2)=Q (scalar s.1) (scalar s.2) := by linarith
  have qc : (scalar p.1:ℂ)^2+(scalar p.1:ℂ)*(scalar p.2:ℂ)+(scalar p.2:ℂ)^2 =
      (scalar s.1:ℂ)^2+(scalar s.1:ℂ)*(scalar s.2:ℂ)+(scalar s.2:ℂ)^2 := by
    exact_mod_cast q
  have total : ∑ r,(slotVector j a b y r-slotVector j l k x r) • phase (j+1)^r.val=0 := by
    simp only [slotVector,sub_smul,sum_sub_distrib,sub_eq_zero]
    rw [Rank.tower_slots_value,Rank.tower_slots_value,←p₁,←p₂,←s₁,←s₂,qc]
  exact fun r => sub_eq_zero.mp (Fintype.linearIndependent_iff.mp (Seven.linearIndependent_composite j hj)
    (fun r=>slotVector j a b y r-slotVector j l k x r) total r)

/-- A finite set of parameter vectors for each raw target type counts at least
as many points as the actual complete block-square fiber, and every vector in
each set satisfies all seven slot equations of the specified source. -/
theorem target_fiber_encoding (j : ℕ) (hj : 0<j) (l k : Rank.Label)
    (x : Fin 4→Seven.composite j) (s : ℂ × ℂ)
    (left : (scalar s.1:ℂ)=x 0 • localMultiplier j l+x 1 • conj (localMultiplier j l))
    (right : (scalar s.2:ℂ)=x 2 • localMultiplier j k+x 3 • conj (localMultiplier j k)) :
    ∃ U : Rank.Label × Rank.Label→Finset (Fin 4→Seven.composite j),
      (((blocks (j+1) ×ˢ blocks (j+1)).filter (fun z=>key z=key s)).card≤∑ t,(U t).card) ∧
      ∀ t,∀ y∈U t,∀ r : Fin 7,
        MvPolynomial.eval y (Rank.slots (Rank.towerEval j) (Rank.label t.1.1 t.1.2) (Rank.label t.2.1 t.2.2) r)=
        MvPolynomial.eval x (Rank.slots (Rank.towerEval j) (Rank.label l.1 l.2) (Rank.label k.1 k.2) r) := by
  let V := (blocks (j+1) ×ˢ blocks (j+1)).filter (fun z=>key z=key s)
  let K := Seven.composite j
  let W := Rank.Label × Rank.Label
  have inside (p : V) : p.val.1∈blocks (j+1) ∧ p.val.2∈blocks (j+1) :=
    mem_product.mp (mem_filter.mp p.property).1
  have represent (p : V) : ∃ t : W,∃ y : Fin 4→K,
      (scalar p.val.1:ℂ)=y 0 • localMultiplier j t.1+y 1 • conj (localMultiplier j t.1) ∧
      (scalar p.val.2:ℂ)=y 2 • localMultiplier j t.2+y 3 • conj (localMultiplier j t.2) := by
    obtain ⟨a,u,v,hp⟩ := scalar_target_cover j (mem_image_of_mem _ (inside p).1)
    obtain ⟨b,w,z,hq⟩ := scalar_target_cover j (mem_image_of_mem _ (inside p).2)
    refine ⟨(a,b),![u,v,w,z],?_,?_⟩
    · change _=(u:ℂ)*localMultiplier j a+(v:ℂ)*conj (localMultiplier j a)
      rw [mul_comm (u:ℂ),mul_comm (v:ℂ)]
      exact hp
    · change _=(w:ℂ)*localMultiplier j b+(z:ℂ)*conj (localMultiplier j b)
      rw [mul_comm (w:ℂ),mul_comm (z:ℂ)]
      exact hq
  choose tag pars coord₁ coord₂ using represent
  let row (t : W) := univ.filter (fun p : V=>tag p=t)
  let U (t : W) := (row t).image pars
  have inj (t : W) : Set.InjOn pars (row t : Set V) := by
    intro p hp q hq eq
    have te := (mem_filter.mp hp).2.trans (mem_filter.mp hq).2.symm
    have pe := coord₁ p
    have qe := coord₂ p
    rw [te,eq,←coord₁ q] at pe
    rw [te,eq,←coord₂ q] at qe
    apply Subtype.ext
    exact Prod.ext (scale_separates _ (block_mem_base (inside p).1) (block_mem_base (inside q).1)
      (Complex.ofReal_injective pe)) (scale_separates _ (block_mem_base (inside p).2) (block_mem_base (inside q).2)
      (Complex.ofReal_injective qe))
  have count : V.card=∑ t : W,(row t).card := by
    have e := card_eq_sum_card_fiberwise (s:=(univ:Finset V)) (t:=(univ:Finset W)) (f:=tag)
      (fun p _=>mem_univ (tag p))
    simpa only [row,card_univ,Fintype.card_coe] using e
  refine ⟨U,?_,?_⟩
  · change V.card≤_
    rw [count]
    exact sum_le_sum (fun t _ => (card_image_of_injOn (inj t)).symm.le)
  · intro t y hy
    obtain ⟨p,hp,rfl⟩ := mem_image.mp hy
    obtain rfl := (mem_filter.mp hp).2
    exact equal_slots j hj _ _ _ _ p.val s (pars p) x (coord₁ p) (coord₂ p) left right
      (mem_filter.mp p.property).2

end SplitRigidity.UROP.Balanced
