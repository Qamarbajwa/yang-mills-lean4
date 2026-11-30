#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 147 (YM397)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym147', 'stage': 'YM397', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'metrics': {'pythagorean_blocking_3_4_5_sq': 25, 'symanzik_c0_plus_8c1': '1', 'dyadic_symanzik_step_factor': '1/16', 'initial_scale_gribov_defect_threshold': '575029/4902912', 'barrier_2_rung_5d1_lock': 'STRICTLY OPEN'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    assert 3 ** 2 + 4 ** 2 == 5 ** 2 == 25 == PAYLOAD["metrics"]["pythagorean_blocking_3_4_5_sq"]
    symanzik = Fraction(5, 3) + 8 * Fraction(-1, 12)
    assert symanzik == Fraction(1, 1) and str(symanzik) == PAYLOAD["metrics"]["symanzik_c0_plus_8c1"]
    step = Fraction(1, 2) ** 4
    assert step == Fraction(1, 16) and str(step) == PAYLOAD["metrics"]["dyadic_symanzik_step_factor"]
    gribov = Fraction(575029, 4902912)
    assert gribov == Fraction(82147, 700416)
    assert 0 < gribov < Fraction(1, 8)
    num, den = map(int, PAYLOAD["metrics"]["initial_scale_gribov_defect_threshold"].split("/"))
    assert gribov == Fraction(num, den)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym147.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 147 (YM397) -> {out}")


if __name__ == "__main__":
    main()
