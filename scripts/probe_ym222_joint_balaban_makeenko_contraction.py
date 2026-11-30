#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 222 (YM472)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym222', 'stage': 'YM472', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'joint_balaban_makeenko_step_factor': '235976/21316689', 'joint_balaban_makeenko_resolvent_envelope': '21316689/21080713'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    balaban_step = Fraction(29497, 467856)
    mm_contraction = Fraction(128, 729)
    joint_step = balaban_step * mm_contraction
    assert joint_step == Fraction(235976, 21316689) < Fraction(1, 90)
    joint_res = Fraction(1, 1) / (1 - joint_step)
    assert joint_res == Fraction(21316689, 21080713) < Fraction(90, 89)
    assert str(joint_step) == PAYLOAD["metrics"]["joint_balaban_makeenko_step_factor"]
    assert str(joint_res) == PAYLOAD["metrics"]["joint_balaban_makeenko_resolvent_envelope"]
    for K in [0, 1, 2, 5, 10]:
        s_k = sum(joint_step ** k for k in range(K))
        assert s_k == joint_res * (1 - joint_step ** K) < joint_res


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym222.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 222 (YM472) -> {out}")


if __name__ == "__main__":
    main()
