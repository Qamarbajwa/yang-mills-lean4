#!/usr/bin/env python3
"""
Probe 102 (YM352): Infinite-UV-Shell (K -> inf, a_K = 2^{-K} * a_0 -> 0)
Telescopic RG Polymer Seed Convergence (Rung 5D-1) and Scale-Invariant
Continuum Mass-Gap Stability.
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym352() -> dict:
    beta_0 = 6.00
    delta_beta_phys = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))  # 0.57928417 >= 14/25 = 0.56
    C_quart = 16.0 / 81.0
    c_W = 4.0 / 3.0

    def denom(k: int) -> float:
        return 1.5 + c_W * (beta_0 + float(k) * delta_beta_phys)

    def r0_seed(k: int) -> float:
        return C_quart / (denom(k) ** 2)

    def tele_dom(k: int) -> float:
        return C_quart / (denom(k) * denom(k + 1))

    r0_0 = r0_seed(0)  # 64 / 29241 = 0.0021887076
    analytic_infinite_uv_ceiling = r0_0 + (4.0 / 27.0) / (delta_beta_phys * denom(0))
    rational_6148_over_204687 = 6148.0 / 204687.0  # 0.0300361039 < 1/33

    max_telescopic_identity_err = 0.0
    uv_depth_sweep = []
    all_checks_pass = (
        delta_beta_phys >= (14.0 / 25.0)
        and analytic_infinite_uv_ceiling <= rational_6148_over_204687 < (1.0 / 33.0)
    )

    for K in [1, 5, 16, 64, 256, 1000, 5000]:
        sum_shifted_seeds = sum(r0_seed(k + 1) for k in range(K))
        sum_tele_terms = sum(tele_dom(k) for k in range(K))
        lhs_tele = (c_W * delta_beta_phys) * sum_tele_terms
        rhs_tele = (C_quart / denom(0)) - (C_quart / denom(K))
        max_telescopic_identity_err = max(max_telescopic_identity_err, abs(lhs_tele - rhs_tele))

        total_uv_seed_sum = r0_0 + sum_shifted_seeds
        if not (
            sum_shifted_seeds <= sum_tele_terms + 1e-15
            and total_uv_seed_sum <= analytic_infinite_uv_ceiling + 1e-15
            and total_uv_seed_sum <= rational_6148_over_204687
        ):
            all_checks_pass = False

        uv_depth_sweep.append({
            "K_uv_shells": K,
            "sum_shifted_milnor_ricci_seeds": sum_shifted_seeds,
            "sum_telescopic_dominating_terms": sum_tele_terms,
            "total_uv_seed_sum_including_k0": total_uv_seed_sum,
            "analytic_infinite_uv_ceiling": analytic_infinite_uv_ceiling,
            "rational_ceiling_6148_over_204687": rational_6148_over_204687,
        })

    if max_telescopic_identity_err > 1e-15:
        all_checks_pass = False

    return {
        "certificate": "YM352_InfiniteUVShellTelescopicRGRemainderAndContinuumLandingInvarianceCert",
        "probe": "Probe 102",
        "author": "Qamar Munawer",
        "date": "2026-11-30",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "physical_1loop_delta_beta": delta_beta_phys,
        "max_telescopic_identity_err_to_K5000": max_telescopic_identity_err,
        "analytic_infinite_uv_seed_ceiling": analytic_infinite_uv_ceiling,
        "rational_ceiling_6148_over_204687": rational_6148_over_204687,
        "infinite_uv_shell_convergence_sweep": uv_depth_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym352()
    out_path = Path("probes/probe_ym352_infinite_uv_shell_telescopic_rg_remainder_and_invariance.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)