#!/usr/bin/env python3
"""
Probe 65 (YM315): Deep-UV Asymptotic-Freedom Shell Growth (K_uv >= 16 Surpasses
the Unassisted Unit-Exchange Threshold), Intermediate-Shell Bootstrap Invariance,
and Unassisted Unit-Exchange Master Continuum Lock.
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym315() -> dict:
    # -------------------------------------------------------------------------
    # Suite 1: Deep-UV Asymptotic-Freedom Shell Growth (K_uv -> infinity)
    # -------------------------------------------------------------------------
    log3 = math.log(3.0)
    half_log3 = 0.5 * log3  # 0.5493061443340549
    phi = 0.5 * (1.0 + math.sqrt(5.0))  # 1.618033988749895

    beta_0 = 6.00
    delta_beta_1loop = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))  # 0.5794015654
    beta_5_1loop = beta_0 - 5.0 * delta_beta_1loop  # 3.102992173
    Theta = 2.0 * math.pi / 3.0
    c_sheet = (3.5 * log3) / (beta_5_1loop * (Theta ** 2))
    C_poly = 1.20

    beta_uv_fib_thresh = math.sqrt((2.0 * phi * c_sheet * C_poly * (Theta ** 2)) / log3)
    beta_uv_unit_thresh = math.sqrt((162.0 * c_sheet * C_poly * (Theta ** 2)) / log3)

    uv_shell_sweep = []
    suite1_pass = delta_beta_1loop > 0.57
    for k_uv in [0, 4, 8, 12, 16, 20, 32]:
        beta_uv_k = beta_0 + k_uv * delta_beta_1loop
        r0_k = C_poly / (beta_uv_k ** 2)
        seed_action_k = c_sheet * r0_k * (Theta ** 2)
        surpasses_fib = beta_uv_k >= beta_uv_fib_thresh
        surpasses_unit = beta_uv_k >= beta_uv_unit_thresh

        if k_uv >= 16 and not (surpasses_unit and beta_uv_k >= (378.0 / 25.0)):
            suite1_pass = False

        uv_shell_sweep.append({
            "K_uv": k_uv,
            "beta_uv_K": beta_uv_k,
            "R0_uv_K": r0_k,
            "seed_action_K": seed_action_k,
            "surpasses_fib_threshold_2p093": surpasses_fib,
            "surpasses_unit_threshold_14p808": surpasses_unit,
        })

    # -------------------------------------------------------------------------
    # Suite 2: Intermediate-Shell Bootstrap Invariance (m = 1 .. N_shells = 200)
    # -------------------------------------------------------------------------
    unit_seed_ceiling = log3 / 162.0
    R0_unit_max = unit_seed_ceiling / (c_sheet * (Theta ** 2))
    q_unit = 8.0 * (10.0 / 81.0)  # 80 / 81

    bootstrap_trace = []
    suite2_pass = True
    for m_step in [1, 2, 3, 4, 5, 10, 25, 50, 100, 200]:
        partial_r = sum(R0_unit_max * (q_unit ** k) for k in range(m_step))
        partial_shift = c_sheet * partial_r * (Theta ** 2)
        beta_m_eff = beta_5_1loop + partial_r
        s_m_eff = (c_sheet * beta_m_eff) * (Theta ** 2)
        w_m = math.exp(-(s_m_eff - 3.0 * log3))
        p_m = (2.0 / 3.0) * (1.0 - ((1.0 - (6.0 * (w_m ** 2)) / ((1.0 + 2.0 * w_m) ** 2)) ** 3))
        chi_m = 1.0 - 1.5 * p_m
        eight_chi8_m = 8.0 * abs((9.0 * (chi_m ** 2) - 1.0) / 8.0)

        if not (
            partial_r <= 81.0 * R0_unit_max + 1e-14
            and partial_shift <= half_log3 + 1e-14
            and 3.0 * log3 - 1e-14 <= s_m_eff <= 4.0 * log3 + 1e-14
            and eight_chi8_m <= (80.0 / 81.0) + 1e-14
        ):
            suite2_pass = False

        bootstrap_trace.append({
            "intermediate_shell_m": m_step,
            "partial_R_m": partial_r,
            "partial_action_shift": partial_shift,
            "intermediate_w_m": w_m,
            "intermediate_eight_chi8_contraction": eight_chi8_m,
        })

    # -------------------------------------------------------------------------
    # Suite 3: Unassisted Unit-Exchange Deep-UV Master Lock at K_uv = 16
    # -------------------------------------------------------------------------
    beta_uv_16 = beta_0 + 16.0 * delta_beta_1loop  # 15.270425 > 14.807843
    r0_unit_16 = C_poly / (beta_uv_16 ** 2)
    r_tot_unit_16 = sum(r0_unit_16 * (q_unit ** k) for k in range(5))
    beta_5_unit_16 = beta_5_1loop + r_tot_unit_16
    s_5_unit_16 = (c_sheet * beta_5_unit_16) * (Theta ** 2)
    w_5_unit_16 = math.exp(-(s_5_unit_16 - 3.0 * log3))
    p_5_unit_16 = (2.0 / 3.0) * (
        1.0 - ((1.0 - (6.0 * (w_5_unit_16 ** 2)) / ((1.0 + 2.0 * w_5_unit_16) ** 2)) ** 3)
    )
    u0_unit_16 = (1.0 - 1.5 * p_5_unit_16) ** 4

    suite3_pass = (
        beta_uv_16 > beta_uv_unit_thresh
        and 3.0 * log3 <= s_5_unit_16 <= 4.0 * log3
        and (1.0 / 3.0) <= w_5_unit_16 <= 1.0
        and u0_unit_16 <= (625.0 / 4096.0) < (1.0 / 6.0)
    )

    all_checks_pass = suite1_pass and suite2_pass and suite3_pass

    return {
        "certificate": "YM315_DeepUVAsymptoticFreedomScaleThresholdBootstrapInvarianceAndUnitMasterLockCert",
        "probe": "Probe 65",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (first-principles 4D SU(3) RG flow proving 0 <= R_0_unit <= C_poly / beta_uv^2 with ratio <= 80/81 as a -> 0, L -> infty)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "beta_uv_fib_threshold": beta_uv_fib_thresh,
        "beta_uv_unit_threshold": beta_uv_unit_thresh,
        "beta_uv_at_K16": beta_uv_16,
        "R0_unit_at_K16": r0_unit_16,
        "five_shell_unit_R_tot_at_K16": r_tot_unit_16,
        "fugacity_w5_unit_at_K16": w_5_unit_16,
        "pontryagin_p5_unit_at_K16": p_5_unit_16,
        "seed_box_purity_u0_unit_at_K16": u0_unit_16,
        "deep_uv_shell_growth_sweep": uv_shell_sweep,
        "intermediate_shell_bootstrap_trace": bootstrap_trace,
    }


if __name__ == "__main__":
    result = run_probe_ym315()
    out_path = Path("probes/probe_ym315_deep_uv_af_scale_threshold_bootstrap_and_unit_master_lock.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
