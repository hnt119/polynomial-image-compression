import SplitRigidity.FiberBounds
import SplitRigidity.FiniteProduct

open Finset
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity

/-- Weighted image inequality, with its original (unnormalized) masses. -/
def ImageInequality {X : Type*} [Fintype X] (F : X → X → X) : Prop :=
  ∀ a b : X→ℝ, (∀ x,0≤a x) → (∀ y,0≤b y) → (∑ x,a x)*(∑ y,b y) ≤ phi F a b

/-- Reindexing a Cartesian square transports the weighted image inequality. -/
theorem imageInequality_equiv {X Y : Type*} [Fintype X] [Fintype Y]
    (e : X ≃ Y) (f : X→X→X) (g : Y→Y→Y) (compat : ∀ x y, g (e x) (e y)=e (f x y))
    (hf : ImageInequality f) : ImageInequality g := by
  intro a b ha hb
  have one := hf (a ∘ e) (b ∘ e) (fun x => ha _) (fun y => hb _)
  rw [←e.sum_comp a,←e.sum_comp b]
  apply one.trans
  unfold phi
  rw [Fintype.card_congr e,←e.sum_comp (fiberMax g a b)]
  apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
  apply sum_le_sum
  intro t _
  apply fiberMax_le_of_forall _ _ _ _ (NNReal.coe_nonneg _)
  intro x y hit
  have eq : g (e x) (e y)=e t := (compat x y).trans (congrArg e hit)
  rw [←eq]
  exact selected_le_fiberMax g a b _ _

/-- The two factor slice calculation for arbitrary correlated input weights.
The fiber maximum must dominate every actual pair of slices. -/
theorem imageInequality_prod {X Z : Type*} [Fintype X] [Fintype Z]
    (f : X→X→X) (g : Z→Z→Z) (hf : ImageInequality f) (hg : ImageInequality g) :
    ImageInequality (fun (p q : X×Z) => (f p.1 q.1,g p.2 q.2)) := by
  intro a b ha hb
  let F := fun (p q : X×Z) => (f p.1 q.1,g p.2 q.2)
  let u := fun x => ∑ z, a (x,z)
  let v := fun y => ∑ w, b (y,w)
  let M := fiberMax F a b
  let H := fun t => (Fintype.card Z:ℝ)*∑ s,M (t,s)
  have less (x y : X) : u x*v y ≤ H (f x y) := by
    have inner := hg (fun z => a (x,z)) (fun w => b (y,w)) (fun _ => ha _) (fun _ => hb _)
    apply inner.trans
    apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
    apply sum_le_sum
    intro s _
    apply fiberMax_le_of_forall _ _ _ _ (NNReal.coe_nonneg _)
    intro z w hs
    have pair := selected_le_fiberMax F a b (x,z) (y,w)
    simpa only [F,hs,M] using pair
  have outer := hf u v (fun x => sum_nonneg (fun _ _ => ha _)) (fun y => sum_nonneg (fun _ _ => hb _))
  rw [Fintype.sum_prod_type,Fintype.sum_prod_type]
  apply outer.trans
  calc
    _ ≤ (Fintype.card X:ℝ)*∑ t,H t := by
      apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
      apply sum_le_sum
      intro t _
      apply fiberMax_le_of_forall _ _ _ _ (mul_nonneg (Nat.cast_nonneg _) (sum_nonneg fun _ _ => NNReal.coe_nonneg _))
      exact fun x y hit => hit ▸ less x y
    _ = _ := by
      change _ = phi F a b
      simp only [H,M,phi,Fintype.card_prod,Nat.cast_mul,Fintype.sum_prod_type,←mul_sum,mul_assoc]

/-- Factor inequalities suffice for every coordinatewise finite product.
Neither input function is required to factor. -/
theorem imageInequality_pi : ∀ {n : ℕ} {X : Fin n → Type*} [∀ i,Fintype (X i)]
    (f : ∀ i,X i→X i→X i), (∀ i,ImageInequality (f i)) →
    ImageInequality (fun (x y : ∀ i,X i) i => f i (x i) (y i)) := by
  intro n
  induction n with
  | zero =>
    intro X _ f _ a b _ _
    let u : (i : Fin 0) → X i := fun i => i.elim0
    letI : Unique ((i : Fin 0) → X i) := ⟨⟨u⟩,fun _ => Subsingleton.elim ..⟩
    let F := fun (x y : ∀ i,X i) i => f i (x i) (y i)
    simpa only [phi,Fintype.sum_unique,Fintype.card_unique,Nat.cast_one,one_mul,
      show F u u=default from Subsingleton.elim ..] using selected_le_fiberMax F a b u u
  | succ n ih =>
    intro X _ f loc
    let e := Fin.consEquiv X
    let g := fun (x y : (i : Fin n)→X i.succ) i => f i.succ (x i) (y i)
    apply imageInequality_equiv e _ _ _ (imageInequality_prod (f 0) g (loc 0) (ih _ fun i => loc i.succ))
    intro x y
    funext i
    cases i using Fin.cases with
    | zero => rfl
    | succ j => rfl

end SplitRigidity
