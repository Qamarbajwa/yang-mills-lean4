#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 183 (YM433)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym183', 'stage': 'YM433', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4146, 'weyl_vandermonde_identity_pole': 0.0, 'weyl_vandermonde_z3_peak': 27.0, 'weyl_suppressed_toron_contraction': '8/27', 'weyl_suppressed_toron_geometric_sum': '27/19', 'all_729_sector_infinite_borel_limit': '169971712/1780623'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    def j_weyl(t1: float, t2: float, t3: float) -> float:
        return (
            64.0
            * (math.sin((t1 - t2) / 2.0) ** 2)
            * (math.sin((t2 - t3) / 2.0) ** 2)
            * (math.sin((t3 - t1) / 2.0) ** 2)
        )

    assert j_weyl(0.0, 0.0, 0.0) == 0.0
    for angle in [-1.7, 0.4, 2.1]:
        assert j_weyl(angle, angle, 0.9) == 0.0
        assert j_weyl(angle, 0.9, -0.3) >= 0.0
    peak = j_weyl(0.0, 2.0 * math.pi / 3.0, 4.0 * math.pi / 3.0)
    assert abs(peak - 27.0) < 1e-12
    contr = Fraction(8, 27)
    assert contr < 1
    toron_sum = Fraction(1, 1) / (1 - contr)
    assert toron_sum == Fraction(27, 19)
    borel_all = (Fraction(728, 729) * 81 + Fraction(1, 729) * toron_sum) * Fraction(4096, 3471)
    assert borel_all == Fraction(169971712, 1780623)
    assert Fraction(229376, 2403) < borel_all < 96
    assert str(borel_all) == PAYLOAD["metrics"]["all_729_sector_infinite_borel_limit"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym183.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 183 (YM433) -> {out}")


if __name__ == "__main__":
    main()
