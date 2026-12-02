import SplitRigidity.RadicalLevels

open Finset
open scoped Classical
noncomputable section
namespace SplitRigidity.UROP.Radical

private theorem start_height : height (level 0)=1 := by
  norm_num [height,level,Finset.sup'_insert]

/-- Five signed outputs are always distinct. The only extra label is
the plus label of the pair (-1,-1). -/
private theorem start_branches {c : ℝ} (hc : 1<c) :
    let r := Real.sqrt ((c-1)*(c+1))
    branches (level 0) c=insert (3*(c-1)) {c-1,2*c-r,c+1,2*c+r,3*(c+1)} := by
  have square : level 0 ×ˢ level 0=({(-1,-1),(-1,1),(1,-1),(1,1)} : Finset (ℝ×ℝ)) := by
    ext ⟨a,b⟩
    simp [level,Prod.mk.injEq];tauto
  rw [branches,square]
  dsimp only
  have lo := Real.sqrt_mul_self (sub_nonneg.mpr hc.le)
  have hi := Real.sqrt_mul_self (by linarith : 0≤c+1)
  have left : c+(-1)=c-1 := by ring
  simp only [biUnion_insert,singleton_biUnion,branch,left,lo,hi,mul_comm (c+1) (c-1),ite_true,
    Bool.false_eq_true,ite_false,one_mul,neg_one_mul]
  ext x
  simp only [mem_union,mem_insert,mem_singleton]
  ring_nf
  tauto

/-- The first four gaps are positive for every legal parameter. -/
private theorem start_order {c : ℝ} (hc : 1<c) :
    let r := Real.sqrt ((c-1)*(c+1))
    c-1<2*c-r ∧ 2*c-r<c+1 ∧ c+1<2*c+r ∧ 2*c+r<3*(c+1) := by
  let r := Real.sqrt ((c-1)*(c+1))
  have rr : r^2=(c-1)*(c+1) := Real.sq_sqrt (mul_nonneg (sub_nonneg.mpr hc.le) (by linarith))
  have rp : 0≤r := Real.sqrt_nonneg _
  have lo : c-1<r := by
    by_contra! h
    nlinarith only [rr,hc,mul_self_le_mul_self rp h]
  have hi : r<c+1 := by
    by_contra! h
    nlinarith only [rr,hc,mul_self_le_mul_self (by linarith : 0≤c+1) h]
  dsimp only
  change c-1<2*c-r ∧ 2*c-r<c+1 ∧ c+1<2*c+r ∧ 2*c+r<3*(c+1)
  exact ⟨by linarith,by linarith,by linarith,by linarith⟩

private theorem five_card {a b c d e : ℝ} (ab : a<b) (bc : b<c) (cd : c<d) (de : d<e) :
    ({a,b,c,d,e} : Finset ℝ).card=5 := by
  simp [card_insert_of_notMem,ne_of_lt,ab,bc,cd,de,ab.trans bc,ab.trans (bc.trans cd),
    ab.trans (bc.trans (cd.trans de)),bc.trans cd,bc.trans (cd.trans de),cd.trans de]

/-- The actual least minimizing candidate at the first step and its complete
normalized input and output sets. -/
theorem first_level :
    parameter (level 0)=5/3 ∧ level 1={-2,-1,1,2} ∧
      image₂ eisenstein (level 1) (level 1)={1,3,4,7,12} := by
  let A := level 0
  have count (c : ℝ) (hc : 1<c) : 5≤(branches A c).card := by
    obtain ⟨ab,bc,cd,de⟩ := start_order hc
    rw [start_branches hc,←five_card ab bc cd de]
    exact card_le_card (subset_insert ..)
  have exactFive : (branches A (5/3)).card=5 := by
    rw [start_branches (by norm_num : (1:ℝ)<5/3)]
    norm_num [Real.sqrt_div,card_insert_of_notMem]
  have early (c : ℝ) (hc : 1<c) (early : c<5/3) : (branches A c).card=6 := by
    let r := Real.sqrt ((c-1)*(c+1))
    have rr : r^2=(c-1)*(c+1) := Real.sq_sqrt (mul_nonneg (sub_nonneg.mpr hc.le) (by linarith))
    have pos : 0≤r := Real.sqrt_nonneg _
    obtain ⟨ab,bc,cd,de⟩ := start_order hc
    change c-1<2*c-r at ab
    change 2*c-r<c+1 at bc
    change c+1<2*c+r at cd
    change 2*c+r<3*(c+1) at de
    have extra : 3*(c-1)<2*c-r := by
      suffices r<3-c by linarith
      by_contra! h
      nlinarith only [rr,early,mul_self_le_mul_self (by linarith : 0≤3-c) h]
    have nm : 3*(c-1)∉({c-1,2*c-r,c+1,2*c+r,3*(c+1)} : Finset ℝ) := by
      simp only [mem_insert,mem_singleton,not_or]
      exact ⟨by linarith,extra.ne,(extra.trans bc).ne,(extra.trans (bc.trans cd)).ne,(extra.trans (bc.trans (cd.trans de))).ne⟩
    rw [start_branches hc,card_insert_of_notMem nm,five_card ab bc cd de]
  have cand : 5/3∈candidates A (height A) := by
    by_contra h
    have n := unlisted_full A (height A) (5/3) (fun _ hu => le_height hu) (by rw [start_height];norm_num) h
    rw [exactFive,labels_card,level_card] at n
    norm_num at n
  have sel := (least_best_parameter A (height A) (fun _ hu => le_height hu)).choose_spec
  change parameter A∈_ ∧ height A<parameter A ∧ _ at sel
  have legal : (1:ℝ)<parameter A := start_height ▸ sel.2.1
  have minimal := sel.2.2.1 (5/3) (by rw [start_height];norm_num)
  have ceq := le_antisymm (minimal.trans exactFive.le) (count _ legal)
  change (branches A (parameter A)).card=5 at ceq
  have upper : parameter A ≤ 5/3 := sel.2.2.2 (5/3) cand (exactFive.trans ceq.symm)
  have pc : parameter A=5/3 := le_antisymm upper (by
    by_contra! h
    have := early _ legal h
    omega)
  have inp : level 1={-2,-1,1,2} := by
    change inputs A (height A) (parameter A)=_
    rw [pc,start_height]
    ext x
    have n : positiveRoot 1 (5/3) (-1)=1 := by norm_num [positiveRoot]
    have p : positiveRoot 1 (5/3) 1=2 := by unfold positiveRoot;rw [show ((5/3:ℝ)+1)/(5/3-1)=4 by norm_num];norm_num
    simp [A,level,inputs,n,p]
    tauto
  refine ⟨pc,inp,?_⟩
  rw [inp]
  ext x
  norm_num [image₂_insert_left,image₂_singleton_left,image_insert,eisenstein]
  tauto

end SplitRigidity.UROP.Radical
