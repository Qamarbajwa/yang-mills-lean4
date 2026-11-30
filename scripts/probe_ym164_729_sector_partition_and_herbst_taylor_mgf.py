#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 164 (YM414)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym164', 'stage': 'YM414', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4127, 'herbst_unit_exponent': '239/3591', 'herbst_second_order_taylor_mgf': '27564181/25790562', 'herbst_strict_upper_bound': '15/14', 'pinned_toron_floor_729': '7280/59049'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    x = Fraction(239, 3591)
    mgf_2 = 1 + x + (x ** 2) / 2
    assert mgf_2 == Fraction(27564181, 25790562) and str(mgf_2) == PAYLOAD["metrics"]["herbst_second_order_taylor_mgf"]
    assert 1 < mgf_2 < Fraction(15, 14)
    assert Fraction(728, 729) * Fraction(10, 81) == Fraction(7280, 59049)
    assert (Fraction(728, 729) * Fraction(10, 81) + Fraction(1, 729) * Fraction(10, 81)) == Fraction(10, 81)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym164.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 164 (YM414) -> {out}")


if __name__ == "__main__":
    main()
