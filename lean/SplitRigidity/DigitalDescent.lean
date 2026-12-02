import SplitRigidity.UROPTransferFamily
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics
import Mathlib.Data.Nat.ModEq
open Finset
open scoped Classical BigOperators
noncomputable section
namespace SplitRigidity.UROP.Digital

def cleared (N : ℕ) (x y : ℕ) : ℤ := ((x:ℤ)-y)^3+(N:ℤ)^2*(x+y)
def image (N : ℕ) (D : Finset ℕ) := image₂ (cleared N) D D

theorem scale_real (N x y : ℕ) (pos : 0<N) :
    (N:ℝ)^3*(((x:ℝ)/N-y/N)^3+(x/N+y/N))=cleared N x y := by
  have h : (N:ℝ)≠0 := by exact_mod_cast pos.ne'
  simp only [cleared,Int.cast_add,Int.cast_mul,Int.cast_pow,Int.cast_sub,Int.cast_natCast]
  field_simp [h]

theorem renormalize (m n r x y : ℕ) :
    cleared (m*n) (r+m*x) (r+m*y)=2*(r:ℤ)*(m*n:ℕ)^2+(m:ℤ)^3*cleared n x y := by
  simp only [cleared,Nat.cast_mul,Nat.cast_add];ring

theorem image_rescale_le (m n r : ℕ) (hm : 0<m) (E D : Finset ℕ)
    (inside : ∀ x∈E,r+m*x∈D) : (image n E).card≤(image (m*n) D).card := by
  let f := fun z : ℤ => 2*(r:ℤ)*(m*n:ℕ)^2+(m:ℤ)^3*z
  have h : (m:ℤ)^3 ≠ 0 := pow_ne_zero _ (by exact_mod_cast hm.ne')
  have inj : Function.Injective f := fun x y e => mul_left_cancel₀ h (add_left_cancel e)
  rw [←card_image_of_injective (image n E) inj]
  apply card_le_card
  intro v hv
  obtain ⟨z,hz,rfl⟩ := mem_image.mp hv
  obtain ⟨x,hx,y,hy,rfl⟩ := mem_image₂.mp hz
  exact mem_image₂.mpr ⟨_,inside x hx,_,inside y hy,renormalize m n r x y⟩

/-- If each step pays its fiber bound or passes to a large congruence class,
at most T descents are possible at the stated population threshold. -/
theorem bounded_descent (smooth : ℕ→Prop) (L K : ℝ) (Lpos : 0<L) (Kge : 1≤K)
    (β : ℝ) (βpos : 0<β)
    (step : ∀ n,0<n → smooth n → ∀ E : Finset ℕ, E⊆range n →
      (E.card:ℝ)^2≤2*L*(image n E).card ∨
        ∃ m,0<m ∧ smooth m ∧ (m:ℝ)≤(n:ℝ)^β ∧ ∃ E' : Finset ℕ,E'⊆range m ∧
          (E.card:ℝ)≤K*E'.card ∧ (image m E').card≤(image n E).card)
    (N T : ℕ) (Np : 0<N) (hN : smooth N) (D : Finset ℕ) (digits : D⊆range N)
    (population : K^T*(N:ℝ)^(β^T)<D.card) :
    (D.card:ℝ)^2≤2*L*K^(2*T)*(image N D).card := by
  let W : ℝ := (image N D).card
  let P := fun j => ∃ n,0<n ∧ smooth n ∧ (n:ℝ)≤(N:ℝ)^(β^j) ∧
    ∃ E : Finset ℕ, E⊆range n ∧ (D.card:ℝ)≤K^j*E.card ∧ (image n E).card≤(image N D).card
  by_contra! bad
  have kp : 0<K := zero_lt_one.trans_le Kge
  have run : ∀ j, j≤T → P j := by
    intro j lim
    induction j with
    | zero => exact ⟨N,Np,hN,by simp,D,digits,by simp,le_rfl⟩
    | succ j ih =>
      obtain ⟨n,np,hn,rate,E,hE,size,sub⟩ := ih (by omega)
      rcases step n np hn E hE with large|smaller
      · exfalso
        have upper : (K^j)^2≤K^(2*T) := by
          rw [←pow_mul,Nat.mul_comm j 2]
          exact pow_le_pow_right₀ Kge (by omega)
        have card : (D.card:ℝ)^2≤(K^j*E.card)^2 := pow_le_pow_left₀ (Nat.cast_nonneg _) size 2
        have cut : (E.card:ℝ)^2 ≤ 2*L*W :=
          large.trans (mul_le_mul_of_nonneg_left (show ((image n E).card:ℝ)≤W by dsimp [W];exact_mod_cast sub) (by positivity))
        rw [mul_pow] at card
        have b := (mul_le_mul_of_nonneg_left cut (sq_nonneg (K^j))).trans
          (mul_le_mul_of_nonneg_right upper (show 0≤2*L*W by dsimp [W];positivity))
        change 2*L*K^(2*T)*W<(D.card:ℝ)^2 at bad
        nlinarith only [card,b,bad]
      · obtain ⟨m,mp,hm,shrink,E',hE',retain,sub'⟩ := smaller
        refine ⟨m,mp,hm,?_,E',hE',?_,sub'.trans sub⟩
        · apply shrink.trans
          rw [pow_succ,Real.rpow_mul (Nat.cast_nonneg N)]
          exact Real.rpow_le_rpow (Nat.cast_nonneg _) rate βpos.le
        · rw [pow_succ,mul_assoc]
          exact size.trans (mul_le_mul_of_nonneg_left retain (pow_nonneg kp.le j))
  obtain ⟨n,_,_,nr,E,hd,hcard,_⟩ := run T le_rfl
  have cap : E.card≤n := (card_le_card hd).trans_eq (card_range n)
  exact population.not_ge (hcard.trans (mul_le_mul_of_nonneg_left
    ((show (E.card:ℝ)≤n by exact_mod_cast cap).trans nr) (pow_nonneg kp.le T)))

end SplitRigidity.UROP.Digital
