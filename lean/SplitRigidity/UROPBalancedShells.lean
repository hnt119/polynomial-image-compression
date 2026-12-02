import SplitRigidity.UROPBalancedSeven

/-! A predecessor norm and one absolute digit determine each new norm label. -/
open Finset Complex IntermediateField
open scoped Classical BigOperators ComplexConjugate
noncomputable section
namespace SplitRigidity.UROP.Balanced.Shells
open Seven

/-- Signed digits −3,…,3 have the absolute-value labels 3,2,1,0,1,2,3. -/
def digit (i : Fin 7) : Fin 4 := ![3,2,1,0,1,2,3] i

def norm (z : ℂ) := z*conj z

def factor (j : ℕ) (i : Fin 7) := norm (2-phase (j+1)^((i.val:ℤ)-3))

private def coeff (j : ℕ) (k : Fin 4) (v : Fin 7) : ℂ :=
  (if v.val=0 then if k.val=0 then 1 else 5 else 0) +
  (if k.val≠0 ∧ v.val=k.val then -2 else 0) +
  (if k.val≠0 ∧ v.val=7-k.val then -2/(phase j) else 0)

private theorem coeff_mem (j : ℕ) (k : Fin 4) (v : Fin 7) : coeff j k v∈base j := by
  unfold coeff
  apply (base j).add_mem
  · apply (base j).add_mem
    · split_ifs <;> norm_num
    · split_ifs <;> norm_num
  · split_ifs
    · exact (base j).div_mem (by norm_num) (mem_adjoin_simple_self _ _)
    · exact (base j).zero_mem

private theorem conj_phase (j : ℕ) : conj (phase j)=(phase j)⁻¹ :=
  (Complex.inv_eq_conj ((primitive j).norm'_eq_one (by positivity))).symm

private theorem factor_expand (j : ℕ) (i : Fin 7) :
    factor j i=∑ v,(coeff j (digit i) v:ℂ)*phase (j+1)^v.val := by
  have hξ : phase (j+1)≠0 := (primitive _).ne_zero (by positivity)
  have hη : phase j ≠ 0 := (primitive _).ne_zero (by positivity)
  have rel := phase_step j
  fin_cases i <;>
    norm_num [factor,digit,norm,coeff,Fin.sum_univ_succ,map_zpow₀,conj_phase,map_ofNat,
      Fin.val_zero,Fin.val_succ] <;>
    (try rw [←rel]; field_simp; ring)

private theorem outside (a b : Fin 4) : ∃ v : Fin 7,v≠0 ∧ v.val≠a.val ∧ v.val≠7-a.val ∧
    v.val≠b.val ∧ v.val≠7-b.val := by
  revert a b;decide

private theorem coeff_at_self (j : ℕ) (k : Fin 4) (hk : k≠0) :
    coeff j k ⟨k.val,by omega⟩ = -2 := by
  have pos : k.val≠0 := fun h => hk (Fin.ext h)
  have H : k.val≠7-k.val := by omega
  simp [coeff,H,pos]

private theorem coeff_off_self (j : ℕ) {a b : Fin 4} (ha : a≠0) (ab : a≠b) :
    coeff j b ⟨a.val,by omega⟩ = 0 := by
  have pos : a.val≠0 := fun h=>ha (Fin.ext h)
  have H : a.val≠7-b.val := by omega
  have e : a.val≠b.val := fun h=>ab (Fin.ext h)
  simp [coeff,H,e,pos]

/-- Equality of two actual norm factors, multiplied by nonzero predecessor norms,
recovers both the current absolute digit and the predecessor norm. -/
theorem recover (j : ℕ) (i l : Fin 7) (u v : base j) (hu : u≠0) (hv : v≠0)
    (eq : (u:ℂ)*factor j i=(v:ℂ)*factor j l) :
    digit i=digit l ∧ u=v := by
  let a := digit i
  let b := digit l
  let w (n : Fin 7) : base j := ⟨(u:ℂ)*coeff j a n-(v:ℂ)*coeff j b n,
    (base j).sub_mem ((base j).mul_mem u.property (coeff_mem j a n)) ((base j).mul_mem v.property (coeff_mem j b n))⟩
  obtain ⟨n,hn,ha,ha',hb,hb'⟩ := outside a b
  have blank : w n=0 := by
    apply Subtype.ext
    have hn' : n.val≠0 := fun e=>hn (Fin.ext e)
    simp [w,coeff,hn',ha,ha',hb,hb']
  have rel : ∑ n,(w n:ℂ)*phase (j+1)^n.val=0 := by
    rw [factor_expand j i,factor_expand j l,mul_sum,mul_sum] at eq
    simpa only [w,a,b,sub_mul,mul_assoc,
      sum_sub_distrib,sub_eq_zero] using eq
  have same := sparse_independent j w ⟨n,blank⟩ rel
  have distinct (a b : Fin 4) (x y : ℂ) (hx : x≠0) (h : a≠0) (ne : a≠b)
      (atAll : ∀ n,x*coeff j a n=y*coeff j b n) : False := by
    have q := atAll ⟨a.val,by omega⟩
    rw [coeff_at_self j a h,coeff_off_self j h ne,mul_zero] at q
    exact (mul_ne_zero hx (by norm_num)) q
  have eqc (n : Fin 7) : (u:ℂ)*coeff j a n=(v:ℂ)*coeff j b n := sub_eq_zero.mp (congrArg Subtype.val (same n))
  have ab : a=b := by
    by_contra ne
    by_cases h : a=0
    · exact distinct b a v u (by simpa using hv) (fun z=>ne (h.trans z.symm)) (Ne.symm ne) (fun n=>(eqc n).symm)
    · exact distinct a b u v (by simpa using hu) h ne eqc
  refine ⟨ab,?_⟩
  have z := eqc 0
  rw [ab] at z
  have nz (k : Fin 4) : coeff j k 0≠0 := by fin_cases k <;> norm_num [coeff]
  exact Subtype.ext (mul_right_cancel₀ (nz b) z)

theorem digit_multiplicity (k : Fin 4) : (univ.filter (fun i : Fin 7 => digit i=k)).card≤2 := by
  revert k;decide

end SplitRigidity.UROP.Balanced.Shells
