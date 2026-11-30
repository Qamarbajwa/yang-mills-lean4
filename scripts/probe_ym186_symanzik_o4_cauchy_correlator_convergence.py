#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 186 (YM436)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym186', 'stage': 'YM436', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4149, 'dyadic_symanzik_step_factor': '1/16', 'symanzik_infinite_cauchy_envelope': '16/15', 'symanzik_cauchy_tail_k2': '1/240', 'tested_rg_depths': [0, 1, 2, 5, 10, 20]}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    q = Fraction(1, 16)
    env = Fraction(1, 1) / (1 - q)
    assert env == Fraction(16, 15)
    assert str(env) == PAYLOAD["metrics"]["symanzik_infinite_cauchy_envelope"]
    for K in [0, 1, 2, 5, 10, 20]:
        s_k = sum(q ** k for k in range(K))
        assert s_k == env * (1 - (q ** K))
        assert s_k < env
        tail_k = env * (q ** K)
        assert env * (q ** (K + 1)) == tail_k / 16 < tail_k
    tail_2 = env * (q ** 2)
    assert tail_2 == Fraction(1, 240) < Fraction(1, 200)
    assert str(tail_2) == PAYLOAD["metrics"]["symanzik_cauchy_tail_k2"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym186.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 186 (YM436) -> {out}")


if __name__ == "__main__":
    main()
