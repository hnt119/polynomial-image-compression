import SplitRigidity.Counting
import Mathlib.RingTheory.RootsOfUnity.Complex
import Mathlib.Tactic

open Finset Complex
open scoped ComplexConjugate BigOperators Classical
noncomputable section
namespace SplitRigidity.UROP.Balanced

def phase (r : ℕ) := Complex.exp (2*Real.pi*Complex.I/(7^r:ℕ))

/-- The actual balanced digit factors and all rotations in the report. -/
def rotated (r : ℕ) : Finset ℂ :=
  univ.image (fun p : (Fin 8 × (Fin r→Fin 7)) × Fin (7^r) =>
    ((p.1.1.val+1:ℕ):ℂ)*(∏ i : Fin r, (2-(phase r)^((((p.1.2 i).val:ℤ)-3)*(7^i.val:ℕ)))) *
    (phase r)^p.2.val)

def blocks (r : ℕ) : Finset ℂ :=
  rotated r ∪ (rotated r).image Neg.neg ∪ (rotated r).image (fun b => conj b-b)

/-- Real coordinate of v in the basis used in Appendix C.3. -/
def scalar (v : ℂ) := v.re+(Real.sqrt 3/3)*v.im

def input (r : ℕ) := (blocks r).image scalar

def Q (x y : ℝ) := x^2+x*y+y^2

def bilinear (v w : ℂ) := 2*v*w+v*conj w+conj v*w-conj v*conj w

def key (p : ℂ × ℂ) := bilinear p.1 p.1+bilinear p.1 p.2+bilinear p.2 p.2

private theorem scalar_mul (v w : ℂ) : scalar (bilinear v w)=3*scalar v*scalar w := by
  simp [scalar,bilinear,Complex.add_re,Complex.sub_re,Complex.mul_re,Complex.add_im,Complex.sub_im,Complex.mul_im]
  ring_nf
  norm_num [Real.sq_sqrt]
  ring

theorem scalar_key (p : ℂ × ℂ) : scalar (key p)=3*Q (scalar p.1) (scalar p.2) := by
  have add (v w : ℂ) : scalar (v+w)=scalar v+scalar w := by simp [scalar];ring
  simp only [key,add,scalar_mul,Q];ring

theorem card_inputs_le (r : ℕ) : (input r).card ≤24*(7^r)^2 := by
  have cb : (rotated r).card≤8*(7^r)^2 := by
    apply card_image_le.trans
    simp [Fintype.card_pi,Fintype.card_prod,pow_two,mul_assoc]
  have c₁ := card_union_le (rotated r) ((rotated r).image Neg.neg)
  have c₂ := card_union_le (rotated r ∪ (rotated r).image Neg.neg) ((rotated r).image (fun b => conj b-b))
  have cu : (blocks r).card≤3*(rotated r).card := by
    dsimp [blocks]
    have n : ((rotated r).image Neg.neg).card≤(rotated r).card := card_image_le
    have d : ((rotated r).image (fun b => conj b-b)).card≤(rotated r).card := card_image_le
    omega
  exact (card_image_le.trans cu).trans (by omega)

/-- Count multiplicities in the full V², then the attained original real image.
The two substantive arithmetic inputs are stated explicitly: separation of
complete keys by X and the population of sources with bounded full fibers. -/
theorem full_fiber_image_lower (r M : ℕ)
    (injects : Set.InjOn scalar (((blocks r ×ˢ blocks r).image key):Set ℂ))
    (many : 32*(7^r)^4 ≤ ((rotated r ×ˢ rotated r).filter
      (fun p => ((blocks r ×ˢ blocks r).filter (fun z => key z=key p)).card≤M)).card) :
    (input r).card^2 ≤ 18*M*(image₂ Q (input r) (input r)).card := by
  let B := rotated r
  let S := blocks r ×ˢ blocks r
  let good := (B ×ˢ B).filter fun p => (S.filter (fun z => key z=key p)).card≤M
  have inside : B⊆blocks r := fun _ hx => mem_union_left _ (mem_union_left _ hx)
  have inc : good⊆S := fun p hp => (Finset.product_subset_product inside inside) (mem_filter.mp hp).1
  have counts (t : ℂ) (ht : t∈good.image key) : (good.filter (fun z => key z=t)).card≤M := by
    obtain ⟨p, hp,rfl⟩ := mem_image.mp ht
    exact (card_le_card (filter_subset_filter _ inc)).trans (mem_filter.mp hp).2
  have cap : good.card ≤ (good.image key).card*M := by
    rw [card_eq_sum_card_image key good]
    simpa using sum_le_sum (s:=good.image key) counts
  have keep : (good.image key).card ≤ (image₂ Q (input r) (input r)).card := by
    have lift : ((good.image key).image scalar) ⊆ (image₂ Q (input r) (input r)).image (fun x => 3*x) := by
      rintro t ht
      obtain ⟨u,hu,rfl⟩ := mem_image.mp ht
      obtain ⟨p,hp,rfl⟩ := mem_image.mp hu
      rw [scalar_key]
      have h := mem_product.mp (inc hp)
      exact mem_image_of_mem _ (mem_image₂.mpr ⟨_,mem_image_of_mem _ h.1,_,mem_image_of_mem _ h.2,rfl⟩)
    have eq := card_image_of_injOn (s:=good.image key) (injects.mono (image_subset_image inc))
    exact eq ▸ (card_le_card lift).trans card_image_le
  have out := cap.trans (Nat.mul_le_mul_right M keep)
  have sc := Nat.pow_le_pow_left (card_inputs_le r) 2
  change 32*(7^r)^4 ≤ good.card at many
  nlinarith only [sc,many.trans out]

end SplitRigidity.UROP.Balanced
