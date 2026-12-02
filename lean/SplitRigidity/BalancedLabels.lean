import SplitRigidity.BalancedTower
open Finset Complex
open scoped Classical BigOperators ComplexConjugate
noncomputable section
namespace SplitRigidity.UROP.Balanced

private def stop (l : Fin 7×Fin 7) : Fin 7 :=
  ⟨(((l.1.val:ℤ)+l.2.val-3)%7).toNat,by omega⟩
private def carry (l : Fin 7×Fin 7) : ℤ := ((l.1.val:ℤ)+l.2.val-3)/7
private theorem stop_unique {l k : Fin 7×Fin 7} (a : l.1=k.1) (b : stop l=stop k) : l=k := by
  apply Prod.ext a
  apply Fin.ext
  have := congrArg Fin.val a
  have v := congrArg Fin.val b
  simp only [stop] at v
  have := l.2.isLt
  have := k.2.isLt
  omega

private def signal (j : ℕ) (l : Fin 7×Fin 7) (b : ℂ) (i : Fin 7) :=
  (if i=l.1 then 2*b else 0)-(if i=stop l then b*(phase j)^carry l else 0)

private theorem carry_norm (j) (l : Fin 7×Fin 7) : ‖(phase j)^carry l‖=1 := by
  rw [norm_zpow,(Seven.primitive j).norm'_eq_one (by positivity : 7^j≠0),one_zpow]

private theorem local_profile (j : ℕ) (l : Fin 7×Fin 7) (b : ℂ) :
    ∑ i:Fin 7,signal j l b i*(phase (j+1))^i.val=localMultiplier j l*b := by
  let z := phase (j+1)
  have zn : z≠0 := (Seven.primitive _).ne_zero (by positivity)
  have digit : (phase j)^carry l*z^(stop l).val=z^((l.1.val:ℤ)+l.2.val-3) := by
    rw [←Seven.phase_step,←zpow_natCast (phase _) 7,←zpow_mul,←zpow_natCast z (stop l).val,←zpow_add₀ zn]
    congr 1
    simp only [carry,stop]
    omega
  simp only [signal,sub_mul,sum_sub_distrib,ite_mul,zero_mul,sum_ite_eq',mem_univ,if_true]
  change 2*b*z^l.1.val - b*(phase j)^carry l*z^(stop l).val=_
  rw [mul_assoc b,digit]
  dsimp [localMultiplier]
  change _ = z^l.1.val*(2-z^((l.2.val:ℤ)-3))*b
  rw [show (l.1.val:ℤ)+l.2.val-3=l.1.val+((l.2.val:ℤ)-3) by ring,zpow_add₀ zn,zpow_natCast]
  ring

private theorem profile_equal {j : ℕ} (l k : Fin 7×Fin 7) (b c : Seven.base j)
    (e : localMultiplier j l*(b:ℂ)=localMultiplier j k*(c:ℂ)) :
    ∀ i,signal j l b i=signal j k c i := by
  let f := fun i => signal j l b i-signal j k c i
  have member (q : Fin 7×Fin 7) (v : Seven.base j) (i) : signal j q v i∈Seven.base j := by
    dsimp [signal]
    apply sub_mem
    · split
      · exact mul_mem (by exact_mod_cast (Seven.base j).natCast_mem 2) v.property
      · exact zero_mem _
    · split
      · exact mul_mem v.property ((⟨phase j,IntermediateField.mem_adjoin_simple_self ℚ (phase j)⟩:Seven.base j)^carry q).property
      · exact zero_mem _
  let w := fun i => (⟨f i,sub_mem (member l b i) (member k c i)⟩ : Seven.base j)
  have z : ∃ i,w i=0 := by
    have sm : ({l.1,stop l,k.1,stop k}:Finset (Fin 7)).card≤4 := Finset.card_insert_le .. |>.trans (by
      have := Finset.card_insert_le (stop l) ({k.1,stop k}:Finset _)
      have := Finset.card_insert_le k.1 ({stop k}:Finset _)
      simp only [card_singleton] at *;omega)
    have missing : ∃ i,i∉({l.1,stop l,k.1,stop k}:Finset (Fin 7)) := by
      by_contra! all
      rw [eq_univ_of_forall all,card_univ,Fintype.card_fin] at sm
      omega
    obtain ⟨i,hi⟩ := missing
    simp only [mem_insert,mem_singleton,not_or] at hi
    refine ⟨i,Subtype.ext ?_⟩
    simp [w,f,signal,hi.1,hi.2.1,hi.2.2.1,hi.2.2.2]
  have eqn : ∑ i:Fin 7,(w i:ℂ)*(phase (j+1))^i.val=0 := by
    change ∑ i:Fin 7, (signal j l b i-signal j k c i)*(phase (j+1))^i.val=0
    simp only [sub_mul,sum_sub_distrib,local_profile,e,sub_self]
  intro i
  exact sub_eq_zero.mp (congrArg (fun x:Seven.base j => (x:ℂ)) (Seven.sparse_independent j w z eqn i))

private theorem signal_diag {j : ℕ} {l : Fin 7×Fin 7} (eq : stop l=l.1) (b : ℂ) (i:Fin 7) :
    signal j l b i=if i=l.1 then b else 0 := by
  have hv := congrArg Fin.val eq
  simp only [stop] at hv
  have hh := l.1.isLt
  have hi := l.2.isLt
  have zer : carry l=0 := by dsimp [carry];omega
  by_cases ai : i=l.1 <;> simp [signal,eq,zer,ai] <;> try ring

private theorem profile_injective {j : ℕ} {l k : Fin 7×Fin 7} {b c : ℂ} (bn : b≠0) (cn : c≠0)
    (eq : ∀ i,signal j l b i=signal j k c i) : l=k ∧ b=c := by
  have nz (q : Fin 7×Fin 7) : (phase j)^carry q≠0 := zpow_ne_zero _ ((Seven.primitive j).ne_zero (by positivity))
  have impossible {l k : Fin 7×Fin 7} {b c : ℂ} (cn : c≠0) (ld : stop l=l.1) (kd : stop k≠k.1)
      (eq : ∀ i,signal j l b i=signal j k c i) : False := by
    have atA := eq k.1
    have atB := eq (stop k)
    rw [signal_diag ld] at atA atB
    by_cases ak : k.1=l.1
    · have diff : stop k≠l.1 := ak ▸ kd
      simp [signal,kd,diff,nz,kd.symm,cn] at atB
    · simp [signal,ak,kd.symm,cn] at atA
  by_cases ld : stop l=l.1 <;> by_cases kd : stop k=k.1
  · have row := eq l.1
    rw [signal_diag ld,signal_diag kd] at row
    by_cases ak : l.1=k.1
    · exact ⟨stop_unique ak (ld.trans (ak.trans kd.symm)),by simpa [ak] using row⟩
    · simp [ak,bn] at row
  · exact (impossible cn ld kd eq).elim
  · exact (impossible bn kd ld (fun i => (eq i).symm)).elim
  · have upper (l : Fin 7×Fin 7) (b : ℂ) (i : Fin 7) (ne : i≠l.1) : ‖signal j l b i‖≤‖b‖ := by
      simp only [signal,if_neg ne,zero_sub,norm_neg]
      split
      · rw [norm_mul,carry_norm,mul_one]
      · simp
    have first (l : Fin 7×Fin 7) (b : ℂ) (ne : stop l≠l.1) : signal j l b l.1=2*b := by simp [signal,ne.symm]
    have ak : l.1=k.1 := by
      by_contra diff
      have u := upper k c l.1 diff
      have v := upper l b k.1 (Ne.symm diff)
      rw [←eq,first _ _ ld,norm_mul] at u
      rw [eq,first _ _ kd,norm_mul] at v
      norm_num at u v
      linarith [norm_pos_iff.mpr bn]
    have same := eq l.1
    rw [first _ _ ld,ak,first _ _ kd] at same
    have bc : b=c := mul_left_cancel₀ (by norm_num : (2:ℂ)≠0) same
    have ends : stop l=stop k := by
      by_contra diff
      have cmp := eq (stop l)
      have bad : stop l≠k.1 := ak ▸ ld
      simp [signal,ld,bad,diff,bn,nz] at cmp
    exact ⟨stop_unique ak ends,bc⟩

theorem localMultiplier_inj {j : ℕ} {l k : Fin 7×Fin 7} {b c : Seven.base j}
    (bn : (b:ℂ)≠0) (cn : (c:ℂ)≠0) (eq : localMultiplier j l*(b:ℂ)=localMultiplier j k*(c:ℂ)) :
    l=k ∧ (b:ℂ)=(c:ℂ) := profile_injective bn cn (profile_equal l k b c eq)

theorem rotated_mem_base {j : ℕ} {b : ℂ} (hb : b∈rotated j) : b∈Seven.base j := by
  let H := Seven.base j
  have z : phase j∈H := IntermediateField.mem_adjoin_simple_self ℚ _
  have power (a : ℤ) : (phase j)^a∈H := ((⟨phase j,z⟩:H)^a).property
  obtain ⟨p,_,rfl⟩ := mem_image.mp hb
  exact H.mul_mem (H.mul_mem (H.natCast_mem _) (H.prod_mem (fun i _ => H.sub_mem (H.natCast_mem _) (power _)))) (H.pow_mem z p.2.val)

theorem rotated_nonzero {j : ℕ} {b : ℂ} (hb : b∈rotated j) : b≠0 := by
  obtain ⟨p,_,rfl⟩ := mem_image.mp hb
  have zn := (Seven.primitive j).ne_zero (by positivity)
  refine mul_ne_zero (mul_ne_zero (by exact_mod_cast Nat.succ_ne_zero p.1.1.val) (prod_ne_zero_iff.mpr ?_)) (pow_ne_zero _ zn)
  intro i _
  apply sub_ne_zero.mpr
  intro possible
  have cmp := congrArg norm possible
  rw [norm_zpow,(Seven.primitive j).norm'_eq_one (by positivity),one_zpow] at cmp
  norm_num at cmp

theorem label_injective (j : ℕ) :
    Function.Injective (fun v : (Fin 7×Fin 7) × (rotated j) => localMultiplier j v.1 * v.2.val) := by
  rintro ⟨l,b⟩ ⟨k,c⟩ e
  have eq := profile_equal l k ⟨b,rotated_mem_base b.2⟩ ⟨c,rotated_mem_base c.2⟩ e
  obtain ⟨lk,bc⟩ := profile_injective (rotated_nonzero b.2) (rotated_nonzero c.2) eq
  exact Prod.ext lk (Subtype.ext bc)

theorem rotated_card (j : ℕ) : (rotated j).card=8*(7^j)^2 := by
  induction j with
  | zero =>
    let f := fun h : Fin 8 => ((h.val+1:ℕ):ℂ)
    have inj : Function.Injective f := fun a b e => Fin.ext (by dsimp [f] at e;exact_mod_cast Nat.add_right_cancel (by exact_mod_cast e : a.val+1=b.val+1))
    have eq : rotated 0=univ.image f := by
      ext z
      constructor
      · intro hz
        obtain ⟨⟨⟨h,w⟩,a⟩,_,rfl⟩ := mem_image.mp hz
        exact mem_image.mpr ⟨h,mem_univ _,by simp [f]⟩
      · intro hz
        obtain ⟨h,_,rfl⟩ := mem_image.mp hz
        exact mem_image.mpr ⟨((h,Fin.elim0),0),mem_univ _,by simp [f]⟩
    rw [eq,card_image_of_injective _ inj];simp
  | succ j ih =>
    let f := fun v : (Fin 7×Fin 7) × (rotated j) => localMultiplier j v.1 * v.2.val
    have eq : rotated (j+1)=univ.image f := by
      rw [rotated_succ]
      ext u
      constructor
      · intro h
        obtain ⟨l,_,v⟩ := mem_biUnion.mp h
        obtain ⟨b,hb,rfl⟩ := mem_image.mp v
        exact mem_image.mpr ⟨(l,⟨b,hb⟩),mem_univ _,rfl⟩
      · intro h
        obtain ⟨⟨l,b⟩,_,rfl⟩ := mem_image.mp h
        exact mem_biUnion.mpr ⟨l,mem_univ _,mem_image_of_mem _ b.2⟩
    rw [eq,card_image_of_injective _ (label_injective j)]
    simp [ih,Fintype.card_prod,pow_succ];ring

end SplitRigidity.UROP.Balanced
