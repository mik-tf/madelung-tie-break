# Lean 4 development

A Lean 4 development of the exact algebra behind Lemmas B and C and Theorems 1 and 2 of the paper. Lean v4.36.0 (see `lean-toolchain`), core library only, no Mathlib. No `sorry`, no `native_decide`, no new `axiom`. The statements are proved over an abstract ordered field (`OrdField`) and an abstract derivation on a commutative ring (`Der`, Leibniz rule only): no calculus and no real analysis are formalized.

## Build and check

```
lake build MadelungLean MadelungLean.Axioms
lake env leanchecker MadelungLean MadelungLean.Axioms MadelungLean.Basic MadelungLean.DiffAlg MadelungLean.Gegenbauer MadelungLean.Laguerre MadelungLean.Order
```

`lake build` compiles everything in seconds on a build host; building `MadelungLean.Axioms` prints the axioms of every headline theorem: only `propext`, `Classical.choice` and `Quot.sound`. `leanchecker` replays the compiled proofs in an independent kernel.

## Files

- `MadelungLean/Basic.lean`: the class `OrdField` and the sign lemmas `mul_pos'`, `mul_nonneg'`, `sq_nonneg'`, `sq_pos'`.
- `MadelungLean/DiffAlg.lean`: the derivation `Der` and its rules (`Der.neg`, `Der.sub`, `Der.one`, `Der.pow`, `Der.nc_zero`, `Der.nc_mul`); `lemmaB` is Lemma B in scaled, division-free form.
- `MadelungLean/Gegenbauer.lean`: the scaled Gegenbauer polynomials `Ct` by their three-term recurrence and the differentiated recurrence `Ct_D_rec`.
- `MadelungLean/Laguerre.lean`: value and derivatives of a product of linear factors (`jet`, `Pv`, `P1`, `P2`) and `laguerre`, Lemma C: `C'^2 - gamma C C'' > 0` for simple real zeros and `0 < gamma <= 1`.
- `MadelungLean/Order.lean`: `D_pos` (Theorem 1), `H_pos` (Theorem 2), the discrete integration by parts `splineGap_nonneg`, `splineGap_pos`, the first-order crossing `slope_lt`, `crossing`, and `chain` (consecutive levels give the full lower-n-first order).
- `MadelungLean/Axioms.lean`: `#print axioms` for every headline theorem.

## What is assumed

- The Gegenbauer equation (G1) and its derivative enter `lemmaB` as the named hypotheses `ode` and `ode'`; they are not derived from the recurrence here.
- That the zeros of C are real and simple (Szego) is the hypothesis `rs.Nodup` on an explicit list of roots; the positive prefactors (K_j > 0, tau_j > 0) are hypotheses of `D_pos`.
- Not formalized: the Tonelli step from D_j to the expectations, Hellmann-Feynman and Kato analyticity (Theorem 3), the interval certificate of Corollary 4, Proposition 5 and Lemma D.
