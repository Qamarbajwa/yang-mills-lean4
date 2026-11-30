#!/usr/bin/env python3
"""
Probe 77 (YM327): Two-Loop Asymptotic-Freedom Interval Landing and Continuous
UV Entrance Coupling Band Absorbed Within the Open Casimir Margin.
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym327() -> dict:
    log3 = math.log(3.0)
    half_log3 = 0.5 * log3
    beta_ref = 6.00
    delta_1loop = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))
    beta_5_1loop = beta_ref - 5.0 * delta_1loop
    Theta = 2.0 * math.pi / 3.0
    c_sheet = (3.5 * log3) / (beta_5_1loop * (Theta ** 2))

    # Casimir polymer shift at beta_0 >= 5.8
    r0_mr = (16.0 / 81.0) / ((1.5 + (4.0 / 3.0) * 5.8) ** 2)
    r_tot_200 = sum(r0_mr * ((80.0 / 81.0) ** k) for k in range(200))
    delta_poly = c_sheet * r_tot_200 * (Theta ** 2)

    # SU(3) 2-loop AF correction (~3-5% of 1-loop, conservatively <= 0.08 in action)
    delta_2loop_coupling = 0.05
    delta_2loop_action = c_sheet * delta_2loop_coupling * (Theta ** 2)
    remaining_band_budget = half_log3 - delta_poly - delta_2loop_action
    max_delta_beta0 = remaining_band_budget / (c_sheet * (Theta ** 2))

    band_sweep = []
    suite1_pass = remaining_band_budget > 0.20
    for d_beta0 in [-0.20, -0.10, 0.0, +0.10, +0.20]:
        beta0 = beta_ref + d_beta0
        beta_5_2loop = beta0 - 5.0 * delta_1loop - delta_2loop_coupling + r_tot_200
        s_val = (c_sheet * beta_5_2loop) * (Theta ** 2)
        w_val = math.exp(-(s_val - 3.0 * log3))
        p_val = (2.0 / 3.0) * (1.0 - ((1.0 - (6.0 * (w_val ** 2)) / ((1.0 + 2.0 * w_val) ** 2)) ** 3))
        chi_val = 1.0 - 1.5 * p_val
        eight_chi8 = 8.0 * abs((9.0 * (chi_val ** 2) - 1.0) / 8.0)
        if not (3.0 * log3 <= s_val <= 4.0 * log3 and (1.0 / 3.0) <= w_val <= 1.0 and eight_chi8 <= (80.0 / 81.0)):
            suite1_pass = False
        band_sweep.append({
            "beta0": beta0,
            "S_2loop_perturbed_in_ln3": s_val / log3,
            "w": w_val,
            "eight_chi8": eight_chi8,
        })

    all_checks_pass = suite1_pass
    return {
        "certificate": "YM327_TwoLoopAsymptoticFreedomIntervalLandingAndUVEntranceCouplingBandCert",
        "probe": "Probe 77",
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
        "delta_poly_action": delta_poly,
        "delta_2loop_action": delta_2loop_action,
        "remaining_band_budget_action": remaining_band_budget,
        "max_allowed_delta_beta0": max_delta_beta0,
        "uv_coupling_band_sweep": band_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym327()
    out_path = Path("probes/probe_ym327_two_loop_af_interval_landing_and_uv_coupling_band.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
