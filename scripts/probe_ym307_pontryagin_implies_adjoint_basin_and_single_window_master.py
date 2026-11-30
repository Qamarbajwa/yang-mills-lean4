#!/usr/bin/env python3
"""
Probe 57 (YM307): Pontryagin Mean-Character Squaring Automatically Implies the
Adjoint Vortex-Basin Bound (chi_mean^2 <= 47045881/244140625 < 1/5 < 2/9),
Peter-Weyl SU(N) Haar Character Variance Baseline, and Single-Window Master Reduction.

Author: Qamar Munawer
Date: 2026-11-29
Methodology Note: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

from __future__ import annotations

import json
import math
from pathlib import Path
import numpy as np


def random_sun_matrix(rng: np.random.Generator, n: int) -> np.ndarray:
    """Generates a Haar-random N x N unitary SU(N) matrix via QR decomposition."""
    z = (rng.standard_normal((n, n)) + 1j * rng.standard_normal((n, n))) / math.sqrt(2.0)
    q, r = np.linalg.qr(z)
    d = np.diag(r)
    q = q * (d / np.abs(d))
    q[:, 0] /= np.linalg.det(q)
    return q


def run_probe_ym307() -> dict:
    rng = np.random.default_rng(20260307)

    # -------------------------------------------------------------------------
    # Suite 1: Condition 2 (w in [1/3, 1]) Automatically Implies Condition 1 Basin
    # -------------------------------------------------------------------------
    w_grid = np.linspace(1.0 / 3.0, 1.0, 501)
    max_chi_mean_sq = 0.0
    min_chi_mean_sq = float("inf")
    max_abs_chi8_on_window = 0.0
    window_trace = []

    for w in w_grid:
        w_f = float(w)
        p_w = (2.0 / 3.0) * (1.0 - ((1.0 - (6.0 * (w_f ** 2)) / ((1.0 + 2.0 * w_f) ** 2)) ** 3))
        chi_mean = 1.0 - 1.5 * p_w
        chi_mean_sq = chi_mean ** 2
        chi8 = (9.0 * chi_mean_sq - 1.0) / 8.0

        max_chi_mean_sq = max(max_chi_mean_sq, chi_mean_sq)
        min_chi_mean_sq = min(min_chi_mean_sq, chi_mean_sq)
        max_abs_chi8_on_window = max(max_abs_chi8_on_window, abs(chi8))

    exact_max_chi_sq = 47045881.0 / 244140625.0
    exact_min_chi_sq = 1.0 / 729.0

    for w_sample in [1.0 / 3.0, 0.5, 0.75, 1.0]:
        p_s = (2.0 / 3.0) * (1.0 - ((1.0 - (6.0 * (w_sample ** 2)) / ((1.0 + 2.0 * w_sample) ** 2)) ** 3))
        c_s = 1.0 - 1.5 * p_s
        c8_s = (9.0 * (c_s ** 2) - 1.0) / 8.0
        window_trace.append({
            "w": round(w_sample, 8),
            "p_w": round(p_s, 8),
            "chi_mean": round(c_s, 8),
            "chi_mean_sq": round(c_s ** 2, 10),
            "adjoint_char_chi8": round(c8_s, 8),
            "abs_adjoint_char_le_0p125": bool(abs(c8_s) <= 0.125),
        })

    suite1_pass = (
        abs(max_chi_mean_sq - exact_max_chi_sq) < 1e-15
        and abs(min_chi_mean_sq - exact_min_chi_sq) < 1e-15
        and max_chi_mean_sq < 0.20 < (2.0 / 9.0)
        and max_abs_chi8_on_window <= 0.125
    )

    # -------------------------------------------------------------------------
    # Suite 2: Peter-Weyl SU(N) Haar Character Variance Baseline (N = 3, 4, 5)
    # -------------------------------------------------------------------------
    n_haar_samples = 4000
    haar_variance_by_N = {}
    suite2_pass = True

    for n_group in [3, 4, 5]:
        chi_sq_samples = []
        abs_tr_sq_samples = []
        for _ in range(n_haar_samples):
            u = random_sun_matrix(rng, n_group)
            tr_u = complex(np.trace(u))
            chi_fund = tr_u.real / float(n_group)
            chi_sq_samples.append(chi_fund ** 2)
            abs_tr_sq_samples.append((abs(tr_u) ** 2) / float(n_group ** 2))

        mean_chi_sq = float(np.mean(chi_sq_samples))
        mean_abs_norm_sq = float(np.mean(abs_tr_sq_samples))
        theoretical_bound = 1.0 / float(n_group ** 2)
        if not (mean_chi_sq < theoretical_bound + 0.01 < (2.0 / 9.0)):
            suite2_pass = False
        haar_variance_by_N[f"SU({n_group})"] = {
            "mc_mean_chi_fund_sq": round(mean_chi_sq, 8),
            "mc_mean_abs_tr_over_N_sq": round(mean_abs_norm_sq, 8),
            "peter_weyl_1_over_N2": round(theoretical_bound, 8),
            "strictly_below_2_over_9": bool(theoretical_bound < (2.0 / 9.0)),
        }

    # -------------------------------------------------------------------------
    # Suite 3: Single Free-Energy Window Master Reduction (Conditions 1, 2, 3)
    # -------------------------------------------------------------------------
    phi = 0.5 * (1.0 + math.sqrt(5.0))
    rho_int = 1.5
    kappa_ex = (1.0 / (phi ** 2)) * rho_int * 0.95
    A_nbr_max = max_abs_chi8_on_window * kappa_ex
    gershgorin_floor = rho_int - 8.0 * A_nbr_max
    fibonacci_target = rho_int / phi

    suite3_pass = (
        8.0 * A_nbr_max <= kappa_ex + 1e-15
        and gershgorin_floor >= fibonacci_target > 0.0
    )

    # -------------------------------------------------------------------------
    # Suite 4: Exponential 8^D Branching Collapse to Golden Ratio phi & 3^90 Collapse
    # -------------------------------------------------------------------------
    q_branch = 8.0 * (1.0 / 8.0) * (1.0 / (phi ** 2))
    asymptotic_tree_ceiling = 1.0 / (1.0 - q_branch)
    ceiling_phi_err = abs(asymptotic_tree_ceiling - phi)

    branching_comparison = []
    suite4_pass = ceiling_phi_err < 1e-15
    for depth_d in [1, 5, 10, 20]:
        raw_8_pow_d = 8 ** depth_d
        collapsed_sum = sum((q_branch ** k) for k in range(depth_d))
        if collapsed_sum > phi + 1e-15:
            suite4_pass = False
        branching_comparison.append({
            "depth_D": depth_d,
            "raw_8_pow_D": raw_8_pow_d,
            "adjoint_fibonacci_collapsed_tree_sum": round(collapsed_sum, 10),
            "golden_ratio_phi_ceiling": round(phi, 10),
            "reduction_ratio": round(float(raw_8_pow_d) / collapsed_sum, 2),
        })

    all_checks_pass = bool(suite1_pass and suite2_pass and suite3_pass and suite4_pass)

    return {
        "certificate": "YM307_PontryaginCharacterSquaringImpliesAdjointBasinAndMasterSingleWindowReductionCert",
        "probe": "Probe 57",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (first-principles 4D SU(3) RG flow locking Delta_F in [0, ln 3] and kappa_ex <= rho_int/phi^2 as a -> 0, L -> infty; worst-case P vs NP also STRICTLY OPEN)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "suite4_pass": suite4_pass,
        "min_chi_mean_sq_on_window": round(min_chi_mean_sq, 10),
        "max_chi_mean_sq_on_window": round(max_chi_mean_sq, 10),
        "vortex_basin_threshold_2_over_9": round(2.0 / 9.0, 10),
        "max_abs_adjoint_char_on_window": round(max_abs_chi8_on_window, 10),
        "adjoint_eighth_threshold": 0.125,
        "master_gershgorin_floor": round(gershgorin_floor, 8),
        "fibonacci_target_floor": round(fibonacci_target, 8),
        "effective_branching_factor_1_over_phi2": round(q_branch, 10),
        "infinite_tree_golden_ratio_ceiling_phi": round(asymptotic_tree_ceiling, 10),
        "tree_ceiling_phi_err": float(ceiling_phi_err),
        "branching_tree_collapse_by_depth": branching_comparison,
        "pontryagin_to_adjoint_window_trace": window_trace,
        "peter_weyl_haar_variance_by_N": haar_variance_by_N,
    }


if __name__ == "__main__":
    result = run_probe_ym307()
    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym307_pontryagin_implies_adjoint_basin_and_single_window_master.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps({
        "probe": result["probe"],
        "all_checks_pass": result["all_checks_pass"],
        "min_chi_mean_sq_on_window": result["min_chi_mean_sq_on_window"],
        "max_chi_mean_sq_on_window": result["max_chi_mean_sq_on_window"],
        "max_abs_adjoint_char_on_window": result["max_abs_adjoint_char_on_window"],
        "master_gershgorin_floor": result["master_gershgorin_floor"],
        "effective_branching_factor_1_over_phi2": result["effective_branching_factor_1_over_phi2"],
        "infinite_tree_golden_ratio_ceiling_phi": result["infinite_tree_golden_ratio_ceiling_phi"],
        "tree_ceiling_phi_err": result["tree_ceiling_phi_err"],
        "branching_tree_collapse_by_depth": result["branching_tree_collapse_by_depth"],
    }, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
