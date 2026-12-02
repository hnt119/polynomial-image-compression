import SplitRigidity.Channel
import Mathlib.Analysis.Complex.Basic

open scoped BigOperators Classical
open Finset IsLocalRing
noncomputable section
namespace SplitRigidity.Spectrum
variable {S : Type*} [CommRing S] [Fintype S] [IsLocalRing S] [Fintype (ResidueField S)]
local notation "q" => (Fintype.card (ResidueField S) : ℝ)

/-- The complex conditional expectation of Lemma 18, over the same uniform units. -/
def complexChannel (A B : Sˣ) (f : S→ℂ) (x:S) : ℂ :=
  (Fintype.card Sˣ : ℝ)⁻¹ • ∑ w : Sˣ,f ((A:S)*w*x+(B:S)*w^2)

omit [IsLocalRing S] [Fintype (ResidueField S)] in
private theorem components (A B : Sˣ) (f:S→ℂ) (x:S) :
    (complexChannel A B f x).re = quadraticChannel A B (fun t => (f t).re) x ∧
    (complexChannel A B f x).im = quadraticChannel A B (fun t => (f t).im) x := by
  simp [complexChannel, quadraticChannel,Complex.re_sum,Complex.im_sum]

omit [CommRing S] [IsLocalRing S] [Fintype (ResidueField S)] in
private theorem norm_sum (h:S→ℂ) :
    ∑ t,‖h t‖^2 = (∑ t,(h t).re^2) + ∑ t,(h t).im^2 := by
  rw [←sum_add_distrib]
  apply sum_congr rfl
  intro t _
  rw [Complex.sq_norm,Complex.normSq_apply,pow_two,pow_two]

/-- On complex mean-zero functions the squared norm is at most 2q/(q-1)². -/
theorem complexChannel_upper (A B : Sˣ) (h2 : (2:ResidueField S)≠0) (f:S→ℂ) (hf : ∑ t,f t=0) :
    ∑ x,‖complexChannel A B f x‖^2 ≤ (2*q/(q-1)^2)*∑ x,‖f x‖^2 := by
  have hr : ∑ t,(f t).re=0 := by rw [←Complex.re_sum,hf,Complex.zero_re]
  have hi : ∑ t,(f t).im=0 := by rw [←Complex.im_sum,hf,Complex.zero_im]
  rw [norm_sum,norm_sum,mul_add]
  simp_rw [(components A B f _).1,(components A B f _).2]
  exact add_le_add (quadraticChannel_upper _ _ h2 _ hr) (quadraticChannel_upper _ _ h2 _ hi)

/-- The upper bound is attained by a nonzero complex test of mean zero. -/
theorem complexChannel_attains (A B : Sˣ) (h2 : (2:ResidueField S)≠0)
    (hq : 3<Fintype.card (ResidueField S)) :
    ∃ f:S→ℂ, (∑ t,f t)=0 ∧ 0<(∑ t,‖f t‖^2) ∧
      (∑ x,‖complexChannel A B f x‖^2) = (2*q/(q-1)^2)*∑ x,‖f x‖^2 := by
  obtain ⟨g,hg,hp,he⟩ := quadraticChannel_attains A B h2 hq
  let f (t:S) : ℂ := g t
  have hn : (∑ t,‖f t‖^2) = ∑ t,(g t)^2 := by simp [f,Real.norm_eq_abs,sq_abs]
  refine ⟨f,by simp [f,←Complex.ofReal_sum,hg],hn ▸ hp,?_⟩
  rw [hn, norm_sum]
  simp_rw [(components A B f _).1,(components A B f _).2]
  simpa [f,quadraticChannel] using he

end SplitRigidity.Spectrum
