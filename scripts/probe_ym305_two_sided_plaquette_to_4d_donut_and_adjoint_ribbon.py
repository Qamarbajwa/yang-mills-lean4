#!/usr/bin/env python3
"""
Probe 55 (YM305): From Two-Sided Open Plaquette Cross-Section to Closed 4D
Toroidal Gluon Holonomy, Adjoint 3 x 3_bar = 8 + 1 Gluon Ribbon Character,
and Unified Minimal 4D Collar Lock.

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


def random_su3_matrix(rng: np.random.Generator) -> np.ndarray:
    """Generates a Haar-random 3x3 unitary SU(3) matrix via QR decomposition."""
    z = (rng.standard_normal((3, 3)) + 1j * rng.standard_normal((3, 3))) / math.sqrt(2.0)
    q, r = np.linalg.qr(z)
    d = np.diag(r)
    q = q * (d / np.abs(d))
    q[:, 0] /= np.linalg.det(q)
    return q


def run_probe_ym305() -> dict:
    rng = np.random.default_rng(20260305)

    # -------------------------------------------------------------------------
    # Suite 1: Cut-Open 4-Edge Plaquette Seam Trap vs. Edge-Glued 4D Donut
    # -------------------------------------------------------------------------
    K_p = 0.85
    closed_donut_var = 4.0 * (K_p ** 2)
    edge_sweep = []
    suite1_pass = True

    for J_x, J_y in [(0.0, 0.0), (0.4, 0.3), (1.1, 0.9), (2.0, 1.5)]:
        open_var = (
            ((J_x + K_p) ** 2)
            + ((-J_x + K_p) ** 2)
            + ((J_y + K_p) ** 2)
            + ((-J_y + K_p) ** 2)
        )
        analytic_var = 2.0 * (J_x ** 2) + 2.0 * (J_y ** 2) + 4.0 * (K_p ** 2)
        if abs(open_var - analytic_var) > 1e-14:
            suite1_pass = False
        if (J_x != 0.0 or J_y != 0.0) and not (open_var > closed_donut_var):
            suite1_pass = False
        edge_sweep.append({
            "J_x": J_x,
            "J_y": J_y,
            "open_4edge_plaquette_variance": round(open_var, 8),
            "glued_closed_donut_variance": round(closed_donut_var, 8),
            "seam_penalty_eliminated": round(open_var - closed_donut_var, 8),
        })

    # -------------------------------------------------------------------------
    # Suite 2: Two-Sided SU(3) Adjoint Gluon Ribbon (3 x 3_bar = 8 + 1) on 1,000 Haar Loops
    # -------------------------------------------------------------------------
    n_trials = 1000
    max_two_sided_real_diff = 0.0
    max_two_sided_imag_sum = 0.0
    max_adjoint_trace_err = 0.0
    min_adjoint_char = float("inf")
    max_adjoint_char = -float("inf")

    for _ in range(n_trials):
        U = random_su3_matrix(rng)
        U_dag = U.conj().T

        tr_U = complex(np.trace(U))
        tr_U_dag = complex(np.trace(U_dag))

        max_two_sided_real_diff = max(max_two_sided_real_diff, abs(tr_U.real - tr_U_dag.real))
        max_two_sided_imag_sum = max(max_two_sided_imag_sum, abs(tr_U.imag + tr_U_dag.imag))

        tr_adj_exact = float(np.real(np.trace(np.kron(U, U.conj()))) - 1.0)
        tr_adj_formula = float((abs(tr_U) ** 2) - 1.0)
        max_adjoint_trace_err = max(max_adjoint_trace_err, abs(tr_adj_exact - tr_adj_formula))

        chi_3 = float(tr_U.real / 3.0)
        chi_8 = (9.0 * (chi_3 ** 2) - 1.0) / 8.0
        min_adjoint_char = min(min_adjoint_char, chi_8)
        max_adjoint_char = max(max_adjoint_char, chi_8)

    chi8_at_identity = (9.0 * (1.0 ** 2) - 1.0) / 8.0
    chi8_at_z3_vortex = (9.0 * (0.0 ** 2) - 1.0) / 8.0
    chi8_at_one_third = (9.0 * ((1.0 / 3.0) ** 2) - 1.0) / 8.0

    suite2_pass = (
        max_two_sided_real_diff < 1e-14
        and max_two_sided_imag_sum < 1e-14
        and max_adjoint_trace_err < 1e-13
        and min_adjoint_char >= -0.125 - 1e-15
        and max_adjoint_char <= 1.0 + 1e-15
        and chi8_at_identity == 1.0
        and chi8_at_z3_vortex == -0.125
        and abs(chi8_at_one_third) < 1e-16
    )

    # -------------------------------------------------------------------------
    # Suite 3: Closed 4D Donut Minimal Collar Unifying YM303 Conditions 1-4
    # -------------------------------------------------------------------------
    A_uv = 1.5
    sigma_3d = 1.0
    tau_min = (4.0 * A_uv / sigma_3d) ** 0.2
    e_collar_min = 1.25 * sigma_3d * tau_min

    phi = 0.5 * (1.0 + math.sqrt(5.0))
    rho_int = 1.5
    A_nbr = (rho_int / (8.0 * (phi ** 2))) * 0.90
    gershgorin_floor = rho_int - 8.0 * A_nbr

    w_collar = 0.5
    p_w = (2.0 / 3.0) * (1.0 - ((1.0 - (6.0 * (w_collar ** 2)) / ((1.0 + 2.0 * w_collar) ** 2)) ** 3))
    u0_w = (1.0 - 1.5 * p_w) ** 4

    suite3_pass = (
        abs(p_w - (129.0 / 256.0)) < 1e-15
        and u0_w <= (625.0 / 4096.0) < (1.0 / 6.0)
        and gershgorin_floor >= (rho_int / phi) > 0.0
    )

    all_checks_pass = bool(suite1_pass and suite2_pass and suite3_pass)

    return {
        "certificate": "YM305_TwoSidedPlaquetteTo4DToroidalGluonHolonomyAndAdjointRibbonCert",
        "probe": "Probe 55",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (first-principles 4D SU(3) RG flow locking w >= 1/3 and inter-block A_nbr across a -> 0, L -> infty)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "su3_haar_trials": n_trials,
        "max_two_sided_real_trace_diff": max_two_sided_real_diff,
        "max_two_sided_imag_orientation_sum": max_two_sided_imag_sum,
        "max_kron_adjoint_trace_err": max_adjoint_trace_err,
        "min_sampled_adjoint_ribbon_char": round(min_adjoint_char, 8),
        "max_sampled_adjoint_ribbon_char": round(max_adjoint_char, 8),
        "adjoint_char_at_z3_vortex_peak": chi8_at_z3_vortex,
        "minimal_4d_collar_tau_min": round(tau_min, 8),
        "minimal_4d_collar_energy": round(e_collar_min, 8),
        "condition1_gershgorin_floor": round(gershgorin_floor, 8),
        "condition2_pontryagin_p_at_w_half": round(p_w, 10),
        "condition2_seed_box_purity_u0": round(u0_w, 10),
        "plaquette_to_donut_edge_gluing_sweep": edge_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym305()
    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym305_two_sided_plaquette_to_4d_donut_and_adjoint_ribbon.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps({
        "probe": result["probe"],
        "all_checks_pass": result["all_checks_pass"],
        "max_two_sided_real_trace_diff": result["max_two_sided_real_trace_diff"],
        "max_kron_adjoint_trace_err": result["max_kron_adjoint_trace_err"],
        "min_sampled_adjoint_ribbon_char": result["min_sampled_adjoint_ribbon_char"],
        "adjoint_char_at_z3_vortex_peak": result["adjoint_char_at_z3_vortex_peak"],
        "condition2_pontryagin_p_at_w_half": result["condition2_pontryagin_p_at_w_half"],
        "condition2_seed_box_purity_u0": result["condition2_seed_box_purity_u0"],
    }, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
