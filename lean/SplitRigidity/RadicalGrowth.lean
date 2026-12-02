import SplitRigidity.RadicalSelection
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.Radical

/-- There are two signs for each unordered pair, including repetitions. -/
theorem labels_card (A : Finset ℝ) : (labels A).card=A.card*(A.card+1) := by
  let P := A ×ˢ A
  let L := P.filter fun p => p.1≤p.2
  let U := P.filter fun p => p.2≤p.1
  have lu : L.image Prod.swap=U := by
    ext ⟨x,y⟩
    constructor
    · intro h
      obtain ⟨⟨u,v⟩,hm,eq⟩ := mem_image.mp h
      obtain ⟨rfl,rfl⟩ : v=x ∧ u=y := ⟨congrArg Prod.fst eq,congrArg Prod.snd eq⟩
      have ⟨hpair,le⟩ := mem_filter.mp hm
      exact mem_filter.mpr ⟨mem_product.mpr ⟨(mem_product.mp hpair).2,(mem_product.mp hpair).1⟩,le⟩
    · intro h
      obtain ⟨hp,hle⟩ := mem_filter.mp h
      exact mem_image.mpr ⟨(y,x),mem_filter.mpr ⟨mem_product.mpr ⟨(mem_product.mp hp).2,(mem_product.mp hp).1⟩,hle⟩,rfl⟩
  have lc : L.card=U.card := by rw [←lu,card_image_of_injective _ Prod.swap_injective]
  have full : L ∪ U=P := by ext ⟨x,y⟩;simp only [L,U,mem_union,mem_filter]; rcases le_total x y with h|h <;> tauto
  have diag : L ∩ U=A.image (fun x => (x,x)) := by
    ext ⟨x,y⟩
    simp only [L,U,P,mem_inter,mem_filter,mem_product,mem_image,Prod.mk.injEq]
    constructor
    · rintro ⟨⟨⟨hx,_⟩,l⟩,⟨_,r⟩⟩;exact ⟨x,hx,rfl,le_antisymm l r⟩
    · rintro ⟨z,hz,rfl,rfl⟩;exact ⟨⟨⟨hz,hz⟩,le_rfl⟩,⟨⟨hz,hz⟩,le_rfl⟩⟩
  have n := card_union_add_card_inter L U
  rw [full,diag,card_image_of_injective _ (fun _ _ h => congrArg Prod.fst h),←lc] at n
  change (A ×ˢ A).card+A.card=L.card+L.card at n
  rw [card_product] at n
  change (L ×ˢ (univ:Finset Bool)).card=_
  rw [card_product,card_univ,Fintype.card_bool]
  nlinarith only [n]

theorem omitted_labels (A B : Finset ℝ) (sub : B⊆A) (C : ℝ) :
    (branches A C).card ≤ (branches B C).card + (A.card*(A.card+1)-B.card*(B.card+1)) := by
  rw [←label_values,←label_values,←labels_card,←labels_card]
  have incl : labels B⊆labels A := by
    rintro ⟨p,i⟩ hp
    obtain ⟨⟨hb,le⟩,bi⟩ := (mem_product.mp hp).imp_left mem_filter.mp
    exact mem_product.mpr ⟨mem_filter.mpr ⟨(product_subset_product sub sub) hb,le⟩,bi⟩
  have pe : labels B ∪ (labels A \ labels B)=labels A := union_sdiff_of_subset incl
  conv_lhs => rw [←pe,image_union]
  exact (card_union_le ..).trans (Nat.add_le_add_left (card_image_le.trans_eq (card_sdiff_of_subset incl)) _)

def signedRoots (B : Finset ℝ) (u : ℝ→ℝ) := B.image u ∪ B.image (fun a => -u a)

theorem common_square_classes (B : Finset ℝ) (C γ : ℝ) (γpos : 0<γ) (u : ℝ→ℝ)
    (good : ∀ a ∈ B, 0<u a ∧ C+a=γ*(u a)^2) :
    branches B C ⊆ (image₂ eisenstein (signedRoots B u) (signedRoots B u)).image (γ*·) := by
  intro z hz
  obtain ⟨⟨x,y⟩,hxy,hh⟩ := mem_biUnion.mp hz
  obtain ⟨hx,hy⟩ := mem_product.mp hxy
  obtain ⟨px,ax⟩ := good x hx
  obtain ⟨py,ay⟩ := good y hy
  have rad : Real.sqrt ((C+x)*(C+y))=γ*u x*u y := by
    rw [ax,ay,show γ*(u x)^2*(γ*(u y)^2)=(γ*u x*u y)^2 by ring,Real.sqrt_sq (by positivity)]
  have pxmem : u x∈signedRoots B u := mem_union_left _ (mem_image_of_mem _ hx)
  simp only [mem_insert,mem_singleton] at hh
  rcases hh with rfl|rfl
  · apply mem_image.mpr
    refine ⟨_,mem_image₂_of_mem pxmem (mem_union_left _ (mem_image_of_mem _ hy)),?_⟩
    change γ*eisenstein (u x) (u y)=_
    simp [eisenstein,branch,rad];linarith only [ax,ay]
  · apply mem_image.mpr
    refine ⟨eisenstein (u x) (-u y),mem_image₂_of_mem pxmem (mem_union_right _ (mem_image_of_mem _ hy)),?_⟩
    simp [eisenstein,branch,rad];linarith only [ax,ay]

/-- Summing the geometric error in the recurrence needs only μ<λ.
The comparison works with an arbitrary finite initial segment. -/
theorem recurrence_bound (v : ℕ→ℝ) (k₀ : ℕ) (rateBase μ H : ℝ)
    (mpos : 0<μ) (rate : μ<rateBase) (hH : 0≤H)
    (step : ∀ k≥k₀, v (k+1)≤rateBase*v k+H*μ^k) :
    ∃ D:ℝ, 0<D ∧ ∀ k≥k₀,v k≤D*rateBase^k := by
  let b := H/(rateBase-μ)
  have diff : b*(rateBase-μ)=H := div_mul_cancel₀ H (sub_ne_zero.mpr rate.ne')
  have bpos : 0≤b := div_nonneg hH (sub_nonneg.mpr rate.le)
  have lpos := mpos.trans rate
  let D := max 1 ((v k₀+b*μ^k₀)/rateBase^k₀)
  have dpos : 0<D := zero_lt_one.trans_le (le_max_left ..)
  have st : v k₀+b*μ^k₀≤D*rateBase^k₀ := (div_le_iff₀ (pow_pos lpos _)).mp (le_max_right ..)
  have cmp : ∀ k≥k₀, v k+b*μ^k≤D*rateBase^k := by
    intro k h
    induction k,h using Nat.le_induction with
    | base => exact st
    | succ k hk ih =>
      rw [pow_succ,pow_succ]
      have recurrence := step k hk
      nlinarith only [recurrence,mul_le_mul_of_nonneg_left ih lpos.le,congrArg (·*μ^k) diff]
  exact ⟨D,dpos,fun k hk => (le_add_of_nonneg_right (mul_nonneg bpos (pow_nonneg mpos.le k))).trans (cmp k hk)⟩

end SplitRigidity.UROP.Radical
