import SplitRigidity.UROPCubicTypeBound
import SplitRigidity.UROPCubicIdeals
import SplitRigidity.UROPCubicRate

/-! The complementary-prime difference-pair estimate and its real-image consequence. -/
open Finset NumberField NumberField.InfinitePlace
open scoped BigOperators Classical Function NNReal
noncomputable section
namespace SplitRigidity.UROP.CubicTransfer

/-- Checkpoint D.1, including all nonunit and mixed local types. -/
theorem difference_pair_bound (K : Type*) [Field K] [NumberField K] [IsTotallyReal K]
    (P : Finset ℕ) (prime : ∀ p∈P,Nat.Prime p) (split : ∀ p∈P,SplitsCompletelyAt K p)
    (res : ∀ p∈P,p%12=1) :
    let Q := ∏ p∈P,p
    ((differencePairs K Q).card:ℝ)≤(4^(P.card+1)*Real.sqrt Q)^(Module.finrank ℚ K) := by
  classical
  let Q := ∏ p∈P,p
  let d := Module.finrank ℚ K
  let T := P×Fin d
  let D := differencePairs K Q
  obtain ⟨J,com,norm,iso,div⟩ := split_ideal_family K P prime split
  let e (i : T) := (iso i).some
  letI (i : T) : Fact i.1.val.Prime := ⟨prime _ i.1.property⟩
  have three (i : T) : (3:ZMod i.1.val)≠0 := by
    intro zero
    have divisible := (ZMod.natCast_eq_zero_iff 3 i.1.val).mp zero
    have small := Nat.le_of_dvd (by decide : 0<3) divisible
    have r := res i.1.val i.1.property
    have p := (prime i.1.val i.1.property).two_le
    omega
  have count (i : T) := local_counts (J i) (e i) (three i)
  letI (i : T) : Fintype (LocalType (J i)) := @Fintype.ofFinite _ (count i).1
  let tags := (i : T)→LocalType (J i)
  have qp : 0<Q := prod_pos fun p hp => (prime _ hp).pos
  have chooseTag (x : (𝓞 K)×(𝓞 K)) (hx : x∈D) (i : T) : ∃ t,compatible (J i) t x := by
    apply local_choice _ (e i)
    apply Ideal.mem_of_dvd _ (mem_filter.mp hx).2.2
    rw [pow_two,pow_two]
    exact Ideal.mul_mem_mul (div i) (div i)
  let lab (x : (𝓞 K)×(𝓞 K)) : tags := if hx : x∈D then fun i => (chooseTag x hx i).choose else fun _ => none
  have applies (x) (hx : x∈D) (i : T) : compatible (J i) (lab x i) x := by
    simp only [lab,dif_pos hx]
    exact (chooseTag x hx i).choose_spec
  have norms : (∏ i : T, (J i).absNorm)=Q^d := by
    change (∏ i : P×Fin d,(J i).absNorm)=Q^d
    rw [Fintype.prod_prod_type]
    simp only [norm,prod_const,card_univ,Fintype.card_fin]
    rw [←prod_pow]
    exact prod_coe_sort P (fun p => p^d)
  have each (t : tags) : ((D.filter (fun x => lab x=t)).card:ℝ)≤(4*Real.sqrt Q)^d := by
    let S := D.filter (fun x => lab x=t)
    obtain ⟨nj,ni,nh,eq,ineq,all⟩ := combine_types J com
      (fun i => (norm i).symm ▸ (prime _ i.1.property).pos) t
    rw [norms] at eq ineq
    have localCond (x) (hx : x∈S) (i : T) : compatible (J i) (t i) x := by
      rw [←(mem_filter.mp hx).2];exact applies x (mem_filter.mp hx).1 i
    have ok (x) (hx : x∈S) (y) (hy : y∈S) := all x y (fun i =>
      local_constraints (J i) (e i) (three i) _ x y (localCond x hx i) (localCond y hy i))
    refine one_type_bound S Q qp ?_ ?_ _ _ _ nj ni nh eq ineq ?_ ?_ ?_
    · intro x hx w
      obtain ⟨a,b⟩ := mem_product.mp (mem_filter.mp (mem_filter.mp hx).1).1
      exact ⟨mem_inputBox.mp a w,mem_inputBox.mp b w⟩
    · intro x hx;exact (mem_filter.mp (mem_filter.mp hx).1).2.1
    · exact fun x hx => (ok x hx x hx).1
    · exact fun x hx y hy => (ok x hx y hy).2.1
    · exact fun x hx y hy => (ok x hx y hy).2.2
  have ntags : Fintype.card tags≤4^(P.card*d) := by
    rw [Fintype.card_pi,show P.card*d=Fintype.card T by simp [T]]
    calc
      _ ≤ ∏ _i : T,(4:ℕ) := prod_le_prod' (fun i _ => by simpa only [Nat.card_eq_fintype_card] using (count i).2)
      _ = _ := by simp
  have added := sum_le_sum (s:=univ) (fun t _ => each t)
  have tot : D.card=∑ t:tags,(D.filter (fun x=>lab x=t)).card := card_eq_sum_card_fiberwise (fun _ _ => mem_univ _)
  rw [←Nat.cast_sum,←tot,sum_const,card_univ,nsmul_eq_mul] at added
  apply added.trans
  have nt : (Fintype.card tags:ℝ)≤(4:ℝ)^(P.card*d) := by exact_mod_cast ntags
  calc
    _ ≤ (4:ℝ)^(P.card*d)*(4*Real.sqrt Q)^d := mul_le_mul_of_nonneg_right nt (by positivity)
    _ = _ := by rw [pow_mul,←mul_pow,pow_succ];congr 1;ring

