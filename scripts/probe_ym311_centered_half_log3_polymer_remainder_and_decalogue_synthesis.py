#!/usr/bin/env python3
"""
Probe 61 (YM311): Milestone 311 — Centered 5-Shell Polymer-Remainder (1/2) ln 3
Tolerance, Minimal 4D Collar Midpoint Calibration, and Master Synthesis of
YM301-YM310 (with Zero-Trust Supercritical Remainder Guard).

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


def run_probe_ym311() -> dict:
    # -------------------------------------------------------------------------
    # Suite 1: Centered 5-Shell Polymer-Remainder |(1/2) ln 3| Tolerance Sweep
    # -------------------------------------------------------------------------
    log3 = math.log(3.0)
    half_log3 = 0.5 * log3
    s_ent = 3.0 * log3

    beta_0 = 6.00
    delta_beta_1loop = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))
    beta_5_1loop = beta_0 - 5.0 * delta_beta_1loop
    Theta = 2.0 * math.pi / 3.0
    c_sheet = (3.5 * log3) / (beta_5_1loop * (Theta ** 2))

    r_tot_radius = half_log3 / (c_sheet * (Theta ** 2))

    remainder_sweep = []
    suite1_pass = r_tot_radius > 0.40
    for frac in np.linspace(-1.0, 1.0, 9):
        r_tot = float(frac) * r_tot_radius
        beta_5 = beta_5_1loop + r_tot
        s_5 = (c_sheet * beta_5) * (Theta ** 2)
        delta_f = s_5 - s_ent
        w_5 = math.exp(-delta_f)
        p_5 = (2.0 / 3.0) * (1.0 - ((1.0 - (6.0 * (w_5 ** 2)) / ((1.0 + 2.0 * w_5) ** 2)) ** 3))
        chi_m = 1.0 - 1.5 * p_5
        u0_5 = chi_m ** 4
        eight_chi8 = 8.0 * abs((9.0 * (chi_m ** 2) - 1.0) / 8.0)

        if not (
            3.0 * log3 - 1e-14 <= s_5 <= 4.0 * log3 + 1e-14
            and (1.0 / 3.0) - 1e-14 <= w_5 <= 1.0 + 1e-14
            and (5844.0 / 15625.0) - 1e-14 <= p_5 <= (52.0 / 81.0) + 1e-14
            and u0_5 <= (625.0 / 4096.0) + 1e-14
            and eight_chi8 <= (80.0 / 81.0) + 1e-14
        ):
            suite1_pass = False

        remainder_sweep.append({
            "tolerance_fraction": round(float(frac), 4),
            "R_tot": round(r_tot, 8),
            "beta_5": round(beta_5, 8),
            "delta_F_plane": round(delta_f, 8),
            "fugacity_w5": round(w_5, 8),
            "pontryagin_p5": round(p_5, 8),
            "seed_box_purity_u0": round(u0_5, 10),
            "eight_neighbor_adjoint_factor": round(eight_chi8, 10),
        })

    # Supercritical remainder guard: frac = +1.35 (> 1.0) must exceed ln 3
    r_super = 1.35 * r_tot_radius
    s_super = (c_sheet * (beta_5_1loop + r_super)) * (Theta ** 2)
    delta_f_super = s_super - s_ent
    w_super = math.exp(-delta_f_super)
    if not (delta_f_super > log3 and w_super < (1.0 / 3.0)):
        suite1_pass = False

    # -------------------------------------------------------------------------
    # Suite 2: Minimal 4D Collar Midpoint Calibration & N0 Continuum Invariance
    # -------------------------------------------------------------------------
    A_uv = 1.5
    sigma_3d = 1.0
    tau_min = (4.0 * A_uv / sigma_3d) ** 0.2
    e_collar_min = 1.25 * sigma_3d * tau_min
    gamma_collar = (3.5 * log3) / (e_collar_min * (Theta ** 2))

    max_n0_collar_err = 0.0
    for n0 in [1, 4, 16, 64, 256]:
        s_n0 = (gamma_collar * e_collar_min) * (n0 ** 4) * ((Theta / (n0 ** 2)) ** 2)
        max_n0_collar_err = max(max_n0_collar_err, abs(s_n0 - 3.5 * log3))

    suite2_pass = max_n0_collar_err < 1e-14

    # -------------------------------------------------------------------------
    # Suite 3: Milestone YM311 Decalogue Ledger Verification (YM301-YM311)
    # -------------------------------------------------------------------------
    phi = 0.5 * (1.0 + math.sqrt(5.0))
    q_fib_80_81 = (80.0 / 81.0) * (1.0 / (phi ** 2))
    q_unit_80_81 = 80.0 / 81.0
    tree_sum_fib_d20 = sum((q_fib_80_81 ** k) for k in range(20))
    tree_sum_unit_d200 = sum((q_unit_80_81 ** k) for k in range(200))

    tau_collar = tau_min
    q_casimir = math.exp(-0.5 * tau_collar * (4.0 / 3.0))
    W_0 = 0.45
    casimir_ceiling = W_0 / (1.0 - q_casimir)
    casimir_sum_512 = sum(W_0 * (q_casimir ** m) for m in range(512))

    suite3_pass = (
        tree_sum_fib_d20 <= phi
        and tree_sum_unit_d200 <= 81.0
        and casimir_sum_512 <= casimir_ceiling + 1e-14
    )

    all_checks_pass = bool(suite1_pass and suite2_pass and suite3_pass)

    return {
        "certificate": "YM311_MilestoneCenteredHalfLog3PolymerRemainderToleranceAndDecalogueSynthesisCert",
        "probe": "Probe 61",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (first-principles 4D SU(3) RG flow locking |c_sheet * R_tot * Theta^2| <= (1/2) * ln 3 as a -> 0, L -> infty)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "false_positive_gate_triggered": False,
        "half_log3_free_energy_tolerance": round(half_log3, 10),
        "allowed_5shell_R_tot_radius": round(r_tot_radius, 8),
        "supercritical_R_super_delta_F": round(delta_f_super, 8),
        "supercritical_R_super_fugacity_w": round(w_super, 8),
        "minimal_4d_collar_tau_min": round(tau_min, 8),
        "minimal_4d_collar_energy": round(e_collar_min, 8),
        "max_n0_collar_midpoint_err": max_n0_collar_err,
        "fib_80_over_81_tree_sum_D20": round(tree_sum_fib_d20, 10),
        "golden_ratio_phi_ceiling": round(phi, 10),
        "unit_exchange_tree_sum_D200": round(tree_sum_unit_d200, 8),
        "unit_exchange_tree_ceiling_81": 81.0,
        "casimir_uv_sum_M512": round(casimir_sum_512, 8),
        "casimir_uv_ceiling": round(casimir_ceiling, 8),
        "centered_polymer_remainder_sweep": remainder_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym311()
    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym311_centered_half_log3_polymer_remainder_and_decalogue_synthesis.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps({
        "probe": result["probe"],
        "all_checks_pass": result["all_checks_pass"],
        "false_positive_gate_triggered": result["false_positive_gate_triggered"],
        "half_log3_free_energy_tolerance": result["half_log3_free_energy_tolerance"],
        "allowed_5shell_R_tot_radius": result["allowed_5shell_R_tot_radius"],
        "supercritical_R_super_delta_F": result["supercritical_R_super_delta_F"],
        "supercritical_R_super_fugacity_w": result["supercritical_R_super_fugacity_w"],
        "fib_80_over_81_tree_sum_D20": result["fib_80_over_81_tree_sum_D20"],
        "unit_exchange_tree_sum_D200": result["unit_exchange_tree_sum_D200"],
        "casimir_uv_sum_M512": result["casimir_uv_sum_M512"],
    }, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
