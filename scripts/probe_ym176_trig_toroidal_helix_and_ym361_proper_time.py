#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 176 (YM426)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym176', 'stage': 'YM426', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4139, 'torus_major_minor_radii': [3.0, 1.0], 'hollow_core_clearance_R_minus_r': 2.0, 'shell_dist_sq_range': [4.0, 16.0], 'sample_proper_time_rate_sq': '1/2'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    R, r = 3.0, 1.0
    assert 0.0 < r < R and (R - r) == 2.0 > 0.0
    for u, phi in [(0.0, 0.5), (1.1, -0.7), (math.pi, 2.3), (4.2, 1.8)]:
        x = (R + r * math.cos(u)) * math.cos(phi)
        y = (R + r * math.cos(u)) * math.sin(phi)
        z = r * math.sin(u)
        cyl_sq = x ** 2 + y ** 2
        dist_sq = cyl_sq + z ** 2
        assert abs(cyl_sq - ((R + r * math.cos(u)) ** 2)) < 1e-13
        assert abs(dist_sq - (R ** 2 + r ** 2 + 2.0 * R * r * math.cos(u))) < 1e-13
        assert (R - r) ** 2 - 1e-13 <= dist_sq <= (R + r) ** 2 + 1e-13
    dtau_sq = Fraction(1, 1) - Fraction(1, 5) - Fraction(1, 5) - Fraction(1, 10)
    assert dtau_sq == Fraction(1, 2) > 0


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym176.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 176 (YM426) -> {out}")


if __name__ == "__main__":
    main()
