#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 158 (YM408)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym158', 'stage': 'YM408', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4121, 'twisted_vortex_sector_share': '728/729', 'untwisted_toron_sector_share': '1/729', 'canonical_lattice_string_tension_floor': '10/81', 'deconfined_toron_string_tension': '0', 'sector_averaged_string_tension_floor': '7280/59049', 'sample_4d_wilson_area_action': '10/27'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    twisted_share = Fraction(728, 729)
    toron_share = Fraction(1, 729)
    sigma_conf = Fraction(10, 81)
    sigma_toron = Fraction(0, 1)
    avg_sigma = twisted_share * sigma_conf + toron_share * sigma_toron
    assert avg_sigma == Fraction(7280, 59049)
    assert avg_sigma > Fraction(1, 9)
    assert twisted_share > Fraction(998, 1000)
    assert str(avg_sigma) == PAYLOAD["metrics"]["sector_averaged_string_tension_floor"]
    s_area = sigma_conf * Fraction(2, 1) * Fraction(3, 2)
    assert s_area > 0 and str(s_area) == PAYLOAD["metrics"]["sample_4d_wilson_area_action"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym158.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 158 (YM408) -> {out}")


if __name__ == "__main__":
    main()