/-- The report's real-image bound for every qualifying field in the 1 mod 12
regime. The rate depends only on the fixed primes and root-discriminant bound. -/
theorem transfer_one (K : Type*) [Field K] [NumberField K] [IsTotallyReal K] (ι : K→+*ℝ)
    (P : Finset ℕ) (prime : ∀ p∈P,Nat.Prime p) (split : ∀ p∈P,SplitsCompletelyAt K p)
    (res : ∀ p∈P,p%12=1) (D : ℝ) (hD : 1≤D)
    (discriminant : |(discr K:ℝ)|≤D^(Module.finrank ℚ K))
    (success : D*(∏ p∈P,((p:ℝ)+1)/(2*p))*(164+64/(↑(∏ p∈P,p):ℝ))<1) :
    let d := Module.finrank ℚ K
    let Q := ∏ p∈P,p
    let A := (inputBox K ((Q:ℝ)/8)).image (fun z : 𝓞 K => ι (z:K)/(Q:ℝ))
    0<delta Q P.card D ∧
      (A.card:ℝ)^2/(1+Real.exp (-delta Q P.card D*d))≤(image₂ RichCubic.cubic A A).card := by
  dsimp only
  let d := Module.finrank ℚ K
  let Q := ∏ p∈P,p
  let B := inputBox K ((Q:ℝ)/8)
  let A := B.image (fun z : 𝓞 K => ι (z:K)/(Q:ℝ))
  have pos : 0<Q := prod_pos fun p hp => (prime p hp).pos
  have qr : 0<(Q:ℝ) := by exact_mod_cast pos
  have dp : 0<D := zero_lt_one.trans_le hD
  let X : ℝ≥0 := ⟨(Q:ℝ)/8,by positivity⟩
  have bsize := inputBox_lower K X
  have cap : Real.sqrt |(discr K:ℝ)|≤(Real.sqrt D)^d := by
    apply (Real.sqrt_le_left (by positivity)).mpr
    rw [←pow_mul, Nat.mul_comm, pow_mul, Real.sq_sqrt dp.le];exact discriminant
  obtain ⟨sz,_⟩ := scale_image (ι.comp (algebraMap (𝓞 K) K)) (ι.injective.comp Subtype.val_injective) Q pos B
  have Asz : A.card=B.card := sz
  have pop : ((Q:ℝ)/(8*Real.sqrt D))^d≤(A.card:ℝ) := by
    rw [Asz,←div_div,div_pow]
    apply (div_le_iff₀ (pow_pos (Real.sqrt_pos.mpr dp) _)).mpr
    exact bsize.trans (mul_le_mul_of_nonneg_left cap (Nat.cast_nonneg _))
  have N : 0<A.card := by
    rw [Asz,card_pos]
    exact ⟨0,mem_inputBox.mpr (by intro w;simp;positivity)⟩
  have bound := complementary_from_counts N d ((Q:ℝ)/(8*Real.sqrt D)) (4^(P.card+1)*Real.sqrt Q)
    (by positivity) (by positivity) pop (difference_pair_bound K P prime split res) (complementary_energy K ι Q pos)
  rw [rate_identity Q P.card D pos dp,←Real.exp_nat_mul,mul_comm (d:ℝ)] at bound
  exact ⟨rate_positive P prime res D hD success,bound⟩

end SplitRigidity.UROP.CubicTransfer
