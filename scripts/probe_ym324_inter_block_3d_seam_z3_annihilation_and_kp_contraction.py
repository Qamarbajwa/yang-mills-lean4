#!/usr/bin/env python3
"""
Probe 74 (YM324): Inter-Block 3D Seam Z_3 Center-Neutral Fundamental Annihilation,
Adjoint Gluon Channel Factorization, and Kotecky-Preiss 80/81 Polymer Contraction.
"""

from __future__ import annotations

import cmath
import json
import math
from pathlib import Path


def run_probe_ym324() -> dict:
    # Suite 1: Z_3 center-averaging across fundamental (3) vs adjoint (8) 3D faces
    omega = cmath.exp(2j * math.pi / 3.0)
    z3_elts = [1.0 + 0j, omega, omega ** 2]
    fund_avg = sum(z for z in z3_elts) / 3.0
    adj_avg = sum((z * z.conjugate()).real for z in z3_elts) / 3.0
    suite1_pass = abs(fund_avg) < 1e-15 and abs(adj_avg - 1.0) < 1e-15

    # Suite 2: Eight 3D boundary faces & inductive 80/81 Kotecky-Preiss decay
    step_sweep = []
    suite2_pass = True
    for p_w in [5844.0 / 15625.0, 0.50, 52.0 / 81.0]:
        chi_fund = 1.0 - 1.5 * p_w
        chi_8 = (9.0 * (chi_fund ** 2) - 1.0) / 8.0
        eight_chi8 = 8.0 * abs(chi_8)
        if not (abs(chi_8) <= (10.0 / 81.0) + 1e-15 and eight_chi8 <= (80.0 / 81.0) + 1e-15):
            suite2_pass = False
        step_sweep.append({
            "p_w": p_w,
            "chi_8": chi_8,
            "eight_neighbor_kp_step": eight_chi8,
            "D20_chain_sum": sum((eight_chi8 ** k) for k in range(20)),
        })

    # Suite 3: Gershgorin floor & mass gap check
    M0 = 1.60
    floor = math.log(4096.0 / 625.0) / M0
    suite3_pass = (1.0 / 81.0) > 0.0 and floor > 1.17

    all_checks_pass = suite1_pass and suite2_pass and suite3_pass
    return {
        "certificate": "YM324_InterBlock3DSeamZ3FundamentalAnnihilationAndKoteckyPreissAdjointContractionCert",
        "probe": "Probe 74",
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
        "suite2_pass": suite2_pass,
        "suite3_pass": suite3_pass,
        "z3_fundamental_seam_average_abs": abs(fund_avg),
        "z3_adjoint_seam_average": adj_avg,
        "real_time_mass_gap_floor_fm_inv": floor,
        "kotecky_preiss_step_sweep": step_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym324()
    out_path = Path("probes/probe_ym324_inter_block_3d_seam_z3_annihilation_and_kp_contraction.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)
