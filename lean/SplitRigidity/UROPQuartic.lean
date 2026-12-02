import SplitRigidity.UROP
import SplitRigidity.SmoothBlocks
import SplitRigidity.CentralBlock
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-! UROP §4.3 and its mathematical appendix: the fixed quartic at the cubic
ramified prime above 7 and the full-interval packing comparison. -/
open Finset IsLocalRing
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity.UROP.Quartic

def form {O : Type*} [CommRing O] (x y : O) := (x+2*y)^4+3*x-y

/-- Doubling the translated image puts all coefficients in the original ring. -/
private theorem support_normal_form {O : Type*} [CommRing O]
    (π α u l τ : O) (two : IsUnit (2:O)) (hu : IsUnit u)
    (seven : (7:O)=π^3*u) (critical : 8*(3*α)^3-1=π^3*l)
    (changeVar : 8*(3*α)=2*(12*(3*α)^2)*τ) :
    let B := Set.range (fun s : O => α+π*s)
    (fun t : O => 2*(t-form α α)) '' Set.image2 form B B =
      Set.range (fun p : O×O => π^2*(12*(3*α)^2)*p.1^2+π^4*p.2) := by
  let A := 12*(3*α)^2
  let shift (w : O) := w+π*τ*w^2
  let tail (w : O) := l*w+2*w^4-A*τ^2*w^4
  have expand (s t w : O) (eq : s+2*t=w) :
      2*(form (α+π*s) (α+π*t)-form α α) =
      π^2*A*(shift w)^2+π^4*(tail w+u*s) := by
    have first : α+π*s+2*(α+π*t)=3*α+π*w := by rw [←eq];ring
    unfold form
    rw [first]
    dsimp [A,shift,tail]
    linear_combination (norm := ring_nf) π*s*seven + π*w*critical + π^3*w^3*changeVar +
      (-π)*eq
  obtain ⟨half,halfEq⟩ := isUnit_iff_exists_inv.mp two
  obtain ⟨iu,invEq⟩ := isUnit_iff_exists_inv.mp hu
  ext z
  constructor
  · rintro ⟨_,⟨_,⟨s,rfl⟩,_,⟨t,rfl⟩,rfl⟩,rfl⟩
    exact ⟨(shift (s+2*t),tail (s+2*t)+u*s),(expand s t _ rfl).symm⟩
  · rintro ⟨⟨z,b⟩,rfl⟩
    let w := z-π*τ*z^2
    let E := -2*τ^2*z^3+π*τ^3*z^4
    have close : shift w=z+π^2*E := by dsimp [shift,w,E];ring
    let correction := A*(2*z*E+π^2*E^2)
    let s := iu*(b-tail w-correction)
    let t := half*(w-s)
    have eq : s+2*t=w := by dsimp [t];linear_combination (w-s)*halfEq
    refine ⟨_,⟨_,⟨s,rfl⟩,_,⟨t,rfl⟩,rfl⟩,?_⟩
    change 2*(form (α+π*s) (α+π*t)-form α α)=π^2*A*z^2+π^4*b
    rw [expand s t w eq,close]
    dsimp only [s,correction]
    linear_combination π^4*(b-tail w-A*(2*z*E+π^2*E^2))*invEq

