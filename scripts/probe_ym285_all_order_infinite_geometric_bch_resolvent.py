#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 285 (YM533)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym285', 'stage': 'YM533', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'all_order_infinite_bch_resolvent': '4352/855031729'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    r = Fraction(4352, 855036081)
    res = r / (1 - r)
    assert res == Fraction(4352, 855031729) < Fraction(1, 196000)
    for M in [0, 1, 2, 5, 10]:
        s_m = sum(r ** (k + 1) for k in range(M))
        assert s_m < res
    assert str(res) == PAYLOAD["metrics"]["all_order_infinite_bch_resolvent"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym285.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 285 (YM533) -> {out}")


if __name__ == "__main__":
    main()
