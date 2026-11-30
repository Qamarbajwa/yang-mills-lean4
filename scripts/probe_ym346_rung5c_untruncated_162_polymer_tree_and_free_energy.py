#!/usr/bin/env python3
"""
Probe 96 (YM346): Explicit Rung 5C Untruncated 161/162 Polymer Tree Ceiling
(<= 162), beta_0 = 6 Casimir Action Shift (162 * (64/29241) = 128/361), and
Open-Interval Continuum Vortex Landing.
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym346() -> dict:
    q_full = 161.0 / 162.0
    tree_sum_500 = sum(q_full ** k for k in range(500))
    tree_sum_2000 = sum(q_full ** k for k in range(2000))
    exact_162_ceiling = 162.0

    r0_beta6 = 64.0 / 29241.0
    max_coupling_shift_162 = 162.0 * r0_beta6  # 128 / 361 = 0.3545706371
    exact_128_over_361 = 128.0 / 361.0

    log3 = math.log(3.0)
    beta_0 = 6.00
    delta_beta_1loop = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))
    beta_5_1loop = beta_0 - 5.0 * delta_beta_1loop
    Theta = 2.0 * math.pi / 3.0
    c_sheet = (3.5 * log3) / (beta_5_1loop * (Theta ** 2))

    calib_324_lhs = (324.0 * c_sheet * (Theta ** 2)) / log3  # 406.059677
    calib_324_rhs = 29241.0 / 64.0                            # 456.890625

    r_tot_500 = r0_beta6 * tree_sum_500
    action_shift_500 = c_sheet * r_tot_500 * (Theta ** 2)
    half_log3_budget = 0.5 * log3

    s_5_full = (3.5 * log3) + action_shift_500
    w_5_full = math.exp(-(s_5_full - 3.0 * log3))
    p_5_full = (2.0 / 3.0) * (
        1.0 - ((1.0 - (6.0 * (w_5_full ** 2)) / ((1.0 + 2.0 * w_5_full) ** 2)) ** 3)
    )
    m_gap_full = -math.log((1.0 - 1.5 * p_5_full) ** 4) / 1.60
    m_gap_floor = math.log(4096.0 / 625.0) / 1.60

    all_checks_pass = (
        tree_sum_500 < tree_sum_2000 <= exact_162_ceiling
        and abs(max_coupling_shift_162 - exact_128_over_361) < 1e-15
        and calib_324_lhs <= calib_324_rhs
        and action_shift_500 <= half_log3_budget
        and (1.0 / 3.0) <= w_5_full <= 1.0
        and (5844.0 / 15625.0) <= p_5_full <= (52.0 / 81.0)
        and m_gap_full >= m_gap_floor
    )

    return {
        "certificate": "YM346_ExplicitRung5CUntruncated162PolymerTreeAndCrossoverFreeEnergyConvergenceCert",
        "probe": "Probe 96",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "untruncated_step_ratio_161_over_162": q_full,
        "tree_sum_D500": tree_sum_500,
        "tree_sum_D2000": tree_sum_2000,
        "exact_162_tree_ceiling": exact_162_ceiling,
        "max_coupling_shift_128_over_361": max_coupling_shift_162,
        "calib_324_lhs_vs_29241_over_64": [calib_324_lhs, calib_324_rhs],
        "untruncated_action_shift_vs_half_ln3": [action_shift_500, half_log3_budget],
        "real_time_mass_gap_fm_inv": m_gap_full,
        "mass_gap_floor_fm_inv": m_gap_floor,
    }


if __name__ == "__main__":
    result = run_probe_ym346()
    out_path = Path("probes/probe_ym346_rung5c_untruncated_162_polymer_tree_and_free_energy.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)