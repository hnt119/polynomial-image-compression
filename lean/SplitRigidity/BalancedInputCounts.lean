import SplitRigidity.BalancedParameters

/-! The disjoint block census and the sharpened bounds for the actual scalar input. -/
open Finset Complex
open scoped BigOperators Classical ComplexConjugate
noncomputable section
namespace SplitRigidity.UROP.Balanced

private def scales : Finset ℂ := univ.image (fun h : Fin 8 => ((h.val+1:ℕ):ℂ))

private theorem scales_card : scales.card=8 := by
  have f : Function.Injective (fun h : Fin 8 => ((h.val+1:ℕ):ℂ)) := by
    intro a b eq
    dsimp only at eq
    apply Fin.ext
    exact Nat.add_right_cancel (by exact_mod_cast eq : a.val+1=b.val+1)
  rw [scales,card_image_of_injective _ f];simp

private theorem scales_contained (j : ℕ) : scales⊆rotated j := by
  intro z hz
  obtain ⟨h,_,rfl⟩ := mem_image.mp hz
  exact mem_image.mpr ⟨((h,fun _=>3),0),mem_univ _,by simp;norm_num⟩

private theorem seed_positive {z : ℂ} (hz : z∈rotated 0) : 0<z.re := by
  obtain ⟨⟨⟨h,w⟩,a⟩,_,rfl⟩ := mem_image.mp hz
  simp;positivity

/-- Negation cannot identify two points of the positive-scale rotated set. -/
theorem neg_not_rotated (j : ℕ) {z : ℂ} (hz : z∈rotated j) : -z∉rotated j := by
  induction j generalizing z with
  | zero =>
    intro both
    have a := seed_positive hz
    have b := seed_positive both
    simp only [neg_re] at b;linarith
  | succ j ih =>
    intro both
    rw [rotated_succ] at hz both
    obtain ⟨l,_,up⟩ := mem_biUnion.mp hz
    obtain ⟨b,hb,rfl⟩ := mem_image.mp up
    obtain ⟨k,_,un⟩ := mem_biUnion.mp both
    obtain ⟨c,hc,eq⟩ := mem_image.mp un
    let u : Seven.base j := ⟨c,rotated_mem_base hc⟩
    let v : Seven.base j := ⟨-b,(Seven.base j).neg_mem (rotated_mem_base hb)⟩
    have ev : localMultiplier j k*(u:ℂ)=localMultiplier j l*(v:ℂ) := by simpa [u,v] using eq
    have en := localMultiplier_inj (l:=k) (k:=l) (b:=u) (c:=v) (rotated_nonzero hc)
      (neg_ne_zero.mpr (rotated_nonzero hb)) ev
    have e : c=-b := en.2
    exact ih hb (e ▸ hc)

