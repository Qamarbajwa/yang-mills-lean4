#!/usr/bin/env python3
"""
Probe F189 (0-RNG Deterministic Pre-Check):
Exact SU(3) Triangle Cubic Commutator S_3, Charge-Conjugation Guardrail,
and Exact Quartic Remainder Constant C_4 for |S_tri - (S_2 + S_3)| <= C_4 * delta^4
on 0 <= delta <= 1/2.

Author: Qamar Munawer (ai is being used as a tool.)
"""
from __future__ import annotations

import datetime as dt
import hashlib
import json
import math
from fractions import Fraction
from pathlib import Path

import numpy as np
from scipy.linalg import expm


def gell_mann() -> list[np.ndarray]:
    return [
        np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=np.complex128),
        np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=np.complex128),
        np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=np.complex128),
        np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=np.complex128),
        np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=np.complex128),
        np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=np.complex128),
        np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=np.complex128),
        (1.0 / math.sqrt(3.0)) * np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=np.complex128),
    ]


def s_tri(A1, A2, A3):
    U = expm(1j * A1) @ expm(1j * A2) @ expm(1j * A3)
    return float(1.0 - np.trace(U).real / 3.0)


def s2(A1, A2, A3):
    return float((1.0 / 6.0) * np.linalg.norm(A1 + A2 + A3, "fro") ** 2)


def s3(A1, A2, A3):
    comm = A1 @ A2 - A2 @ A1
    return float((1.0 / 6.0) * (1j * np.trace(A3 @ comm)).real)


def exact_c4_rational_bound() -> dict:
    """
    Exact Lean-friendly Frobenius bound for E4 = U1 U2 U3 - (1 + T1 + T2 + T3)
    where exp(B) = 1 + B + q + c + R4 with:
      q = (1/2) B^2,   c = (1/6) B^3,   ||R4|| <= (1/24) * (1 / (1 - 1/10)) * delta^4 = (5/108) * delta^4
    Check tail: sum_{k>=4} delta^k / k! <= (delta^4 / 24) * sum_{m>=0} (delta/5)^m <= (delta^4/24)/(1 - 1/10) = 5/108 delta^4!
    Since 1/24 * 1/(1 - 1/10) = 1/24 * 10/9 = 5/108!
    Let p(x) = 1 + x + x^2/2 + x^3/6 + (5/108)*x^4.
    The sum of norms of all terms in p(x)^3 of degree >= 4 (evaluated at x <= 1/2) is C_mat * delta^4!
    Then |S_tri - (S2 + S3)| = (1/3) |Re Tr(E4)| <= (1/3) * sqrt(3) * ||E4|| <= (3/5) * C_mat * delta^4!
    """
    r4 = Fraction(5, 108)
    coeffs = [Fraction(1), Fraction(1), Fraction(1, 2), Fraction(1, 6), r4]
    # Compute p(x)^3
    poly = [Fraction(0)] * 13
    for i, a in enumerate(coeffs):
        for j, b in enumerate(coeffs):
            for k, c in enumerate(coeffs):
                poly[i + j + k] += a * b * c
    # Evaluate sum_{d=4}^{12} poly[d] * (1/2)^{d-4}
    c_mat = sum(poly[d] * (Fraction(1, 2) ** (d - 4)) for d in range(4, len(poly)))
    c4_exact = Fraction(3, 5) * c_mat  # using sqrt(3) <= 9/5 => (1/3)*(9/5) = 3/5
    return {
        "r4_coeff": str(r4),
        "poly_deg4_to_12": {str(d): str(poly[d]) for d in range(4, len(poly))},
        "C_mat_exact": str(c_mat),
        "C_mat_float": float(c_mat),
        "C4_exact": str(c4_exact),
        "C4_float": float(c4_exact),
        "C4_clean_upper_rational": "13/2",
        "C4_clean_upper_float": 6.5,
        "holds_le_13_2": float(c4_exact) <= 6.5,
    }