/-- Count squares at depth two. Zero has seven roots. Each nonzero square
has precisely the two opposite unit roots, even though the ring has zero divisors. -/
private theorem square_count_two {S : Type*} [CommRing S] [Fintype S] [IsLocalRing S]
    [Fintype (ResidueField S)] (card : Fintype.card S=49) (q : Fintype.card (ResidueField S)=7)
    (h2 : (2:ResidueField S)≠0) (nil : ∀ x : S,residue S x=0 → x^2=0) :
    (Set.range (fun x : S => x^2)).ncard=22 := by
  classical
  let ρ := residue S
  let sq := univ.image (fun x : S=>x^2)
  let N (t:S) := (univ.filter (fun x : S=>x^2=t)).card
  have zero : (0:S)∈sq := mem_image.mpr ⟨0,mem_univ _,by simp⟩
  have count0 : N 0=7 := by
    have eqn : univ.filter (fun x : S=>x^2=0)=Spectrum.resFiber (0:ResidueField S) := by
      ext x
      simp only [Spectrum.resFiber,mem_filter,mem_univ,true_and]
      change x^2=0 ↔ ρ x=0
      exact ⟨fun h => by simpa only [map_pow,map_zero,pow_eq_zero_iff (by decide : 2≠0)] using congrArg ρ h, nil x⟩
    have size := Spectrum.sum_residue_pullback (S:=S) (fun _ => (1:ℝ))
    simp only [sum_const,card_univ,nsmul_eq_mul,mul_one,card,q,Nat.cast_ofNat] at size
    change (univ.filter (fun x : S=>x^2=0)).card=7
    rw [eqn]
    exact_mod_cast (show ((Spectrum.resFiber (0:ResidueField S)).card:ℝ)=7 by linarith)
  have pair (t : S) (ht : t∈sq.erase 0) : N t=2 := by
    obtain ⟨nt,att⟩ := mem_erase.mp ht
    obtain ⟨w,_,rfl⟩ := mem_image.mp att
    have nw : ρ w ≠0 := fun zero => nt (nil w zero)
    have twoW : (2:ResidueField S)*ρ w≠0 := mul_ne_zero h2 nw
    have opp : w≠-w := by
      intro eqn;apply twoW
      have h := congrArg ρ eqn
      rw [map_neg] at h;rw [two_mul];exact eq_neg_iff_add_eq_zero.mp h
    have fiber : univ.filter (fun x : S=>x^2=w^2)={w,-w} := by
      ext x
      simp only [mem_filter,mem_univ,true_and,mem_insert,mem_singleton]
      constructor
      · intro eqn
        have prod : (x+w)*(x-w)=0 := by linear_combination eqn
        have eql : (ρ x)^2=(ρ w)^2 := by simpa using congrArg ρ eqn
        rcases sq_eq_sq_iff_eq_or_eq_neg.mp eql with he|he
        · left;apply sub_eq_zero.mp
          exact ((residue_ne_zero_iff_isUnit _).mp (by simpa [map_add,he,←two_mul] using twoW :
            ρ (x+w)≠0)).mul_right_eq_zero.mp prod
        · right;apply eq_neg_of_add_eq_zero_left
          have unit : IsUnit (x-w) := (residue_ne_zero_iff_isUnit _).mp (by
            change ρ (x-w)≠0
            rw [map_sub,he,show -ρ w-ρ w= -(2*ρ w) by ring];exact neg_ne_zero.mpr twoW)
          exact unit.mul_right_eq_zero.mp (by rwa [mul_comm])
      · rintro (rfl|rfl) <;> simp
    simp [N,fiber,opp]
  have sum : 49=∑ t∈sq,N t := by
    rw [←card,←card_univ];exact card_eq_sum_card_image (fun x : S => x^2) univ
  rw [←sum_erase_add _ _ zero,count0] at sum
  have rest : (∑ t∈sq.erase 0,N t)=(sq.erase 0).card*2 := by
    calc
      _ = ∑ _t∈sq.erase 0,2 := sum_congr rfl pair
      _ = _ := by simp
  rw [rest,card_erase_of_mem zero] at sum
  have eqn : Set.range (fun x : S => x^2) = (sq : Set S) := by ext;simp [sq]
  rw [eqn,Set.ncard_coe_finset];omega

variable {O : Type*} [CommRing O] [IsDomain O] [IsDiscreteValuationRing O]
local notation "P" => maximalIdeal O

