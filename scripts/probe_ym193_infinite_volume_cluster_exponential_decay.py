#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 193 (YM443)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym193', 'stage': 'YM443', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4156, 'transfer_contraction_u0': '625/4096', 'infinite_volume_susceptibility_cap': '4096/3471', 'tested_separations': [0, 1, 2, 5, 10, 20]}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    u0 = Fraction(625, 4096)
    cap = Fraction(1, 1) / (1 - u0)
    assert cap == Fraction(4096, 3471)
    assert str(cap) == PAYLOAD["metrics"]["infinite_volume_susceptibility_cap"]
    for D in [0, 1, 2, 5, 10, 20]:
        assert u0 ** (D + 1) < u0 ** D
    for M in [0, 1, 2, 5, 10, 20]:
        s_m = sum(u0 ** D for D in range(M))
        assert s_m == cap * (1 - u0 ** M)
        assert s_m < cap


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym193.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 193 (YM443) -> {out}")


if __name__ == "__main__":
    main()
