import SplitRigidity.UROPAsymptotic
import SplitRigidity.PrimeCRT

open Finset NumberField
open scoped BigOperators NNReal Classical

namespace SplitRigidity.UROP
noncomputable section

/-- A totally real number field at one layer of the supplied tower. -/
structure TotallyRealLayer where
  carrier : Type
  [field : Field carrier]
  [numberField : NumberField carrier]
  [totallyReal : IsTotallyReal carrier]

attribute [instance] TotallyRealLayer.field TotallyRealLayer.numberField TotallyRealLayer.totallyReal

/-- The portion of the external field-supply theorem used in report Theorem 1
(report Appendix B.1, Proposition 3.8(P1–P4) of its first reference).
The same primes split at every layer and the discriminant bound is uniform in ℓ.
Unbounded degrees suffice; the proof uses no nesting beyond this consequence. -/
def SplitTowerSupply : Prop :=
  ∃ C : ℝ, 0≤C ∧ ∃ ℓ₀ : ℕ, ∀ ℓ ≥ ℓ₀, ∃ P : Finset ℕ,
    P.card=(ℓ-1)^2/100 ∧ (∀ p∈P, p.Prime ∧ p%4=1) ∧
    ∃ D : ℝ, 0<D ∧ Real.log D≤C*ℓ*Real.log ℓ ∧
      ∀ n : ℕ, ∃ L : TotallyRealLayer, n≤Module.finrank ℚ L.carrier ∧
        |(discr L.carrier : ℝ)|=D^Module.finrank ℚ L.carrier ∧
        (∀ p∈P, SplitsCompletelyAt L.carrier p)

/-- UROP report Theorem 1, conditional only on the explicitly stated external
supply of totally real fields with many completely split rational primes. -/
theorem square_plus_linear_compression (supply : SplitTowerSupply) (a b c e : ℤ) :
    ∃ ε : ℝ, 0<ε ∧ ∀ N : ℕ, ∃ A : Finset ℝ, N≤A.card ∧
      ((image₂ (fun x y : ℝ => (a*x+b*y)^2+c*x+e*y) A A).card : ℝ) ≤
        (A.card:ℝ)^(2-ε) := by
  obtain ⟨C,hC,ℓ₀,fields⟩ := supply
  let M : ℝ := 2*coeffCost a b c e+1
  have hcost : 0≤coeffCost a b c e := by unfold coeffCost; positivity
  have hM : 1≤M := by dsimp [M]; linarith
  obtain ⟨ℓ,hℓ,choose⟩ := choose_tower_size hC hM ℓ₀
  obtain ⟨P,hcount,hp,D,hD,hdisc,layers⟩ := fields ℓ hℓ
  have prime : ∀ p∈P, p.Prime := fun p hi => (hp p hi).1
  have large : ∀ p∈P, 5≤p := by
    intro p hi
    obtain ⟨pr,modp⟩ := hp p hi
    have hmin := pr.two_le
    omega
  let θ := M*D*squareDensity P
  obtain ⟨hθ,hθ'⟩ := choose D P hD hdisc hcount large
  let R : ℝ := ∏ p∈P,(p:ℝ)
  have Rpos : 0<R := prod_pos fun p hx => by exact_mod_cast (prime p hx).pos
  let X : ℝ≥0 := ⟨R+2*Real.sqrt D+1,by positivity⟩
  have xr : R≤(X:ℝ) := by dsimp [X]; linarith [Real.sqrt_nonneg D]
  have xs : 2*Real.sqrt D≤(X:ℝ) := by dsimp [X]; linarith
  have xl : 1<(2*(X:ℝ)+1) := by linarith
  refine ⟨-Real.log θ/Real.log (2*(X:ℝ)+1), div_pos (neg_pos.mpr (Real.log_neg hθ hθ')) (Real.log_pos xl),?_⟩
  intro N
  obtain ⟨L,deg,rd,split⟩ := layers N
  obtain ⟨A,pop,upper,img⟩ := real_layer L.carrier a b c e P prime large D hD rd
    (splitPrimesCRT L.carrier P prime split) X xr xs
  let d := Module.finrank ℚ L.carrier
  have grow : (2:ℕ)^d≤A.card := by exact_mod_cast pop
  have hn : 0<(A.card:ℝ) := by exact_mod_cast (Nat.lt_of_lt_of_le (Nat.pow_pos (by decide : 0<2)) grow)
  have size : N≤A.card := (deg.trans (Nat.lt_pow_self (by decide : 1<2)).le).trans grow
  refine ⟨A,size,?_⟩
  have bound := (degree_saving (θ:=θ) d xl hθ hθ' hn upper img).2
  have poly : (fun x y : ℝ => (a*x+b*y)^2+c*x+e*y)=auxiliary a b c e 1 := by
    funext x y
    simp [auxiliary,add_assoc]
  rw [poly]
  exact bound

end
end SplitRigidity.UROP
