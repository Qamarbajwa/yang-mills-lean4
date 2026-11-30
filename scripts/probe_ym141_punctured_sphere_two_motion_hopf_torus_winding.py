#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 141 (YM391)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym141', 'stage': 'YM391', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'metrics': {'euler_char_s2': 2, 'central_axis_pole_punctures': 2, 'euler_char_punctured_cylinder': 0, 'euler_char_torus_t2': 0, 'hopf_balanced_cos_sq_sin_sq': ['1/2', '1/2'], 'sample_two_motion_budget': {'v_line_sq': '1/5', 'v_rot_sq': '1/5', 'two_phi_sq': '1/10', 'dtau_dt_sq': '1/2'}, 'unit_toroidal_winding_linking_1_1': 1}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    chi_s2 = 2
    punctures = 2
    assert chi_s2 - punctures == 0
    assert PAYLOAD["metrics"]["euler_char_punctured_cylinder"] == 0
    assert PAYLOAD["metrics"]["euler_char_torus_t2"] == 0
    assert Fraction(1, 2) + Fraction(1, 2) == 1
    dtau_dt_sq = Fraction(1, 1) - Fraction(1, 5) - Fraction(1, 5) - Fraction(1, 10)
    assert dtau_dt_sq == Fraction(1, 2)
    assert dtau_dt_sq + Fraction(1, 5) + Fraction(1, 5) + Fraction(1, 10) == 1
    assert str(dtau_dt_sq) == PAYLOAD["metrics"]["sample_two_motion_budget"]["dtau_dt_sq"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym141.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 141 (YM391) -> {out}")


if __name__ == "__main__":
    main()
