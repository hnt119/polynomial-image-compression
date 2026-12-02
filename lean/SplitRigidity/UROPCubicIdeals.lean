import SplitRigidity.UROPCubicLocal
import SplitRigidity.PrimeCRT

/-! Assignment of prime-square types and combination of their ideal conditions. -/
open Finset NumberField
open scoped BigOperators Classical Function
noncomputable section
namespace SplitRigidity.UROP.CubicTransfer

private theorem mem_prod_powers {A T : Type*} [CommRing A] [Fintype T]
    (J : T→Ideal A) (disjoint : Pairwise (IsCoprime on J)) (v : T→ℕ) {z : A}
    (h : ∀ i,z∈(J i)^(v i)) : z∈∏ i,(J i)^(v i) := by
  classical
  have com : Pairwise (fun i j => IsCoprime (J i^v i) (J j^v j)) :=
    fun _ _ ne => ((disjoint ne).pow_left).pow_right
  have eq (s : Finset T) : s.inf (fun i => J i^v i)=∏ i∈s,(J i)^(v i) := by
    induction s using Finset.induction_on with
    | empty => simp [Ideal.one_eq_top]
    | @insert i s ne ih =>
      rw [inf_insert,prod_insert ne,ih]
      apply Ideal.inf_eq_mul_of_isCoprime
      exact IsCoprime.prod_right_iff.mpr fun j hj => com (fun e => ne (e ▸ hj))
  rw [←eq,inf_univ_eq_iInf]
  exact Ideal.mem_iInf.mpr h

/-- A completely split family provides distinct maximal ideals of the prescribed
norms, with an intrinsic residue-field presentation at every place above p. -/
theorem split_ideal_family (K : Type*) [Field K] [NumberField K] (P : Finset ℕ)
    (prime : ∀ p∈P,Nat.Prime p) (split : ∀ p∈P,SplitsCompletelyAt K p) :
    ∃ J : (P×Fin (Module.finrank ℚ K))→Ideal (𝓞 K),
      Pairwise (IsCoprime on J) ∧ (∀ i,(J i).absNorm=i.1.val) ∧
      (∀ i, Nonempty ((𝓞 K ⧸ J i) ≃+* ZMod i.1.val)) ∧
      (∀ i, ((∏ p∈P,p:ℕ):𝓞 K)∈J i) := by
  classical
  choose ideals injective maximal norms product using fun p : P => split p p.property
  let J := fun i : P×Fin (Module.finrank ℚ K) => ideals i.1 i.2
  have size (i) : (J i).absNorm=i.1.val := norms _ _
  refine ⟨J,?_,size,?_,?_⟩
  · intro i j ne
    haveI : (J i).IsMaximal := maximal _ _
    haveI : (J j).IsMaximal := maximal _ _
    apply Ideal.isCoprime_of_isMaximal
    intro same
    apply ne
    have hp : i.1=j.1 := Subtype.ext ((size i).symm.trans ((congrArg Ideal.absNorm same).trans (size j)))
    rcases i with ⟨p,i⟩;rcases j with ⟨q,j⟩;change p=q at hp;subst q
    exact Prod.ext rfl (injective p same)
  · intro i
    have n : Nat.card (𝓞 K ⧸ J i)=i.1.val := (size i)
    letI := Nat.finite_of_card_ne_zero (n.trans_ne (prime _ i.1.property).ne_zero)
    letI := Fintype.ofFinite (𝓞 K ⧸ J i)
    exact ⟨(ZMod.ringEquivOfPrime _ (prime _ i.1.property) (by simpa only [←Nat.card_eq_fintype_card] using n)).symm⟩
  · intro i
    have pin : (i.1.val:𝓞 K)∈J i := by
      have sub : (∏ j, ideals i.1 j) ≤ ideals i.1 i.2 :=
        Ideal.prod_le_inf.trans (Finset.inf_le (mem_univ i.2))
      apply sub
      rw [←product]
      exact Ideal.subset_span (Set.mem_singleton _)
    obtain ⟨e,he⟩ := dvd_prod_of_mem id i.1.property
    rw [show (∏ p∈P,p)=i.1.val*e from he,Nat.cast_mul]
    exact (J i).mul_mem_right _ pin

/-- Combining all local types gives three global ideals with the exact norm
relation and the lower bound for the positive quadratic form. -/
theorem combine_types {K T : Type*} [Field K] [NumberField K] [Fintype T]
    (J : T→Ideal (𝓞 K)) (com : Pairwise (IsCoprime on J)) (nn : ∀ i,0<(J i).absNorm)
    (t : ∀ i,LocalType (J i)) :
    let U := ∏ i,(J i)^(jExp (J i) (t i))
    let V := ∏ i,(J i)^(bExp (J i) (t i))
    let H := ∏ i,(J i)^(hExp (J i) (t i))
    let N := ∏ i,(J i).absNorm
    0<U.absNorm ∧ 0<V.absNorm ∧ 0<H.absNorm ∧
    U.absNorm*V.absNorm=N^2 ∧ N^2≤U.absNorm*H.absNorm ∧
    ∀ x y : (𝓞 K)×(𝓞 K),
      (∀ i, x.1-x.2∈(J i)^(jExp (J i) (t i)) ∧
        (x.1-x.2=y.1-y.2 → (x.1+x.2)-(y.1+y.2)∈(J i)^(bExp (J i) (t i))) ∧
        (x.1-y.1)^2+(x.1-y.1)*(x.2-y.2)+(x.2-y.2)^2∈(J i)^(hExp (J i) (t i))) →
        x.1-x.2∈U ∧ (x.1-x.2=y.1-y.2 → (x.1+x.2)-(y.1+y.2)∈V) ∧
        (x.1-y.1)^2+(x.1-y.1)*(x.2-y.2)+(x.2-y.2)^2∈H := by
  dsimp only
  have exp (i : T) : jExp (J i) (t i)+bExp (J i) (t i)=2 ∧ 2≤jExp (J i) (t i)+hExp (J i) (t i) := by
    cases h : t i with
    | none => norm_num [jExp,bExp,hExp]
    | some w => by_cases e : w.val=1 <;> simp [jExp,bExp,hExp,e]
  simp only [map_prod,map_pow,←prod_mul_distrib,←prod_pow,←pow_add]
  refine ⟨prod_pos (fun i _ => pow_pos (nn _) _),prod_pos (fun i _ => pow_pos (nn _) _),
    prod_pos (fun i _ => pow_pos (nn _) _),?_,?_,?_⟩
  · apply prod_congr rfl;intro i _;rw [(exp i).1]
  · apply prod_le_prod' ;intro i _;exact Nat.pow_le_pow_right (nn i) (exp i).2
  · intro x y conditions
    exact ⟨mem_prod_powers J com _ (fun i => (conditions i).1),
      fun eq => mem_prod_powers J com _ (fun i => (conditions i).2.1 eq),
      mem_prod_powers J com _ (fun i => (conditions i).2.2)⟩

end SplitRigidity.UROP.CubicTransfer
