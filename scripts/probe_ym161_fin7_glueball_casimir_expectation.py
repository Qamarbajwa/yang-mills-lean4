#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 161 (YM411)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym161', 'stage': 'YM411', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4124, 'seven_channel_mean_casimir_weight': '67/21', 'excess_over_fundamental_floor': '13/7', 'channel_multiplicities': [1, 5, 1], 'casimir_weights': ['4/3', '3', '6']}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    w0, w2, wmp = Fraction(4, 3), Fraction(3, 1), Fraction(6, 1)
    mean_w = (1 * w0 + 5 * w2 + 1 * wmp) / 7
    assert mean_w == Fraction(67, 21) and str(mean_w) == PAYLOAD["metrics"]["seven_channel_mean_casimir_weight"]
    assert mean_w - w0 == Fraction(13, 7) and str(mean_w - w0) == PAYLOAD["metrics"]["excess_over_fundamental_floor"]
    assert mean_w > 3
    amps = (Fraction(1, 1), Fraction(1, 2), Fraction(1, 3), Fraction(1, 4), Fraction(1, 5), Fraction(1, 6), Fraction(1, 2))
    lhs = Fraction(4, 3) * sum(a ** 2 for a in amps)
    rhs = w0 * (amps[0] ** 2) + w2 * sum(a ** 2 for a in amps[1:6]) + wmp * (amps[6] ** 2)
    assert lhs <= rhs


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym161.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 161 (YM411) -> {out}")


if __name__ == "__main__":
    main()
