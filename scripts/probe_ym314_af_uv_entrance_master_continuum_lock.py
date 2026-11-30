#!/usr/bin/env python3
"""
Probe 64 (YM314): Deep-UV Asymptotic-Freedom Entrance Coupling Master Continuum
Lock (beta_uv in [2.5, 16.0] & Unassisted Unit-Exchange 1000-Shell Sweep).

Author: Qamar Munawer
Date: 2026-11-29
Methodology Note: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym314() -> dict:
    # -------------------------------------------------------------------------
    # Suite 1: Unassisted Unit-Exchange <= ln 3 / 162 up to N_shells = 1000
    # -------------------------------------------------------------------------
    log3 = math.log(3.0)
    half_log3 = 0.5 * log3
    phi = 0.5 * (1.0 + math.sqrt(5.0))

    unit_seed_action_ceiling = log3 / 162.0
    fib_seed_action_ceiling = log3 / (2.0 * phi)

    beta_0 = 6.00
    delta_beta_1loop = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))
    beta_5_1loop = beta_0 - 5.0 * delta_beta_1loop
    Theta = 2.0 * math.pi / 3.0
    c_sheet = (3.5 * log3) / (beta_5_1loop * (Theta ** 2))

    R0_unit_max = unit_seed_action_ceiling / (c_sheet * (Theta ** 2))
    q_unit = 8.0 * (10.0 / 81.0)

    unit_shell_sweep = []
    suite1_pass = R0_unit_max > 0.005 and q_unit < 1.0

    for n_shells in [1, 5, 10, 50, 200, 1000]:
        sum_unit = sum(R0_unit_max * (q_unit ** k) for k in range(n_shells))
        shift_unit = c_sheet * sum_unit * (Theta ** 2)
        if not (
            sum_unit <= 81.0 * R0_unit_max + 1e-14
            and shift_unit <= half_log3 + 1e-14
        ):
            suite1_pass = False
        unit_shell_sweep.append({
            "N_shells": n_shells,
            "unit_cumulative_R_tot": round(sum_unit, 10),
            "ceiling_81_R0_unit": round(81.0 * R0_unit_max, 10),
            "unit_action_shift": round(shift_unit, 10),
            "half_log3_tolerance": round(half_log3, 10),
        })

    # -------------------------------------------------------------------------
    # Suite 2: Deep-UV Asymptotic-Freedom Entrance Master Sweep (beta_uv = 2.5..16.0)
    # -------------------------------------------------------------------------
    C_poly = 1.20
    beta_uv_fib_min = math.sqrt((2.0 * phi * c_sheet * C_poly * (Theta ** 2)) / log3)
    beta_uv_unit_min = math.sqrt((162.0 * c_sheet * C_poly * (Theta ** 2)) / log3)

    q_fib = 8.0 * (10.0 / 81.0) * (1.0 / (phi ** 2))
    uv_coupling_sweep = []
    suite2_pass = beta_uv_fib_min < 2.20 and beta_uv_unit_min < 15.0

    for beta_uv in [2.5, 4.0, 6.0, 10.0, 16.0]:
        r0_uv = C_poly / (beta_uv ** 2)
        seed_action = c_sheet * r0_uv * (Theta ** 2)
        r_tot_5 = sum(r0_uv * (q_fib ** k) for k in range(5))
        beta_5 = beta_5_1loop + r_tot_5
        s_5 = (c_sheet * beta_5) * (Theta ** 2)
        w_5 = math.exp(-(s_5 - 3.0 * log3))
        p_5 = (2.0 / 3.0) * (1.0 - ((1.0 - (6.0 * (w_5 ** 2)) / ((1.0 + 2.0 * w_5) ** 2)) ** 3))
        chi_m = 1.0 - 1.5 * p_5
        u0_5 = chi_m ** 4
        eight_chi8 = 8.0 * abs((9.0 * (chi_m ** 2) - 1.0) / 8.0)

        if not (
            seed_action <= fib_seed_action_ceiling
            and 3.0 * log3 <= s_5 <= 4.0 * log3
            and (1.0 / 3.0) <= w_5 <= 1.0
            and (5844.0 / 15625.0) <= p_5 <= (52.0 / 81.0)
            and u0_5 <= (625.0 / 4096.0)
            and eight_chi8 <= (80.0 / 81.0)
        ):
            suite2_pass = False

        uv_coupling_sweep.append({
            "beta_uv": beta_uv,
            "R0_uv": round(r0_uv, 8),
            "seed_action": round(seed_action, 10),
            "R_tot_5shell": round(r_tot_5, 8),
            "fugacity_w5": round(w_5, 8),
            "pontryagin_p5": round(p_5, 8),
            "seed_box_purity_u0": round(u0_5, 10),
            "eight_neighbor_adjoint_factor": round(eight_chi8, 10),
        })

    all_checks_pass = bool(suite1_pass and suite2_pass)

    return {
        "certificate": "YM314_AsymptoticFreedomUVEntranceMasterContinuumLockCert",
        "probe": "Probe 64",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (first-principles 4D SU(3) RG flow proving R_0 <= C_poly / beta_uv^2 with ratio <= 80/81 as a -> 0, L -> infty)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "unit_seed_action_ceiling_ln3_over_162": round(unit_seed_action_ceiling, 10),
        "fib_seed_action_ceiling_ln3_over_2phi": round(fib_seed_action_ceiling, 10),
        "max_allowed_unit_uv_seed_R0": round(R0_unit_max, 8),
        "beta_uv_fib_threshold": round(beta_uv_fib_min, 8),
        "beta_uv_unit_threshold": round(beta_uv_unit_min, 8),
        "unit_shell_accumulation_sweep": unit_shell_sweep,
        "asymptotic_freedom_uv_coupling_sweep": uv_coupling_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym314()
    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym314_af_uv_entrance_master_continuum_lock.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps({
        "probe": result["probe"],
        "all_checks_pass": result["all_checks_pass"],
        "unit_1000shell_shift": result["unit_shell_accumulation_sweep"][-1]["unit_action_shift"],
        "beta_uv_fib_threshold": result["beta_uv_fib_threshold"],
        "beta_uv_unit_threshold": result["beta_uv_unit_threshold"],
        "beta_2p5_purity_u0": result["asymptotic_freedom_uv_coupling_sweep"][0]["seed_box_purity_u0"],
        "beta_16_purity_u0": result["asymptotic_freedom_uv_coupling_sweep"][-1]["seed_box_purity_u0"],
    }, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
