import SplitRigidity.UROPBalanced
import Mathlib.Algebra.MvPolynomial.Polynomial
import Mathlib.Algebra.MvPolynomial.Degrees

/-! Counting zeros on a finite union of nonzero circles, uniformly in the coefficients. -/
open Finset Complex Polynomial
open scoped ComplexConjugate BigOperators Classical
noncomputable section
namespace SplitRigidity.UROP.Balanced.Exceptions

abbrev Poly := MvPolynomial (Fin 2) ℂ
abbrev Exp := Fin 2 →₀ ℕ
def radius (z : ℂ) : ℂ := z*conj z

private theorem degree_bound (P : Poly) (d : ℕ) (hd : P.totalDegree≤d) {m : Exp} (hm : m∈P.support) :
    m 0+m 1≤d := by
  have h := (MvPolynomial.le_totalDegree hm).trans hd
  rwa [Finsupp.sum_fintype _ _ (fun _ => rfl),Fin.sum_univ_two] at h

private def index (d : ℕ) (m : Exp) := d+m 0-m 1

/-- After multiplication by z^d, substitution on the circle z·conj z=t is polynomial in z. -/
private def circle (P : Poly) (d : ℕ) (t : ℂ) : ℂ[X] :=
  ∑ m∈P.support,Polynomial.monomial (index d m) (P.coeff m*t^(m 1))

