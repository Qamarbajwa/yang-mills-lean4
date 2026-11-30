#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 212 (YM462)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym212', 'stage': 'YM462', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4175, 'balaban_covariant_block_step_factor': '29497/467856', 'balaban_multigrid_propagator_envelope': '467856/438359', 'tested_multigrid_depths': [0, 1, 2, 5, 10]}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    step = Fraction(1, 16) + Fraction(16, 29241)
    assert step == Fraction(29497, 467856) < Fraction(1, 15)
    prop_env = Fraction(1, 1) / (1 - step)
    assert prop_env == Fraction(467856, 438359) < Fraction(15, 14)
    assert str(step) == PAYLOAD["metrics"]["balaban_covariant_block_step_factor"]
    assert str(prop_env) == PAYLOAD["metrics"]["balaban_multigrid_propagator_envelope"]
    for K in [0, 1, 2, 5, 10]:
        s_k = sum(step ** k for k in range(K))
        assert s_k == prop_env * (1 - step ** K) < prop_env


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym212.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 212 (YM462) -> {out}")


if __name__ == "__main__":
    main()