/-- Complex conjugation reverses the phase and the sign of each digit. -/
theorem conj_rotated {j : ℕ} {z : ℂ} (hz : z∈rotated j) : conj z∈rotated j := by
  obtain ⟨⟨⟨h,w⟩,a⟩,_,rfl⟩ := mem_image.mp hz
  let ξ := phase j
  let q := 7^j
  have hξ := Seven.primitive j
  have nz : ξ≠0 := hξ.ne_zero (by positivity)
  have ci : conj ξ=ξ⁻¹ := (Complex.inv_eq_conj (hξ.norm'_eq_one (by positivity))).symm
  let b : Fin q := ⟨(q-a.val)%q,Nat.mod_lt _ (by dsimp [q];positivity)⟩
  have phase_inv : ξ^b.val = conj (ξ^a.val) := by
    change ξ^((q-a.val)%q)=_
    rw [←pow_eq_pow_mod _ hξ.pow_eq_one,map_pow,ci,inv_pow]
    apply eq_inv_of_mul_eq_one_left
    rw [←pow_add,Nat.sub_add_cancel (Nat.le_of_lt a.isLt)]
    exact hξ.pow_eq_one
  let v (i : Fin j) := (w i).rev
  have each (i : Fin j) : ξ^(((v i).val-3:ℤ)*(7^i.val:ℕ)) =
      conj (ξ^(((w i).val-3:ℤ)*(7^i.val:ℕ))) := by
    rw [map_zpow₀,ci,inv_zpow']
    congr 1
    have rev : ((v i).val:ℤ)-3 = -((w i).val-3:ℤ) := by
      change ((7-(w i).val-1:ℕ):ℤ)-3=_
      have := (w i).isLt
      omega
    rw [rev,neg_mul]
  apply mem_image.mpr
  refine ⟨((h,v),b),mem_univ _,?_⟩
  change ((h.val+1:ℕ):ℂ)*(∏ i, (2-ξ^(((v i).val-3:ℤ)*(7^i.val:ℕ))))*ξ^b.val=_
  rw [phase_inv]
  simp only [map_mul,map_prod,map_sub,map_ofNat,map_natCast,each]
  rfl

private theorem not_imaginary {j : ℕ} {z : ℂ} (hz : z∈rotated j) : conj z≠-z := by
  intro eq
  exact neg_not_rotated j hz (eq ▸ conj_rotated hz)

def negativeBlock (r : ℕ) := (rotated r).image Neg.neg
def differenceBlock (r : ℕ) := (rotated r).image (fun b=>conj b-b)

/-- The three blocks B, −B and D are pairwise disjoint, at every depth. -/
theorem blocks_disjoint (j : ℕ) : Disjoint (rotated j) (negativeBlock j) ∧
    Disjoint (rotated j) (differenceBlock j) ∧ Disjoint (negativeBlock j) (differenceBlock j) := by
  have imaginary {z : ℂ} (hz : z∈differenceBlock j) : conj z = -z := by
    obtain ⟨v,_,rfl⟩ := mem_image.mp hz
    simp
  refine ⟨disjoint_left.mpr ?_,disjoint_left.mpr ?_,disjoint_left.mpr ?_⟩
  · intro z hz hn
    obtain ⟨v,hv,rfl⟩ := mem_image.mp hn
    exact neg_not_rotated j hv hz
  · exact fun z hz hd => not_imaginary hz (imaginary hd)
  · intro z hn hd
    obtain ⟨v,hv,rfl⟩ := mem_image.mp hn
    exact not_imaginary hv (by simpa using congrArg Neg.neg (imaginary hd))

/-- The eight distinct positive scales all have difference zero. -/
private theorem difference_count (j : ℕ) :
    1≤(differenceBlock j).card ∧ (differenceBlock j).card+7≤(rotated j).card := by
  let f := fun b : ℂ=>conj b-b
  have zero (b : ℂ) (h : b∈scales) : f b=0 := by
    obtain ⟨t,_,rfl⟩ := mem_image.mp h;simp [f]
  have one : (1:ℂ)∈scales := mem_image.mpr ⟨0,mem_univ _,by norm_num⟩
  have contains : 0∈differenceBlock j := mem_image.mpr ⟨1,scales_contained j one,zero _ one⟩
  have sub : differenceBlock j⊆insert 0 (((rotated j) \ scales).image f) := by
    intro z hz
    obtain ⟨b,hb,rfl⟩ := mem_image.mp hz
    by_cases h : b∈scales
    · exact mem_insert.mpr (Or.inl (zero _ h))
    · exact mem_insert_of_mem (mem_image_of_mem f (mem_sdiff.mpr ⟨hb,h⟩))
  have ub := (card_le_card sub).trans (card_insert_le ..)
  have hi : (((rotated j) \ scales).image f).card≤((rotated j) \ scales).card := card_image_le
  have all := card_sdiff_add_card_eq_card (scales_contained j)
  rw [scales_card] at all
  exact ⟨card_pos.mpr ⟨0,contains⟩,by omega⟩

/-- The exact input bounds of Appendix C.3 for q=7^j, including j=0. -/
theorem balanced_input_counts (j : ℕ) : 16*(7^j)^2+1≤(input j).card ∧ (input j).card≤24*(7^j)^2-7 := by
  have ins : (input j).card=(blocks j).card :=
    card_image_of_injOn ((scale_separates j).mono (fun _ hz=>block_mem_base hz))
  obtain ⟨bn,bd,nd⟩ := blocks_disjoint j
  have blocks_size : (blocks j).card=2*(rotated j).card+(differenceBlock j).card := by
    change ((rotated j∪negativeBlock j) ∪differenceBlock j).card=_
    rw [card_union_of_disjoint (Finset.disjoint_union_left.mpr ⟨bd,nd⟩),card_union_of_disjoint bn,
      negativeBlock,card_image_of_injective _ neg_injective,two_mul]
  obtain ⟨lo,hi⟩ := difference_count j
  rw [ins,blocks_size,rotated_card]
  rw [rotated_card] at hi
  omega

end SplitRigidity.UROP.Balanced
