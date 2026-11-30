#!/usr/bin/env python3
"""
Probe 63 (YM313): Dual Golden-Ratio (<= ln 3 / (2*phi)) and Unit-Exchange
(<= ln 3 / 162) UV Polymer Seed Laws, Asymptotic-Freedom UV Coupling Threshold,
and Multi-Shell Accumulation into YM311.

Author: Qamar Munawer
Date: 2026-11-29
Methodology Note: ai is being used as a tool
Epistemic Lock: status: verified-finite | open_horizon_lock: STRICTLY OPEN
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym313() -> dict:
    # -------------------------------------------------------------------------
    # Suite 1: Dual Golden-Ratio & Unit-Exchange UV Polymer Seed Laws
    # -------------------------------------------------------------------------
    log3 = math.log(3.0)
    half_log3 = 0.5 * log3
    phi = 0.5 * (1.0 + math.sqrt(5.0))

    fib_seed_action_ceiling = log3 / (2.0 * phi)
    unit_seed_action_ceiling = log3 / 162.0

    beta_0 = 6.00
    delta_beta_1loop = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))
    beta_5_1loop = beta_0 - 5.0 * delta_beta_1loop
    Theta = 2.0 * math.pi / 3.0
    c_sheet = (3.5 * log3) / (beta_5_1loop * (Theta ** 2))

    R0_fib_max = fib_seed_action_ceiling / (c_sheet * (Theta ** 2))
    R0_unit_max = unit_seed_action_ceiling / (c_sheet * (Theta ** 2))

    q_fib = 8.0 * (10.0 / 81.0) * (1.0 / (phi ** 2))
    q_unit = 8.0 * (10.0 / 81.0)

    dual_shell_sweep = []
    suite1_pass = R0_fib_max > 0.25 and R0_unit_max > 0.005

    for n_shells in [1, 5, 10, 50, 200]:
        sum_fib = sum(R0_fib_max * (q_fib ** k) for k in range(n_shells))
        sum_unit = sum(R0_unit_max * (q_unit ** k) for k in range(n_shells))
        shift_fib = c_sheet * sum_fib * (Theta ** 2)
        shift_unit = c_sheet * sum_unit * (Theta ** 2)

        if not (
            sum_fib <= R0_fib_max * phi + 1e-14
            and shift_fib <= half_log3 + 1e-14
            and sum_unit <= 81.0 * R0_unit_max + 1e-14
            and shift_unit <= half_log3 + 1e-14
        ):
            suite1_pass = False

        dual_shell_sweep.append({
            "N_shells": n_shells,
            "fib_cumulative_R_tot": round(sum_fib, 10),
            "fib_action_shift": round(shift_fib, 10),
            "unit_cumulative_R_tot": round(sum_unit, 10),
            "unit_action_shift": round(shift_unit, 10),
            "half_log3_tolerance": round(half_log3, 10),
        })

    # -------------------------------------------------------------------------
    # Suite 2: Asymptotic-Freedom UV Coupling Threshold (R_0 <= C_poly / beta_uv^2)
    # -------------------------------------------------------------------------
    C_poly = 1.20
    beta_uv_fib_min = math.sqrt((2.0 * phi * c_sheet * C_poly * (Theta ** 2)) / log3)
    beta_uv_unit_min = math.sqrt((162.0 * c_sheet * C_poly * (Theta ** 2)) / log3)

    beta_uv_sample = 6.00
    r0_at_beta6 = C_poly / (beta_uv_sample ** 2)
    seed_action_at_beta6 = c_sheet * r0_at_beta6 * (Theta ** 2)

    suite2_pass = (
        beta_uv_fib_min < beta_uv_sample
        and seed_action_at_beta6 <= fib_seed_action_ceiling
    )

    # -------------------------------------------------------------------------
    # Suite 3: End-to-End Wiring into YM311 Continuum Vortex Window at beta_uv = 6.0
    # -------------------------------------------------------------------------
    r_tot_beta6_5shell = sum(r0_at_beta6 * (q_fib ** k) for k in range(5))
    beta_5_perturbed = beta_5_1loop + r_tot_beta6_5shell
    s_5_perturbed = (c_sheet * beta_5_perturbed) * (Theta ** 2)
    w_5 = math.exp(-(s_5_perturbed - 3.0 * log3))
    p_5 = (2.0 / 3.0) * (1.0 - ((1.0 - (6.0 * (w_5 ** 2)) / ((1.0 + 2.0 * w_5) ** 2)) ** 3))
    chi_m = 1.0 - 1.5 * p_5
    u0_5 = chi_m ** 4
    eight_chi8 = 8.0 * abs((9.0 * (chi_m ** 2) - 1.0) / 8.0)

    suite3_pass = (
        3.0 * log3 <= s_5_perturbed <= 4.0 * log3
        and (1.0 / 3.0) <= w_5 <= 1.0
        and (5844.0 / 15625.0) <= p_5 <= (52.0 / 81.0)
        and u0_5 <= (625.0 / 4096.0)
        and eight_chi8 <= (80.0 / 81.0)
    )

    all_checks_pass = bool(suite1_pass and suite2_pass and suite3_pass)

    return {
        "certificate": "YM313_DualUVPolymerSeedLawsAndAFThresholdCert",
        "probe": "Probe 63",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (first-principles 4D SU(3) RG flow proving |R k| <= R_0 * (80/81)^k across crossover as a -> 0, L -> infty)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "suite1_pass": suite1_pass,
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "fib_seed_action_ceiling_ln3_over_2phi": round(fib_seed_action_ceiling, 10),
        "unit_seed_action_ceiling_ln3_over_162": round(unit_seed_action_ceiling, 10),
        "R0_fib_max": round(R0_fib_max, 8),
        "R0_unit_max": round(R0_unit_max, 8),
        "beta_uv_fib_threshold": round(beta_uv_fib_min, 8),
        "beta_uv_unit_threshold": round(beta_uv_unit_min, 8),
        "beta_uv_sample_6p0_seed_action": round(seed_action_at_beta6, 10),
        "beta_5_perturbed_at_beta6": round(beta_5_perturbed, 8),
        "fugacity_w5_at_beta6": round(w_5, 8),
        "pontryagin_p5_at_beta6": round(p_5, 8),
        "seed_box_purity_u0_at_beta6": round(u0_5, 10),
        "eight_neighbor_adjoint_factor_at_beta6": round(eight_chi8, 10),
        "dual_shell_accumulation_sweep": dual_shell_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym313()
    out_path = Path(r"D:\Comfy UI\yang mills and the mass gap\probes\probe_ym313_dual_uv_polymer_seed_laws_and_af_coupling_threshold.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps({
        "probe": result["probe"],
        "all_checks_pass": result["all_checks_pass"],
        "unit_seed_action_ceiling_ln3_over_162": result["unit_seed_action_ceiling_ln3_over_162"],
        "R0_unit_max": result["R0_unit_max"],
        "beta_uv_fib_threshold": result["beta_uv_fib_threshold"],
        "beta_uv_unit_threshold": result["beta_uv_unit_threshold"],
        "beta_uv_sample_6p0_seed_action": result["beta_uv_sample_6p0_seed_action"],
        "seed_box_purity_u0_at_beta6": result["seed_box_purity_u0_at_beta6"],
        "eight_neighbor_adjoint_factor_at_beta6": result["eight_neighbor_adjoint_factor_at_beta6"],
    }, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
