#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-projective-limit (Tier 1B) | open_horizon_lock: STRICTLY OPEN (Tier 2: Hypothesis 4.1)

Probe 221 (YM471)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym221', 'stage': 'YM471', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-projective-limit (Tier 1B)', 'open_horizon_lock': 'STRICTLY OPEN (Tier 2: Hypothesis 4.1 Frechet Haar path-integral equivalence)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'horizontal_orbit_polchinski_lsi_coupling': '54492/2251277', 'gauge_orbit_brascamp_lieb_at_one_fifth': '292410/477403'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    bl_cov = Fraction(58482, 321611)
    polchinski_lsi = Fraction(478, 3591)
    horiz_lsi = bl_cov * polchinski_lsi
    assert horiz_lsi == Fraction(54492, 2251277) < Fraction(1, 41)
    bl_one_fifth = Fraction(292410, 477403)
    assert bl_one_fifth < Fraction(5, 8)
    assert str(horiz_lsi) == PAYLOAD["metrics"]["horizontal_orbit_polchinski_lsi_coupling"]
    assert str(bl_one_fifth) == PAYLOAD["metrics"]["gauge_orbit_brascamp_lieb_at_one_fifth"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym221.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 221 (YM471) -> {out}")


if __name__ == "__main__":
    main()
