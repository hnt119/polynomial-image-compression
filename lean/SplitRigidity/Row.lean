import SplitRigidity.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Dynamics.Newton
import Mathlib.RingTheory.HopkinsLevitzki
import Mathlib.GroupTheory.Index
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination

open scoped BigOperators

namespace SplitRigidity.Row

noncomputable section
open Finset IsLocalRing Polynomial

variable {F : Type*} [Field F] [Fintype F]

def smoothRows (t : F) : Finset F := by
  classical
  exact univ.filter fun x => ∃ y : F, y ≠ 0 ∧ y^2 - x^2 = t

/-- The field count, uniformly in the target, with the simple column derivative retained. -/
theorem smoothRows_count (h2 : (2 : F) ≠ 0) (t : F) :
    Fintype.card F ≤ 2 * (smoothRows t).card + 3 := by
  classical
  let E := univ.filter fun p : F × F => p.2^2 - p.1^2 = t
  let pars := (univ : Finset F).erase 0
  let pt (a : F) : F × F := ((t/a-a)/2, (t/a+a)/2)
  have hp : pars.card ≤ E.card := by
    apply card_le_card_of_injOn pt
    · intro a ha
      have ha0 : a ≠ 0 := (mem_erase.mp ha).1
      change pt a ∈ E
      apply mem_filter.mpr
      refine ⟨mem_univ _, ?_⟩
      change ((t/a+a)/2)^2 - ((t/a-a)/2)^2 = t
      field_simp [h2, ha0]
      ring
    · intro a _ b _ hab
      have recovery (a : F) : (pt a).2 - (pt a).1 = a := by
        dsimp [pt]
        generalize t/a = z
        field_simp [h2]
        ring
      rw [← recovery a, hab, recovery]
  let bad := E.filter fun p => p.2 = 0
  let good := E.filter fun p => p.2 ≠ 0
  have hbad : bad.card ≤ 2 := by
    by_cases he : bad.Nonempty
    · obtain ⟨p, hp⟩ := he
      refine (card_le_card (t := {p, (-p.1,p.2)}) ?_).trans card_le_two
      intro z hz
      obtain ⟨hpE,hp0⟩ := mem_filter.mp hp
      obtain ⟨hzE,hz0⟩ := mem_filter.mp hz
      have hpEq := (mem_filter.mp hpE).2
      have hzEq := (mem_filter.mp hzE).2
      have heq : z.1^2 = p.1^2 := by
        simp only [hp0, hz0, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true,
          zero_pow, zero_sub] at hpEq hzEq
        exact neg_injective (hzEq.trans hpEq.symm)
      rcases sq_eq_sq_iff_eq_or_eq_neg.mp heq with h | h
      · exact mem_insert_self _ _ |> fun hn => (Prod.ext h (hz0.trans hp0.symm)) ▸ hn
      · exact mem_insert_of_mem (mem_singleton.mpr (Prod.ext h (hz0.trans hp0.symm)))
    · simp [not_nonempty_iff_eq_empty.mp he]
  have hgood : good.card ≤ 2 * (smoothRows t).card := by
    apply card_le_mul_card_image_of_maps_to (f := Prod.fst)
    · intro p hp
      obtain ⟨hpE,hp0⟩ := mem_filter.mp hp
      exact mem_filter.mpr ⟨mem_univ _, p.2, hp0, (mem_filter.mp hpE).2⟩
    · intro x _
      let U := good.filter (fun p : F × F => p.1 = x)
      change U.card ≤ 2
      by_cases hU : U.Nonempty
      · obtain ⟨p,hp⟩ := hU
        refine (card_le_card (t := {p, (p.1,-p.2)}) ?_).trans card_le_two
        intro z hz
        obtain ⟨hzG,hzx⟩ := mem_filter.mp hz
        obtain ⟨hpG,hpx⟩ := mem_filter.mp hp
        have hzE := (mem_filter.mp (mem_filter.mp hzG).1).2
        have hpE := (mem_filter.mp (mem_filter.mp hpG).1).2
        rw [hzx] at hzE
        rw [hpx] at hpE
        have heq : z.2^2 = p.2^2 := by linear_combination hzE - hpE
        rcases sq_eq_sq_iff_eq_or_eq_neg.mp heq with h | h
        · exact mem_insert.mpr (Or.inl (Prod.ext (hzx.trans hpx.symm) h))
        · exact mem_insert_of_mem (mem_singleton.mpr (Prod.ext (hzx.trans hpx.symm) h))
      · simp [not_nonempty_iff_eq_empty.mp hU]
  have hsplit : bad.card + good.card = E.card :=
    E.filter_card_add_filter_neg_card_eq_card (fun p => p.2 = 0)
  have hpars : pars.card = Fintype.card F - 1 := by simp [pars]
  omega

