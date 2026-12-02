import SplitRigidity.UROPBalancedShellCount
import SplitRigidity.UROPBalancedTypes

/-! Count actual bounded-fiber sources across the admissible raw branch pairs. -/
open Finset Complex
open scoped Classical BigOperators ComplexConjugate
noncomputable section
namespace SplitRigidity.UROP.Balanced

/-- One nonzero exceptional polynomial per admissible source type. Every
nonexceptional point has bounded multiplicity in the unrestricted target set. -/
def SourceExceptions (j d M : ℕ) : Prop :=
  ∀ l k : Rank.Label, Rank.admissible (Rank.label l.1 l.2) (Rank.label k.1 k.2) →
    ∃ P : MvPolynomial (Fin 4) ℂ, P≠0 ∧ P.totalDegree≤d ∧
    ∀ b∈rotated j, ∀ c∈rotated j, MvPolynomial.eval ![b,conj b,c,conj c] P≠0 →
      ((blocks (j+1) ×ˢ blocks (j+1)).filter
        (fun p=>key p=key (localMultiplier j l*b,localMultiplier j k*c))).card≤M

private abbrev Tags := Rank.Label × Rank.Label
private def goodTypes : Finset Tags := univ.filter (fun p =>
  Rank.admissible (Rank.label p.1.1 p.1.2) (Rank.label p.2.1 p.2.2))

private theorem goodTypes_card : goodTypes.card=1344 := by
  let e := Equiv.ofBijective (fun p : Rank.Label => Rank.label p.1 p.2) Rank.label_bijective
  let f := e.prodCongr e
  have eq : goodTypes.image f = univ.filter (fun p : Tags => Rank.admissible p.1 p.2) := by
    ext p
    constructor
    · intro hp
      obtain ⟨u,hu,rfl⟩ := mem_image.mp hp
      exact mem_filter.mpr ⟨mem_univ _,(mem_filter.mp hu).2⟩
    · intro hp
      obtain ⟨u,rfl⟩ := f.surjective p
      exact mem_image.mpr ⟨u,mem_filter.mpr ⟨mem_univ _,(mem_filter.mp hp).2⟩,rfl⟩
  rw [←card_image_of_injective goodTypes f.injective,eq]
  exact Rank.type_counts.2

private abbrev Source := (Σ _ : Tags,ℂ × ℂ)

private def child (j : ℕ) (s : Source) : ℂ × ℂ :=
  (localMultiplier j s.1.1*s.2.1,localMultiplier j s.1.2*s.2.2)

