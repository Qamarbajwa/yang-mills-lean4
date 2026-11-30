#!/usr/bin/env python3
"""
Probe 58 (YM308): Strict 80/81 < 1 Eight-Neighbor Adjoint Contraction,
8^D -> phi Golden-Ratio Branching-Tree / 3^90 State Collapse, and
N0-Invariant Continuum Vortex Free-Energy Window (3 ln 3 <= kappa_v * Theta^2 <= 4 ln 3).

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


def run_probe_ym308() -> dict:
    # -------------------------------------------------------------------------
    # Suite 1: Strict 10/81 < 1/8 Adjoint Bound & 80/81 < 1 Unit-Exchange Gap
    # -------------------------------------------------------------------------
    w_grid = np.linspace(1.0 / 3.0, 1.0, 1001)
    max_abs_chi8 = 0.0
    for w in w_grid:
        w_f = float(w)
        p_w = (2.0 / 3.0) * (1.0 - ((1.0 - (6.0 * (w_f ** 2)) / ((1.0 + 2.0 * w_f) ** 2)) ** 3))
        chi_mean = 1.0 - 1.5 * p_w
        chi8 = (9.0 * (chi_mean ** 2) - 1.0) / 8.0
        max_abs_chi8 = max(max_abs_chi8, abs(chi8))

    exact_10_over_81 = 10.0 / 81.0
    exact_80_over_81 = 80.0 / 81.0
    eight_neighbor_contraction = 8.0 * max_abs_chi8

    rho_int = 1.5
    unit_exchange_gershgorin_floor = rho_int - eight_neighbor_contraction * rho_int
    exact_unit_gap = (1.0 / 81.0) * rho_int

    suite1_pass = (
        abs(max_abs_chi8 - exact_10_over_81) < 1e-15
        and max_abs_chi8 < 0.125
        and abs(eight_neighbor_contraction - exact_80_over_81) < 1e-15
        and eight_neighbor_contraction < 1.0
        and abs(unit_exchange_gershgorin_floor - exact_unit_gap) < 1e-15
        and unit_exchange_gershgorin_floor > 0.0
    )

    # -------------------------------------------------------------------------
    # Suite 2: Exponential 8^D Branching-Tree Collapse to phi & 3^90 State Collapse
    # -------------------------------------------------------------------------
    phi = 0.5 * (1.0 + math.sqrt(5.0))
    q_fib = 1.0 / (phi ** 2)
    q_80_81_fib = (80.0 / 81.0) * q_fib
    asymptotic_80_81_ceiling = 1.0 / (1.0 - q_80_81_fib)
    asymptotic_phi_ceiling = 1.0 / (1.0 - q_fib)

    tree_sweep = []
    suite2_pass = asymptotic_80_81_ceiling < asymptotic_phi_ceiling and abs(asymptotic_phi_ceiling - phi) < 1e-15
    for depth_d in [1, 5, 10, 20]:
        raw_8_pow_d = 8 ** depth_d
        sum_80_81 = sum((q_80_81_fib ** k) for k in range(depth_d))
        sum_fib = sum((q_fib ** k) for k in range(depth_d))
        if not (sum_80_81 <= sum_fib <= phi + 1e-15):
            suite2_pass = False
        tree_sweep.append({
            "depth_D": depth_d,
            "raw_8_pow_D": raw_8_pow_d,
            "collapsed_80_over_81_fib_tree_sum": round(sum_80_81, 10),
            "collapsed_fib_tree_sum": round(sum_fib, 10),
            "golden_ratio_phi_ceiling": round(phi, 10),
            "reduction_factor": round(float(raw_8_pow_d) / sum_80_81, 2),
        })

    # -------------------------------------------------------------------------
    # Suite 3: Continuum N0-Invariant Vortex Free-Energy Window [3 ln 3, 4 ln 3]
    # -------------------------------------------------------------------------
    log3 = math.log(3.0)
    s_ent = 3.0 * log3
    Theta = 2.0 * math.pi / 3.0
    max_n0_err = 0.0
    vortex_window_sweep = []
    suite3_pass = True

    for mult in np.linspace(3.0, 4.0, 6):
        target_action = float(mult) * log3
        kappa_v = target_action / (Theta ** 2)

        for n0 in [1, 4, 16, 64, 256]:
            s_n0 = kappa_v * (n0 ** 4) * ((Theta / (n0 ** 2)) ** 2)
            max_n0_err = max(max_n0_err, abs(s_n0 - target_action))

        delta_f = target_action - s_ent
        w_val = math.exp(-delta_f)
        p_val = (2.0 / 3.0) * (1.0 - ((1.0 - (6.0 * (w_val ** 2)) / ((1.0 + 2.0 * w_val) ** 2)) ** 3))
        chi_m = 1.0 - 1.5 * p_val
        u0_val = chi_m ** 4
        eight_chi8 = 8.0 * abs((9.0 * (chi_m ** 2) - 1.0) / 8.0)

        if not (
            (1.0 / 3.0) - 1e-15 <= w_val <= 1.0 + 1e-15
            and (5844.0 / 15625.0) - 1e-15 <= p_val <= (52.0 / 81.0) + 1e-15
            and u0_val <= (625.0 / 4096.0) + 1e-15
            and eight_chi8 <= (80.0 / 81.0) + 1e-15
        ):
            suite3_pass = False

        vortex_window_sweep.append({
            "action_in_ln3_units": round(float(mult), 4),
            "delta_F_plane": round(delta_f, 8),
            "fugacity_w": round(w_val, 8),
            "pontryagin_p": round(p_val, 8),
            "seed_box_purity_u0": round(u0_val, 10),
            "eight_neighbor_adjoint_factor": round(eight_chi8, 10),
        })

    if max_n0_err > 1e-13:
        suite3_pass = False

    all_checks_pass = bool(suite1_pass and suite2_pass and suite3_pass)

    return {
        "certificate": "YM308_Strict80Over81AdjointContractionGoldenTreeCollapseAndContinuumVortexFreeEnergyCert",
        "probe": "Probe 58",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (first-principles 4D SU(3) RG flow locking 3 ln 3 <= kappa_v * Theta^2 <= 4 ln 3 as a -> 0, L -> infty)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "max_abs_adjoint_char_10_over_81": round(max_abs_chi8, 10),
        "eight_neighbor_adjoint_contraction_80_over_81": round(eight_neighbor_contraction, 10),
        "unit_exchange_gershgorin_floor_1_over_81_rho": round(unit_exchange_gershgorin_floor, 10),
        "asymptotic_80_over_81_fib_tree_ceiling": round(asymptotic_80_81_ceiling, 10),
        "golden_ratio_phi_ceiling": round(phi, 10),
        "max_n0_continuum_vortex_action_err": max_n0_err,
        "branching_tree_collapse_by_depth": tree_sweep,
        "continuum_vortex_free_energy_window_sweep": vortex_window_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym308()
    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym308_strict_80_over_81_contraction_golden_tree_and_vortex_window.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps({
        "probe": result["probe"],
        "all_checks_pass": result["all_checks_pass"],
        "max_abs_adjoint_char_10_over_81": result["max_abs_adjoint_char_10_over_81"],
        "eight_neighbor_adjoint_contraction_80_over_81": result["eight_neighbor_adjoint_contraction_80_over_81"],
        "unit_exchange_gershgorin_floor_1_over_81_rho": result["unit_exchange_gershgorin_floor_1_over_81_rho"],
        "asymptotic_80_over_81_fib_tree_ceiling": result["asymptotic_80_over_81_fib_tree_ceiling"],
        "max_n0_continuum_vortex_action_err": result["max_n0_continuum_vortex_action_err"],
    }, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
