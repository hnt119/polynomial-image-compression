import SplitRigidity.FieldPerturbation
import SplitRigidity.Corollaries

open Finset
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity.FieldPerturbation

private theorem uniform_phi {X : Type*} [Fintype X] [Nonempty X] (F : X→X→X)
    (sur : ∀ t, ∃ x y, F x y=t) : phi F (countingLaw X).weight (countingLaw X).weight = 1 := by
  change phi F (uniformOn Set.univ) (uniformOn Set.univ)=1
  have img : Set.image2 F Set.univ Set.univ=Set.univ := Set.eq_univ_of_forall fun t => by
    obtain ⟨x,y,he⟩ := sur t
    exact ⟨x,Set.mem_univ _,y,Set.mem_univ _,he⟩
  have nz : (Fintype.card X:ℝ)≠0 := by exact_mod_cast Fintype.card_pos.ne'
  rw [phi_uniform_sets _ _ _ Set.univ_nonempty Set.univ_nonempty,img]
  simp [setSize,nz]

theorem independent_uniform {n : ℕ} {X : Fin n → Type*} [∀i,Fintype (X i)] [∀i,Nonempty (X i)] :
    (piLaw (fun i => countingLaw (X i))).weight=uniformOn Set.univ := by
  funext x
  change (∏ i,(countingLaw (X i)).weight (x i))=(countingLaw (∀i,X i)).weight x
  simp only [countingLaw_weight,Nat.card_pi,Nat.cast_prod,Finset.prod_inv_distrib]

/-- Proposition 11 on any fixed nonempty list of fields, including a one-field list.
At depth one the only admissible ideal is the whole product. -/
theorem proposition11 {r : ℕ} (K : Fin (r+1) → Type*) [∀ i, Field (K i)] [∀ i,Fintype (K i)]
    (h2 : ∀ i, (2:K i)≠0) (hq : ∀ i, 19≤Fintype.card (K i))
    (a b c d : ∀ i,K i) (hc : ∀ i,c i≠0) (hd : ∀ i,d i≠0) (disc : ∀ i,(d i)^2=(b i)^2-4*a i*c i)
    (h : ℝ) (h0 : 0<h) (h1 : h<1) :
    let μ : ∀ i, Law (K i) := Fin.cons (spike (X:=K 0) h h0 h1) (fun i => countingLaw (K i.succ))
    let ν := fun i => countingLaw (K i)
    let P (x y : ∀ i,K i) (i) := Row.form (a i) (b i) (c i) (x i) (y i)
    let E := deficit P (piLaw μ).weight (piLaw ν).weight
    let dR := jointDistance {Set.univ} (piLaw μ).weight (piLaw ν).weight
    let q : ℝ := Fintype.card (K 0)
    E=h*(q-1)/2 ∧ dR=2*h*(1-1/q) ∧ dR=4*E/q := by
  let μ : ∀ i, Law (K i) := Fin.cons (spike (X:=K 0) h h0 h1) (fun i => countingLaw (K i.succ))
  let ν := fun i => countingLaw (K i)
  let f i := Row.form (a i) (b i) (c i)
  let P (x y : ∀ i,K i) (i) := f i (x i) (y i)
  let q : ℝ := Fintype.card (K 0)
  let E := deficit P (piLaw μ).weight (piLaw ν).weight
  let dR := jointDistance {Set.univ} (piLaw μ).weight (piLaw ν).weight
  change E=h*(q-1)/2 ∧ dR=2*h*(1-1/q) ∧ dR=4*E/q
  have head := field_exact (h2 0) (hq 0) (a 0) (b 0) (c 0) (d 0) (hc 0) (hd 0) (disc 0) h h0 h1
  change deficit (f 0) (μ 0).weight (ν 0).weight=h*(q-1)/2 ∧ l1 (μ 0).weight (ν 0).weight=2*h*(1-1/q) at head
  have tails (i : Fin r) : phi (f i.succ) (μ i.succ).weight (ν i.succ).weight=1 := by
    apply uniform_phi
    intro t
    obtain ⟨⟨x,y⟩,_,he⟩ := FieldWeights.field_fiber_punctured (h2 i.succ) (hq i.succ) (a i.succ) (b i.succ) (c i.succ) (d i.succ) (hc i.succ) (hd i.succ) (disc i.succ) t
    exact ⟨x,y,he⟩
  have eng : E=h*(q-1)/2 := by
    change phi (fun x y i => f i (x i) (y i)) (piLaw μ).weight (piLaw ν).weight-1=_
    rw [phi_pi,Fin.prod_univ_succ]
    simpa only [tails,prod_const_one,mul_one] using head.1
  have whole : (piLaw ν).weight=uniformOn Set.univ := independent_uniform
  have dist : dR=2*h*(1-1/q) := by
    change jointDistance {Set.univ} (piLaw μ).weight (piLaw ν).weight=_
    rw [whole,jointDistance_uniform_right _ (Set.mem_singleton _),←whole,←head.2]
    let τ := piLaw (fun i : Fin r => ν i.succ)
    unfold l1
    rw [←(Fin.consEquiv K).sum_comp (fun x => |(piLaw μ).weight x-(piLaw ν).weight x|),Fintype.sum_prod_type]
    apply sum_congr rfl
    intro x _
    have congr (y : ∀ i : Fin r,K i.succ) :
        |(piLaw μ).weight (Fin.cons x y)-(piLaw ν).weight (Fin.cons x y)| =
        |(μ 0).weight x - (ν 0).weight x| * τ.weight y := by
      simp only [piLaw,Fin.prod_univ_succ,Fin.cons_zero,Fin.cons_succ]
      change |(μ 0).weight x * τ.weight y - (ν 0).weight x * τ.weight y| = _
      rw [←sub_mul,abs_mul,abs_of_nonneg (τ.nonneg y)]
    change (∑ y, |(piLaw μ).weight (Fin.cons x y)-(piLaw ν).weight (Fin.cons x y)|)=_
    simp_rw [congr]
    rw [←mul_sum,τ.total,mul_one]
  refine ⟨eng,dist,?_⟩
  rw [eng,dist]
  have nz : q≠0 := by dsimp [q];exact_mod_cast Fintype.card_pos.ne'
  field_simp
  ring

end SplitRigidity.FieldPerturbation
