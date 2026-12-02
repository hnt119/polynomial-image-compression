import SplitRigidity.BalancedLabels
import SplitRigidity.UROPBalancedShells
import SplitRigidity.UROPBalancedExceptions

open Finset Complex IntermediateField
open scoped Classical BigOperators ComplexConjugate
noncomputable section
namespace SplitRigidity.UROP.Balanced.Shells
open Seven

private theorem norm_mul (x y : ℂ) : norm (x*y)=norm x*norm y := by simp [norm];ring

theorem norm_phase (j n : ℕ) : norm (phase j^n)=1 := by
  change phase j^n*conj (phase j^n)=1
  have h := Complex.inv_eq_conj ((primitive j).norm'_eq_one (by positivity))
  rw [map_pow,←h,←mul_pow,mul_inv_cancel₀ ((primitive j).ne_zero (by positivity)),one_pow]

private theorem norm_step (j : ℕ) (l : Fin 7 × Fin 7) (z : ℂ) :
    norm (localMultiplier j l*z)=norm z*factor j l.2 := by
  rw [localMultiplier,norm_mul,norm_mul,norm_phase,one_mul,mul_comm];rfl

private theorem closed_conj (j : ℕ) {z : ℂ} (h : z∈base j) : conj z∈base j := by
  let σ := (Complex.conjAe.restrictScalars ℚ).toAlgHom
  have sub : base j≤(base j).comap σ := by
    apply adjoin_simple_le_iff.mpr
    change conj (phase j)∈base j
    exact Complex.inv_eq_conj ((primitive j).norm'_eq_one (by positivity)) ▸
      (base j).inv_mem (mem_adjoin_simple_self _ _)
  exact sub h

private theorem norm_nonzero {z : ℂ} (h : z≠0) : norm z≠0 := mul_ne_zero h (by simpa using h)

/-- The 7^j rotations contribute no new radii. -/
theorem radius_count (j : ℕ) : ((rotated j).image norm).card≤8*7^j := by
  let amp (p : Fin 8 × (Fin j→Fin 7)) : ℂ :=
    ((p.1.val+1:ℕ):ℂ)*∏ i : Fin j, (2-(phase j)^((((p.2 i).val:ℤ)-3)*(7^i.val:ℕ)))
  have sub : (rotated j).image norm⊆univ.image (fun p=>norm (amp p)) := by
    intro x hx
    obtain ⟨z,hz,rfl⟩ := mem_image.mp hx
    obtain ⟨p,_,rfl⟩ := mem_image.mp hz
    rw [norm_mul,norm_phase,mul_one]
    exact mem_image_of_mem _ (mem_univ p.1)
  exact (card_le_card sub).trans (card_image_le.trans (by simp [Fintype.card_pi,Fintype.card_prod]))

private theorem seed (t : ℂ) : ((rotated 0).filter (fun z=>norm z=t)).card≤1 := by
  apply card_le_one.mpr
  intro x hx y hy
  obtain ⟨mx,ex⟩ := mem_filter.mp hx
  obtain ⟨my,ey⟩ := mem_filter.mp hy
  obtain ⟨p,_,rfl⟩ := mem_image.mp mx
  obtain ⟨q,_,rfl⟩ := mem_image.mp my
  have pz : p.2.val=0 := by have h := p.2.isLt; simp only [pow_zero] at h;omega
  have qz : q.2.val=0 := by have h := q.2.isLt; simp only [pow_zero] at h;omega
  have e := ex.trans ey.symm
  simp only [Finset.univ_eq_empty,prod_empty,mul_one,pz,qz,pow_zero] at e ⊢
  norm_num [norm] at e ⊢
  have en : (p.1.1.val+1)*(p.1.1.val+1)=(q.1.1.val+1)*(q.1.1.val+1) := by exact_mod_cast e
  exact_mod_cast Nat.add_right_cancel (Nat.mul_self_inj.mp en)

/-- Per-step count of each nonzero radius. Only two signed digits and seven
possible rotations can lead from the recovered predecessor radius. -/
private theorem shell_step (j M : ℕ)
    (prev : ∀ t, ((rotated j).filter (fun z=>norm z=t)).card≤M) (t : ℂ) :
    ((rotated (j+1)).filter (fun z=>norm z=t)).card≤14*M := by
  have next := (rotated_succ j).le
  let S := (rotated (j+1)).filter (fun z=>norm z=t)
  by_cases em : S.Nonempty
  · obtain ⟨x,hx⟩ := em
    obtain ⟨l,_,hx'⟩ := mem_biUnion.mp (next (mem_filter.mp hx).1)
    obtain ⟨w,hw,rfl⟩ := mem_image.mp hx'
    let v : base j := ⟨norm w,(base j).mul_mem (rotated_mem_base hw) (closed_conj j (rotated_mem_base hw))⟩
    have hv : v≠0 := fun hv=>norm_nonzero (Balanced.rotated_nonzero hw) (congrArg Subtype.val hv)
    let labels := (univ : Finset (Fin 7)) ×ˢ (univ.filter (fun i : Fin 7=>digit i=digit l.2))
    let parent := (rotated j).filter (fun z=>norm z=norm w)
    have sub : S⊆labels.biUnion (fun a=>parent.image (localMultiplier j a*·)) := by
      intro y hy
      obtain ⟨a,_,hy'⟩ := mem_biUnion.mp (next (mem_filter.mp hy).1)
      obtain ⟨z,hz,rfl⟩ := mem_image.mp hy'
      let u : base j := ⟨norm z,(base j).mul_mem (rotated_mem_base hz) (closed_conj j (rotated_mem_base hz))⟩
      have hu : u≠0 := fun hu=>norm_nonzero (Balanced.rotated_nonzero hz) (congrArg Subtype.val hu)
      have eq := (mem_filter.mp hy).2.trans (mem_filter.mp hx).2.symm
      rw [norm_step,norm_step] at eq
      obtain ⟨de,old⟩ := recover j a.2 l.2 u v hu hv eq
      exact mem_biUnion.mpr ⟨a,mem_product.mpr ⟨mem_univ _,mem_filter.mpr ⟨mem_univ _,de⟩⟩,
        mem_image_of_mem _ (mem_filter.mpr ⟨hz,congrArg Subtype.val old⟩)⟩
    have cnt : labels.card≤14 := by
      rw [card_product,card_univ,Fintype.card_fin];have := digit_multiplicity (digit l.2);omega
    have bound := sum_le_sum (s:=labels) (fun a _=> (show (parent.image (localMultiplier j a*·)).card≤M from card_image_le.trans (prev _)))
    rw [sum_const,nsmul_eq_mul] at bound
    exact (card_le_card sub).trans (card_biUnion_le.trans (bound.trans (Nat.mul_le_mul_right _ cnt)))
  · change S.card≤_
    simp [not_nonempty_iff_eq_empty.mp em]

/-- The circle population claimed in BFO-T3 for the actual recursive sets. -/
theorem shell_count (j : ℕ) (t : ℂ) : ((rotated j).filter (fun z=>norm z=t)).card≤7^j*2^j := by
  induction j generalizing t with
  | zero => simpa using seed t
  | succ j ih =>
    have b := shell_step j _ ih t
    convert b using 1; ring

def exceptionCap (d j : ℕ) := 16*d*7^j+(d/2)*7^j*2^j

theorem exceptional_one (j d : ℕ) (P : MvPolynomial (Fin 2) ℂ) (pn : P≠0) (hd : P.totalDegree≤d) :
    ((rotated j).filter (fun z=>MvPolynomial.eval ![z,conj z] P=0)).card≤exceptionCap d j := by
  have b := Exceptions.one (rotated j) (8*7^j) (7^j*2^j) d (fun _ hz=>Balanced.rotated_nonzero hz)
    (radius_count j) (shell_count j) P pn hd
  convert b using 1
  unfold exceptionCap;ring

theorem exceptional_two (j d : ℕ) (P : MvPolynomial (Fin 4) ℂ) (pn : P≠0) (hd : P.totalDegree≤d) :
    ((rotated j×ˢrotated j).filter (fun p=>MvPolynomial.eval ![p.1,conj p.1,p.2,conj p.2] P=0)).card ≤
    2*(rotated j).card*exceptionCap d j := by
  have b := Exceptions.two (rotated j) (8*7^j) (7^j*2^j) d (fun _ hz=>Balanced.rotated_nonzero hz)
    (radius_count j) (shell_count j) P pn hd
  convert b using 1
  unfold exceptionCap;ring

private theorem powers (j : ℕ) : (j+1)*2^j≤7^j := by
  induction j with
  | zero => decide
  | succ j ih =>
    rw [pow_succ,pow_succ]
    nlinarith only [Nat.mul_le_mul_right 7 ih,show 0≤j*2^j from Nat.zero_le _,show 0≤2^j from Nat.zero_le _]

/-- Uniform vanishing of the exceptional fraction, in reciprocal-integer form.
Here N=8·7^(2j) and the bound holds at every j≥5nd. -/
theorem relative_cap (d n j : ℕ) (hj : 5*n*d≤j) :
    n*(2*exceptionCap d j)≤(rotated j).card := by
  rw [rotated_card]
  have pos : 1≤2^j := Nat.one_le_pow _ _ (by decide)
  have h : exceptionCap d j≤17*d*7^j*2^j := by
    unfold exceptionCap
    have a := Nat.mul_le_mul_left (16*d*7^j) pos
    have b := Nat.mul_le_mul_right (7^j*2^j) (Nat.div_le_self d 2)
    nlinarith only [a,b]
  have target : 34*n*d*2^j≤8*7^j := by
    have u := Nat.mul_le_mul_right (2^j) hj
    have v := Nat.mul_le_mul_left 8 (powers j)
    nlinarith only [u,v,show 0≤n*d*2^j from Nat.zero_le _,show 0≤2^j from Nat.zero_le _]
  nlinarith only [Nat.mul_le_mul_left (2*n) h,Nat.mul_le_mul_right (7^j) target]

/-- The 1,344 good source types exceed half of all 2,401 types after
subtracting the uniform polynomial exceptions, with the explicit cutoff 50d. -/
theorem half_population (d j : ℕ) (hj : 50*d≤j) :
    let N := (rotated j).card
    2401*N^2 ≤ 2*1344*(N^2-2*N*exceptionCap d j) := by
  dsimp only
  let N := (rotated j).card
  let E := exceptionCap d j
  have frac : 10*(2*E)≤N := relative_cap d 10 j hj
  have count := Nat.mul_le_mul_left N frac
  change 2401*N^2 ≤ 2*1344*(N^2-2*N*E)
  have small : 2*N*E≤N^2 := by nlinarith only [count,show 0≤N*E from Nat.zero_le _]
  nlinarith only [count,Nat.sub_add_cancel small]

end SplitRigidity.UROP.Balanced.Shells
