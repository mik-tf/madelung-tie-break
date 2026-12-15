import MadelungLean.Basic
/-!
# Lemma C (Laguerre inequality), Appendix A.2

For a real-rooted polynomial with simple roots and `0 < γ ≤ 1`:
`C'^2 - γ C C'' > 0` at every point.  Polynomials are represented by their root
list; value, first and second derivative are given by the Leibniz recursion.
-/
namespace MadelungLean
variable {α : Type} [OrdField α]

/-- value, first and second derivative at `x` of `∏ (x - r)`. -/
def jet (x : α) : List α → α × α × α
  | [] => (1, 0, 0)
  | r :: rs =>
    let q := jet x rs
    ((x - r) * q.1, q.1 + (x - r) * q.2.1, 2 * q.2.1 + (x - r) * q.2.2)

def Pv (x : α) (rs : List α) : α := (jet x rs).1
def P1 (x : α) (rs : List α) : α := (jet x rs).2.1
def P2 (x : α) (rs : List α) : α := (jet x rs).2.2

/-- `P'^2 - P P''` -/
def Sv (x : α) (rs : List α) : α := P1 x rs * P1 x rs - Pv x rs * P2 x rs

theorem Pv_cons (x r : α) (rs : List α) : Pv x (r :: rs) = (x - r) * Pv x rs := rfl
theorem P1_cons (x r : α) (rs : List α) :
    P1 x (r :: rs) = Pv x rs + (x - r) * P1 x rs := rfl
theorem P2_cons (x r : α) (rs : List α) :
    P2 x (r :: rs) = 2 * P1 x rs + (x - r) * P2 x rs := rfl

theorem Sv_cons (x r : α) (rs : List α) :
    Sv x (r :: rs) = Pv x rs * Pv x rs + ((x - r) * (x - r)) * Sv x rs := by
  unfold Sv; rw [P1_cons, Pv_cons, P2_cons]; grind

theorem Sv_nil (x : α) : Sv x ([] : List α) = 0 := by
  unfold Sv P1 Pv P2 jet; grind

/-- The value of the product is nonzero off the roots. -/
theorem Pv_ne_zero (x : α) : ∀ rs : List α, (∀ r ∈ rs, x ≠ r) → Pv x rs ≠ 0
  | [], _ => by unfold Pv jet; grind
  | r :: rs, h => by
    rw [Pv_cons]
    have h1 : x - r ≠ 0 := by
      have := h r (by simp); grind
    have h2 := Pv_ne_zero x rs (fun r' hr' => h r' (by simp [hr']))
    intro hz
    grind

theorem Sv_nonneg (x : α) : ∀ rs : List α, 0 ≤ Sv x rs
  | [] => by rw [Sv_nil]; grind
  | r :: rs => by
    rw [Sv_cons]
    have h1 := sq_nonneg' (Pv x rs)
    have h2 := mul_nonneg' (sq_nonneg' (x - r)) (Sv_nonneg x rs)
    grind

/-- Strict positivity of `P'^2 - P P''` for a nonempty list of distinct roots. -/
theorem Sv_pos (x : α) : ∀ rs : List α, rs ≠ [] → rs.Nodup → 0 < Sv x rs
  | [], h, _ => absurd rfl h
  | r :: rs, _, hnd => by
    rw [Sv_cons]
    have hsn := Sv_nonneg x rs
    by_cases hx : x - r = 0
    · -- x = r: P(rs)(r) is a product of nonzero differences
      have hne : ∀ r' ∈ rs, x ≠ r' := by
        intro r' hr' hxr
        have : r ∉ rs := (List.nodup_cons.mp hnd).1
        have : r = r' := by grind
        subst this; grind
      have h1 := sq_pos' (Pv_ne_zero x rs hne)
      grind
    · by_cases hrs : rs = []
      · subst hrs
        have : Pv x ([] : List α) = 1 := by unfold Pv jet; grind
        rw [this, Sv_nil]; grind
      · have hp := Sv_pos x rs hrs (List.nodup_cons.mp hnd).2
        have h2 := mul_pos' (sq_pos' hx) hp
        have h1 := sq_nonneg' (Pv x rs)
        grind

/-- **Lemma C (Laguerre inequality).**  For `C = β ∏ (x - rᵢ)` with simple roots and
`0 < γ ≤ 1`, `C'^2 - γ C C'' > 0` everywhere. -/
theorem laguerre (x β γ : α) (rs : List α) (hne : rs ≠ []) (hnd : rs.Nodup)
    (hβ : β ≠ 0) (hγ0 : 0 < γ) (hγ1 : γ ≤ 1) :
    0 < (β * P1 x rs) * (β * P1 x rs) - γ * ((β * Pv x rs) * (β * P2 x rs)) := by
  have hS := Sv_pos x rs hne hnd
  have hb := sq_pos' hβ
  have hq := sq_nonneg' (P1 x rs)
  have h1 : 0 ≤ (1 - γ) * (P1 x rs * P1 x rs) := mul_nonneg' (by grind) hq
  have h2 : 0 < γ * Sv x rs := mul_pos' hγ0 hS
  have h3 : 0 < (β * β) * ((1 - γ) * (P1 x rs * P1 x rs) + γ * Sv x rs) :=
    mul_pos' hb (by grind)
  unfold Sv at h3
  grind

end MadelungLean
