#!/usr/bin/env python3
"""
Probe 82 (YM332): Explicit Fin 8 x Fin 3 Gell-Mann Casimir Operator Sum,
Lie-Derivative Gradient Ceiling <= 4/27 across 3,000 Haar SU(3) matrices,
Cartan-Clock Gradient Norm 1/12, and Bakry-Emery Ratio 1/18 = 1/(2*3^2).
"""

from __future__ import annotations

import cmath
import json
import math
from pathlib import Path
import numpy as np


def gell_mann_generators() -> list[np.ndarray]:
    s3 = math.sqrt(3.0)
    lam1 = np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=complex)
    lam2 = np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=complex)
    lam3 = np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=complex)
    lam4 = np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=complex)
    lam5 = np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=complex)
    lam6 = np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=complex)
    lam7 = np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=complex)
    lam8 = np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=complex) / s3
    return [0.5 * lam for lam in (lam1, lam2, lam3, lam4, lam5, lam6, lam7, lam8)]


def run_probe_ym332() -> dict:
    rng = np.random.default_rng(20260332)
    T = gell_mann_generators()

    # 1. Orthonormality Tr(T_a T_b) = (1/2) delta_ab and Casimir sum_a T_a^2 = (4/3) I_3
    ortho_err = 0.0
    for a in range(8):
        for b in range(8):
            expected = 0.5 if a == b else 0.0
            ortho_err = max(ortho_err, abs(complex(np.trace(T[a] @ T[b])) - expected))

    casimir_op = sum((t @ t for t in T), np.zeros((3, 3), dtype=complex))
    casimir_err = float(np.max(np.abs(casimir_op - (4.0 / 3.0) * np.eye(3))))

    # 2. Lie-derivative gradient ceiling across 3,000 Haar SU(3) matrices
    max_grad_sq = 0.0
    max_casimir_formula_err = 0.0
    for _ in range(3000):
        Z = rng.standard_normal((3, 3)) + 1j * rng.standard_normal((3, 3))
        Q, R = np.linalg.qr(Z)
        Q = Q * np.diag(R) / np.abs(np.diag(R))
        U = Q / (np.linalg.det(Q) ** (1.0 / 3.0))

        # Full matrix Lie derivative L_{T_a} chi_3(U) = -(1/3) Im Tr(T_a U)
        grads = [-(1.0 / 3.0) * float(np.imag(np.trace(t @ U))) for t in T]
        grad_sq = float(sum(g * g for g in grads))
        max_grad_sq = max(max_grad_sq, grad_sq)

        # Compare with diagonalized eigenvalue formula sum_a -> (sum_{i<j}(s_i-s_j)^2)/54
        evals = np.linalg.eigvals(U)
        s = np.imag(evals)
        s0, s1, s2 = float(s[0]), float(s[1]), float(s[2])
        eig_grad_sq = ((s0 - s1) ** 2 + (s1 - s2) ** 2 + (s2 - s0) ** 2) / 54.0
        max_casimir_formula_err = max(max_casimir_formula_err, abs(grad_sq - eig_grad_sq))

    # 3. Exact Cartan clock matrix gradient norm = 1/12 and Bakry-Emery ratio = 1/18
    omega = cmath.exp(2j * math.pi / 3.0)
    U_cartan = np.diag([1.0 + 0j, omega, omega ** 2])
    cartan_grads = [-(1.0 / 3.0) * float(np.imag(np.trace(t @ U_cartan))) for t in T]
    cartan_grad_sq = float(sum(g * g for g in cartan_grads))
    bakry_emery_ratio = cartan_grad_sq / 1.5
    haar_var_re_chi3 = 1.0 / (2.0 * (3.0 ** 2))

    # Empirical Monte Carlo check of Haar variance of Re(chi_3) on 20,000 SU(3) samples
    re_chi3_vals = []
    for _ in range(20000):
        Z = rng.standard_normal((3, 3)) + 1j * rng.standard_normal((3, 3))
        Q, R = np.linalg.qr(Z)
        Q = Q * np.diag(R) / np.abs(np.diag(R))
        U = Q / (np.linalg.det(Q) ** (1.0 / 3.0))
        re_chi3_vals.append(float(np.real(np.trace(U))) / 3.0)
    empirical_var = float(np.var(re_chi3_vals))

    all_checks_pass = (
        ortho_err < 1e-14
        and casimir_err < 1e-14
        and max_grad_sq <= (4.0 / 27.0) + 1e-14
        and max_casimir_formula_err < 1e-13
        and abs(cartan_grad_sq - (1.0 / 12.0)) < 1e-14
        and abs(bakry_emery_ratio - haar_var_re_chi3) < 1e-14
        and abs(empirical_var - haar_var_re_chi3) < 0.003
    )

    return {
        "certificate": "YM332_ExplicitFin8GellMannCasimirOperatorSumAndLieDerivativeGradientCeilingCert",
        "probe": "Probe 82",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "gell_mann_trace_ortho_err": ortho_err,
        "casimir_operator_4_3_err": casimir_err,
        "haar_samples_gradient": 3000,
        "max_observed_grad_sq": max_grad_sq,
        "theoretical_ceiling_4_27": 4.0 / 27.0,
        "max_eig_formula_match_err": max_casimir_formula_err,
        "cartan_clock_grad_sq": cartan_grad_sq,
        "cartan_bakry_emery_ratio": bakry_emery_ratio,
        "exact_haar_var_re_chi3": haar_var_re_chi3,
        "empirical_haar_var_20k": empirical_var,
    }


if __name__ == "__main__":
    result = run_probe_ym332()
    out_path = Path("probes/probe_ym332_explicit_fin8_gell_mann_casimir_and_lie_gradient.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
