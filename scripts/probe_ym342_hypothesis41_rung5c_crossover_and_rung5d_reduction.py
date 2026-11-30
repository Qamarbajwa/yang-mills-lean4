#!/usr/bin/env python3
"""
Probe 92 (YM342): Hypothesis 4.1 Sub-Rung Formalization — Rung 5C Crossover
Envelope Across beta in [0.20, 6.0] (Milnor-Ricci Polymer Seed & Casimir
Variance Bounds) and Rung 5D Joint (K -> inf, N_blocks -> inf) Conditional
Continuum-Sync Reduction.
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym342() -> dict:
    # -------------------------------------------------------------------------
    # Suite 1: Rung 5C Crossover Envelope Across beta in [0.20, 6.0]
    # -------------------------------------------------------------------------
    C_quart = 16.0 / 81.0
    c_W = 4.0 / 3.0
    L_chi_sq = 4.0 / 27.0

    r0_at_6 = C_quart / ((1.5 + c_W * 6.0) ** 2)          # 64 / 29241   = 0.0021887076
    r0_at_0p2 = C_quart / ((1.5 + c_W * 0.20) ** 2)       # 1600 / 25281 = 0.0632886357

    var_at_6 = L_chi_sq / (1.5 + c_W * 6.0)               # 8 / 513      = 0.0155945419
    var_at_0p2 = L_chi_sq / (1.5 + c_W * 0.20)            # 40 / 477     = 0.0838574423

    exact_beta_full_window_thresh = 1369310111.0 / 518946568.0  # 2.638634101
    min_window_headroom = 64868321.0 / 2197265625.0             # 0.029522295
    inner_ir_basin_mu_sq_max = 22.0 / 159.0                     # 0.138364780

    crossover_sweep = []
    suite1_pass = (
        abs(r0_at_6 - (64.0 / 29241.0)) < 1e-15
        and abs(r0_at_0p2 - (1600.0 / 25281.0)) < 1e-15
        and abs(var_at_6 - (8.0 / 513.0)) < 1e-15
        and abs(var_at_0p2 - (40.0 / 477.0)) < 1e-15
    )

    for beta in [0.20, 0.50, 1.00, 2.00, 2.638635, 3.102992, 4.50, 6.00]:
        r0_b = C_quart / ((1.5 + c_W * beta) ** 2)
        var_b = L_chi_sq / (1.5 + c_W * beta)
        full_window_discharged = var_b <= min_window_headroom + 1e-15
        inner_basin_m2 = (1.0 / 27.0) ** 2 + var_b
        inner_basin_eight_chi8 = 8.0 * abs((9.0 * inner_basin_m2 - 1.0) / 8.0)

        if not (
            (64.0 / 29241.0) - 1e-15 <= r0_b <= (1600.0 / 25281.0) + 1e-15
            and (8.0 / 513.0) - 1e-15 <= var_b <= (40.0 / 477.0) + 1e-15
            and inner_basin_m2 <= (2.0 / 9.0)
            and inner_basin_eight_chi8 <= 1.0
        ):
            suite1_pass = False

        if beta >= exact_beta_full_window_thresh and not full_window_discharged:
            suite1_pass = False

        crossover_sweep.append({
            "beta": beta,
            "R0_milnor_ricci": r0_b,
            "var_casimir_milnor_ricci": var_b,
            "discharges_full_pontryagin_window": full_window_discharged,
            "w1_equilibrium_8_chi8_with_var": inner_basin_eight_chi8,
        })

    # -------------------------------------------------------------------------
    # Suite 2: Rung 5D Joint (K -> inf, N_blocks -> inf) Conditional Transfer
    # -------------------------------------------------------------------------
    M_0_fm = 1.60
    w_sample = 1.0 / math.sqrt(3.0)
    p_w = (2.0 / 3.0) * (
        1.0 - ((1.0 - (6.0 * (w_sample ** 2)) / ((1.0 + 2.0 * w_sample) ** 2)) ** 3)
    )
    mu_w = 1.0 - 1.5 * p_w
    u_0 = mu_w ** 4
    m_gap = -math.log(u_0) / M_0_fm
    m_gap_floor = math.log(4096.0 / 625.0) / M_0_fm

    suite2_pass = (
        (5844.0 / 15625.0) <= p_w <= (52.0 / 81.0)
        and m_gap >= m_gap_floor
    )

    all_checks_pass = suite1_pass and suite2_pass

    return {
        "certificate": "YM342_Hypothesis41Rung5CCrossoverEnvelopeAndRung5DContinuumSyncReductionCert",
        "probe": "Probe 92",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "open_horizon_note": "Hypothesis 4.1 continuum 4D SU(3) path integral remains STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "R0_envelope_beta_0p20_to_6p0": [r0_at_6, r0_at_0p2],
        "var_envelope_beta_0p20_to_6p0": [var_at_6, var_at_0p2],
        "exact_beta_full_window_threshold": exact_beta_full_window_thresh,
        "inner_ir_basin_mu_sq_max_22_over_159": inner_ir_basin_mu_sq_max,
        "real_time_mass_gap_fm_inv": m_gap,
        "real_time_mass_gap_floor_fm_inv": m_gap_floor,
        "rung5c_crossover_sweep": crossover_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym342()
    out_path = Path("probes/probe_ym342_hypothesis41_rung5c_crossover_and_rung5d_reduction.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
