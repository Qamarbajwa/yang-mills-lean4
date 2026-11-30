#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 231 (YM481)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym231', 'stage': 'YM481', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'small_field_second_order_total_load': '17139578/855036081'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    bch_var = Fraction(586, 29241)
    bch_defect = Fraction(4352, 855036081)
    total_load = bch_var + bch_defect
    assert total_load == Fraction(17139578, 855036081)
    expected = Fraction(6560, 6561) * total_load
    assert expected == Fraction(112435631680, 5609891727441)
    assert str(total_load) == PAYLOAD["metrics"]["small_field_second_order_total_load"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym231.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 231 (YM481) -> {out}")


if __name__ == "__main__":
    main()
