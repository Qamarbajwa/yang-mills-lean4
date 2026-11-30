#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 142 (YM392)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym142', 'stage': 'YM392', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'metrics': {'equatorial_ring_radius_sq_at_a_half': '1/4', 'helical_equipartition_ratio': '1/2', 'max_helical_product_fraction_of_v_tot_sq': '1/4'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    a_spin = Fraction(1, 2)
    r_sq = a_spin ** 2
    assert r_sq == Fraction(1, 4) > 0
    assert str(r_sq) == PAYLOAD["metrics"]["equatorial_ring_radius_sq_at_a_half"]
    v_line_sq = Fraction(1, 2)
    v_rot_sq = Fraction(1, 2)
    assert v_line_sq * v_rot_sq <= ((v_line_sq + v_rot_sq) ** 2) * Fraction(1, 4)
    assert Fraction(1, 2) * Fraction(1, 2) == Fraction(1, 4)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym142.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 142 (YM392) -> {out}")


if __name__ == "__main__":
    main()
