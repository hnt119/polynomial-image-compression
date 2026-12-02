import SplitRigidity.UROPBalancedSeven
open Finset Complex
open scoped BigOperators Classical ComplexConjugate
noncomputable section
namespace SplitRigidity.UROP.Balanced

def localMultiplier (j : ℕ) (l : Fin 7 × Fin 7) :=
  (phase (j+1))^l.1.val * (2-(phase (j+1))^((l.2.val:ℤ)-3))

private def amp (j : ℕ) (h : Fin 8) (w : Fin j→Fin 7) (a : ℕ) : ℂ :=
  ((h.val+1:ℕ):ℂ) * (∏ i : Fin j, (2-(phase j)^(((w i).val-3:ℤ)*(7^i.val:ℕ)))) * (phase j)^a

private theorem split_amp (j : ℕ) (h : Fin 8) (w : Fin (j+1)→Fin 7) (a b : ℕ) (ha : a<7) :
    amp (j+1) h w (a+7*b)=localMultiplier j (⟨a,ha⟩,w 0)*amp j h (fun i => w i.succ) b := by
  have digit (i : Fin j) : (phase (j+1))^(((w i.succ).val-3:ℤ)*(7^i.succ.val:ℕ))=
      (phase j)^(((w i.succ).val-3:ℤ)*(7^i.val:ℕ)) := by
    rw [←Seven.phase_step j,←zpow_natCast (phase (j+1)) 7,←zpow_mul]
    congr 1
    simp only [Fin.val_succ,pow_succ,Nat.cast_mul,Nat.cast_ofNat];ring
  simp only [amp,Fin.prod_univ_succ,Fin.val_zero,pow_zero,Nat.cast_one,mul_one,digit,
    localMultiplier,pow_add,pow_mul,Seven.phase_step]
  ring

theorem rotated_succ (j : ℕ) :
    rotated (j+1)=univ.biUnion (fun l => (rotated j).image (localMultiplier j l*·)) := by
  ext z
  constructor
  · rintro hz
    obtain ⟨⟨⟨h,w⟩,a⟩,_,rfl⟩ := mem_image.mp hz
    have lim : a.val/7<7^j := (Nat.div_lt_iff_lt_mul (by decide : 0<7)).mpr (by simpa [pow_succ] using a.isLt)
    let b : Fin (7^j) := ⟨a.val/7,lim⟩
    let l : Fin 7×Fin 7 := (⟨a.val%7,Nat.mod_lt _ (by decide)⟩,w 0)
    refine mem_biUnion.mpr ⟨l,mem_univ _,mem_image.mpr ⟨amp j h (fun i => w i.succ) b.val,?_,?_⟩⟩
    · exact mem_image.mpr ⟨((h,fun i => w i.succ),b),mem_univ _,rfl⟩
    · change localMultiplier j l*_ = amp (j+1) h w a.val
      convert (split_amp j h w (a.val%7) (a.val/7) (Nat.mod_lt _ (by decide))).symm using 1
      exact congrArg (amp (j+1) h w) (Nat.mod_add_div _ _).symm
  · intro hz
    obtain ⟨⟨a,i⟩,_,hblock⟩ := mem_biUnion.mp hz
    obtain ⟨v,hv,rfl⟩ := mem_image.mp hblock
    obtain ⟨⟨⟨h,w⟩,b⟩,_,rfl⟩ := mem_image.mp hv
    let w' : Fin (j+1)→Fin 7 := Fin.cons i w
    have lim : a.val+7*b.val<7^(j+1) := by rw [pow_succ];have := a.isLt;have := b.isLt;omega
    refine mem_image.mpr ⟨((h,w'),⟨a.val+7*b.val,lim⟩),mem_univ _,?_⟩
    simpa [w',amp] using split_amp j h w' a.val b.val a.isLt

end SplitRigidity.UROP.Balanced