private theorem child_eq (j : ℕ) (s t : Source) (a : s.2.1∈rotated j) (b : s.2.2∈rotated j)
    (a' : t.2.1∈rotated j) (b' : t.2.2∈rotated j) (eq : child j s=child j t) : s=t := by
  rcases s with ⟨⟨l,k⟩,⟨x,y⟩⟩
  rcases t with ⟨⟨l',k'⟩,⟨x',y'⟩⟩
  have ex : (l,(⟨x,a⟩:(rotated j)))=(l',⟨x',a'⟩) := label_injective j (congrArg Prod.fst eq)
  have ey : (k,(⟨y,b⟩:(rotated j)))=(k',⟨y',b'⟩) := label_injective j (congrArg Prod.snd eq)
  obtain ⟨rfl,hx⟩ := Prod.mk.inj ex
  obtain ⟨rfl,hy⟩ := Prod.mk.inj ey
  obtain rfl := congrArg Subtype.val hx
  obtain rfl := congrArg Subtype.val hy
  rfl

/-- The half-population in the actual ordered Cartesian square of the next level. -/
theorem population_of_exceptions (j d M : ℕ) (late : 50*d≤j) (ex : SourceExceptions j d M) :
    32*(7^(j+1))^4 ≤ ((rotated (j+1) ×ˢ rotated (j+1)).filter
      (fun p => ((blocks (j+1) ×ˢ blocks (j+1)).filter (fun z => key z=key p)).card≤M)).card := by
  let B := rotated j
  let N := B.card
  let E := Shells.exceptionCap d j
  let output := (rotated (j+1) ×ˢ rotated (j+1)).filter
    (fun p => ((blocks (j+1) ×ˢ blocks (j+1)).filter (fun z=>key z=key p)).card≤M)
  let parents (s : Tags) := (B ×ˢ B).filter (fun p=>
    ((blocks (j+1) ×ˢ blocks (j+1)).filter (fun z=>key z=key (child j ⟨s,p⟩))).card≤M)
  have pop (s : Tags) (hs : s∈goodTypes) : N^2-2*N*E≤(parents s).card := by
    obtain ⟨P,pn,hd,ok⟩ := ex s.1 s.2 (mem_filter.mp hs).2
    let bad := (B ×ˢ B).filter (fun p=>MvPolynomial.eval ![p.1,conj p.1,p.2,conj p.2] P=0)
    have cap : bad.card≤2*N*E := Shells.exceptional_two j d P pn hd
    have sub : (B ×ˢ B) \ bad⊆parents s := by
      intro p hp
      obtain ⟨h,hb⟩ := mem_sdiff.mp hp
      have s0 := mem_product.mp h
      exact mem_filter.mpr ⟨h,ok _ s0.1 _ s0.2 (fun e=>hb (mem_filter.mpr ⟨h,e⟩))⟩
    have count := card_le_card sub
    rw [card_sdiff_of_subset (show bad⊆B ×ˢ B from filter_subset ..),card_product,←pow_two] at count
    exact (Nat.sub_le_sub_left cap (N^2)).trans count
  let S := goodTypes.sigma parents
  have occurs (l : Rank.Label) (c : ℂ) (hc : c∈B) : localMultiplier j l*c∈rotated (j+1) := by
    rw [rotated_succ]
    exact mem_biUnion.mpr ⟨l,mem_univ _,mem_image_of_mem _ hc⟩
  have inside (s : Source) (hs : s∈S) : s.2.1∈B ∧ s.2.2∈B :=
    mem_product.mp (mem_filter.mp (mem_sigma.mp hs).2).1
  have represented : S.card≤output.card := by
    apply card_le_card_of_injOn (child j)
    · intro s hs
      have h := inside s hs
      exact mem_filter.mpr ⟨mem_product.mpr ⟨occurs _ _ h.1, occurs _ _ h.2⟩,(mem_filter.mp (mem_sigma.mp hs).2).2⟩
    · intro s hs t ht eq
      exact child_eq j s t (inside s hs).1 (inside s hs).2 (inside t ht).1 (inside t ht).2 eq
  have many : 1344*(N^2-2*N*E)≤S.card := by
    have b := sum_le_sum pop
    simpa only [S,card_sigma,sum_const,nsmul_eq_mul,goodTypes_card] using b
  have half : 2401*N^2≤2*1344*(N^2-2*N*E) := Shells.half_population d j late
  have weighted : 2401*N^2≤2*output.card := by
    calc _ ≤ 2*(1344*(N^2-2*N*E)) := by simpa only [Nat.mul_assoc] using half
         _ ≤ _ := Nat.mul_le_mul_left 2 (many.trans represented)
  have n : N=8*(7^j)^2 := rotated_card j
  rw [n] at weighted
  change 32*(7^(j+1))^4≤output.card
  rw [pow_succ (7:ℕ) j]
  nlinarith only [weighted]

/-- On any B² row whose complete V² fiber has at most M targets, each attained
real output accounts for at most M sources. This gives the absolute image bound. -/
theorem absolute_image_of_population (r M : ℕ) (pop : 32*(7^r)^4 ≤
    ((rotated r ×ˢ rotated r).filter (fun p=>((blocks r ×ˢ blocks r).filter (fun z=>key z=key p)).card≤M)).card) :
    32*(7^r)^4 ≤ M*(image₂ Q (input r) (input r)).card := by
  let V := blocks r ×ˢ blocks r
  let G := (rotated r ×ˢ rotated r).filter (fun p=>(V.filter (fun z=>key z=key p)).card≤M)
  let f (p : ℂ × ℂ) := Q (scalar p.1) (scalar p.2)
  let T := image₂ Q (input r) (input r)
  have inBlock : rotated r⊆blocks r := fun _ h => mem_union_left _ (mem_union_left _ h)
  have inside : G⊆V := fun p hp => product_subset_product inBlock inBlock (mem_filter.mp hp).1
  have lands : ∀ p∈G,f p∈T := by
    intro p hp
    obtain ⟨a,b⟩ := mem_product.mp (inside hp)
    exact mem_image₂.mpr ⟨_,mem_image_of_mem _ a,_,mem_image_of_mem _ b,rfl⟩
  have count : G.card=∑ t∈T,(G.filter (fun p=>f p=t)).card := card_eq_sum_card_fiberwise lands
  have rows (t : ℝ) (_ : t∈T) : (G.filter (fun p=>f p=t)).card≤M := by
    by_cases occ : (G.filter (fun p=>f p=t)).Nonempty
    · obtain ⟨p,hp⟩ := occ
      apply (card_le_card ?_).trans (mem_filter.mp (mem_filter.mp hp).1).2
      intro z hz
      have iz := inside (mem_filter.mp hz).1
      have ip := inside (mem_filter.mp hp).1
      refine mem_filter.mpr ⟨iz,keys_separate r (mem_image_of_mem _ iz) (mem_image_of_mem _ ip) ?_⟩
      rw [scalar_key,scalar_key]
      exact congrArg (fun a : ℝ=>3*a) ((mem_filter.mp hz).2.trans (mem_filter.mp hp).2.symm)
    · simp [not_nonempty_iff_eq_empty.mp occ]
  have total := sum_le_sum rows
  rw [←count,sum_const,nsmul_eq_mul,Nat.mul_comm] at total
  exact pop.trans total

/-- A common bound on the full target fibers for at least half of the actual complex
sources also bounds the number of distinct real outputs for all sufficiently large levels. -/
theorem eventual_image_of_exceptions (d M j₀ : ℕ) (ex : ∀ j≥j₀,SourceExceptions j d M) :
    ∃ r₀ : ℕ,∀ r≥r₀,
      (32*(7^r)^4 ≤ ((rotated r ×ˢ rotated r).filter
        (fun p=>((blocks r ×ˢ blocks r).filter (fun z=>key z=key p)).card≤M)).card) ∧
      (32*(7^r)^4≤M*(image₂ Q (input r) (input r)).card) ∧
      ((input r).card^2≤18*M*(image₂ Q (input r) (input r)).card) := by
  refine ⟨max j₀ (50*d)+1,?_⟩
  intro r hr
  obtain ⟨j,rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : r≠0)
  have h := population_of_exceptions j d M (by omega) (ex j (by omega))
  exact ⟨h,absolute_image_of_population (j+1) M h,full_fiber_image (j+1) M h⟩

end SplitRigidity.UROP.Balanced
