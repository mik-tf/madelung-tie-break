import MadelungLean.DiffAlg
/-!
# Gegenbauer recurrence and ODE (fact G1)

`Ct a x n` is `n! * C_n^{(a/2)}(x)`, defined by the division-free three-term recurrence
`Ct n = (2n+a-2) x Ct(n-1) - (n-1)(n+a-2) Ct(n-2)`, `Ct 0 = 1`, `Ct 1 = a x`.
We prove, inside an abstract differential ring (no calculus), the differentiated
recurrence `Ct_D_rec`.  The Gegenbauer ODE of Appendix A.1,
`z Ct'' - (a+1) x Ct' + n (n+a) Ct = 0` with `z = 1 - x^2`, is not proved here: it
enters `lemmaB` as the named hypotheses `ode` and `ode'`.
-/
namespace MadelungLean
variable {R : Type} [Lean.Grind.CommRing R]

def Ct (a x : R) : Nat → R
  | 0 => 1
  | 1 => a * x
  | n + 2 => (2 * nc (n + 2) + a - 2) * x * Ct a x (n + 1)
              - nc (n + 1) * (nc (n + 2) + a - 2) * Ct a x n

theorem Ct_D_rec (d : Der R) (a x : R) (hx : d.D x = 1) (ha : d.D a = 0) (n : Nat) :
    d.D (Ct a x (n + 2)) =
      (2 * nc (n + 2) + a - 2) * (Ct a x (n + 1) + x * d.D (Ct a x (n + 1)))
        - nc (n + 1) * (nc (n + 2) + a - 2) * d.D (Ct a x n) := by
  have e : Ct a x (n + 2) = (2 * nc (n + 2) + a - 2) * x * Ct a x (n + 1)
              - nc (n + 1) * (nc (n + 2) + a - 2) * Ct a x n := rfl
  have h3 : d.D (2:R) = 0 := by
    have : (2:R) = 1 + 1 := by grind
    rw [this, d.add, d.one]; grind
  have h1 : d.D (nc (n + 2) : R) = 0 := d.nc_zero (n + 2)
  have h2 : d.D (nc (n + 1) : R) = 0 := d.nc_zero (n + 1)
  have h4 : d.D (nc (n + 2) + a : R) = 0 := by rw [d.add, h1, ha]; grind
  rw [e, d.sub, d.mul, d.mul, d.mul, d.mul, d.sub, d.add, d.sub, d.mul, h4, h3, h1, h2, ha, hx]
  grind

end MadelungLean
