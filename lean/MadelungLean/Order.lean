import MadelungLean.Laguerre
/-!
# Theorem 1 (D_j > 0), Theorem 2 (H_l > 0), finite spline order, tie-break assembly
-/
namespace MadelungLean
variable {α : Type} [OrdField α]

/-- Theorem 1: the closed form `D_j = coef * z^m * Q_j` is positive, where
`Q_j = C'^2 - gamma C C''` with `C = beta * prod (x - r)` real simple roots. -/
theorem D_pos (x β γ coef zm : α) (rs : List α) (hne : rs ≠ []) (hnd : rs.Nodup)
    (hβ : β ≠ 0) (hγ0 : 0 < γ) (hγ1 : γ ≤ 1) (hc : 0 < coef) (hz : 0 < zm) :
    0 < coef * zm * ((β * P1 x rs) * (β * P1 x rs) - γ * ((β * Pv x rs) * (β * P2 x rs))) :=
  mul_pos' (mul_pos' hc hz) (laguerre x β γ rs hne hnd hβ hγ0 hγ1)

/-- Theorem 2: `H_l = D_{2l} + D_{2l+1} > 0`. -/
theorem H_pos {d0 d1 : α} (h0 : 0 < d0) (h1 : 0 < d1) : 0 < d0 + d1 := by grind

/-- Finite spline order (Karamata / integration by parts, discrete form):
`E_p h - E_q h = b*H(0) + sum w_i H(t_i)`; strictly positive when `b ≥ 0`, `w_i ≥ 0`,
`H ≥ 0` at the knots and `H(t_k) > 0` for a knot with `w_k > 0`. -/
def splineGap (b H0 : α) : List (α × α) → α
  | [] => b * H0
  | (w, Ht) :: rest => w * Ht + splineGap b H0 rest

theorem splineGap_nonneg (b H0 : α) (hb : 0 ≤ b) (h0 : 0 ≤ H0) :
    ∀ ks : List (α × α), (∀ k ∈ ks, 0 ≤ k.1 ∧ 0 ≤ k.2) → 0 ≤ splineGap b H0 ks
  | [], _ => by simp only [splineGap]; exact mul_nonneg' hb h0
  | (w, Ht) :: rest, h => by
      have hk := h (w, Ht) (by simp)
      have := splineGap_nonneg b H0 hb h0 rest (fun k hk' => h k (by simp [hk']))
      have := mul_nonneg' hk.1 hk.2
      simp only [splineGap]; grind

theorem splineGap_pos (b H0 : α) (hb : 0 ≤ b) (h0 : 0 ≤ H0) :
    ∀ ks : List (α × α), (∀ k ∈ ks, 0 ≤ k.1 ∧ 0 ≤ k.2) →
      (∃ k ∈ ks, 0 < k.1 ∧ 0 < k.2) → 0 < splineGap b H0 ks
  | [], _, ⟨k, hk, _⟩ => by simp at hk
  | (w, Ht) :: rest, h, ⟨k, hk, hkp⟩ => by
      have hh := h (w, Ht) (by simp)
      have hr := splineGap_nonneg b H0 hb h0 rest (fun k hk' => h k (by simp [hk']))
      simp only [splineGap]
      rcases List.mem_cons.mp hk with e | e
      · subst e
        have := mul_pos' hkp.1 hkp.2
        grind
      · have ih := splineGap_pos b H0 hb h0 rest (fun k hk' => h k (by simp [hk'])) ⟨k, e, hkp⟩
        have := mul_nonneg' hh.1 hh.2
        grind

/-- Slope order from Hellmann-Feynman: `Z'_l = Z_N * E_l h`. -/
theorem slope_lt {ZN El El1 : α} (hZ : 0 < ZN) (hE : El1 < El) : ZN * El1 < ZN * El := by
  have := mul_pos' hZ (show 0 < El - El1 by grind)
  grind

/-- First-order crossing: if the expansions `Z_l = ZN + e s_l + e^2 r_l` hold with
`|r| <= M` and the slope gap is `>= delta > 0`, then for `0 < e` and `2 M e < delta`
level `l+1` lies strictly below level `l`. -/
theorem crossing {ZN s s1 r r1 M δ e : α} (he : 0 < e) (hδ : δ ≤ s - s1)
    (hr : r1 - r ≤ 2 * M) (hsmall : 2 * M * e < δ) :
    ZN + e * s1 + e * e * r1 < ZN + e * s + e * e * r := by
  have h1 : 0 < e * (s - s1 - 2 * M * e) := mul_pos' he (by grind)
  have h2 : 0 ≤ e * e * (2 * M + (r - r1)) := mul_nonneg' (mul_nonneg' (by grind) (by grind)) (by grind)
  grind

/-- Chain: a strict step at every level below `L` gives the full lower-n-first order. -/
theorem chain (Z : Nat → α) (L : Nat) (h : ∀ l, l < L → Z (l + 1) < Z l) :
    ∀ l m, l < m → m ≤ L → Z m < Z l := by
  intro l m hlm
  induction m with
  | zero => omega
  | succ m ih =>
    intro hm
    have hs := h m (by omega)
    rcases Nat.lt_or_ge l m with hl | hl
    · have := ih hl (by omega); grind
    · have : l = m := by omega
      subst this; exact hs

end MadelungLean
