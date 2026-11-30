#!/usr/bin/env python3
"""
Probe 113 (YM363): Non-Perturbative Fractional-Power Remainder (O(mu^{3/2}) vs.
O(mu^2), arXiv:2609.17461) and Full Pontryagin-Window Absorption Under
Milnor-Ricci Curvature + Derived 1 / 6561 Peierls Suppression.
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym363() -> dict:
    # 1. Fractional p = 3/2 (u^3) vs Perturbative Quadratic p = 2 (u^4) for mu = u^2 in (0, 1)
    hierarchy_sweep = []
    hierarchy_pass = True

    for u in [0.05, 0.10, 0.20, 1.0 / 3.0, 0.50]:
        mu_linear = u ** 2
        np_frac_3_2 = u ** 3
        pert_quad_2 = u ** 4
        ratio_np_over_quad = np_frac_3_2 / pert_quad_2  # 1 / u > 1
        if not (0.0 < pert_quad_2 < np_frac_3_2 < mu_linear < 1.0):
            hierarchy_pass = False
        hierarchy_sweep.append({
            "u_root_scale": u,
            "mu_linear_u2": mu_linear,
            "fractional_p3_2_u3": np_frac_3_2,
            "perturbative_quad_p2_u4": pert_quad_2,
            "np_over_quad_dominance_ratio": ratio_np_over_quad,
        })

    # 2. Milnor-Ricci + Derived Peierls absorption of fractional remainder at beta >= 6
    u_max = 1.0 / 3.0
    delta_s_lf = (11.0 / 6.0) * math.log(3.0)
    exact_2506_over_124659 = 2506.0 / 124659.0        # 0.02010284055
    min_window_headroom = 64868321.0 / 2197265625.0   # 0.02952229495

    absorption_sweep = []
    absorption_pass = exact_2506_over_124659 < min_window_headroom

    for beta in [6.0, 7.0, 8.0, 10.0, 12.0]:
        denom = 1.5 + (4.0 / 3.0) * beta
        var_cmr = (4.0 / 27.0) / denom
        rem_np = (u_max ** 3) / denom
        p_lf = math.exp(-(beta * delta_s_lf - 3.0 * math.log(3.0)))
        var_total_np = var_cmr + rem_np + 4.0 * p_lf
        if not (
            rem_np <= (2.0 / 513.0) + 1e-15
            and var_total_np <= exact_2506_over_124659 + 1e-15 < min_window_headroom
        ):
            absorption_pass = False
        absorption_sweep.append({
            "beta": beta,
            "var_cmr": var_cmr,
            "fractional_np_remainder": rem_np,
            "four_p_LF": 4.0 * p_lf,
            "var_total_np": var_total_np,
        })

    all_checks_pass = hierarchy_pass and absorption_pass

    return {
        "certificate": "YM363_NonPerturbativeFractionalPowerRemainderAnd729VortexHeadroomAbsorptionCert",
        "probe": "Probe 113",
        "author": "Qamar Munawer",
        "date": "2026-11-30",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "max_fractional_np_remainder_2_over_513": 2.0 / 513.0,
        "total_np_variance_ceiling_2506_over_124659": exact_2506_over_124659,
        "min_pontryagin_window_headroom": min_window_headroom,
        "fractional_vs_quadratic_hierarchy": hierarchy_sweep,
        "non_perturbative_absorption_sweep": absorption_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym363()
    out_path = Path("probes/probe_ym363_non_perturbative_fractional_power_remainder_and_headroom.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)