import SplitRigidity.UROPRadicals
open Finset Polynomial
open scoped Classical Polynomial
noncomputable section
namespace SplitRigidity.UROP.Radical

def labels (A : Finset ℝ) : Finset ((ℝ×ℝ)×Bool) :=
  ((A ×ˢ A).filter (fun p => p.1≤p.2)) ×ˢ univ

def value (C : ℝ) (l : (ℝ×ℝ)×Bool) := branch C l.1.1 l.1.2 l.2

theorem label_values (A : Finset ℝ) (C : ℝ) :
    (labels A).image (value C) = branches A C := by
  ext t
  constructor
  · intro ht
    obtain ⟨⟨⟨x,y⟩,i⟩,hl,rfl⟩ := mem_image.mp ht
    have h := (mem_filter.mp (mem_product.mp hl).1).1
    apply mem_biUnion.mpr
    exact ⟨(x,y),h,by cases i <;> simp [value]⟩
  · intro ht
    obtain ⟨⟨x,y⟩,h,hout⟩ := mem_biUnion.mp ht
    have one (i : Bool) : branch C x y i ∈ (labels A).image (value C) := by
      rcases le_total x y with lo|lo
      · exact mem_image.mpr ⟨((x,y),i),mem_product.mpr ⟨mem_filter.mpr ⟨h,lo⟩,mem_univ _⟩,rfl⟩
      · have mem : (y,x)∈A ×ˢ A := mem_product.mpr ⟨(mem_product.mp h).2,(mem_product.mp h).1⟩
        exact mem_image.mpr ⟨((y,x),i),mem_product.mpr ⟨mem_filter.mpr ⟨mem,lo⟩,mem_univ _⟩,by
          simp only [value,branch,add_right_comm (2*C) y x,mul_comm (C+y) (C+x)]⟩
    rcases mem_insert.mp hout with eq|eq
    · exact eq ▸ one true
    · exact (mem_singleton.mp eq) ▸ one false

private theorem same_sum {a b x y C : ℝ} (ab : a≤b) (xy : x≤y)
    (ha : 0<C+a) (hb : 0<C+b) (hx : 0<C+x) (hy : 0<C+y)
    (i j : Bool) (sums : a+b=x+y) (out : branch C a b i=branch C x y j) :
    a=x ∧ b=y ∧ i=j := by
  have u := Real.sqrt_pos.mpr (mul_pos ha hb)
  have v := Real.sqrt_pos.mpr (mul_pos hx hy)
  have su := Real.sq_sqrt (mul_pos ha hb).le
  have sv := Real.sq_sqrt (mul_pos hx hy).le
  have shift : 2*C+a+b=2*C+x+y := by linarith only [sums]
  unfold branch at out
  rw [shift] at out
  have signs : i=j := by
    cases i <;> cases j <;> try rfl
    all_goals norm_num at out;linarith only [out,u,v]
  subst j
  have equal : Real.sqrt ((C+a)*(C+b))=Real.sqrt ((C+x)*(C+y)) := by cases i <;> simpa using out
  rw [equal] at su
  have prod : a*b=x*y := by nlinarith only [su,sv,congrArg (C*·) sums]
  have split : (a-x)*(a-y)=0 := by nlinarith only [prod,congrArg (a*·) sums]
  rcases mul_eq_zero.mp split with z|z
  · exact ⟨sub_eq_zero.mp z,by linarith,rfl⟩
  · have ax : a=x := by linarith
    exact ⟨ax,by linarith,rfl⟩

def possible (A : Finset ℝ) : Finset ℝ :=
  (labels A).biUnion fun l => (labels A).biUnion fun k =>
    (collisionPoly (l.1.1+l.1.2) (l.1.1*l.1.2) (k.1.1+k.1.2) (k.1.1*k.1.2)).roots.toFinset

def candidates (A : Finset ℝ) (M : ℝ) : Finset ℝ :=
  insert (M+1) ((possible A).filter (fun C => M<C ∧ ¬Set.InjOn (value C) (labels A)))

/-- A legal parameter missing from the candidate list gives every label
a distinct output. The roots are filtered by their actual signed values. -/
theorem unlisted_full (A : Finset ℝ) (M C : ℝ) (height : ∀ a∈A,|a|≤M)
    (legal : M<C) (outside : C∉candidates A M) :
    (branches A C).card=(labels A).card := by
  rw [←label_values]
  apply card_image_of_injOn
  rintro ⟨⟨a,b⟩,i⟩ hl ⟨⟨x,y⟩,j⟩ hk eqn
  have hl' := mem_filter.mp (mem_product.mp hl).1
  have hk' := mem_filter.mp (mem_product.mp hk).1
  have pos (u) (hu:u∈A) : 0<C+u := by linarith [(abs_le.mp (height u hu)).1]
  have ha := pos _ (mem_product.mp hl'.1).1
  have hb := pos _ (mem_product.mp hl'.1).2
  have hx := pos _ (mem_product.mp hk'.1).1
  have hy := pos _ (mem_product.mp hk'.1).2
  by_cases sums : a+b=x+y
  · obtain ⟨rfl,rfl,rfl⟩ := same_sum hl'.2 hk'.2 ha hb hx hy i j sums eqn
    rfl
  · exfalso
    apply outside
    apply mem_insert_of_mem
    apply mem_filter.mpr
    refine ⟨mem_biUnion.mpr ⟨((a,b),i),hl,mem_biUnion.mpr ⟨((x,y),j),hk,?_⟩⟩,legal,?_⟩
    · rw [Multiset.mem_toFinset,mem_roots (collisionPoly_ne_zero sums)]
      exact collision_root ha hb hx hy i j eqn
    · intro inj
      have pair := inj hl hk eqn
      exact sums (congrArg (fun p : (ℝ×ℝ)×Bool => p.1.1+p.1.2) pair)

/-- Minimizing over the finite list minimizes the full one-step image over
all legal real parameters. Ties can be settled by the least minimizer. -/
theorem least_best_parameter (A : Finset ℝ) (M : ℝ) (height : ∀ a∈A,|a|≤M) :
    ∃ C∈candidates A M, M<C ∧ (∀ z,M<z → (branches A C).card≤(branches A z).card) ∧
      ∀ z∈candidates A M,(branches A z).card=(branches A C).card → C≤z := by
  let T := candidates A M
  let v := fun z => (branches A z).card
  have non : T.Nonempty := ⟨M+1,mem_insert_self ..⟩
  obtain ⟨b,hb,bmin⟩ := T.exists_min_image v non
  let U := T.filter fun z => v z=v b
  have hu : U.Nonempty := ⟨b,mem_filter.mpr ⟨hb,rfl⟩⟩
  let c := U.min' hu
  have cdata := mem_filter.mp (min'_mem U hu)
  change c∈T ∧ v c=v b at cdata
  have cap : v c≤(labels A).card := by dsimp [v];rw [←label_values];exact card_image_le
  have ok (z) (hz:z∈T) : M<z := by
    rcases mem_insert.mp hz with rfl|hf
    · linarith
    · exact (mem_filter.mp hf).2.1
  refine ⟨c,cdata.1,ok c cdata.1,?_,?_⟩
  · intro z hz
    by_cases h : z∈T
    · exact cdata.2.le.trans (bmin z h)
    · exact (unlisted_full A M z height hz h).symm ▸ cap
  · intro z hz eqn
    exact min'_le U z (mem_filter.mpr ⟨hz,eqn.trans cdata.2⟩)

end SplitRigidity.UROP.Radical
