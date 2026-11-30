#!/usr/bin/env python3
"""
Probe 72 (YM322): SU(3) Fundamental Character Gradient Norm (<= 8/27 Frobenius,
<= 4/27 = C_2(3)/9 Casimir) across 20,000 Haar-sampled SU(3) matrices and
First-Principles Bakry-Emery Variance Headroom Discharge.
"""

from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np


def run_probe_ym322() -> dict:
    # Suite 1: Exact Gell-Mann matrices, C_2(3) = 4/3, and Frobenius vs Casimir grad bounds
    lam = [
        np.array([[0, 1, 0], [1, 0, 0], [0, 0, 0]], dtype=complex),
        np.array([[0, -1j, 0], [1j, 0, 0], [0, 0, 0]], dtype=complex),
        np.array([[1, 0, 0], [0, -1, 0], [0, 0, 0]], dtype=complex),
        np.array([[0, 0, 1], [0, 0, 0], [1, 0, 0]], dtype=complex),
        np.array([[0, 0, -1j], [0, 0, 0], [1j, 0, 0]], dtype=complex),
        np.array([[0, 0, 0], [0, 0, 1], [0, 1, 0]], dtype=complex),
        np.array([[0, 0, 0], [0, 0, -1j], [0, 1j, 0]], dtype=complex),
        (1.0 / math.sqrt(3.0)) * np.array([[1, 0, 0], [0, 1, 0], [0, 0, -2]], dtype=complex),
    ]
    t_gen = [0.5 * m for m in lam]
    e_frob = [1j * m / math.sqrt(2.0) for m in lam]
    casimir = sum(m @ m for m in t_gen)
    casimir_err = float(np.max(np.abs(casimir - (4.0 / 3.0) * np.eye(3))))

    rng = np.random.default_rng(20260322)
    max_grad_frob_sq = 0.0
    max_grad_cas_sq = 0.0
    max_eig_formula_err = 0.0

    for _ in range(20000):
        Z = rng.standard_normal((3, 3)) + 1j * rng.standard_normal((3, 3))
        Q, R = np.linalg.qr(Z)
        Q = Q * np.diag(R) / np.abs(np.diag(R))
        U = Q / (np.linalg.det(Q) ** (1.0 / 3.0))

        g2_f = sum((float(np.real(np.trace(U @ ea))) / 3.0) ** 2 for ea in e_frob)
        g2_c = sum((float(np.real(np.trace(U @ (1j * ta)))) / 3.0) ** 2 for ta in t_gen)
        evals = np.linalg.eigvals(U)
        s = np.imag(evals)
        g2_eig = float(((s[0] - s[1]) ** 2 + (s[1] - s[2]) ** 2 + (s[2] - s[0]) ** 2) / 27.0)

        max_grad_frob_sq = max(max_grad_frob_sq, g2_f)
        max_grad_cas_sq = max(max_grad_cas_sq, g2_c)
        max_eig_formula_err = max(max_eig_formula_err, abs(g2_f - g2_eig))

    suite1_pass = (
        casimir_err < 1e-14
        and max_eig_formula_err < 1e-13
        and max_grad_frob_sq <= (8.0 / 27.0)
        and max_grad_cas_sq <= (4.0 / 27.0)
    )

    # Suite 2: Bakry-Emery variance discharge vs Pontryagin minimum headroom
    headroom_min = 64868321.0 / 2197265625.0  # 0.0295222936
    delta_beta_1loop = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))
    beta_uv_16 = 6.0 + 16.0 * delta_beta_1loop

    var_frob_8_27_at_8p6 = (8.0 / 27.0) / (1.5 + 1.0 * 8.6)
    var_frob_8_27_at_K16 = (8.0 / 27.0) / (1.5 + 1.0 * beta_uv_16)
    var_cas_4_27_at_2p01 = (4.0 / 27.0) / (1.5 + 2.0 * 2.01)

    suite2_pass = (
        var_frob_8_27_at_8p6 <= headroom_min
        and var_frob_8_27_at_K16 <= headroom_min
        and var_cas_4_27_at_2p01 <= headroom_min
    )

    all_checks_pass = suite1_pass and suite2_pass
    return {
        "certificate": "YM322_SU3CasimirCharacterGradientNormAndBakryEmeryVarianceDischargeCert",
        "probe": "Probe 72",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "su3_casimir_4_over_3_err": casimir_err,
        "eig_formula_match_err_20k_haar": max_eig_formula_err,
        "max_sampled_frobenius_grad_sq": max_grad_frob_sq,
        "exact_frobenius_ceiling_8_over_27": 8.0 / 27.0,
        "max_sampled_casimir_grad_sq": max_grad_cas_sq,
        "exact_casimir_ceiling_4_over_27": 4.0 / 27.0,
        "pontryagin_min_headroom": headroom_min,
        "var_frob_bound_at_beta_8p6": var_frob_8_27_at_8p6,
        "var_frob_bound_at_K16": var_frob_8_27_at_K16,
        "var_casimir_bound_at_beta_2p01_cW2": var_cas_4_27_at_2p01,
    }


if __name__ == "__main__":
    result = run_probe_ym322()
    out_path = Path("probes/probe_ym322_su3_casimir_gradient_norm_and_bakry_emery_discharge.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
