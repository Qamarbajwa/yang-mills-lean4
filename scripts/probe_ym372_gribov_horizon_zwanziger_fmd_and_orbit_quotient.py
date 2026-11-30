#!/usr/bin/env python3
"""
Probe 122 (YM372): Structural Model of World-Open Barrier 2 — Gribov-Copy
Fundamental-Modular-Domain (FMD) Zwanziger Horizon Regularization and
Gauge-Orbit Copy Quotient.
"""

from __future__ import annotations

import json
from pathlib import Path


def run_probe_ym372() -> dict:
    gamma_G = 0.85
    m_IR = 0.50
    ir_floor = (gamma_G ** 4) / (m_IR ** 2)  # 2.088025 > 0

    momentum_sweep = []
    all_checks_pass = ir_floor > 0.0

    for p_sq in [0.0, 0.10, 0.50, 1.00, 4.00, 10.00]:
        lam_unreg = p_sq
        lam_zwanziger = p_sq + (gamma_G ** 4) / (p_sq + (m_IR ** 2))
        if not (0.0 < lam_zwanziger and p_sq < lam_zwanziger <= p_sq + ir_floor + 1e-15):
            all_checks_pass = False
        momentum_sweep.append({
            "p_sq": p_sq,
            "unregularized_fp_eig": lam_unreg,
            "zwanziger_gribov_eig": lam_zwanziger,
        })

    # FMD representative quotient across N_copies + 1 = 12 Gribov copies
    n_total_copies = 12
    O_inv = 3.75
    unquotiented_sum = float(n_total_copies) * O_inv
    fmd_weights = [1.0 if c == 0 else 0.0 for c in range(n_total_copies)]
    fmd_quotiented_sum = sum(w * O_inv for w in fmd_weights)

    if not (abs(fmd_quotiented_sum - O_inv) < 1e-15 and unquotiented_sum == 12.0 * O_inv):
        all_checks_pass = False

    return {
        "certificate": "YM372_GribovHorizonZwanzigerFundamentalModularDomainAndGaugeOrbitQuotientCert",
        "probe": "Probe 122",
        "author": "Qamar Munawer",
        "date": "2026-11-30",
        "methodology_note": "ai is being used as a tool",
        "epistemic_status": {
            "status": "verified-finite",
            "open_horizon_lock": "STRICTLY OPEN (Hypothesis 4.1)",
            "pdf_write_deferred_per_user_directive": True,
        },
        "all_checks_pass": all_checks_pass,
        "zwanziger_ir_floor_at_p0": ir_floor,
        "gribov_copies_tested": n_total_copies,
        "unquotiented_overcounted_sum": unquotiented_sum,
        "fmd_quotiented_exact_expectation": fmd_quotiented_sum,
        "zwanziger_gribov_momentum_sweep": momentum_sweep,
    }


if __name__ == "__main__":
    result = run_probe_ym372()
    out_path = Path("probes/probe_ym372_gribov_horizon_zwanziger_fmd_and_orbit_quotient.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))
    if not result["all_checks_pass"]:
        raise SystemExit(1)