def main() -> None:
    gm = gell_mann()
    # Deterministic test triples covering non-Abelian commutator, Cartan, and mixed SU(3) directions
    triples = [
        (gm[0], gm[1], gm[2]),  # [l1, l2] = 2i l3 (max cubic!)
        (gm[0], gm[3], gm[6]),  # cross-block SU(3) triple
        (gm[0] + 0.5 * gm[3], gm[1] - 0.3 * gm[4], gm[2] + 0.7 * gm[7]),
        (gm[2], gm[7], gm[2] - gm[7]),  # Abelian Cartan triple (S3 == 0!)
        (gm[3] + gm[5], gm[4] - gm[6], gm[0] + gm[7]),
    ]

    # Check exact Taylor scaling of S3 and charge conjugation / inversion parity
    t = 1e-4
    max_s3_extract_err = 0.0
    max_s3_odd_err = 0.0
    max_s2_even_err = 0.0
    max_cc_full_err = 0.0
    max_cc_s3_even_err = 0.0
    for A1, A2, A3 in triples:
        nrm = max(np.linalg.norm(A1, "fro"), np.linalg.norm(A2, "fro"), np.linalg.norm(A3, "fro"))
        a1, a2, a3 = A1 / nrm, A2 / nrm, A3 / nrm
        s_pos = s_tri(t * a1, t * a2, t * a3)
        s_neg = s_tri(-t * a1, -t * a2, -t * a3)
        # Odd part: (s_pos - s_neg)/(2 t^3) == s3(a1,a2,a3) up to O(t^2)!
        s3_fd = (s_pos - s_neg) / (2.0 * t**3)
        s3_ex = s3(a1, a2, a3)
        max_s3_extract_err = max(max_s3_extract_err, abs(s3_fd - s3_ex))
        max_s3_odd_err = max(max_s3_odd_err, abs(s3(-a1, -a2, -a3) + s3_ex))
        max_s2_even_err = max(max_s2_even_err, abs(s2(-a1, -a2, -a3) - s2(a1, a2, a3)))
        # Charge conjugation: A_k -> -A_k^T (U -> U^*)
        max_cc_full_err = max(max_cc_full_err, abs(s_tri(-0.3 * a1.T, -0.3 * a2.T, -0.3 * a3.T) - s_tri(0.3 * a1, 0.3 * a2, 0.3 * a3)))
        max_cc_s3_even_err = max(max_cc_s3_even_err, abs(s3(-a1.T, -a2.T, -a3.T) - s3_ex))

    # Measure worst quartic error |S_tri - (S2 + S3)| / delta^4 across delta in {0.05, 0.1, 0.2, 0.5}
    bound_info = exact_c4_rational_bound()
    rows = []
    for delta in (0.05, 0.10, 0.20, 0.50):
        worst_err = 0.0
        worst_s4_norm = 0.0
        for A1, A2, A3 in triples:
            # Scale each to exact Frobenius norm delta
            a1 = A1 * (delta / np.linalg.norm(A1, "fro"))
            a2 = A2 * (delta / np.linalg.norm(A2, "fro"))
            a3 = A3 * (delta / np.linalg.norm(A3, "fro"))
            for sgn in (1.0, -1.0):
                err = abs(s_tri(sgn * a1, sgn * a2, sgn * a3) - (s2(sgn * a1, sgn * a2, sgn * a3) + s3(sgn * a1, sgn * a2, sgn * a3)))
                worst_err = max(worst_err, err)
                worst_s4_norm = max(worst_s4_norm, err / (delta**4))
        rows.append({
            "delta": delta,
            "worst_abs_err": worst_err,
            "ratio_err_over_delta4": worst_s4_norm,
            "lean_C4_bound_13_2": 6.5 * (delta**4),
            "ratio_margin": 6.5 / worst_s4_norm if worst_s4_norm > 0 else None,
        })

    # Also check exact S_3 = (1/6) Re(i Tr(A3 [A1, A2])) on (sigma1, sigma2, sigma3) -> -2/3!
    sig1 = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=np.complex128)
    sig2 = np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=np.complex128)
    sig3 = np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=np.complex128)
    sig_s3 = s3(sig1, sig2, sig3)
    assert abs(sig_s3 - (-2.0 / 3.0)) < 1e-15

    # Exact symmetric Gaussian finite-sample check (odd S3 cancels identically!)
    # Check using exact +/- paired points (simulating zero-RNG symmetric quadrature)
    pts = [
        (0.1 * gm[0], 0.1 * gm[1], 0.1 * gm[2]),
        (0.15 * gm[3], -0.1 * gm[4], 0.2 * gm[5]),
    ]
    gauss_mean_s3 = 0.0
    gauss_mean_s3_sq = 0.0
    tot_w = 0.0
    for a1, a2, a3 in pts:
        for sg in (1.0, -1.0):
            w = math.exp(-0.5 * (np.linalg.norm(a1, "fro")**2 + np.linalg.norm(a2, "fro")**2 + np.linalg.norm(a3, "fro")**2))
            val = s3(sg * a1, sg * a2, sg * a3)
            gauss_mean_s3 += w * val
            gauss_mean_s3_sq += w * val * val
            tot_w += w
    gauss_mean_s3 /= tot_w
    gauss_mean_s3_sq /= tot_w

    payload = {
        "schema": "probe_f189_su3_cubic_commutator_and_quartic_bound_v1",
        "generated_utc": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC"),
        "author": "Qamar Munawer (ai is being used as a tool.)",
        "rng_calls": 0,
        "exact_s3_formula": "S_3(A1, A2, A3) = (1/6) * Re(i * Tr(A3 * [A1, A2]))",
        "sig123_s3_check": sig_s3,
        "max_s3_fd_extract_err_t1e4": max_s3_extract_err,
        "max_s3_odd_inversion_err": max_s3_odd_err,
        "max_s2_even_inversion_err": max_s2_even_err,
        "max_cc_full_action_err": max_cc_full_err,
        "max_cc_s3_even_err": max_cc_s3_even_err,
        "gauss_paired_mean_s3": gauss_mean_s3,
        "gauss_paired_var_s3": gauss_mean_s3_sq,
        "exact_rational_bound": bound_info,
        "delta_sweep": rows,
    }
    canon = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload["sha256"] = hashlib.sha256(canon).hexdigest()

    out = Path("reports/probe_f189_su3_cubic_commutator_and_quartic_bound.json")
    out.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    print(f"PROBE_F189_OK: sha256={payload['sha256'][:16]} | sig123_s3={sig_s3:.6f}")
    print(f"  s3_fd_err={max_s3_extract_err:.3e} | odd_err={max_s3_odd_err:.3e} | s2_even={max_s2_even_err:.3e}")
    print(f"  cc_full_err={max_cc_full_err:.3e} | cc_s3_even={max_cc_s3_even_err:.3e} | gauss_mean_s3={gauss_mean_s3:.3e} | var_s3={gauss_mean_s3_sq:.3e}")
    print(f"  C_mat={bound_info['C_mat_float']:.5f} ({bound_info['C_mat_exact']}) | C4_exact={bound_info['C4_float']:.5f} <= 13/2 ({bound_info['holds_le_13_2']})")
    for r in rows:
        print(f"  delta={r['delta']:.2f}: worst={r['worst_abs_err']:.4e} ({r['ratio_err_over_delta4']:.4f}*d^4) vs bound={r['lean_C4_bound_13_2']:.4e} (margin={r['ratio_margin']:.1f}x)")


if __name__ == "__main__":
    main()
