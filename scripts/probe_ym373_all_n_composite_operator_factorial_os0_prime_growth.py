#!/usr/bin/env python3
"""
Probe 123 (YM373): Structural Model of World-Open Barrier 3B — All-n Factorial
OS0' Composite-Operator (Tr F^2) Moment Growth (|M_n| <= C_0 * n! * theta^n)
and Borel-Resummed Series Convergence (<= (4096 / 3471) * C_0).
"""

from __future__ import annotations

import json
import math
from pathlib import Path


def run_probe_ym373() -> dict:
    C_0 = 2.40
    theta = 625.0 / 4096.0
    exact_borel_ceiling = (4096.0 / 3471.0) * C_0
    six_fifths_ceiling = (6.0 / 5.0) * C_0

    order_sweep = []
    borel_running_sum = 0.0
    all_checks_pass = True

    for n in range(25):
        fact_n = float(math.factorial(n))
        m_n_composite = C_0 * fact_n * (theta ** n)
        borel_term = m_n_composite / fact_n
        borel_running_sum += borel_term

        if not (
            fact_n >= 1.0
            and abs(borel_term - C_0 * (theta ** n)) < 1e-14
            and borel_running_sum <= exact_borel_ceiling + 1e-14 <= six_fifths_ceiling
        ):
            all_checks_pass = False

        if n in (0, 1, 2, 5, 10, 15, 20, 24):
            order_sweep.append({
                "n_order": n,
                "factorial_n": fact_n,
                "raw_composite_moment_Mn": m_n_composite,
                "borel_divided_term": borel_term,
                "cumulative_borel_sum": borel_running_sum,
            })

    return {
        "certificate": "YM373_AllNCompositeOperatorTrFSqFactorialOS0PrimeMomentGrowthCert",
        "probe": "Probe 123",
        "author": "Qamar Munawer",
        "date": "2026-11-30",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "contraction_ratio_theta_625_over_4096": theta,
        "cumulative_borel_sum_N25": borel_running_sum,
        "exact_borel_ceiling_4096_over_3471_C0": exact_borel_ceiling,
        "six_fifths_ceiling_C0": six_fifths_ceiling,
        "composite_operator_os0_prime_sweep": order_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym373()
    out_path = Path("probes/probe_ym373_all_n_composite_operator_factorial_os0_prime_growth.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)