/-- A fixed set of residue classes lifts with exactly q to the power of the
number of new digits per class. -/
private theorem lift_count (b d : ℕ) (ord : 0<residueOrder O) (T : Set (DVRQuot O b)) :
    (Ideal.Quotient.factorPow P (Nat.le_add_right b d) ⁻¹' T).ncard = T.ncard * residueOrder O^d := by
  classical
  letI : Fintype (DVRQuot O b) := @Fintype.ofFinite _ (finite_dvrQuot ord _)
  letI : Fintype (DVRQuot O (b+d)) := @Fintype.ofFinite _ (finite_dvrQuot ord _)
  let r := Ideal.Quotient.factorPow P (Nat.le_add_right b d)
  have size (t) : (univ.filter (fun x=>r x=t)).card=residueOrder O^d := by
    rw [←Fintype.card_subtype,←Nat.card_eq_fintype_card]
    exact reduction_fibers (O:=O) b d t
  have eqn : (univ.filter (fun x=>r x∈T.toFinset) : Set _) = r ⁻¹' T := by ext;simp
  rw [←eqn,Set.ncard_coe_finset,←sum_card_fiberwise_eq_card_filter,T.ncard_eq_toFinset_card']
  simp [size]

private theorem quotient_squares_two (order : residueOrder O=7) :
    (Set.range (fun x : DVRQuot O 2=>x^2)).ncard=22 := by
  let R := DVRQuot O 2
  let ρ : R →+* ResidueField O := Ideal.Quotient.factor (Ideal.pow_le_self (I:=P) (by decide : 2≠0))
  have sur : Function.Surjective ρ := Ideal.Quotient.factor_surjective _
  letI : Nontrivial R := sur.nontrivial
  letI : IsLocalRing R := IsLocalRing.of_surjective' _ (Ideal.Quotient.mk_surjective (I:=P^2))
  letI : Fintype R := @Fintype.ofFinite _ (finite_dvrQuot (O:=O) (by omega) 2)
  let e : ResidueField R ≃+* ResidueField O :=
    (Ideal.quotEquivOfEq (ker_eq_maximalIdeal ρ sur).symm).trans (ρ.quotientKerEquivOfSurjective sur)
  letI : Finite (ResidueField R) := Finite.of_surjective (residue R) Ideal.Quotient.mk_surjective
  letI : Fintype (ResidueField R) := Fintype.ofFinite _
  have q : Fintype.card (ResidueField R)=7 := by rw [←Nat.card_eq_fintype_card,Nat.card_congr e.toEquiv];exact order
  apply square_count_two (S:=R) (by rw [←Nat.card_eq_fintype_card,dvrQuot_card,order];decide) q
  · apply Ring.two_ne_zero
    intro he
    have h := FiniteField.even_card_of_char_two he;rw [q] at h;omega
  · intro x hx
    obtain ⟨a,rfl⟩ := Ideal.Quotient.mk_surjective x
    have mem : Ideal.Quotient.mk (P^2) a ∈ dvrIdeal O 2 1 := by
      rw [maximalIdeal_quot 2 (by decide)]
      exact Ideal.Quotient.eq_zero_iff_mem.mp hx
    have pa : a∈P := by simpa [dvrIdeal,sup_eq_left.mpr (Ideal.pow_le_self (I:=P) (by decide : 2≠0))] using mem
    rw [←map_pow,Ideal.Quotient.eq_zero_iff_mem]
    exact Ideal.pow_mem_pow pa 2

private theorem quotient_squares_one (order : residueOrder O=7) :
    (Set.range (fun x : DVRQuot O 1=>x^2)).ncard=4 := by
  classical
  letI maximal : (P^1).IsMaximal := by rw [pow_one];infer_instance
  letI field : Field (DVRQuot O 1) := Ideal.Quotient.field _
  letI : Fintype (DVRQuot O 1) := @Fintype.ofFinite _ (finite_dvrQuot (O:=O) (by omega) 1)
  have q : Fintype.card (DVRQuot O 1)=7 := by rw [←Nat.card_eq_fintype_card,dvrQuot_card,order,pow_one]
  have h2 : (2:DVRQuot O 1)≠0 := by
    apply Ring.two_ne_zero;intro he;have hh := FiniteField.even_card_of_char_two he;rw [q] at hh;omega
  have same : Set.range (fun x : DVRQuot O 1=>x^2)=(UROP.squares (DVRQuot O 1):Set _) := by ext;simp [UROP.squares]
  rw [same,Set.ncard_coe_finset,UROP.card_squares _ h2,q]

/-- All elements of the input residue class in the projection of O. -/
def inputClass (O : Type*) [CommRing O] [IsDomain O] [IsDiscreteValuationRing O] (k : ℕ) (α : O) :
    Set (DVRQuot O k) := Ideal.Quotient.mk _ '' {z : O | z-α∈maximalIdeal O}

private theorem scaled_support_card (π : O) (hπ : Irreducible π) (α u l τ : O)
    (two : IsUnit (2:O)) (hu : IsUnit u) (seven : (7:O)=π^3*u)
    (critical : 8*(3*α)^3-1=π^3*l) (changeVar : 8*(3*α)=2*(12*(3*α)^2)*τ) (n : ℕ) :
    let B := inputClass O (2+n) α
    (Set.image2 form B B).ncard = (Set.range (fun p : O×O =>
      Ideal.Quotient.mk (P^n) ((12*(3*α)^2)*p.1^2+π^2*p.2))).ncard := by
  let M := Ideal.Quotient.mk (P^(2+n))
  let m := Ideal.Quotient.mk (P^n)
  let A := 12*(3*α)^2
  let B := Set.range (fun s : O=>α+π*s)
  let Q := Set.image2 form B B
  have ib : inputClass O (2+n) α=M '' B := by
    unfold inputClass
    apply congrArg (Set.image M)
    ext x
    change x-α∈P ↔ ∃ t,α+π*t=x
    rw [hπ.maximalIdeal_eq,Ideal.mem_span_singleton]
    constructor <;> rintro ⟨t,ht⟩ <;> exact ⟨t,by linear_combination -ht⟩
  have map : M '' Q=Set.image2 form (M '' B) (M '' B) :=
    Set.image_image2_distrib (fun a b=>by simp only [form,map_add,map_mul,map_pow,map_sub,map_ofNat])
  let shift (z : DVRQuot O (2+n)) := 2*(z-M (form α α))
  have inj : Function.Injective shift := by
    intro x y eq
    have eq' : x-M (form α α)=y-M (form α α) := (show IsUnit (2:DVRQuot O (2+n)) by simpa [M] using two.map M).mul_left_cancel eq
    exact sub_left_inj.mp eq'
  have strip : shift '' (M '' Q) = M '' ((fun t : O => 2*(t-form α α)) '' Q) := by
    simp only [Set.image_image]
    congr 1
  have normal := support_normal_form π α u l τ two hu seven critical changeVar
  change (fun t : O => 2*(t-form α α)) '' Q=Set.range (fun p : O×O => π^2*A*p.1^2+π^4*p.2) at normal
  have scaled : M '' Set.range (fun p : O×O=>π^2*A*p.1^2+π^4*p.2) =
      scaleDVR π hπ 2 n '' Set.range (fun p : O×O=>m (A*p.1^2+π^2*p.2)) := by
    rw [←Set.range_comp',←Set.range_comp']
    congr 1;funext p
    rw [show scaleDVR π hπ 2 n (m (A*p.1^2+π^2*p.2))=M (π^2*(A*p.1^2+π^2*p.2)) from rfl]
    congr 1;ring
  dsimp only
  rw [ib,←map,←Set.ncard_image_of_injective (M '' Q) inj,strip,normal,scaled,
    Set.ncard_image_of_injective _ (scaleDVR_injective π hπ 2 n)]

private theorem scaled_squares (π A : O) (hπ : Irreducible π) (n : ℕ) :
    let r := Ideal.Quotient.factorPow P (Nat.le_add_right 2 n)
    let t := Ideal.Quotient.mk (P^2)
    let m := Ideal.Quotient.mk (P^(2+n))
    Set.range (fun p : O×O=>m (A*p.1^2+π^2*p.2)) =
      r ⁻¹' ((fun x=>t A*x) '' Set.range (fun y : DVRQuot O 2=>y^2)) := by
  dsimp only
  let r := Ideal.Quotient.factorPow P (Nat.le_add_right 2 n)
  let t := Ideal.Quotient.mk (P^2)
  let m := Ideal.Quotient.mk (P^(2+n))
  have ker (x y : O) : t x=t y ↔ π^2∣x-y := by
    rw [Ideal.Quotient.eq,hπ.maximalIdeal_eq,Ideal.span_singleton_pow,Ideal.mem_span_singleton]
  ext x
  constructor
  · rintro ⟨⟨a,b⟩,rfl⟩
    refine ⟨(t a)^2,⟨t a,rfl⟩,?_⟩
    change t A*(t a)^2=t (A*a^2+π^2*b)
    rw [←map_pow,←map_mul,ker]
    exact ⟨-b,by ring⟩
  · rintro ⟨_,⟨y,rfl⟩,hy⟩
    obtain ⟨x,rfl⟩ := Ideal.Quotient.mk_surjective x
    obtain ⟨y,rfl⟩ := Ideal.Quotient.mk_surjective y
    change t A*(t y)^2=t x at hy
    rw [←map_pow,←map_mul] at hy
    obtain ⟨b,hb⟩ := (ker _ _).mp hy.symm
    refine ⟨(y,b),?_⟩
    change m (A*y^2+π^2*b)=m x
    congr 1;linear_combination -hb

private theorem first_squares (π A : O) (hπ : Irreducible π) :
    let t := Ideal.Quotient.mk (P^1)
    Set.range (fun p : O×O=>t (A*p.1^2+π^2*p.2)) =
      (fun x=>t A*x) '' Set.range (fun y : DVRQuot O 1=>y^2) := by
  let t := Ideal.Quotient.mk (P^1)
  have zero : t π=0 := by
    rw [Ideal.Quotient.eq_zero_iff_mem,pow_one,hπ.maximalIdeal_eq,Ideal.mem_span_singleton]
  ext x
  constructor
  · rintro ⟨⟨a,b⟩,rfl⟩
    exact ⟨(t a)^2,⟨t a,rfl⟩,by change t A*(t a)^2=t (A*a^2+π^2*b);simp [zero]⟩
  · rintro ⟨_,⟨y,rfl⟩,rfl⟩
    obtain ⟨y,rfl⟩ := Ideal.Quotient.mk_surjective y
    exact ⟨(y,0),by change t (A*y^2+π^2*0)=t A*(t y)^2;simp⟩

private theorem inputClass_count (n : ℕ) (α : O) (ord : 0<residueOrder O) :
    (inputClass O (1+n) α).ncard=residueOrder O^n := by
  let r := Ideal.Quotient.factorPow P (Nat.le_add_right 1 n)
  let t := Ideal.Quotient.mk (P^1)
  let m := Ideal.Quotient.mk (P^(1+n))
  have eqn : inputClass O (1+n) α=r ⁻¹' {t α} := by
    ext x
    constructor
    · rintro ⟨a,ha,rfl⟩
      change t a=t α
      rw [Ideal.Quotient.eq,pow_one]
      exact ha
    · obtain ⟨x,rfl⟩ := Ideal.Quotient.mk_surjective x
      intro hx
      change t x=t α at hx
      refine ⟨x,?_,rfl⟩
      change x-α∈P
      rwa [Ideal.Quotient.eq,pow_one] at hx
  rw [eqn,lift_count _ _ ord,Set.ncard_singleton,one_mul]

/-- Total ramification of 7 gives the quotient's characteristic at every depth 3m. -/
theorem characteristic (ram : Ideal.span ({(7:O)}:Set O)=P^3) (m : ℕ) :
    ringChar (DVRQuot O (3*m))=7^m := by
  let R := DVRQuot O (3*m)
  obtain ⟨π,hπ⟩ := IsDiscreteValuationRing.exists_irreducible O
  have span : Ideal.span ({π^3}:Set O) = Ideal.span ({(7:O)}:Set O) := by
    rw [ram,hπ.maximalIdeal_eq,Ideal.span_singleton_pow]
  obtain ⟨u,seven⟩ := Ideal.span_singleton_eq_span_singleton.mp span
  have killed (j : ℕ) : (((7^j:ℕ):R)=0) ↔ m≤j := by
    have eq : (↑(7^j:ℕ):R)=Ideal.Quotient.mk (P^(3*m)) ((7:O)^j) := by
      simp only [Nat.cast_pow,Nat.cast_ofNat,map_pow,map_ofNat]
    rw [eq,Ideal.Quotient.eq_zero_iff_mem,hπ.maximalIdeal_eq,Ideal.span_singleton_pow,
      Ideal.mem_span_singleton,←seven,mul_pow,←pow_mul,(u.isUnit.pow j).dvd_mul_right,
      pow_dvd_pow_iff hπ.ne_zero hπ.not_isUnit]
    omega
  have dv : ringChar R ∣ 7^m := (ringChar.spec R _).mp ((killed m).mpr le_rfl)
  obtain ⟨j,le,eq⟩ := (Nat.dvd_prime_pow (by decide : Nat.Prime 7)).mp dv
  have rev : m≤j := (killed j).mp ((ringChar.spec R _).mpr (eq ▸ dvd_rfl))
  rwa [Nat.le_antisymm le rev] at eq

/-- The ramified local computation of UROP §4.3, in the actual finite
quotients. The two residue and ramification assumptions describe the source
cubic local field. The permitted input is its whole specified residue class. -/
theorem local_count (e : ResidueField O ≃+* ZMod 7) (ram : Ideal.span ({(7:O)}:Set O)=P^3)
    (α m : ℕ) (a : α=3 ∨ α=5 ∨ α=6) (hm : 1≤m) :
    let R := DVRQuot O (3*m)
    let B := inputClass O (3*m) (α:O)
    Nat.card R=7^(3*m) ∧ B.ncard=7^(3*m-1) ∧
    (Set.image2 form B B).ncard=if m=1 then 4 else 22*7^(3*m-4) := by
  classical
  have ord : residueOrder O=7 := by
    change Nat.card (ResidueField O)=7
    rw [Nat.card_congr e.toEquiv,Nat.card_eq_fintype_card,ZMod.card]
  have pos : 0<residueOrder O := by omega
  obtain ⟨π,hπ⟩ := IsDiscreteValuationRing.exists_irreducible O
  have span : Ideal.span ({π^3}:Set O) = Ideal.span ({(7:O)}:Set O) := by
    rw [ram,hπ.maximalIdeal_eq,Ideal.span_singleton_pow]
  obtain ⟨u,seven'⟩ := Ideal.span_singleton_eq_span_singleton.mp span
  have seven : (7:O)=π^3*u := seven'.symm
  have unitNat (z : ℕ) (hz : (z:ZMod 7)≠0) : IsUnit (z:O) := by
    apply (residue_ne_zero_iff_isUnit _).mp
    intro zero
    apply hz
    have eq := congrArg e zero
    simpa only [map_natCast,map_zero] using eq
  have two : IsUnit (2:O) := unitNat 2 (by decide)
  let A := 12*(3*(α:O))^2
  have unitA : IsUnit A := by
    rcases a with rfl|rfl|rfl
    · convert unitNat 972 (by decide) using 1; norm_num [A]
    · convert unitNat 2700 (by decide) using 1; norm_num [A]
    · convert unitNat 3888 (by decide) using 1; norm_num [A]
  have inject (k : ℕ) : Function.Injective (fun x : DVRQuot O k => Ideal.Quotient.mk (P^k) A*x) :=
    fun _ _ he => ((Ideal.Quotient.mk (P^k)).isUnit_map unitA).mul_left_cancel he
  obtain ⟨l,crit⟩ : ∃ l:O,8*(3*(α:O))^3-1=π^3*l := by
    rcases a with rfl|rfl|rfl
    · exact ⟨833*u,by norm_num;linear_combination 833*seven⟩
    · exact ⟨3857*u,by norm_num;linear_combination 3857*seven⟩
    · exact ⟨6665*u,by norm_num;linear_combination 6665*seven⟩
  obtain ⟨iv,inverse⟩ := isUnit_iff_exists_inv.mp (two.mul unitA)
  let τ := iv*(8*(3*(α:O)))
  have changeVar : 8*(3*(α:O))=2*A*τ := by dsimp [τ];linear_combination -(8*(3*(α:O)))*inverse
  have support := scaled_support_card π hπ (α:O) (u:O) l τ two u.isUnit seven crit changeVar
  dsimp only
  refine ⟨by rw [dvrQuot_card,ord],?_,?_⟩
  · have k : 3*m=1+(3*m-1) := by omega
    conv_lhs => rw [k]
    rw [inputClass_count _ _ pos,ord]
  · by_cases h : m=1
    · subst m
      rw [if_pos rfl]
      have H := support 1
      dsimp only at H
      rw [first_squares π A hπ,Set.ncard_image_of_injective _
        (inject 1),quotient_squares_one ord] at H
      exact H
    · rw [if_neg h]
      let n := 3*m-4
      have k : 3*m=2+(2+n) := by dsimp [n];omega
      conv_lhs => rw [k]
      have H := support (2+n)
      dsimp only at H
      rw [scaled_squares π A hπ n,lift_count _ _ pos,Set.ncard_image_of_injective _
        (inject 2),quotient_squares_two ord,ord] at H
      exact H

/-- Output density divided by the square of input density. -/
theorem normalized_factor (e : ResidueField O ≃+* ZMod 7) (ram : Ideal.span ({(7:O)}:Set O)=P^3)
    (α m : ℕ) (a : α=3 ∨ α=5 ∨ α=6) (hm : 1≤m) :
    let R := DVRQuot O (3*m)
    let B := inputClass O (3*m) (α:O)
    (Nat.card R:ℝ)*(Set.image2 form B B).ncard / (B.ncard:ℝ)^2 =
      if m=1 then 4/7 else 22/49 := by
  obtain ⟨r,b,out⟩ := local_count e ram α m a hm
  dsimp only at *
  rw [r,b,out]
  by_cases h : m=1
  · subst m;norm_num
  · rw [if_neg h,if_neg h]
    let d := 3*m-4
    change _*(↑(22*7^d:ℕ):ℝ)/_=_
    have k : 3*m=d+4 := by dsimp [d];omega
    have j : 3*m-1=d+3 := by dsimp [d];omega
    rw [j,k]
    push_cast
    rw [pow_add,pow_add]
    field_simp
    ring

/-- Any upper bound on the full continuous diameter also sees the three
diagonal inputs at the centre and endpoints of the interval. -/
theorem diagonal_width (b X W : ℝ)
    (plus : form (b+X) (b+X)-form b b ≤ W)
    (minus : form (b-X) (b-X)-form b b ≤ W) : 81*X^4 ≤ W := by
  unfold form at plus minus
  nlinarith only [plus,minus,sq_nonneg (b*X)]

/-- The stated logarithmic rate of the full-interval certificate is negative.
D≥1 suffices, in particular the source tower's D≥7^(2/3) does. -/
theorem interval_rate_negative (X D W : ℝ) (m : ℕ) (hX : 0<X) (hD : 1≤D) (_hm : 2≤m)
    (width : 81*X^4≤W) :
    Real.log (X^2/(D*((22/49:ℝ)^(1/3:ℝ))*(W+7^m)))<0 := by
  let u : ℝ := (22/49:ℝ)^(1/3:ℝ)
  have up : 0<u := Real.rpow_pos_of_pos (by norm_num) _
  have u3 : u^3=22/49 := by
    dsimp [u]
    rw [←Real.rpow_natCast,←Real.rpow_mul (by norm_num)]
    norm_num
  have ul : 1/2≤u := by
    apply le_of_not_gt
    intro bad
    have p := pow_lt_pow_left₀ bad up.le (by decide : 3≠0)
    norm_num at p
    linarith
  have pow7 : (1:ℝ)≤7^m := one_le_pow₀ (by norm_num)
  have width' : 2*X^2 < W+7^m := by
    nlinarith only [width,pow7,sq_nonneg (9*X^2-1),sq_pos_of_pos hX]
  have denom : X^2<D*u*(W+7^m) := by
    have hdu : 1/2≤D*u := ul.trans (le_mul_of_one_le_left up.le hD)
    nlinarith only [width',mul_le_mul_of_nonneg_right hdu (show 0≤W+7^m by nlinarith [sq_nonneg (X^2)])]
  apply Real.log_neg (div_pos (sq_pos_of_pos hX) (lt_trans (sq_pos_of_pos hX) denom))
  exact (div_lt_one (lt_trans (sq_pos_of_pos hX) denom)).mpr denom

/-- The interval bound itself, for any enclosing output interval, including
the exact range in the report. The arithmetic-geometric mean gives 18√(7^m). -/
theorem full_interval_failure (X D lo hi : ℝ) (m : ℕ)
    (hX : 0<X) (hD : 1≤D) (hm : 2≤m)
    (enc : ∀ x∈Set.Icc (-1-X) (-1+X), ∀ y∈Set.Icc (-1-X) (-1+X),
      form x y∈Set.Icc lo hi) :
    18*Real.sqrt ((7:ℝ)^m) ≤ (hi-lo+7^m)/X^2 ∧
      Real.log (X^2/(D*((22/49:ℝ)^(1/3:ℝ))*(hi-lo+7^m)))<0 := by
  let I := Set.Icc (-1-X) (-1+X)
  have plus : -1+X∈I := ⟨by linarith,le_rfl⟩
  have minus : -1-X∈I := ⟨le_rfl,by linarith⟩
  have cen : (-1:ℝ)∈I := ⟨by linarith,by linarith⟩
  have W := diagonal_width (-1) X (hi-lo)
    (sub_le_sub (enc _ plus _ plus).2 (enc _ cen _ cen).1)
    (sub_le_sub (enc _ minus _ minus).2 (enc _ cen _ cen).1)
  refine ⟨?_,interval_rate_negative X D _ m hX hD hm W⟩
  apply (le_div_iff₀ (sq_pos_of_pos hX)).mpr
  have eq := Real.sq_sqrt (pow_nonneg (by norm_num : 0≤(7:ℝ)) m)
  nlinarith only [W,sq_nonneg (9*X^2-Real.sqrt ((7:ℝ)^m)),eq]

end SplitRigidity.UROP.Quartic