private theorem circle_eval (P : Poly) (d : ℕ) (hd : P.totalDegree≤d) (z : ℂ) :
    (circle P d (radius z)).eval z = z^d*MvPolynomial.eval ![z,conj z] P := by
  rw [circle,Polynomial.eval_finset_sum,MvPolynomial.eval_eq',mul_sum]
  apply sum_congr rfl
  intro m hm
  have hb := degree_bound P d hd hm
  have e : m 1+index d m=d+m 0 := by dsimp [index];omega
  simp only [Polynomial.eval_monomial,Fin.prod_univ_two,Matrix.cons_val_zero,Matrix.cons_val_one,
    radius,mul_pow]
  calc
    _ = P.coeff m*(conj z)^(m 1)*(z^(m 1)*z^(index d m)) := by ring
    _ = _ := by rw [←pow_add,e,pow_add];ring

private theorem circle_degree (P : Poly) (d : ℕ) (hd : P.totalDegree≤d) (t : ℂ) :
    (circle P d t).natDegree≤2*d := by
  apply Polynomial.natDegree_sum_le_of_forall_le
  intro m hm
  have b := degree_bound P d hd hm
  exact (Polynomial.natDegree_monomial_le _).trans (by dsimp [index];omega)

private def diagonal (P : Poly) (d k : ℕ) : Finset Exp := P.support.filter fun m=>index d m=k
private def critical (P : Poly) (d k : ℕ) : ℂ[X] :=
  ∑ m∈diagonal P d k, Polynomial.monomial (min (m 0) (m 1)) (P.coeff m)

private theorem diagonal_inj (d : ℕ) (m n : Exp) (hm : m 0+m 1≤d) (hn : n 0+n 1≤d)
    (eq : index d m=index d n) (eq' : min (m 0) (m 1)=min (n 0) (n 1)) : m=n := by
  ext i
  dsimp [index] at eq
  fin_cases i <;> simp only [Fin.zero_eta,Fin.mk_one] <;> omega

private theorem critical_nonzero (P : Poly) (d : ℕ) (hd : P.totalDegree≤d) (m : Exp) (hm : m∈P.support) :
    critical P d (index d m)≠0 := by
  have inside : m∈diagonal P d (index d m) := mem_filter.mpr ⟨hm,rfl⟩
  have c : (critical P d (index d m)).coeff (min (m 0) (m 1))=P.coeff m := by
    rw [critical,Polynomial.finset_sum_coeff,sum_eq_single m]
    · simp
    · intro n hn ne
      rw [Polynomial.coeff_monomial]
      exact if_neg (fun eq => ne (diagonal_inj d n m (degree_bound P d hd (mem_filter.mp hn).1)
        (degree_bound P d hd hm) (mem_filter.mp hn).2 eq))
    · exact fun h => (h inside).elim
  intro h
  rw [h,Polynomial.coeff_zero] at c
  exact MvPolynomial.mem_support_iff.mp hm c.symm

private theorem critical_degree (P : Poly) (d k : ℕ) (hd : P.totalDegree≤d) :
    (critical P d k).natDegree≤d/2 := by
  apply Polynomial.natDegree_sum_le_of_forall_le
  intro m hm
  have h := degree_bound P d hd (mem_filter.mp hm).1
  exact (Polynomial.natDegree_monomial_le _).trans (by omega)

private theorem critical_coeff (P : Poly) (d k : ℕ) (hd : P.totalDegree≤d) (t : ℂ) :
    (circle P d t).coeff k = t^(d-k)*(critical P d k).eval t := by
  rw [circle,Polynomial.finset_sum_coeff,critical,Polynomial.eval_finset_sum,mul_sum,diagonal,sum_filter]
  apply sum_congr rfl
  intro m hm
  rw [Polynomial.coeff_monomial,Polynomial.eval_monomial]
  by_cases h : index d m=k
  · simp only [h,if_true]
    have b := degree_bound P d hd hm
    have e : d-k+min (m 0) (m 1)=m 1 := by dsimp [index] at h;omega
    calc _ = P.coeff m*t^(d-k+min (m 0) (m 1)) := by rw [e]
         _ = _ := by rw [pow_add];ring
  · simp [h]

private theorem roots_le (P : ℂ[X]) (ne : P≠0) (S : Finset ℂ) (zero : ∀ z∈S,P.eval z=0) :
    S.card≤P.natDegree :=
  Polynomial.card_le_degree_of_subset_roots (fun z hz => (Polynomial.mem_roots ne).mpr (zero z hz))

/-- Formula (17) in its general finite-set form. Distinct positive radii and points
per radius are counted separately. The zero polynomial is excluded. -/
theorem one (S : Finset ℂ) (C M d : ℕ) (nz : ∀ z∈S,z≠0) (circles : (S.image radius).card≤C)
    (shell : ∀ t, (S.filter (fun z => radius z=t)).card≤M) (P : Poly) (pn : P≠0)
    (hd : P.totalDegree≤d) :
    (S.filter (fun z=>MvPolynomial.eval ![z,conj z] P=0)).card ≤ C*(2*d)+(d/2)*M := by
  let Z := S.filter (fun z=>MvPolynomial.eval ![z,conj z] P=0)
  obtain ⟨m,hm⟩ := MvPolynomial.support_nonempty.mpr pn
  let H := critical P d (index d m)
  have hne : H≠0 := critical_nonzero P d hd m hm
  let T := S.image radius
  let bad := T.filter (fun t => H.eval t=0)
  have nbad : bad.card≤d/2 := (roots_le H hne bad (fun t ht => (mem_filter.mp ht).2)).trans (critical_degree P d _ hd)
  have eq : Z.card = ∑ t∈T,(Z.filter (fun z=>radius z=t)).card :=
    card_eq_sum_card_fiberwise (fun z hz=>mem_image_of_mem _ (mem_filter.mp hz).1)
  have row (t) (ht : t∈T) : (Z.filter (fun z=>radius z=t)).card≤(2*d)+(if t∈bad then M else 0) := by
    by_cases h : t∈bad
    · rw [if_pos h];exact (card_le_card (filter_subset_filter _ (filter_subset ..))).trans ((shell t).trans (by omega))
    · rw [if_neg h,add_zero]
      have ht' : H.eval t≠0 := fun e => h (mem_filter.mpr ⟨ht,e⟩)
      obtain ⟨w,hw,rfl⟩ := mem_image.mp ht
      have rt : radius w≠0 := mul_ne_zero (nz w hw) (by simpa using nz w hw)
      have nn : circle P d (radius w)≠0 := by
        intro he
        have ce := critical_coeff P d (index d m) hd (radius w)
        rw [he,Polynomial.coeff_zero] at ce
        exact (mul_ne_zero (pow_ne_zero _ rt) ht') ce.symm
      apply (roots_le _ nn _ ?_).trans (circle_degree P d hd _)
      intro z hz
      rw [←(mem_filter.mp hz).2,circle_eval P d hd z,(mem_filter.mp (mem_filter.mp hz).1).2,mul_zero]
  have ns := sum_le_sum row
  rw [←eq,sum_add_distrib,sum_const,nsmul_eq_mul] at ns
  have sub : bad⊆T := filter_subset _ _
  rw [←sum_filter,filter_mem_eq_inter,inter_eq_right.mpr sub,sum_const,nsmul_eq_mul] at ns
  exact ns.trans (Nat.add_le_add (Nat.mul_le_mul_right _ circles) (Nat.mul_le_mul_right _ nbad))



private abbrev Four := MvPolynomial (Fin 4) ℂ
private abbrev Exp4 := Fin 4 →₀ ℕ
private def front (m : Exp4) : Exp := Finsupp.equivFunOnFinite.symm ![m 0,m 1]
private def back (m : Exp4) : Exp := Finsupp.equivFunOnFinite.symm ![m 2,m 3]

private theorem exponent_parts {m n : Exp4} (a : front m=front n) (b : back m=back n) : m=n := by
  ext i
  have a₀ := congrArg (fun x : Exp => x 0) a
  have a₁ := congrArg (fun x : Exp => x 1) a
  have b₀ := congrArg (fun x : Exp => x 0) b
  have b₁ := congrArg (fun x : Exp => x 1) b
  fin_cases i <;> first | exact a₀ | exact a₁ | exact b₀ | exact b₁

private def coefficient (P : Four) (u : Exp) : Poly :=
  ∑ m∈P.support.filter (fun m=>front m=u),MvPolynomial.monomial (back m) (P.coeff m)

private def specialized (P : Four) (c : ℂ) : Poly :=
  ∑ m∈P.support,MvPolynomial.monomial (front m) (P.coeff m*c^(m 2)*(conj c)^(m 3))

private theorem eval_term (m : Exp) (a z : ℂ) :
    MvPolynomial.eval ![z,conj z] (MvPolynomial.monomial m a) = a*(z^(m 0)*(conj z)^(m 1)) := by
  rw [MvPolynomial.eval_monomial,Finsupp.prod_pow,Fin.prod_univ_two]
  rfl

private theorem eval_specialized (P : Four) (b c : ℂ) :
    MvPolynomial.eval ![b,conj b] (specialized P c)=MvPolynomial.eval ![b,conj b,c,conj c] P := by
  rw [specialized,map_sum,MvPolynomial.eval_eq']
  apply sum_congr rfl
  intro m _
  rw [eval_term,Fin.prod_univ_four]
  change _*(b^(m 0)*(conj b)^(m 1))=P.coeff m*(b^(m 0)*(conj b)^(m 1)*c^(m 2)*(conj c)^(m 3))
  ring

private theorem coeff_specialized (P : Four) (c : ℂ) (u : Exp) :
    (specialized P c).coeff u=MvPolynomial.eval ![c,conj c] (coefficient P u) := by
  rw [specialized,MvPolynomial.coeff_sum,coefficient,map_sum,sum_filter]
  apply sum_congr rfl
  intro m _
  rw [MvPolynomial.coeff_monomial,eval_term]
  by_cases h : front m=u
  · simp only [h,if_true];change _=P.coeff m*(c^(m 2)*(conj c)^(m 3));ring
  · simp [h]

private theorem chosen (P : Four) (m : Exp4) (hm : m∈P.support) : coefficient P (front m)≠0 := by
  let T := P.support.filter (fun n=>front n=front m)
  have ht : m∈T := mem_filter.mpr ⟨hm,rfl⟩
  have c : (coefficient P (front m)).coeff (back m)=P.coeff m := by
    rw [coefficient,MvPolynomial.coeff_sum,sum_eq_single m]
    · simp
    · intro n hn ne
      rw [MvPolynomial.coeff_monomial]
      exact if_neg (fun eq => ne (exponent_parts (mem_filter.mp hn).2 eq))
    · exact fun h => (h ht).elim
  intro zero
  rw [zero,MvPolynomial.coeff_zero] at c
  exact MvPolynomial.mem_support_iff.mp hm c.symm

private theorem subdegree (P : Four) (m : Exp4) (hm : m∈P.support) :
    m 0+m 1+m 2+m 3≤P.totalDegree := by
  have h := MvPolynomial.le_totalDegree hm
  rwa [Finsupp.sum_fintype _ _ (fun _ => rfl),Fin.sum_univ_four] at h

private theorem degrees (P : Four) (u : Exp) (c : ℂ) :
    (coefficient P u).totalDegree≤P.totalDegree ∧ (specialized P c).totalDegree≤P.totalDegree := by
  constructor
  · apply MvPolynomial.totalDegree_finsetSum_le
    intro m hm
    apply (MvPolynomial.totalDegree_monomial_le _ _).trans
    rw [Finsupp.sum_fintype _ _ (fun _=>rfl),Fin.sum_univ_two]
    change m 2+m 3≤_
    have h := subdegree P m (mem_filter.mp hm).1
    omega
  · apply MvPolynomial.totalDegree_finsetSum_le
    intro m hm
    apply (MvPolynomial.totalDegree_monomial_le _ _).trans
    rw [Finsupp.sum_fintype _ _ (fun _=>rfl),Fin.sum_univ_two]
    change m 0+m 1≤_
    have h := subdegree P m hm
    omega

/-- Formula (18) for every four-variable polynomial of the given degree. -/
theorem two (S : Finset ℂ) (C M d : ℕ) (nz : ∀ z∈S,z≠0) (circles : (S.image radius).card≤C)
    (shell : ∀ t, (S.filter (fun z => radius z=t)).card≤M) (P : MvPolynomial (Fin 4) ℂ) (pn : P≠0)
    (hd : P.totalDegree≤d) :
    ((S×ˢS).filter (fun p=>MvPolynomial.eval ![p.1,conj p.1,p.2,conj p.2] P=0)).card ≤
      2*S.card*(C*(2*d)+(d/2)*M) := by
  let Z := (S×ˢS).filter (fun p=>MvPolynomial.eval ![p.1,conj p.1,p.2,conj p.2] P=0)
  let T := C*(2*d)+(d/2)*M
  obtain ⟨m,hm⟩ := MvPolynomial.support_nonempty.mpr pn
  let f := coefficient P (front m)
  let bad := S.filter (fun c=>MvPolynomial.eval ![c,conj c] f=0)
  have nb : bad.card≤T := one S C M d nz circles shell f (chosen P m hm) ((degrees P (front m) 0).1.trans hd)
  have eq : Z.card=∑ c∈S,(Z.filter (fun z=>z.2=c)).card :=
    card_eq_sum_card_fiberwise (fun z hz=>(mem_product.mp (mem_filter.mp hz).1).2)
  have row (c) (hc : c∈S) : (Z.filter (fun z=>z.2=c)).card≤T+(if c∈bad then S.card else 0) := by
    let rowset := Z.filter (fun z=>z.2=c)
    have hi : Set.InjOn Prod.fst (rowset : Set (ℂ × ℂ)) := fun x hx y hy he => Prod.ext he
      ((mem_filter.mp hx).2.trans (mem_filter.mp hy).2.symm)
    have inside : rowset.image Prod.fst⊆S := by
      rintro b hb
      obtain ⟨p,hp,rfl⟩ := mem_image.mp hb
      exact (mem_product.mp (mem_filter.mp (mem_filter.mp hp).1).1).1
    change rowset.card≤_
    rw [←card_image_of_injOn hi]
    by_cases h : c∈bad
    · rw [if_pos h];exact (card_le_card inside).trans (by omega)
    · rw [if_neg h,add_zero]
      have fval : MvPolynomial.eval ![c,conj c] f≠0 := fun e => h (mem_filter.mpr ⟨hc,e⟩)
      have ne : specialized P c≠0 := by
        intro zero
        have ex := coeff_specialized P c (front m)
        rw [zero,MvPolynomial.coeff_zero] at ex
        exact fval ex.symm
      apply (card_le_card ?_).trans (one S C M d nz circles shell _ ne ((degrees P (front m) c).2.trans hd))
      intro b hb
      refine mem_filter.mpr ⟨inside hb,?_⟩
      obtain ⟨p,hp,rfl⟩ := mem_image.mp hb
      rw [eval_specialized,←(mem_filter.mp hp).2]
      exact (mem_filter.mp (mem_filter.mp hp).1).2
  have total := sum_le_sum row
  rw [←eq,sum_add_distrib,sum_const,nsmul_eq_mul,←sum_filter,filter_mem_eq_inter,
    inter_eq_right.mpr (show bad⊆S from filter_subset ..),sum_const,nsmul_eq_mul] at total
  change Z.card≤2*S.card*T
  exact total.trans (by nlinarith only [Nat.mul_le_mul_right S.card nb])

end SplitRigidity.UROP.Balanced.Exceptions
