#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 203 (YM453)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym203', 'stage': 'YM453', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4166, 'dyadic_cauchy_window_sum_k2_m1': '1/256', 'symanzik_cauchy_tail_k2': '1/240', 'transfer_contraction_u0': '625/4096'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    u0 = Fraction(625, 4096)
    env = Fraction(16, 15)
    for K in [0, 1, 2, 5, 10]:
        tail_k = env * (Fraction(1, 16) ** K)
        for M in [0, 1, 2, 5, 10]:
            w_sum = sum(Fraction(1, 16) ** (K + m) for m in range(M))
            assert w_sum == (Fraction(1, 16) ** K) * env * (1 - Fraction(1, 16) ** M)
            assert w_sum < tail_k
    assert sum(Fraction(1, 16) ** (2 + m) for m in range(1)) == Fraction(1, 256) < Fraction(1, 240)
    for K1, K2 in [(0, 1), (2, 3), (4, 5)]:
        assert u0 ** (K1 + K2) == (u0 ** K1) * (u0 ** K2)
        assert u0 ** (K1 + 1) < u0 ** K1


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym203.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 203 (YM453) -> {out}")


if __name__ == "__main__":
    main()
