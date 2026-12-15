/-!
# Basic: the ordered-field interface

Everything in this development is proved for an arbitrary ordered field `α`
(so it applies to `Rat` and to any model of the reals), using only core Lean
(`Lean.Grind` algebra classes).  No Mathlib, no axioms beyond the standard three.
-/

namespace MadelungLean

/-- Ordered field of characteristic zero, built only from core classes. -/
class OrdField (α : Type) extends Lean.Grind.Field α, LE α, LT α,
    Std.IsLinearOrder α, Std.LawfulOrderLT α, Lean.Grind.OrderedRing α,
    Lean.Grind.IsCharP α 0

variable {α : Type} [OrdField α]

theorem mul_pos' {a b : α} (ha : 0 < a) (hb : 0 < b) : 0 < a * b :=
  Lean.Grind.OrderedRing.mul_pos ha hb

theorem mul_nonneg' {a b : α} (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a * b := by
  rcases Std.le_iff_lt_or_eq.mp ha with h | h
  · rcases Std.le_iff_lt_or_eq.mp hb with h2 | h2
    · exact Std.le_of_lt (mul_pos' h h2)
    · subst h2; grind
  · subst h; grind

theorem sq_nonneg' (a : α) : 0 ≤ a * a := by
  rcases Std.lt_trichotomy a 0 with h | h | h
  · have : 0 < (-a) * (-a) := mul_pos' (by grind) (by grind)
    grind
  · subst h; grind
  · exact Std.le_of_lt (mul_pos' h h)

theorem sq_pos' {a : α} (h : a ≠ 0) : 0 < a * a := by
  rcases Std.lt_trichotomy a 0 with h1 | h1 | h1
  · have : 0 < (-a) * (-a) := mul_pos' (by grind) (by grind)
    grind
  · exact absurd h1 h
  · exact mul_pos' h1 h1

end MadelungLean
