import MadelungLean.Basic
/-!
# Differential-algebra layer: Lemma B of Appendix A.2

`Der R` is a derivation on a commutative ring.  All identities are proved by
formal Leibniz-rule algebra: no calculus, no analysis.
-/
namespace MadelungLean

/-- Natural-number cast defined by recursion (avoids `NatCast` instance diamonds). -/
def nc {R : Type} [Lean.Grind.CommRing R] : Nat → R
  | 0 => 0
  | n + 1 => nc n + 1

structure Der (R : Type) [Lean.Grind.CommRing R] where
  D : R → R
  add : ∀ a b, D (a + b) = D a + D b
  mul : ∀ a b, D (a * b) = D a * b + a * D b

variable {R : Type} [Lean.Grind.CommRing R]

theorem Der.neg (d : Der R) (a : R) : d.D (-a) = - d.D a := by
  have h := d.add a (-a)
  have h0 : d.D (0 : R) = 0 := by
    have := d.mul (0:R) 0
    grind
  have : a + -a = 0 := by grind
  rw [this, h0] at h
  grind

theorem Der.sub (d : Der R) (a b : R) : d.D (a - b) = d.D a - d.D b := by
  have : a - b = a + -b := by grind
  rw [this, d.add, d.neg]; grind

theorem Der.one (d : Der R) : d.D (1 : R) = 0 := by
  have := d.mul (1:R) 1
  grind

/-- Power rule. -/
theorem Der.pow (d : Der R) (a : R) (n : Nat) :
    d.D (a ^ (n + 1)) = nc (n + 1) * a ^ n * d.D a := by
  induction n with
  | zero => simp [nc]; grind
  | succ m ih =>
    have e1 : a ^ (m + 1 + 1) = a ^ (m + 1) * a := by grind
    rw [e1, d.mul, ih]
    have e2 : nc (m + 1 + 1) = (nc (m + 1) : R) + 1 := rfl
    rw [e2]
    have e3 : a ^ (m + 1) = a ^ m * a := by grind
    rw [e3]
    grind

theorem Der.nc_zero (d : Der R) (n : Nat) : d.D (nc n : R) = 0 := by
  induction n with
  | zero =>
    have := d.mul (0:R) 0
    show d.D (0:R) = 0
    grind
  | succ m ih =>
    show d.D ((nc m : R) + 1) = 0
    rw [d.add, ih, d.one]; grind

/-- Derivative of `k * a` for a constant integer `k`. -/
theorem Der.nc_mul (d : Der R) (n : Nat) (a : R) :
    d.D (nc n * a) = nc n * d.D a := by
  rw [d.mul, d.nc_zero]; grind

/-- **Lemma B** (scaled form, no division).  With `z = 1 - c^2`, `e+1` the paper's `e`,
`z C'' = 2 e c C' - tau C` (and its derivative), the quantity
`Γ = z^(e+2) ((e+1) C'^2 - e C C'')` satisfies
`Γ' = -2 (tau + (e+1) e) z^(e+1) C C'`. -/
theorem lemmaB (d : Der R) (c C τ : R) (e : Nat)
    (hc : d.D c = 1)
    (ode : (1 - c * c) * d.D (d.D C) = 2 * nc (e + 1) * c * d.D C - τ * C)
    (ode' : (1 - c * c) * d.D (d.D (d.D C)) - 2 * c * d.D (d.D C)
        = 2 * nc (e + 1) * d.D C + 2 * nc (e + 1) * c * d.D (d.D C) - τ * d.D C) :
    d.D ((1 - c * c) ^ (e + 2) *
          (nc (e + 1) * d.D C * d.D C - nc e * C * d.D (d.D C)))
      = -2 * (τ + nc (e + 1) * nc e) * (1 - c * c) ^ (e + 1) * C * d.D C := by
  have hz : d.D (1 - c * c) = -2 * c := by
    rw [d.sub, d.one, d.mul, hc]; grind
  have hp := d.pow (1 - c * c) e
  rw [hz] at hp
  have e2 : (1 - c * c) ^ (e + 2) = (1 - c * c) ^ (e + 1) * (1 - c * c) := by grind
  have e1 : (1 - c * c) ^ (e + 1) = (1 - c * c) ^ e * (1 - c * c) := by grind
  have hX : d.D (nc (e + 1) * d.D C * d.D C - nc e * C * d.D (d.D C))
      = nc (e + 1) * (d.D (d.D C) * d.D C + d.D C * d.D (d.D C))
        - nc e * (d.D C * d.D (d.D C) + C * d.D (d.D (d.D C))) := by
    rw [d.sub, d.mul, d.nc_mul, d.mul, d.nc_mul]
    grind
  have hs : nc (e + 2) = (nc (e + 1) : R) + 1 := rfl
  have hs1 : nc (e + 1) = (nc e : R) + 1 := rfl
  rw [e2, d.mul, d.mul, hp, hX]
  rw [e1] at *
  generalize (1 - c * c) ^ e = w at *
  generalize d.D (d.D (d.D C)) = C3 at *
  generalize d.D (d.D C) = C2 at *
  generalize d.D C = C1 at *
  rw [hs1] at *
  generalize (nc e : R) = m at *
  grind

end MadelungLean