def form {S : Type*} [CommRing S] (a b c x y : S) : S := a*x^2 + b*x*y + c*y^2

def goodRows (a b c t : F) : Finset F := by
  classical
  exact univ.filter fun x => ∃ y : F, 2*c*y+b*x ≠ 0 ∧ form a b c x y = t

/-- Complete the square in each fixed row and transport the field count back
to the original Cartesian coordinates. -/
theorem goodRows_count (h2 : (2 : F) ≠ 0) (a b c d t : F) (hc : c ≠ 0) (hd : d ≠ 0)
    (hdisc : d^2 = b^2-4*a*c) : Fintype.card F ≤ 2*(goodRows a b c t).card+3 := by
  classical
  let row (u : F) := (2*c*u)/d
  have dx (u : F) : d * row u = 2*c*u := by dsimp [row]; field_simp
  suffices hm : (smoothRows (t/c)).card ≤ (goodRows a b c t).card by
    have hl := smoothRows_count h2 (t/c)
    omega
  apply card_le_card_of_injOn row
  · intro u hu
    obtain ⟨v, hv, hnorm⟩ := (mem_filter.mp (show u ∈ smoothRows (t/c) from hu)).2
    let x := row u
    let y := v - b*x/(2*c)
    have hy : 2*c*y + b*x = 2*c*v := by dsimp [y]; field_simp; ring
    have hx : d*x=2*c*u := dx _
    have hel : 4*c*form a b c x y = (2*c*y+b*x)^2 - (d*x)^2 := by
      rw [mul_pow d, hdisc]
      unfold form
      ring
    change row u ∈ goodRows a b c t
    refine mem_filter.mpr ⟨mem_univ _, y, ?_, ?_⟩
    · change 2*c*y+b*x ≠ 0
      rw [hy]
      exact mul_ne_zero (mul_ne_zero h2 hc) hv
    · change form a b c x y = t
      have hscale : (4 : F)*c ≠ 0 := by
        rw [show (4 : F) = 2*2 by norm_num]
        exact mul_ne_zero (mul_ne_zero h2 h2) hc
      apply mul_left_cancel₀ hscale
      calc
        4*c*form a b c x y = (2*c*v)^2-(2*c*u)^2 := by rw [hel,hy,hx]
        _ = 4*c*(c*(v^2-u^2)) := by ring
        _ = 4*c*t := by rw [hnorm]; field_simp
  · intro u _ v _ heq
    apply mul_left_cancel₀ (mul_ne_zero h2 hc)
    rw [← dx u, ← dx v, heq]

variable {S : Type*} [CommRing S] [Fintype S] [IsLocalRing S]

