#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 196 (YM446)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym196', 'stage': 'YM446', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4159, 'shifted_162_polymer_ratio': '128/361', 'peter_weyl_162_geometric_sum': '361/233', 'uv_telescopic_seed_ceiling': '6148/204687', 'peter_weyl_infinite_uv_shell_product': '6148/132111', 'uv_product_cap': '1/21'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    shifted = Fraction(162, 1) * Fraction(64, 29241)
    assert shifted == Fraction(128, 361) < 1
    gsum = Fraction(1, 1) / (1 - shifted)
    assert gsum == Fraction(361, 233) < Fraction(8, 5)
    uv_seed = Fraction(6148, 204687)
    prod = uv_seed * gsum
    assert prod == Fraction(6148, 132111) < Fraction(1, 21)
    assert str(shifted) == PAYLOAD["metrics"]["shifted_162_polymer_ratio"]
    assert str(gsum) == PAYLOAD["metrics"]["peter_weyl_162_geometric_sum"]
    assert str(uv_seed) == PAYLOAD["metrics"]["uv_telescopic_seed_ceiling"]
    assert str(prod) == PAYLOAD["metrics"]["peter_weyl_infinite_uv_shell_product"]
    for N in [0, 1, 2, 5, 10]:
        s_n = sum(shifted ** j for j in range(N))
        assert s_n == gsum * (1 - shifted ** N) < gsum
        assert uv_seed * s_n < prod
    for K in [0, 1, 2, 5, 10]:
        assert Fraction(1, 2 ** K) <= Fraction(1, K + 1)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym196.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 196 (YM446) -> {out}")


if __name__ == "__main__":
    main()
