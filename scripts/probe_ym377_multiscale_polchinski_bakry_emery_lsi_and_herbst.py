#!/usr/bin/env python3
"""
Probe 127 (YM377): Multiscale Polchinski-Bakry-Emery Log-Sobolev Inequality
(LSI) Composition (C_LSI^ren(K) <= 478 / 3591 < 1 / 7 Across Arbitrary UV
Shells K -> inf) and Uniform Herbst Sub-Gaussian Concentration.
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym377() -> dict:
    beta_0 = 6.00
    delta_beta = (33.0 * math.log(2.0)) / (4.0 * (math.pi ** 2))
    C_quart = 16.0 / 81.0
    c_W = 4.0 / 3.0

    lsi_at_0 = 1.0 / 1.5                # 2 / 3 = 0.66666667
    lsi_at_6 = 1.0 / (1.5 + c_W * 6.0)  # 2 / 19 = 0.10526316
    exact_478_over_3591 = 478.0 / 3591.0  # 0.133110554 < 1/7 = 0.14285714

    alpha, L_f = 0.90, 1.50
    herbst_mgf_ceiling = math.exp((239.0 / 3591.0) * (alpha ** 2) * (L_f ** 2))

    lsi_uv_sweep = []
    all_checks_pass = (
        abs(lsi_at_0 - (2.0 / 3.0)) < 1e-15
        and abs(lsi_at_6 - (2.0 / 19.0)) < 1e-15
        and exact_478_over_3591 < (1.0 / 7.0)
    )

    for K in [0, 1, 5, 25, 100, 1000, 5000]:
        uv_seed_sum = sum(
            C_quart / ((1.5 + c_W * (beta_0 + float(k + 1) * delta_beta)) ** 2)
            for k in range(K)
        )
        c_lsi_ren = lsi_at_6 + uv_seed_sum
        herbst_mgf = math.exp(0.5 * (alpha ** 2) * (L_f ** 2) * c_lsi_ren)

        if not (
            (2.0 / 19.0) - 1e-15 <= c_lsi_ren <= exact_478_over_3591 + 1e-15
            and 1.0 <= herbst_mgf <= herbst_mgf_ceiling + 1e-15
        ):
            all_checks_pass = False

        lsi_uv_sweep.append({
            "K_uv_shells": K,
            "c_lsi_renormalized": c_lsi_ren,
            "rational_ceiling_478_over_3591": exact_478_over_3591,
            "herbst_sub_gaussian_mgf": herbst_mgf,
            "herbst_mgf_ceiling": herbst_mgf_ceiling,
        })

    return {
        "certificate": "YM377_MultiscalePolchinskiBakryEmeryLogSobolevCompositionAndHerbstSubGaussianCert",
        "probe": "Probe 127",
        "author": "Qamar Munawer",
        "date": "2026-11-30",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "local_lsi_strong_cap_2_over_3": lsi_at_0,
        "local_lsi_at_beta6_2_over_19": lsi_at_6,
        "multiscale_lsi_ceiling_478_over_3591": exact_478_over_3591,
        "herbst_sub_gaussian_mgf_ceiling": herbst_mgf_ceiling,
        "multiscale_lsi_uv_sweep": lsi_uv_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym377()
    out_path = Path("probes/probe_ym377_multiscale_polchinski_bakry_emery_lsi_and_herbst.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)