/-- Every residue-field solution with nonzero column derivative lifts for the specified
row and target. In a finite local ring the maximal ideal is nilpotent, so polynomial
Newton lifting terminates after finitely many iterations. -/
theorem lift_row (a b c x t : S) (v : ResidueField S)
    (hv : 2*residue S c*v + residue S b * residue S x ≠ 0)
    (heq : form (residue S a) (residue S b) (residue S c) (residue S x) v = residue S t) :
    ∃ y : S, form a b c x y = t ∧ residue S y = v := by
  obtain ⟨y₀, rfl⟩ := Ideal.Quotient.mk_surjective v
  let P : S[X] := C (a*x^2-t) + C (b*x)*X + C c*X^2
  have hev (y : S) : aeval y P = form a b c x y - t := by simp [P,form]; ring
  have hder (y : S) : aeval y P.derivative = 2*c*y+b*x := by
    simp [P, derivative_add, derivative_mul, derivative_pow]; ring
  have hz : residue S (aeval y₀ P) = 0 := by
    rw [hev, map_sub]
    apply sub_eq_zero.mpr
    simpa [form] using heq
  have hn : IsNilpotent (aeval y₀ P) := by
    have hI := (isArtinianRing_iff_isNilpotent_maximalIdeal S).mp inferInstance
    apply mem_nilradical.mp
    exact ((Ideal.FG.isNilpotent_iff_le_nilradical (IsNoetherian.noetherian _)).mp hI)
      ((residue_eq_zero_iff _).mp hz)
  have hu : IsUnit (aeval y₀ P.derivative) := by
    apply (residue_ne_zero_iff_isUnit _).mp
    simpa [hder] using hv
  obtain ⟨y, ⟨hsub, hry⟩, _⟩ := Polynomial.existsUnique_nilpotent_sub_and_aeval_eq_zero hn hu
  refine ⟨y, sub_eq_zero.mp ((hev y).symm.trans hry), ?_⟩
  have hy := hsub.map (residue S)
  rw [map_sub, isNilpotent_iff_eq_zero, sub_eq_zero] at hy
  exact hy.symm

def representedRows (a b c t : S) : Finset S := by
  classical
  exact univ.filter fun x => ∃ y : S, form a b c x y = t

private def fiberSize (S : Type*) [CommRing S] [Fintype S] [IsLocalRing S] : ℕ := by
  classical
  exact (univ.filter fun x : S => residue S x = 0).card

open scoped Classical in
private theorem residue_preimage_card (U : Finset (ResidueField S)) :
    (univ.filter fun x : S => residue S x ∈ U).card = U.card * fiberSize S := by
  classical
  rw [← sum_card_fiberwise_eq_card_filter univ U (residue S)]
  apply sum_const_nat
  intro z _
  exact AddMonoidHom.card_fiber_eq_of_mem_range (residue S)
    (Ideal.Quotient.mk_surjective z) (Ideal.Quotient.mk_surjective 0)

/-- Lemma 19 for any finite local ring, hence for any positive-depth finite DVR quotient.
The hypotheses on c and d are stated in the actual residue field. -/
theorem row_density [Fintype (ResidueField S)] (a b c t : S) (d : ResidueField S)
    (h2 : (2 : ResidueField S) ≠ 0) (hc : residue S c ≠ 0) (hd : d ≠ 0)
    (hdisc : d^2 = (residue S b)^2 - 4 * residue S a * residue S c) :
    ((Fintype.card (ResidueField S) : ℝ) - 3) / (2 * Fintype.card (ResidueField S))
      ≤ ((representedRows a b c t).card : ℝ) / Fintype.card S := by
  classical
  let U := goodRows (residue S a) (residue S b) (residue S c) (residue S t)
  let q := Fintype.card (ResidueField S)
  let m := fiberSize S
  have hU : q ≤ 2*U.card+3 := goodRows_count h2 _ _ _ d _ hc hd hdisc
  have hS : Fintype.card S = q*m := by
    simpa [q,m] using (residue_preimage_card (S := S) univ)
  have hpre : U.card*m ≤ (representedRows a b c t).card := by
    rw [show U.card*m = (univ.filter fun x : S => residue S x ∈ U).card from
      (residue_preimage_card (S := S) U).symm]
    apply card_le_card
    intro x hx
    obtain ⟨v,hv,heq⟩ := (mem_filter.mp (mem_filter.mp hx).2).2
    obtain ⟨y,hy,-⟩ := lift_row a b c x t v hv heq
    exact mem_filter.mpr ⟨mem_univ _,y,hy⟩
  have hq : (0:ℝ) < q := by exact_mod_cast (Fintype.card_pos (α := ResidueField S))
  have hSpos : (0:ℝ) < Fintype.card S := by exact_mod_cast (Fintype.card_pos (α := S))
  have hUreal : (q:ℝ) ≤ 2*(U.card:ℝ)+3 := by exact_mod_cast hU
  have hSreal : (Fintype.card S:ℝ) = (q:ℝ)*m := by exact_mod_cast hS
  change ((q:ℝ)-3)/(2*q) ≤ _
  calc
    ((q:ℝ)-3)/(2*q) ≤ (U.card:ℝ)/q := by
      apply (div_le_div_iff₀ (by linarith : (0:ℝ)<2*q) hq).mpr
      calc
        ((q:ℝ)-3)*q ≤ (2*(U.card:ℝ))*q := mul_le_mul_of_nonneg_right (by linarith) hq.le
        _ = _ := by ring
    _ = ((U.card:ℝ)*m)/Fintype.card S := by
      apply (div_eq_div_iff hq.ne' hSpos.ne').mpr
      rw [hSreal]
      ring
    _ ≤ _ := div_le_div_of_nonneg_right (by exact_mod_cast hpre) hSpos.le

