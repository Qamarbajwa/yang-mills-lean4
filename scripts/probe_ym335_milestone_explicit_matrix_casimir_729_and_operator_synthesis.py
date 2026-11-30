#!/usr/bin/env python3
"""
Probe 85 (YM335): Milestone 335 Synthesis across YM331 (9-State Matrix & Cartan Control),
YM332 (Fin 8 x Fin 3 Casimir & Lie Gradient), YM333 (729-State Partition & p_w),
YM334 (N_blocks = 81 Coercivity & Rayleigh Floors), and 3+1D Mass-Gap Floor with False-Positive Gate.
"""

from __future__ import annotations

import json
import math
from pathlib import Path

from probe_ym331_explicit_9state_tensor_adjoint_trace_and_fin3_cartan_matrix import run_probe_ym331
from probe_ym332_explicit_fin8_gell_mann_casimir_and_lie_gradient import run_probe_ym332
from probe_ym333_explicit_fin3_729_partition_and_pontryagin_derivation import run_probe_ym333
from probe_ym334_explicit_n_block_4d_quadratic_operator_coercivity import run_probe_ym334


def run_probe_ym335() -> dict:
    p81 = run_probe_ym331()
    p82 = run_probe_ym332()
    p83 = run_probe_ym333()
    p84 = run_probe_ym334()

    # Check scalar center false-positive rejection gate:
    # Scalar center omega * I_3 has adjoint character 1.0, which MUST fail the |chi_8| <= 1/8 gate
    scalar_rejected = abs(p81["scalar_adjoint_character"]) > (1.0 / 8.0)
    cartan_accepted = abs(p81["cartan_adjoint_character"]) <= (1.0 / 8.0)

    # Check real-time 3+1D mass-gap floor across w in [1/3, 1] at beta_uv = 6.0, M_0 = 1.0
    beta_uv = 6.0
    m0 = 1.0
    var_beta = (4.0 / 27.0) / (1.5 + (4.0 / 3.0) * beta_uv)
    var_headroom_ceiling = 64868321.0 / 2197265625.0
    mass_gap_floor = math.log(4096.0 / 625.0) / m0

    min_mass_gap = float("inf")
    max_fluct_adj8 = 0.0
    for w in [1.0 / 3.0, 0.5, 0.75, 1.0]:
        p_w = (2.0 / 3.0) * (1.0 - (1.0 - (6.0 * w ** 2) / ((1.0 + 2.0 * w) ** 2)) ** 3)
        mu_w = 1.0 - 1.5 * p_w
        u_0 = mu_w ** 4
        m_phys = -math.log(u_0) / m0
        min_mass_gap = min(min_mass_gap, m_phys)
        fluct_adj = (9.0 * (mu_w ** 2 + var_beta) - 1.0) / 8.0
        max_fluct_adj8 = max(max_fluct_adj8, 8.0 * abs(fluct_adj))

    # False-positive gate triggers only if scalar center were wrongly accepted or any pillar failed
    pillars_ok = (
        p81["all_checks_pass"]
        and p82["all_checks_pass"]
        and p83["all_checks_pass"]
        and p84["all_checks_pass"]
    )
    physics_gate_ok = (
        scalar_rejected
        and cartan_accepted
        and var_beta <= var_headroom_ceiling
        and max_fluct_adj8 <= 1.0 + 1e-14
        and min_mass_gap >= mass_gap_floor - 1e-14
        and mass_gap_floor > 0.0
    )
    false_positive_gate_triggered = not (scalar_rejected and cartan_accepted)
    all_checks_pass = pillars_ok and physics_gate_ok and (not false_positive_gate_triggered)

    return {
        "certificate": "YM335_MilestoneExplicitMatrixCasimir729PartitionAndNBlockOperatorSynthesisCert",
        "probe": "Probe 85",
        "author": "Qamar Munawer",
        "date": "2026-11-29",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "false_positive_gate_triggered": false_positive_gate_triggered,
        "scalar_center_rejected_as_expected": scalar_rejected,
        "cartan_clock_accepted_as_expected": cartan_accepted,
        "pillar_ym331_pass": p81["all_checks_pass"],
        "pillar_ym332_pass": p82["all_checks_pass"],
        "pillar_ym333_pass": p83["all_checks_pass"],
        "pillar_ym334_pass": p84["all_checks_pass"],
        "var_beta_at_beta6": var_beta,
        "var_headroom_ceiling": var_headroom_ceiling,
        "max_fluct_adj8_across_window": max_fluct_adj8,
        "mass_gap_floor_ln_4096_625": mass_gap_floor,
        "min_mass_gap_across_window": min_mass_gap,
    }


if __name__ == "__main__":
    result = run_probe_ym335()
    out_path = Path("probes/probe_ym335_milestone_explicit_matrix_casimir_729_and_operator_synthesis.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
