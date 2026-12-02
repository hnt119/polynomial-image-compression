import SplitRigidity.RigidityLower

/-! In the singular branch the two coordinate axes consume nonzero output residues. -/
open Finset IsLocalRing
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity
open FieldWeights

private theorem axis_sum {K : Type*} [Field K] [Fintype K] (c : K) (hc : c≠0)
    (w g : K→ℝ) (hg : ∀ t, 0≤g t) (dom : ∀ x≠0, w x≤g (c*x^2)) :
    ∑ x∈univ.erase 0,w x ≤ 2*∑ t∈univ.erase 0,g t := by
  classical
  let G := fun t : K => if t=0 then 0 else g t
  have nn : ∀ t, 0≤G t := fun t => by by_cases h : t=0 <;> simp [G,h,hg]
  calc
    _ ≤ ∑ x∈univ.erase 0,G (c*x^2) := by
      apply sum_le_sum
      intro x hx
      have nz := (mem_erase.mp hx).1
      simpa [G,mul_ne_zero hc (pow_ne_zero 2 nz)] using dom x nz
    _ ≤ 2*∑ t,G t := by
      apply Spectrum.sum_le_twice_of_fibers _ _ _ nn
      intro t
      let S := (univ.erase (0:K)).filter (fun x => c*x^2=t)
      rcases S.eq_empty_or_nonempty with hh | ⟨u,hu⟩
      · change S.card≤2; simp [hh]
      · apply (card_le_card (t:={u,-u}) ?_).trans card_le_two
        intro x hx
        have e := mul_left_cancel₀ hc ((mem_filter.mp hx).2.trans (mem_filter.mp hu).2.symm)
        have p : (x-u)*(x+u)=0 := by linear_combination e
        rcases mul_eq_zero.mp p with h|h
        · simp [sub_eq_zero.mp h]
        · simp [eq_neg_of_add_eq_zero_left h]
    _ = _ := by
      rw [←sum_erase_add _ _ (mem_univ (0:K))]
      simp only [G,if_pos rfl,add_zero]
      congr 1
      apply sum_congr rfl
      intro t ht
      simp [(mem_erase.mp ht).1]

/-- At most two points of either punctured axis lie above each nonzero residue. -/
theorem singular_axis_capacity {R : Type*} [CommRing R] [Fintype R] [IsLocalRing R]
    [Fintype (ResidueField R)] (a b c : R) (ha : residue R a≠0) (hc : residue R c≠0)
    (disc : (residue R b)^2-4*residue R a*residue R c≠0) (α β : Law R) :
    let A := residueMass α.weight 0
    let B := residueMass β.weight 0
    (Fintype.card (ResidueField R):ℝ)/4*(B*(1-A)+A*(1-B)) ≤
      ∑ t∈univ.erase 0,residueCapacity (Row.form a b c) α.weight β.weight t := by
  dsimp only
  let ρ := residue R
  let A := residueMass α.weight
  let B := residueMass β.weight
  let f := fun p : ResidueField R×ResidueField R => Row.form (ρ a) (ρ b) (ρ c) p.1 p.2
  let L := punctured f (pairWeight A B)
  have nn (t) : 0≤L t := NNReal.coe_nonneg _
  have xaxis := axis_sum (ρ a) ha (fun x => A x*B 0) L nn (by
    intro x hx
    apply le_maxOn (pairWeight A B) (p:=(x,0))
    simp [f,Row.form,hx,Prod.ext_iff])
  have yaxis := axis_sum (ρ c) hc (fun y => A 0*B y) L nn (by
    intro y hy
    apply le_maxOn (pairWeight A B) (p:=(0,y))
    simp [f,Row.form,hy,Prod.ext_iff])
  have totalA := (residueLaw α).total
  have totalB := (residueLaw β).total
  change ∑ x,A x=1 at totalA
  change ∑ y,B y=1 at totalB
  rw [←sum_erase_add _ _ (mem_univ (0:ResidueField R))] at totalA totalB
  rw [←sum_mul,show ∑ x∈univ.erase 0,A x=1-A 0 by linarith] at xaxis
  rw [←mul_sum,show ∑ y∈univ.erase 0,B y=1-B 0 by linarith] at yaxis
  have cap := sum_le_sum (s:=univ.erase (0:ResidueField R)) (fun t _ => punctured_capacity a b c disc α.weight β.weight t)
  change ∑ t∈univ.erase 0,(Fintype.card (ResidueField R):ℝ)*L t ≤ _ at cap
  rw [←mul_sum] at cap
  apply le_trans _ cap
  change _/4*(B 0*(1-A 0)+A 0*(1-B 0)) ≤ _
  rw [div_mul_eq_mul_div,div_le_iff₀ (by norm_num : (0:ℝ)<4)]
  rw [mul_assoc]
  apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
  linarith [mul_comm (1-A 0) (B 0)]

end SplitRigidity
