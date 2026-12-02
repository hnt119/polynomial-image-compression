import SplitRigidity.LocalImage
import SplitRigidity.FieldFibers

/-! Lemma 7. Smooth rows control each atom from the spread of residue products. -/
open Finset IsLocalRing
open scoped BigOperators Classical
noncomputable section
namespace SplitRigidity.ResidueStability

private theorem terminal_arithmetic {q v z e : ℝ} (hq : 19 ≤ q) (he : 0≤e)
    (small : e ≤ 1/(4*q^2)) (vmax : q*v ≤ 1+3*q^2*e)
    (row : z*(1-v) ≤ (q-1)*(1/q-3*q*e) + 2*(1+e-q*(1/q-3*q*e))) :
    z-1 ≤ 4*q^2*e := by
  have qp : 0<q := by linarith
  have es : 4*q^2*e≤1 := by
    have := (le_div_iff₀ (show 0<4*q^2 by positivity)).mp small
    nlinarith only [this]
  have vsmall : q*v≤7/4 := by linarith only [vmax,es]
  have den : 0<1-v := by
    by_contra! bad
    nlinarith only [mul_le_mul_of_nonneg_left (show 1≤v by linarith) qp.le,vsmall,hq]
  have row' : z*(1-v) ≤ 1-1/q+(2+3*q*(q+1))*e := by
    calc
      _ ≤ _ := row
      _ = _ := by field_simp;ring
  by_contra! bad
  have prod := mul_lt_mul_of_pos_right (show 1+4*q^2*e<z by linarith only [bad]) den
  have np : 0 ≤ q^2-13*q-2 := by
    nlinarith only [mul_nonneg (sub_nonneg.mpr hq) qp.le,hq]
  have vr : v ≤ 1/q+3*q*e := by
    apply le_of_mul_le_mul_left _ qp
    calc
      _ ≤ _ := vmax
      _ = _ := by field_simp
  nlinarith only [prod,row',vr,mul_le_mul_of_nonneg_right vsmall (show 0≤4*q*e by positivity),
    mul_nonneg np he]

private theorem l1_of_atom_ceiling {X : Type*} [Fintype X] [Nonempty X] (α : Law X)
    (C : ℝ) (hC : 0≤C) (bound : ∀ x,(Fintype.card X:ℝ)*α.weight x-1 ≤ C) :
    l1 α.weight (uniformOn Set.univ) ≤ 2*C := by
  classical
  let N : ℝ := Fintype.card X
  have pos : 0<N := by dsimp [N];positivity
  have h (x) : |α.weight x-1/N| ≤ 2*C/N-(α.weight x-1/N) := by
    have b : α.weight x ≤ (C+1)/N := (le_div_iff₀ pos).mpr (by linarith only [bound x])
    apply abs_le.mpr
    constructor
    · linarith only [div_nonneg (show 0≤2*C by positivity) pos.le]
    · rw [add_div] at b
      rw [mul_div_assoc];linarith only [b]
  have H := sum_le_sum (s:=univ) (fun x _ => h x)
  rw [sum_sub_distrib,sum_sub_distrib,α.total] at H
  simpa [l1,uniformOn,N,one_div,pos.ne',Fintype.card_ne_zero,div_eq_mul_inv,
    mul_comm,mul_left_comm,mul_assoc] using H

