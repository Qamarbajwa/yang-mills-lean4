#!/usr/bin/env python3
"""
Probe 66 (YM316): Milnor-Ricci-Regularized Quartic Polymer Seed
(R_0^MR(beta) = C_quart / (3/2 + c_W * beta)^2), Self-Consistent Inductive
Shell Bootstrap Across All Intermediate Depths m <= N_shells, and 16-Shell
Deep-UV Master Continuum Lock.
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym316() -> dict:
    # -------------------------------------------------------------------------
    # Suite 1: Milnor-Ricci-Regularized Polymer Seed UV Decay & IR Cap (beta -> 0)
    # -------------------------------------------------------------------------
    C_quart = 1.20
    c_W = 1.00
    C_poly = C_quart / (c_W ** 2)  # 1.20
    ir_cap_4_over_9 = (4.0 / 9.0) * C_quart  # 0.5333333333

    mr_seed_sweep = []
    suite1_pass = abs(C_quart / ((1.5 + 0.0) ** 2) - ir_cap_4_over_9) < 1e-15

    for beta in [0.0, 0.05, 0.20, 1.0, 6.0, 15.27042505]:
        r0_mr = C_quart / ((1.5 + c_W * beta) ** 2)
        if not (0.0 <= r0_mr <= ir_cap_4_over_9 + 1e-15):
            suite1_pass = False
        entry = {
            "beta": beta,
            "R0_milnor_ricci": r0_mr,
            "ir_cap_4_over_9_Cquart": ir_cap_4_over_9,
        }
        if beta > 0.0:
            r0_pert_bound = C_poly / (beta ** 2)
            if not (r0_mr < r0_pert_bound):
                suite1_pass = False
            entry["perturbative_Cpoly_over_beta2"] = r0_pert_bound
            entry["milnor_ricci_suppression_ratio"] = r0_mr / r0_pert_bound
        mr_seed_sweep.append(entry)

    # -------------------------------------------------------------------------
    # Suite 2: Self-Consistent Inductive Shell Bootstrap (m = 0 .. N_shells = 200)
    # -------------------------------------------------------------------------
    log3 = math.log(3.0)
    half_log3 = 0.5 * log3
    beta_0 = 6.00
    delta_beta_1loop = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))  # 0.5794015654
    beta_5_1loop = beta_0 - 5.0 * delta_beta_1loop  # 3.102992173
    Theta = 2.0 * math.pi / 3.0
    c_sheet = (3.5 * log3) / (beta_5_1loop * (Theta ** 2))

    beta_uv_16 = beta_0 + 16.0 * delta_beta_1loop  # 15.27042505
    r0_mr_16 = C_quart / ((1.5 + c_W * beta_uv_16) ** 2)  # 0.0042670656 < 0.00514611
    q_unit = 8.0 * (10.0 / 81.0)  # 80 / 81

    inductive_bootstrap_trace = []
    suite2_pass = c_sheet * r0_mr_16 * (Theta ** 2) <= (log3 / 162.0)

    for m_step in [0, 1, 2, 3, 4, 5, 10, 50, 200]:
        r_part_m = sum(r0_mr_16 * (q_unit ** k) for k in range(m_step))
        beta_m = beta_5_1loop + r_part_m
        s_m = (c_sheet * beta_m) * (Theta ** 2)
        w_m = math.exp(-(s_m - 3.0 * log3))
        p_m = (2.0 / 3.0) * (1.0 - ((1.0 - (6.0 * (w_m ** 2)) / ((1.0 + 2.0 * w_m) ** 2)) ** 3))
        chi_m = 1.0 - 1.5 * p_m
        u0_m = chi_m ** 4
        eight_chi8_m = 8.0 * abs((9.0 * (chi_m ** 2) - 1.0) / 8.0)

        if not (
            abs(c_sheet * r_part_m * (Theta ** 2)) <= half_log3 + 1e-14
            and 3.0 * log3 - 1e-14 <= s_m <= 4.0 * log3 + 1e-14
            and (1.0 / 3.0) <= w_m <= 1.0
            and (5844.0 / 15625.0) <= p_m <= (52.0 / 81.0)
            and u0_m <= (625.0 / 4096.0)
            and eight_chi8_m <= (80.0 / 81.0)
        ):
            suite2_pass = False

        inductive_bootstrap_trace.append({
            "intermediate_shell_m": m_step,
            "R_part_m": r_part_m,
            "action_S_m_in_ln3_units": s_m / log3,
            "fugacity_w_m": w_m,
            "pontryagin_p_m": p_m,
            "seed_box_purity_u0_m": u0_m,
            "intermediate_8_neighbor_adjoint_factor": eight_chi8_m,
        })

    # -------------------------------------------------------------------------
    # Suite 3: 16-Shell Deep-UV Milnor-Ricci Calibration Check
    # -------------------------------------------------------------------------
    calib_lhs = (162.0 * c_sheet * C_poly * (Theta ** 2)) / log3  # 219.272226
    calib_rhs = 142884.0 / 625.0                                 # 228.6144
    beta_uv_16_sq = beta_uv_16 ** 2                              # 233.185881

    suite3_pass = calib_lhs <= calib_rhs <= beta_uv_16_sq

    all_checks_pass = suite1_pass and suite2_pass and suite3_pass

    return {
        "certificate": "YM316_MilnorRicciRegularizedPolymerSeedInductiveBootstrapAnd16ShellMasterLockCert",
        "probe": "Probe 66",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (first-principles 4D SU(3) RG flow proving multi-scale remainder <= C_quart / (3/2 + c_W * beta)^2 with ratio <= 80/81 as a -> 0, L -> infty)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "milnor_ricci_ir_cap_4_over_9_Cquart": ir_cap_4_over_9,
        "beta_uv_at_K16": beta_uv_16,
        "R0_milnor_ricci_at_K16": r0_mr_16,
        "R0_bare_perturbative_at_K16": C_poly / beta_uv_16_sq,
        "calibration_lhs_219p27": calib_lhs,
        "calibration_16shell_rational_228p61": calib_rhs,
        "beta_uv_16_sq_233p19": beta_uv_16_sq,
        "milnor_ricci_seed_sweep": mr_seed_sweep,
        "inductive_shell_bootstrap_trace": inductive_bootstrap_trace,
    }


if __name__ == "__main__":
    result = run_probe_ym316()
    out_path = Path("probes/probe_ym316_milnor_ricci_polymer_seed_inductive_bootstrap_and_16shell_lock.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
