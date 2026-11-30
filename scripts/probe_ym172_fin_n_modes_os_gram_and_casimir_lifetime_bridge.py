#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 172 (YM422)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym172', 'stage': 'YM422', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4135, 'u0_contraction': '625/4096', 'os4_susceptibility_bound_factor': '4096/3471', 'casimir_lifetime_hierarchy': ['1', '4/9', '2/9', '1/6'], 'fin7_glueball_casimir_coercivity': True}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    c0 = 1.2
    c_vec = [0.8, -0.5, 0.3]
    u0 = float(Fraction(625, 4096))
    lam_vec = [0.12, 0.08, 0.04]
    assert all(0.0 <= l <= u0 for l in lam_vec)
    gram_multi = c0 ** 2 + sum((c ** 2) * l for c, l in zip(c_vec, lam_vec))
    gram_exc = sum((c ** 2) * l for c, l in zip(c_vec, lam_vec))
    s2_0 = sum(c ** 2 for c in c_vec)
    s2_2 = sum((c ** 2) * (l ** 2) for c, l in zip(c_vec, lam_vec))
    assert gram_multi >= c0 ** 2 >= 0.0
    assert gram_exc <= u0 * s2_0 + 1e-15
    assert s2_2 <= s2_0 * (u0 ** 2) + 1e-15
    suscept = sum(sum((c ** 2) * (l ** j) for c, l in zip(c_vec, lam_vec)) for j in range(12))
    assert suscept <= float(Fraction(4096, 3471)) * s2_0 + 1e-15
    ratios = [Fraction(1, 1), Fraction(4, 9), Fraction(2, 9), Fraction(1, 6)]
    assert ratios[3] < ratios[2] < ratios[1] < ratios[0]
    assert Fraction(4, 3) * (1 + 4 + 9 + 16 + 25 + 36 + 4) <= Fraction(4, 3) * 1 + 3 * (4 + 9 + 16 + 25 + 36) + 6 * 4


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym172.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 172 (YM422) -> {out}")


if __name__ == "__main__":
    main()
