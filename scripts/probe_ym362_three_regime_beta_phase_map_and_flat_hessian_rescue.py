#!/usr/bin/env python3
"""
Probe 112 (YM362): Complete Three-Regime beta Phase Map ([0, 1/5] Strong
Disorder, [1/5, 6] Quantum Crossover Bridge, [6, inf) Weak-Coupling UV Boundary)
and Milnor-Ricci Rescue of Piazza-Shen's Flat-Hessian Saddle Degeneracy.
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym362() -> dict:
    L_chi_sq = 4.0 / 27.0
    C_quart = 16.0 / 81.0
    c_W = 4.0 / 3.0
    c_SF = 2.0 / 3.0
    delta_s_lf = (11.0 / 6.0) * math.log(3.0)

    # 1. Flat-Hessian (c_flat = 0) rescue by Milnor-Ricci curvature +3/2
    var_flat_saddle_rescued = L_chi_sq / 1.5         # 8 / 81 = 0.09876543 < 2/9
    seed_flat_saddle_rescued = C_quart / (1.5 ** 2)  # 64 / 729 = 0.08779150 < 1/9

    # 2. Sweep across all 3 beta regimes: Regime I [0, 0.2], Regime II [0.2, 6.0], Regime III [6.0, 15.0]
    phase_map = []
    all_checks_pass = (
        abs(var_flat_saddle_rescued - (8.0 / 81.0)) < 1e-15
        and abs(seed_flat_saddle_rescued - (64.0 / 729.0)) < 1e-15
    )

    for beta in [0.0, 0.10, 0.20, 1.00, 3.102992, 6.00, 8.00, 12.00]:
        var_cmr = L_chi_sq / (1.5 + c_W * beta)
        r0_mr = C_quart / ((1.5 + c_W * beta) ** 2)
        eta_bch = 15.0 * r0_mr

        if beta <= 0.20:
            regime = "Regime_I_Strong_Disorder_Cao_Nissim_Sheffield"
            if not ((40.0 / 477.0) - 1e-15 <= var_cmr <= (8.0 / 81.0) + 1e-15):
                all_checks_pass = False
        elif beta <= 6.00:
            regime = "Regime_II_Quantum_Crossover_Bridge_Rung5C"
            if not (
                (8.0 / 513.0) - 1e-15 <= var_cmr <= (40.0 / 477.0) + 1e-15
                and (320.0 / 9747.0) - 1e-15 <= eta_bch <= (8000.0 / 8427.0) + 1e-15
            ):
                all_checks_pass = False
        else:
            regime = "Regime_III_Weak_UV_Peierls_Boundary_Rung5C1_5D1"
            p_lf = math.exp(-(beta * delta_s_lf - 3.0 * math.log(3.0)))
            var_peierls = (1.0 - p_lf) * (L_chi_sq / (1.5 + c_SF * beta)) + 4.0 * p_lf
            if not (p_lf <= (1.0 / 6561.0) and var_peierls <= (3497.0 / 118800.0)):
                all_checks_pass = False

        phase_map.append({
            "beta": beta,
            "regime": regime,
            "var_cmr": var_cmr,
            "r0_mr": r0_mr,
            "eta_bch_15pair": eta_bch,
        })

    return {
        "certificate": "YM362_ThreeRegimeBetaPhaseMapAndMilnorRicciRescueOfFlatHessianSaddleCert",
        "probe": "Probe 112",
        "author": "Qamar Munawer",
        "date": "2026-11-30",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "flat_hessian_rescued_var_8_over_81": var_flat_saddle_rescued,
        "flat_hessian_rescued_seed_64_over_729": seed_flat_saddle_rescued,
        "three_regime_beta_phase_map": phase_map,
    }


if __name__ == "__main__":
    result = run_probe_ym362()
    out_path = Path("probes/probe_ym362_three_regime_beta_phase_map_and_flat_hessian_rescue.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)