/-- A nonzero square root of the discriminant in the residue field supplies the
two unit linear factors with unit difference in the original ring. -/
theorem split_units (a b c : S) (ha : IsUnit a) (hc : IsUnit c) (d : ResidueField S)
    (h2 : (2 : ResidueField S) ≠ 0) (hd : d ≠ 0)
    (hdisc : d^2 = (residue S b)^2 - 4 * residue S a * residue S c) :
    ∃ u v : Sˣ, IsUnit ((u:S) - v) ∧
      ∀ x y, form a b c x y = a * (x-u*y) * (x-v*y) := by
  let Δ := b^2 - 4*a*c
  obtain ⟨D,hDs,hDr⟩ := lift_row (S := S) 0 0 1 0 Δ d
    (by simpa using mul_ne_zero h2 hd) (by simpa [form,Δ] using hdisc)
  have hD : D^2 = Δ := by simpa [form] using hDs
  have hDu : IsUnit D := (residue_ne_zero_iff_isUnit _).mp (hDr ▸ hd)
  have h2S : IsUnit (2:S) := (residue_ne_zero_iff_isUnit _).mp (by simpa only [map_ofNat] using h2)
  let u := (↑((h2S.mul ha).unit⁻¹) : S) * (-b+D)
  let v := (↑((h2S.mul ha).unit⁻¹) : S) * (-b-D)
  have hmul (w : S) : (2*a) * ((↑((h2S.mul ha).unit⁻¹) : S)*w) = w := by
    have hz : (2*a)*(↑((h2S.mul ha).unit⁻¹) : S) = 1 := (h2S.mul ha).unit.val_inv
    rw [← mul_assoc, hz, one_mul]
  have hu : (2*a)*u = -b+D := hmul _
  have hv : (2*a)*v = -b-D := hmul _
  have hsum : a*(u+v) = -b := by
    apply h2S.mul_left_cancel
    linear_combination hu + hv
  have hprod : a*u*v = c := by
    apply (h2S.mul (h2S.mul ha)).mul_left_cancel
    calc
      (2*(2*a))*(a*u*v) = ((2*a)*u)*((2*a)*v) := by ring
      _ = _ := by rw [hu,hv]; dsimp [Δ] at hD; linear_combination -hD
  have hdiff : a*(u-v)=D := by
    apply h2S.mul_left_cancel
    linear_combination hu - hv
  have hdiffunit := ((Commute.all a (u-v)).isUnit_mul_iff.mp (hdiff ▸ hDu)).2
  have hprodunit := (Commute.all (a*u) v).isUnit_mul_iff.mp (hprod ▸ hc)
  have huu := ((Commute.all a u).isUnit_mul_iff.mp hprodunit.1).2
  have hvu := hprodunit.2
  refine ⟨huu.unit,hvu.unit,?_, ?_⟩
  · simpa only [huu.unit_spec, hvu.unit_spec] using hdiffunit
  · intro x y
    rw [huu.unit_spec,hvu.unit_spec]
    unfold form
    linear_combination (x*y)*hsum - y^2*hprod

end
end SplitRigidity.Row
