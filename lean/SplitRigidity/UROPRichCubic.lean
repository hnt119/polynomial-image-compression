import Mathlib.Algebra.MvPolynomial.Funext
import Mathlib.Tactic

/-! The minus-sign cubic construction in the report, §4.4 and Appendix C.5. -/
open Finset MvPolynomial
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity.UROP.RichCubic

/-- The two vertices associated with an index. `true` is the plus sign. -/
def vertex {R : Type*} [CommRing R] (e : Bool) (z : R) : R :=
  36*z^3+(if e then 3*z else -(3*z))+2

def cubic {R : Type*} [CommRing R] (x y : R) := (x-y)^3-3*(x+y)

private theorem designated_value {R : Type*} [CommRing R] (z : R) :
    cubic (vertex true z) (vertex false z) = -12 := by simp [vertex,cubic];ring

abbrev Label (n : ℕ) := Fin n×Bool
abbrev Pair (n : ℕ) := Label n×Label n

def designated {n : ℕ} (p : Pair n) : Prop := p.1.1=p.2.1 ∧ p.1.2=true ∧ p.2.2=false

def output {n : ℕ} {R : Type*} [CommRing R] (x : Fin n→R) (p : Pair n) :=
  cubic (vertex p.1.2 (x p.1.1)) (vertex p.2.2 (x p.2.1))

private def tag (e : Option Bool) : ℤ := match e with
  | none => 2
  | some b => vertex b 1
private def exceptional (a b : Option Bool) : Prop :=
  (a=none ∧ b=none) ∨ (a=some true ∧ b=some false)

/-- Evaluating a single coordinate at 1 and all others at 0 distinguishes the
nine local patterns apart from the prescribed collision at −12. -/
private theorem tag_test : ∀ a b c d : Option Bool,
    cubic (tag a) (tag b)=cubic (tag c) (tag d) →
      (a=c ∧ b=d) ∨ (exceptional a b ∧ exceptional c d) := by
  rintro (_|(_|_)) (_|(_|_)) (_|(_|_)) (_|(_|_)) <;> norm_num [tag,vertex,cubic,exceptional]

private def localTag {n : ℕ} (k : Fin n) (v : Label n) : Option Bool :=
  if v.1=k then some v.2 else none

private theorem eval_vertex {R : Type*} [CommRing R] (e : Bool) :
    vertex e 0=(2:R) := by cases e <;> simp [vertex]

private theorem output_probe {n : ℕ} (k : Fin n) (p : Pair n) :
    output (fun i => if i=k then (1:ℤ) else 0) p=
      cubic (tag (localTag k p.1)) (tag (localTag k p.2)) := by
  have val (v : Label n) : vertex v.2 (if v.1=k then (1:ℤ) else 0)=tag (localTag k v) := by
    by_cases h : v.1=k <;> simp [localTag,h,tag,eval_vertex]
  exact congrArg₂ cubic (val p.1) (val p.2)

private theorem polynomial_output (n : ℕ) (p : Pair n) (x : Fin n→ℤ) :
    eval x (output (fun i : Fin n => (X i : MvPolynomial (Fin n) ℤ)) p)=output x p := by
  rcases p with ⟨⟨i,a⟩,⟨j,b⟩⟩
  cases a <;> cases b <;> simp [output,vertex,cubic]

