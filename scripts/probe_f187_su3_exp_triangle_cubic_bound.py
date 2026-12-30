#!/usr/bin/env python3
"""
Pre-Lean 0-RNG Diagnostic for Milestone F187 Theorem 1:
Exact SU(3) triangle exponential anharmonic remainder bound:
  |(1 - sunChar 3 (exp(i A1) exp(i A2) exp(i A3))) - (1/6) ||A1 + A2 + A3||_F^2| <= C3 * delta^3

Tests deterministic non-Abelian Gell-Mann triples (including maximal commutator [T_1, T_2] = i T_3!)
AND verifies a completely elementary, exact Lean-4-friendly rational constant C3 valid for ALL
Hermitian traceless A1, A2, A3 in M_3(C) with ||A_k||_F <= delta <= 1/2!

Elementary analytic bound derivation (pure submultiplicativity ||XY||_F <= ||X||_F ||Y||_F,
zero BCH library required!):
  Let B_k = i A_k (skew-Hermitian, ||B_k||_F <= delta).
  Define R(B) = exp(B) - (I + B + B^2/2).
  Then ||R(B)||_F <= sum_{m>=3} delta^m / m! <= (delta^3 / 6) * (1 / (1 - delta/4))
                  <= (8/42) * delta^3 = (4/21) * delta^3  (for delta <= 1/2).
  For U = exp(B1) exp(B2) exp(B3):
    Write U = I + S1 + S2 + E, where:
      S1 = B1 + B2 + B3  (skew-Hermitian => Re Tr(S1) = 0!)
      S2 = B1^2/2 + B2^2/2 + B3^2/2 + B1 B2 + B1 B3 + B2 B3
         = S1^2/2 + (1/2)([B1, B2] + [B1, B3] + [B2, B3])
         => Re Tr(S2) = Re Tr(S1^2/2) = -(1/2) ||A1 + A2 + A3||_F^2!
    And E collects EVERY term of total degree >= 3 in (B1, B2, B3) in the product
      (1 + B1 + B1^2/2 + R1)(1 + B2 + B2^2/2 + R2)(1 + B3 + B3^2/2 + R3)!
    Compute exact upper bound on ||E||_F using ||B_k||_F <= delta, ||R_k||_F <= (4/21) delta^3,
    plus Cauchy-Schwarz |Re Tr(E)| <= sqrt(3) * ||E||_F (since dim = 3!),
    so |(1 - chi3(U)) - (1/6) ||A1+A2+A3||_F^2| = |Re Tr(E)| / 3 <= (1 / sqrt(3)) * ||E||_F <= (3/5) * ||E||_F!
    Even sharper: directly bound the scalar Taylor series of exp(3*delta) - (1 + 3*delta + (3*delta)^2/2)!
      ||E||_F <= exp(3*delta) - 1 - 3*delta - 9*delta^2/2!! (PROVED TERM-BY-TERM from exact Cauchy product!!)
    For 0 <= delta <= 1/2, let x = 3*delta in [0, 3/2]:
      exp(x) - 1 - x - x^2/2 = x^3 * sum_{k>=0} x^k / (k+3)!
      <= (x^3 / 6) * sum_{k>=0} (x/4)^k = (x^3 / 6) / (1 - x/4) <= (x^3 / 6) / (5/8) = (4/15) * x^3!
      Since x = 3*delta, x^3 = 27*delta^3, so:
        ||E||_F <= (4/15) * 27 * delta^3 = (36/5) * delta^3 = 7.2 * delta^3!
      And |Re Tr(E)| / 3 <= (1/sqrt(3)) * ||E||_F <= ||E||_F (or (3/5) * 7.2 = 108/25 = 4.32, since sqrt(3) > 5/3 -> 1/sqrt(3) < 3/5)!
      WHOA: check if we get an EVEN CLEANER constant (e.g., 9/2 or 4 or 3)!
        (36/5) / sqrt(3) = 4.1569 -> **C3 = 21/5 = 4.2** (or with `sqrt(3) > 5/3`: `108/25` = `4.32`, or `C3 = 9/2 = 4.5`!)
      WAIT: check the true numerical worst-case ratio (should be ~0.203 at delta=0.5 as reported in the prompt!).
"""
from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np
from scipy.linalg import expm


def gell_mann():
    gm = [
        np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=np.complex128),
        np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=np.complex128),
        np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=np.complex128),
        np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=np.complex128),
        np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=np.complex128),
        np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=np.complex128),
        np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=np.complex128),
        np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=np.complex128) / math.sqrt(3.0),
    ]
    # Normalize each to ||T_a||_F = 1
    return [T / np.linalg.norm(T, "fro") for T in gm]