private theorem product_interval {K : Type*} [Fintype K] [Nonempty K] (A B : Law K)
    (e : ℝ) (spread : ∀ u v : K×K,A.weight u.1*B.weight u.2-A.weight v.1*B.weight v.2≤3*e)
    (x y : K) :
    let q : ℝ := Fintype.card K
    1/q-3*q*e ≤ q*(A.weight x*B.weight y) ∧ q*B.weight y ≤ 1+3*q^2*e := by
  classical
  let q : ℝ := Fintype.card K
  let w (u : K×K) := A.weight u.1*B.weight u.2
  have qp : 0<q := by dsimp [q];positivity
  have total : ∑ u,w u = 1 := by
    rw [Fintype.sum_prod_type];simp only [w,←mul_sum,B.total,mul_one,A.total]
  have const (a : ℝ) : (∑ _u : K×K,a) = q^2*a := by
    simp [q,Fintype.card_prod,pow_two]
  have lo (u : K×K) := sum_le_sum (s:=univ) (fun v _ =>
    show w v ≤ w u+3*e by linarith only [spread v u])
  have hi (u : K×K) := sum_le_sum (s:=univ) (fun v _ =>
    show w u-3*e ≤ w v by linarith only [spread u v])
  constructor
  · have L := lo (x,y)
    rw [const,total] at L
    apply le_of_mul_le_mul_left _ qp
    change q*(1/q-3*q*e)≤q*(q*w (x,y))
    rw [mul_sub, mul_one_div_cancel qp.ne']
    nlinarith only [L]
  · have atom (i : K) : w (i,y) ≤ 1/q^2+3*e := by
      have H := hi (i,y)
      rw [const,total] at H
      have := (le_div_iff₀ (show 0<q^2 by positivity)).mpr (show (w (i,y)-3*e)*q^2 ≤ 1 by linarith only [H])
      linarith only [this]
    have b := sum_le_sum (s:=univ) (fun i _ => atom i)
    change (∑ i,A.weight i*B.weight y)≤∑ _i:K,(1/q^2+3*e) at b
    rw [←sum_mul,A.total,one_mul,sum_const,card_univ,nsmul_eq_mul] at b
    change B.weight y ≤ q*(1/q^2+3*e) at b
    calc
      _ ≤ q*(q*(1/q^2+3*e)) := mul_le_mul_of_nonneg_left b qp.le
      _ = _ := by field_simp;ring

variable {R : Type*} [CommRing R] [Fintype R] [IsLocalRing R] [Fintype (ResidueField R)]
local notation "K" => ResidueField R
local notation "ρ" => residue R

/-- The row with x fixed loses just one critical column residue. Its smooth
target capacities dominate all the other masses, with multiplicity at most two. -/
private theorem row_ceiling (h2 : (2:K)≠0) (hq : 19≤Fintype.card K)
    (a b c : R) (d : K) (hc : ρ c≠0) (hd : d≠0) (disc : d^2=(ρ b)^2-4*ρ a*ρ c)
    (α β : Law R) (e : ℝ) (sumE : phi (Row.form a b c) α.weight β.weight=1+e)
    (small : e≤1/(4*(Fintype.card K:ℝ)^2))
    (spread : ∀ u v : K×K, residueMass α.weight u.1*residueMass β.weight u.2-
      residueMass α.weight v.1*residueMass β.weight v.2≤3*e) (x : R) :
    (Fintype.card R:ℝ)*α.weight x-1 ≤ 4*(Fintype.card K:ℝ)^2*e := by
  classical
  let q : ℝ := Fintype.card K
  let N : ℝ := Fintype.card R
  let A := residueLaw α
  let B := residueLaw β
  let W := residueCapacity (Row.form a b c) α.weight β.weight
  let baseline := 1/q-3*q*e
  let g := Row.form (ρ a) (ρ b) (ρ c) (ρ x)
  let critical : K := -(ρ b*ρ x)/(2*ρ c)
  let U := univ.erase critical
  have sumW : ∑ t,W t=1+e := (sum_residueCapacity ..).trans sumE
  have Q : (19:ℝ)≤q := by dsimp [q];exact_mod_cast hq
  have he : 0≤e := by linarith only [spread (0,0) (0,0)]
  have interval := product_interval A B e spread
  have lower (t : K) : baseline ≤ W t := by
    obtain ⟨p,hp,hf⟩ := FieldWeights.field_fiber_punctured h2 hq (ρ a) (ρ b) (ρ c) d hc hd disc t
    have inn : A.weight p.1*B.weight p.2 ≤ FieldWeights.punctured
        (fun u : K×K => Row.form (ρ a) (ρ b) (ρ c) u.1 u.2)
        (FieldWeights.pairWeight A.weight B.weight) t := FieldWeights.le_maxOn (FieldWeights.pairWeight A.weight B.weight)
      (mem_filter.mpr ⟨mem_erase.mpr ⟨hp,mem_univ _⟩,hf⟩)
    exact (interval p.1 p.2).1.trans ((mul_le_mul_of_nonneg_left inn (show 0≤q by positivity)).trans
      (punctured_capacity a b c (disc ▸ pow_ne_zero 2 hd) α.weight β.weight t))
  have row (v : K) (hv : v∈U) : N*α.weight x*B.weight v ≤ W (g v) := by
    have good : 2*ρ c*v+ρ b*ρ x≠0 := by
      intro crit
      apply (mem_erase.mp hv).1
      apply (eq_div_iff (mul_ne_zero h2 hc)).mpr
      linear_combination crit
    have one := smooth_row_bound a b c x v good α.weight β.weight
    exact (mul_assoc ..).le.trans (mul_le_mul_of_nonneg_left one (show 0≤N by positivity))
  have cap (t : K) : (U.filter (fun v=>g v=t)).card≤2 := by
    have count := FieldFibers.row_cap h2 (ρ a) (ρ b) (ρ c) hc {t} (ρ x)
    have mem : U.filter (fun v => g v=t) ⊆
        univ.filter (fun v => Row.form (ρ a) (ρ b) (ρ c) (ρ x) v∈({t}:Finset K)) := by
      intro v hv
      exact mem_filter.mpr ⟨mem_univ _,mem_singleton.mpr (mem_filter.mp hv).2⟩
    have deg : Ferrers.rowDegree (fun u v => Row.form (ρ a) (ρ b) (ρ c) u v∈({t}:Finset K)) (ρ x)=
        (univ.filter (fun v => Row.form (ρ a) (ρ b) (ρ c) (ρ x) v∈({t}:Finset K))).card := by
      apply congrArg Finset.card;ext v;simp
    rw [deg,card_singleton,mul_one] at count
    exact (card_le_card mem).trans count
  have excess := Spectrum.sum_le_twice_of_fibers U g (fun t=> W t-baseline)
    (fun t=>sub_nonneg.mpr (lower t)) cap
  have charge := sum_le_sum row
  have sumB : ∑ v ∈ U,B.weight v = 1-B.weight critical := by
    have eq := sum_erase_add univ B.weight (mem_univ critical)
    rw [B.total] at eq;linarith only [eq]
  have countU : (U.card:ℝ)=q-1 := by simp [U,q,Nat.cast_sub Fintype.card_pos]
  rw [←mul_sum,sumB] at charge
  change (∑ v∈U,(W (g v)-baseline)) ≤ 2*(∑ t,(W t-baseline)) at excess
  rw [show (∑ v∈U,(W (g v)-baseline))=(∑ v∈U,W (g v))-(∑ _v∈U,baseline) from sum_sub_distrib _ _,
    show (∑ t,(W t-baseline))=(∑ t,W t)-(∑ _t:K,baseline) from sum_sub_distrib _ _,sumW] at excess
  simp only [sum_const,card_univ,nsmul_eq_mul] at excess
  rw [countU] at excess
  apply terminal_arithmetic Q he small (interval (ρ x) critical).2
  change N*α.weight x*(1-B.weight critical)≤(q-1)*baseline+2*(1+e-q*baseline)
  linarith only [charge,excess]

/-- Lemma 7 for any finite local ring with the stated split residue quadratic.
Taking the finite DVR quotient supplies the manuscript specialization. -/
theorem uniform_terminal (h2 : (2:K)≠0) (hq : 19≤Fintype.card K)
    (a b c : R) (d : K) (ha : ρ a≠0) (hc : ρ c≠0) (hd : d≠0)
    (disc : d^2=(ρ b)^2-4*ρ a*ρ c) (α β : Law R)
    (small : deficit (Row.form a b c) α.weight β.weight≤1/(4*(Fintype.card K:ℝ)^2))
    (spread : ∀ u v : K×K, residueMass α.weight u.1*residueMass β.weight u.2-
      residueMass α.weight v.1*residueMass β.weight v.2≤3*deficit (Row.form a b c) α.weight β.weight) :
    l1 α.weight (uniformOn Set.univ)+l1 β.weight (uniformOn Set.univ) ≤
      16*(Fintype.card K:ℝ)^2*deficit (Row.form a b c) α.weight β.weight := by
  let e := deficit (Row.form a b c) α.weight β.weight
  have se : phi (Row.form a b c) α.weight β.weight=1+e := by dsimp [e,deficit];ring
  have he : 0≤e := by linarith only [spread (0,0) (0,0)]
  have C : 0 ≤ 4*(Fintype.card K:ℝ)^2*e := by positivity
  have left := l1_of_atom_ceiling α _ C (row_ceiling h2 hq a b c d hc hd disc α β e se small spread)
  have swap : Row.form c b a = Function.swap (Row.form a b c) := by
    funext x y;unfold Row.form Function.swap;ring
  have se' : phi (Row.form c b a) β.weight α.weight=1+e := by
    simpa only [swap,phi,fiberMax_swap] using se
  have disc' : d^2=(ρ b)^2-4*ρ c*ρ a := by rw [disc];ring
  have spread' (u v : K×K) : residueMass β.weight u.1*residueMass α.weight u.2-
      residueMass β.weight v.1*residueMass α.weight v.2≤3*e := by
    simpa only [Prod.fst_swap,Prod.snd_swap,mul_comm] using spread u.swap v.swap
  have right := l1_of_atom_ceiling β _ C (row_ceiling h2 hq c b a d ha hd disc' β α e se' small spread')
  change _ ≤ 16*(Fintype.card K:ℝ)^2*e
  linarith only [left,right]

end SplitRigidity.ResidueStability