/-- Equality as polynomials forces the same labeled pair, except for the
common designated value. No hypotheses about previous choices are needed. -/
private theorem symbolic_separation {n : ℕ} (p q : Pair n) (off : ¬ designated p)
    (eq : output (fun i : Fin n => (X i : MvPolynomial (Fin n) ℤ)) p=
      output (fun i : Fin n => (X i : MvPolynomial (Fin n) ℤ)) q) : p=q := by
  have read (k : Fin n) := congrArg (eval (fun i => if i=k then (1:ℤ) else 0)) eq
  simp only [polynomial_output,output_probe] at read
  have matchAt (k : Fin n) (incident : p.1.1=k ∨ p.2.1=k) :
      localTag k p.1=localTag k q.1 ∧ localTag k p.2=localTag k q.2 := by
    apply (tag_test _ _ _ _ (read k)).resolve_right
    rintro ⟨ex,_⟩
    by_cases hx : p.1.1=k <;> by_cases hy : p.2.1=k <;>
      simp_all [exceptional,localTag,designated]
  have identify (v w : Label n) (h : localTag v.1 v=localTag v.1 w) : v=w := by
    by_cases e : w.1=v.1
    · exact Prod.ext e.symm (by simpa [localTag,e] using h)
    · simp [localTag,e] at h
  exact Prod.ext (identify p.1 q.1 (matchAt _ (Or.inl rfl)).1)
    (identify p.2 q.2 (matchAt _ (Or.inr rfl)).2)

/-- Simultaneous avoidance on any prescribed infinite set of indices. -/
theorem choose_indices (n : ℕ) (S : Set ℤ) (hs : S.Infinite) :
    ∃ x : Fin n→ℤ, (∀ k,x k∈S) ∧
      ∀ p q : Pair n, output x p=output x q → p=q ∨ (designated p ∧ designated q) := by
  let V := fun p : Pair n => output (fun i : Fin n => (X i : MvPolynomial (Fin n) ℤ)) p
  let U := univ.filter (fun z : Pair n×Pair n => z.1≠z.2 ∧ ¬ designated z.1)
  let P := ∏ z∈U, (V z.1-V z.2)
  have nz : P≠0 := prod_ne_zero_iff.mpr fun z hz => by
    obtain ⟨neq,off⟩ := (mem_filter.mp hz).2
    exact sub_ne_zero.mpr (fun e => neq (symbolic_separation z.1 z.2 off e))
  obtain ⟨x,hx,neq⟩ : ∃ x ∈ Set.pi Set.univ (fun _ : Fin n=>S),eval x P≠0 := by
    by_contra! h
    apply nz
    apply funext_set (fun _ : Fin n => S) (fun _ => hs)
    intro x hx;simpa using h x hx
  refine ⟨x,fun k => hx k trivial,?_⟩
  have separate (p q : Pair n) (off : ¬designated p) (ne : p≠q) : output x p≠output x q := by
    have mem : (p,q)∈U := mem_filter.mpr ⟨mem_univ _,ne,off⟩
    have log : (∏ z∈U,eval x (V z.1-V z.2))≠0 := by simpa [P] using neq
    have test := prod_ne_zero_iff.mp log (p,q) mem
    simpa [V,polynomial_output,sub_eq_zero] using test
  intro p q hit
  by_cases ne : p=q
  · exact Or.inl ne
  right
  constructor
  · by_contra off; exact separate p q off ne hit
  · by_contra off; exact separate q p off (Ne.symm ne) hit.symm


private def plusminus {n : ℕ} (k : Fin n) : Pair n := ((k,true),(k,false))

private theorem designated_iff {n : ℕ} (p : Pair n) : designated p ↔ ∃ k,p=plusminus k := by
  rcases p with ⟨⟨i,a⟩,⟨j,b⟩⟩
  constructor
  · change (i=j ∧ a=true ∧ b=false) → _
    rintro ⟨rfl,rfl,rfl⟩; exact ⟨_,rfl⟩
  · rintro ⟨k,h⟩; rw [h];exact ⟨rfl,rfl,rfl⟩

