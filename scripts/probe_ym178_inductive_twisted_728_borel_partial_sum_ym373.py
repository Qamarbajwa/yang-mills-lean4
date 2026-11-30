#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 178 (YM428)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym178', 'stage': 'YM428', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4141, 'twisted_sector_multiplier': '728/9', 'contraction_ratio': '625/4096', 'borel_closed_form_limit': '229376/2403', 'tested_orders': [0, 1, 2, 5, 10, 20]}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    q = Fraction(625, 4096)
    target = Fraction(229376, 2403)
    coeff = Fraction(728, 729) * Fraction(81, 1)
    assert target * (1 - q) == coeff
    for N in [0, 1, 2, 5, 10, 20]:
        s_n = sum(coeff * (q ** n) for n in range(N))
        assert s_n == target * (1 - (q ** N))
        assert s_n < target < 96


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym178.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 178 (YM428) -> {out}")


if __name__ == "__main__":
    main()