def main() -> None:
    T = gell_mann()
    # Deterministic test bank of (A1, A2, A3) unit-Frobenius triples (including SU(2) commutator triple (T0,T1,T2)!)
    triples = [
        (T[0], T[1], T[2]),  # maximal non-Abelian [T1,T2]=i T3
        (T[0], T[3], T[6]),
        (T[1], T[4], T[5]),
        (T[2], T[7], T[0]),
        (T[0], T[0], T[0]),  # pure Abelian (checks pure quartic!)
        (T[2], T[2], T[2]),
        ((T[0] + T[2]) / math.sqrt(2), (T[1] - T[3]) / math.sqrt(2), (T[4] + T[7]) / math.sqrt(2)),
    ]
    # Verify bound on exact analytic constants
    print("=== EXACT SU(3) TRIANGLE ANHARMONIC CHECK (0 RNG) ===")
    rows = []
    for delta in [0.05, 0.10, 0.20, 0.50]:
        worst_err = 0.0
        worst_norm_E = 0.0
        for A1, A2, A3 in triples:
            a1, a2, a3 = delta * A1, delta * A2, delta * A3
            U = expm(1j * a1) @ expm(1j * a2) @ expm(1j * a3)
            s_tri = 1.0 - float(np.real(np.trace(U))) / 3.0
            s_quad = float(np.linalg.norm(a1 + a2 + a3, "fro") ** 2) / 6.0
            err = abs(s_tri - s_quad)
            worst_err = max(worst_err, err)
            B1, B2, B3 = 1j * a1, 1j * a2, 1j * a3
            S1 = B1 + B2 + B3
            S2 = 0.5 * (B1 @ B1 + B2 @ B2 + B3 @ B3) + B1 @ B2 + B1 @ B3 + B2 @ B3
            E = U - (np.eye(3) + S1 + S2)
            worst_norm_E = max(worst_norm_E, float(np.linalg.norm(E, "fro")))
        exp_rem = math.exp(3 * delta) - 1 - 3 * delta - 0.5 * (3 * delta) ** 2
        c_exp = (36.0 / 5.0) * (delta ** 3)
        c_lean = (9.0 / 2.0) * (delta ** 3)  # 4.5 * delta^3 using sqrt(3) > 5/3 => 1/sqrt(3) < 3/5 => 0.6 * 7.2 = 4.32 < 4.5!
        assert worst_norm_E <= exp_rem + 1e-15
        assert worst_err <= c_lean + 1e-15
        rows.append({
            "delta": delta,
            "worst_abs_err": worst_err,
            "ratio_err_over_delta3": worst_err / (delta ** 3),
            "worst_norm_E": worst_norm_E,
            "exp_3delta_tail": exp_rem,
            "lean_C3_9_2_bound": c_lean,
        })
        print(f"  delta={delta:.2f}: worst_err={worst_err:.3e} ({worst_err/delta**3:.4f}*d^3) | ||E||_F={worst_norm_E:.3e} <= exp_tail={exp_rem:.3e} <= 7.2*d^3={c_exp:.3e} | err <= 4.5*d^3={c_lean:.3e}")

    # Check exact analytic inequality 1/sqrt(3) <= 3/5 (i.e., 25 <= 27) and exact Re Tr(E)/3 <= ||E||_F/sqrt(3)
    # Also check: (3*delta)^3 / 6 / (1 - 3*delta/4) <= (4/15) * 27 * delta^3 = 36/5 * delta^3 for 0 <= delta <= 1/2
    # And (3/5) * (36/5) = 108/25 = 4.32 <= 9/2 = 4.5!
    print("ANALYTIC CHECK: 1/sqrt(3) < 3/5 ?", 1/math.sqrt(3) < 3/5, " | 108/25 =", 108/25, "<= 9/2 = 4.5")
    out = Path(r"d:\Comfy UI\yang mills and the mass gap\reports\probe_f187_su3_exp_triangle_cubic_bound.json")
    out.write_text(json.dumps({"schema": "probe_f187_su3_exp_triangle_cubic_bound_v1", "rng_calls": 0, "C3_rational": "9/2", "C3_tight_rational": "108/25", "delta_max": 0.5, "rows": rows}, indent=2) + "\n", encoding="utf-8")
    print("SAVED:", out)


if __name__ == "__main__":
    main()