/-- Exact image size and exact rich multiplicity on a single 2n-element set.
The indices may all be taken in any given infinite set of integers. -/
theorem rich_fiber (n : ℕ) (hn : 0<n) (S : Set ℤ) (hs : S.Infinite) :
    ∃ x : Fin n→ℤ, (∀ k,x k∈S) ∧ Function.Injective x ∧
      let v := fun p : Label n => vertex p.2 (x p.1)
      let A := univ.image v
      let P := A×ˢA
      A.card=2*n ∧ (P.filter fun z => cubic z.1 z.2= -12).card=n ∧
      (P.image fun z => cubic z.1 z.2).card=4*n^2-n+1 ∧
      ∀ p q : Pair n,output x p=output x q ↔ p=q ∨ (designated p ∧ designated q) := by
  classical
  obtain ⟨x,hx,sep⟩ := choose_indices n S hs
  let v (p : Label n) := vertex p.2 (x p.1)
  let y := output x
  have rich (i : Fin n) : y (plusminus i) = -12 := designated_value _
  have diag (p : Label n) : ¬designated (p,p) := by simp [designated]
  have vinj : Function.Injective v := by
    intro p q h
    have eq : y (p,p)=y (q,q) := congrArg (fun z => cubic z z) h
    exact congrArg Prod.fst ((sep _ _ eq).resolve_right (fun hh => diag _ hh.1))
  have xinj : Function.Injective x := by
    intro i j e
    have eq : v (i,true)=v (j,true) := congrArg (vertex true) e
    exact congrArg Prod.fst (vinj eq)
  refine ⟨x,hx,xinj,?_⟩
  let A := univ.image v
  let P := A×ˢA
  let f (z : ℤ×ℤ) := cubic z.1 z.2
  let rep (p : Pair n) := (v p.1,v p.2)
  have repInj : Function.Injective rep := fun a b h => Prod.ext (vinj (congrArg Prod.fst h)) (vinj (congrArg Prod.snd h))
  have pair : P=univ.image rep := by
    ext z
    constructor
    · intro h
      obtain ⟨l,_,el⟩ := mem_image.mp (mem_product.mp h).1
      obtain ⟨r,_,er⟩ := mem_image.mp (mem_product.mp h).2
      exact mem_image.mpr ⟨(l,r),mem_univ _,Prod.ext el er⟩
    · rintro h
      obtain ⟨p,_,rfl⟩ := mem_image.mp h
      exact mem_product.mpr ⟨mem_image_of_mem v (mem_univ p.1),mem_image_of_mem v (mem_univ p.2)⟩
  let good := univ.filter (fun p : Pair n => designated p)
  let other := univ.filter (fun p : Pair n => ¬designated p)
  have goodRep : good=univ.image plusminus := by ext p;simp [good,designated_iff,eq_comm]
  have size : good.card=n := by rw [goodRep,card_image_of_injective];simp;exact fun i j h => congrArg (fun p : Pair n => p.1.1) h
  let i0 : Fin n := ⟨0,hn⟩
  have only (p : Pair n) : y p= -12 ↔ designated p := by
    constructor
    · intro h
      rcases sep p (plusminus i0) (h.trans (rich _).symm) with he|hd
      · exact (designated_iff _).mpr ⟨_,he⟩
      · exact hd.1
    · intro h
      obtain ⟨k,rfl⟩ := (designated_iff _).mp h
      exact rich k
  have richSet : P.filter (fun z => f z= -12)=good.image rep := by
    rw [pair]
    ext z
    constructor
    · intro h
      obtain ⟨p,_,e⟩ := mem_image.mp (mem_filter.mp h).1
      have eq : y p= -12 := (congrArg f e).trans (mem_filter.mp h).2
      exact mem_image.mpr ⟨p,mem_filter.mpr ⟨mem_univ _,(only _).mp eq⟩,e⟩
    · intro h
      obtain ⟨p,hp,rfl⟩ := mem_image.mp h
      exact mem_filter.mpr ⟨mem_image_of_mem rep (mem_univ p),(only p).mpr (mem_filter.mp hp).2⟩
  have single : Set.InjOn y other := by
    intro p hp q _ hit
    exact (sep p q hit).resolve_right (fun hd => (mem_filter.mp hp).2 hd.1)
  have miss : (-12:ℤ)∉other.image y := by
    rintro h
    obtain ⟨p,hp,hit⟩ := mem_image.mp h
    exact (mem_filter.mp hp).2 ((only p).mp hit)
  have entire : P.image f=insert (-12) (other.image y) := by
    rw [pair,image_image]
    change univ.image y=_
    ext t
    constructor
    · intro h
      obtain ⟨p,_,rfl⟩ := mem_image.mp h
      by_cases q : designated p
      · exact mem_insert.mpr (Or.inl ((only p).mpr q))
      · exact mem_insert_of_mem (mem_image_of_mem y (mem_filter.mpr ⟨mem_univ p,q⟩))
    · intro h
      rcases mem_insert.mp h with rfl|hh
      · exact mem_image.mpr ⟨plusminus i0,mem_univ _,rich _⟩
      · exact image_subset_image (subset_univ _) hh
  have parts := filter_card_add_filter_neg_card_eq_card (s:=univ) (designated (n:=n))
  change good.card+other.card=univ.card at parts
  simp only [size,card_univ,Fintype.card_prod,Fintype.card_fin,Fintype.card_bool] at parts
  change A.card=_ ∧ (P.filter (fun z => f z= -12)).card=_ ∧ (P.image f).card=_ ∧ _
  refine ⟨?_,?_,?_,?_⟩
  · simp [A,card_image_of_injective _ vinj,Label,mul_comm]
  · rw [richSet,card_image_of_injective _ repInj,size]
  · rw [entire,card_insert_of_notMem miss,card_image_of_injOn single]
    have arithmetic : (n*2)*(n*2)=4*n^2 := by ring
    omega
  · intro p q
    refine ⟨sep p q,?_⟩
    rintro (rfl|⟨hp,hq⟩)
    · rfl
    · exact ((only p).mpr hp).trans ((only q).mpr hq).symm

