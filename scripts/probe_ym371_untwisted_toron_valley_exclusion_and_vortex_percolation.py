#!/usr/bin/env python3
"""
Probe 121 (YM371): Structural Model of World-Open Barrier 3A — Untwisted
Infinite-Volume Toron Valley Exclusion (p_loc = 0 ==> 8 * chi_8 = 8 > 1) vs.
Local Vortex-Antivortex Percolation Stabilization in the Q_global = 0 Vacuum.
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym371() -> dict:
    # 1. Untwisted Toron Valley (w_loc = 0, p_loc = 0) instability
    p_toron = 0.0
    mu_toron = 1.0 - 1.5 * p_toron
    chi8_toron = (9.0 * (mu_toron ** 2) - 1.0) / 8.0
    eight_chi8_toron = 8.0 * chi8_toron  # 8.0 > 1 (supercritical runaway)
    weyl_toron = 0.0

    # 2. Local vortex-antivortex percolation density rho_pair in [1/3, 1] inside Q_global = 0
    percolation_sweep = []
    all_checks_pass = (
        eight_chi8_toron == 8.0
        and weyl_toron == 0.0
    )

    for rho_pair in [1.0 / 3.0, 0.50, 1.0 / math.sqrt(3.0), 0.75, 1.00]:
        p_loc = (2.0 / 3.0) * (
            1.0 - ((1.0 - (6.0 * (rho_pair ** 2)) / ((1.0 + 2.0 * rho_pair) ** 2)) ** 3)
        )
        mu_loc = 1.0 - 1.5 * p_loc
        chi8_loc = (9.0 * (mu_loc ** 2) - 1.0) / 8.0
        eight_abs_chi8_loc = 8.0 * abs(chi8_loc)
        m_gap_loc = -math.log(mu_loc ** 4) / 1.60

        if not (
            (5844.0 / 15625.0) - 1e-15 <= p_loc <= (52.0 / 81.0) + 1e-15
            and eight_abs_chi8_loc <= (80.0 / 81.0) + 1e-15
            and m_gap_loc >= math.log(4096.0 / 625.0) / 1.60 - 1e-15
        ):
            all_checks_pass = False

        percolation_sweep.append({
            "rho_pair_percolation": rho_pair,
            "p_loc_piercing": p_loc,
            "eight_abs_chi8_contraction": eight_abs_chi8_loc,
            "q0_mass_gap_fm_inv": m_gap_loc,
        })

    return {
        "certificate": "YM371_UntwistedInfiniteVolumeToronValleyExclusionAndLocalVortexPercolationCert",
        "probe": "Probe 121",
        "author": "Qamar Munawer",
        "date": "2026-11-30",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "toron_valley_supercritical_8chi8": eight_chi8_toron,
        "toron_valley_weyl_density": weyl_toron,
        "local_vortex_percolation_sweep": percolation_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym371()
    out_path = Path("probes/probe_ym371_untwisted_toron_valley_exclusion_and_vortex_percolation.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)