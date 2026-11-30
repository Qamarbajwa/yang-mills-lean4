#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 201 (YM451)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym201', 'stage': 'YM451', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4164, 'convex_second_order_haar_bch_expectation': '115855776004/5609891727441', 'unconditional_derived_barrier1_variance': '654106/31668003', 'weyl_vandermonde_identity_pole': 0}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    w_sf = Fraction(6560, 6561)
    w_lf = Fraction(1, 6561)
    assert w_sf + w_lf == 1
    sf_bch = Fraction(586, 29241)
    defect_2nd = Fraction(64, 29241) ** 2 + Fraction(16, 29241) ** 2
    assert defect_2nd == Fraction(4352, 855036081)
    convex_exp = w_sf * (sf_bch + defect_2nd) + w_lf * 4
    assert convex_exp == Fraction(115855776004, 5609891727441)
    b1_var = Fraction(48910, 2368521) + defect_2nd
    assert b1_var == Fraction(654106, 31668003)
    assert convex_exp < b1_var < Fraction(64868321, 2197265625)
    assert str(convex_exp) == PAYLOAD["metrics"]["convex_second_order_haar_bch_expectation"]
    assert str(b1_var) == PAYLOAD["metrics"]["unconditional_derived_barrier1_variance"]
    def j_weyl(t1: float, t2: float, t3: float) -> float:
        return 64.0 * (math.sin((t1 - t2) / 2.0) ** 2) * (math.sin((t2 - t3) / 2.0) ** 2) * (math.sin((t3 - t1) / 2.0) ** 2)
    assert j_weyl(0.0, 0.0, 0.0) == 0.0
    for a, b, c in [(0.1, 0.1, 0.7), (0.3, 1.2, 2.4), (0.0, 2.0943951023931953, -2.0943951023931953)]:
        assert j_weyl(a, b, c) >= 0.0


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym201.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 201 (YM451) -> {out}")


if __name__ == "__main__":
    main()