/-- The integer construction embedded into the reals, with all ordered pairs counted. -/
theorem real_rich_fiber (n : ℕ) (hn : 0<n) : ∃ A : Finset ℝ,
    A.card=2*n ∧ ((A×ˢA).filter fun z => cubic z.1 z.2= -12).card=n ∧
      ((A×ˢA).image fun z => cubic z.1 z.2).card=4*n^2-n+1 := by
  obtain ⟨x,_,_,vsize,rsize,isize,_⟩ := rich_fiber n hn (Set.Ioi 0) (Set.Ioi_infinite 0)
  let I := univ.image (fun p : Label n => vertex p.2 (x p.1))
  let e : ℤ ↪ ℝ := ⟨(↑), Int.cast_injective⟩
  let g : ℤ×ℤ ↪ ℝ×ℝ := e.prodMap e
  have pairs : (I.map e)×ˢ(I.map e)=(I×ˢI).map g := (prodMap_map_product e e I I).symm
  have cast (p : ℤ×ℤ) : cubic (g p).1 (g p).2=e (cubic p.1 p.2) := by simp [g,e,cubic]
  refine ⟨I.map e, (card_map _).trans vsize,?_,?_⟩
  · rw [pairs,filter_map,card_map]
    convert rsize using 2
    ext p
    simp only [mem_filter,Function.comp_apply]
    change (p∈I×ˢI ∧ cubic (g p).1 (g p).2= -12) ↔ (p∈I×ˢI ∧ cubic p.1 p.2= -12)
    rw [cast]
    change (_ ∧ ((cubic p.1 p.2:ℤ):ℝ)= -12) ↔ _
    norm_cast
  · rw [pairs,map_eq_image,image_image]
    change ((I×ˢI).image (fun p => cubic (g p).1 (g p).2)).card=_
    simp_rw [cast]
    change ((I×ˢI).image (e ∘ fun p => cubic p.1 p.2)).card=_
    rw [←image_image,card_image_of_injective _ e.injective]
    exact isize

end SplitRigidity.UROP.RichCubic
