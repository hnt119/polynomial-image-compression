import SplitRigidity.RegularEdges
import SplitRigidity.RigidityLower

open Finset IsLocalRing
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity

private theorem many_units {S : Type*} [CommRing S] [Fintype S] [IsLocalRing S]
    [Fintype (ResidueField S)] (large : 6≤Fintype.card (ResidueField S)) :
    5*Fintype.card S≤6*unitCount S := by
  let K := ResidueField S
  let m : ℝ := (Spectrum.resFiber (0:K)).card
  let q : ℝ := Fintype.card K
  have nr : (Fintype.card S:ℝ)=m*q := by
    simpa [m,q,K] using Spectrum.sum_residue_pullback (S:=S) (fun _ => (1:ℝ))
  have u := Spectrum.sum_residue_pullback (S:=S) (fun z => if z≠0 then (1:ℝ) else 0)
  have nz : univ.filter (fun x : ResidueField S => x≠0)=univ.erase 0 := by ext x;simp
  have inside : univ.filter (fun x:S => residue S x≠0)=univ.filter IsUnit := by
    ext x;simp
  simp only [sum_boole,nz,inside,card_erase_of_mem (mem_univ _),card_univ,Nat.cast_sub Fintype.card_pos,Nat.cast_one] at u
  have ur : (unitCount S:ℝ) = m*(q-1) := u
  have qq : 6≤q := by dsimp [q,K];exact_mod_cast large
  have bound : 5*(Fintype.card S:ℝ)≤6*unitCount S := by
    rw [nr,ur];nlinarith only [mul_nonneg (show 0≤m by positivity) (sub_nonneg.mpr qq)]
  exact_mod_cast bound

variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]

/-- Uniformity in both ideal marginals and in the output follows by
counting edges in the actual reduced quotient. Only the output inequality
is needed after extending a nonnegative function to the ambient ring. -/
theorem factor_regular_edges (f : Factor O) [Fintype (DVRQuot O f.depth)]
    (s : ℕ) (hs : 2*s≤f.depth) :
    let I := dvrIdeal O f.depth s
    ∃ (G : I→Finset I) (d : ℕ), (∀ x,(G x).card=d) ∧
      (∀ y, (univ.filter fun x => y∈G x).card=d) ∧ 5*Fintype.card I≤6*d ∧
      ∀ H : DVRQuot O f.depth → ℝ, (∀ t,0≤H t) →
        (Fintype.card I:ℝ)*(∑ x,∑ y∈G x,H (quadratic f.a f.b f.c x y)) ≤
          d*(Fintype.card (DVRQuot O f.depth):ℝ)*∑ t,H t := by
  cases f with
  | mk k pos odd large a b c ha hc split =>
    dsimp only at hs ⊢
    obtain ⟨n,eqn⟩ : ∃ n,k=s+(s+n) := ⟨k-2*s,by omega⟩
    subst k
    let f : Factor O := ⟨s+(s+n),pos,odd,large,a,b,c,ha,hc,split⟩
    let S := DVRQuot O n
    let I := dvrIdeal O (s+(s+n)) s
    have qpos : 0<residueOrder O := by omega
    letI : Finite S := finite_dvrQuot qpos n
    letI : Fintype S := Fintype.ofFinite S
    obtain ⟨π,hπ⟩ := IsDiscreteValuationRing.exists_irreducible O
    let r : I→S := rowReduction π hπ s n
    let e : S→DVRQuot O (s+(s+n)) := outputEmbedding π hπ s n
    let m := residueOrder O^s
    obtain ⟨a',u,v,diff,repr⟩ := Row.factor_split_at_reduction f n (show n≤s+(s+n) by omega)
    have units : 5*Fintype.card S≤6*unitCount S := by
      by_cases hn : 0<n
      · let g := f.reduce n hn (show n≤s+(s+n) by omega)
        letI : Nontrivial S := (Ideal.Quotient.factor_surjective (Ideal.pow_le_self (I:=maximalIdeal O) hn.ne')).nontrivial
        letI : IsLocalRing S := IsLocalRing.of_surjective' _ (Ideal.Quotient.mk_surjective (I:=(maximalIdeal O)^n))
        letI : Finite (ResidueField S) := Finite.of_surjective (residue S) Ideal.Quotient.mk_surjective
        letI : Fintype (ResidueField S) := Fintype.ofFinite _
        have facts := @factor_residue_facts O _ _ _ g (inferInstance : IsLocalRing S)
          (inferInstance : Fintype (ResidueField S))
        exact many_units (S:=S) (le_trans (by decide : 6≤19) facts.2.2)
      · have one : Fintype.card S=1 := by
          rw [←Nat.card_eq_fintype_card];change Nat.card (DVRQuot O n)=1
          rw [dvrQuot_card,show n=0 by omega,pow_zero]
        letI : Unique S := (Fintype.card_eq_one_iff_nonempty_unique.mp one).some
        have all (x : S) : IsUnit x := Subsingleton.elim (1:S) x ▸ isUnit_one
        have uc : unitCount S=1 := by
          unfold unitCount
          rw [show (univ.filter fun x:S => IsUnit x)=univ from filter_true_of_mem (fun x _ => all x),card_univ,one]
        rw [uc,one];decide
    obtain ⟨rows,cols⟩ := unitEdges_regular r u m (rowReduction_fibers π hπ s n)
    have icard : Fintype.card I=m*Fintype.card S := by
      simp only [←Nat.card_eq_fintype_card,I,S,dvrIdeal_card,dvrQuot_card,m,pow_add]
    refine ⟨unitEdges r u,m*unitCount S,rows,?_,?_,?_⟩
    · intro y
      convert cols y using 1; congr 1; ext x; simp
    · change 5*Fintype.card I≤_
      rw [icard]
      calc
        5*(m*Fintype.card S)=m*(5*Fintype.card S) := by ring
        _ ≤ m*(6*unitCount S) := Nat.mul_le_mul_left m units
        _ = _ := by ring
    · intro H hH
      have out (x y : I) : quadratic a b c x y =
          e ((a':S)*(r x-u*r y)*(r x-v*r y)) := by
        rw [show quadratic a b c x y = _ from reduced_form π hπ s n a b c x y]
        exact congrArg e (repr (r x) (r y))
      have sub : (∑ t:S,H (e t))≤∑ t,H t := by
        rw [←sum_image (f:=H) (s:=univ) (g:=e) (outputEmbedding_injective π hπ s n).injOn]
        exact sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun i _ _ => hH i)
      have cap : (Fintype.card I:ℝ)*(m:ℝ)^2*(unitCount S:ℝ) =
          (m*unitCount S:ℕ)*(Fintype.card (DVRQuot O (s+(s+n))):ℝ) := by
        simp only [icard,←Nat.card_eq_fintype_card,S,m,dvrQuot_card,pow_add,Nat.cast_mul,Nat.cast_pow]
        ring
      simp_rw [out]
      rw [unitEdges_outputs r m (rowReduction_fibers π hπ s n) a' u v diff (fun t => H (e t))]
      rw [←mul_assoc,←mul_assoc,cap]
      exact mul_le_mul_of_nonneg_left sub (by positivity)

end SplitRigidity
