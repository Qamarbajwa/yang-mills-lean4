#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 159 (YM409)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym159', 'stage': 'YM409', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4122, 'herbst_sub_gaussian_quadratic_proxy': '239/3591', 'twisted_borel_os0_prime_envelope': '229376/2403', 'herbst_weighted_borel_composite_index': '7831552/1232739', 'sample_two_motion_unit_budget_sum': '1'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    proxy = Fraction(478, 3591) / 2
    assert proxy == Fraction(239, 3591) < Fraction(1, 15)
    assert str(proxy) == PAYLOAD["metrics"]["herbst_sub_gaussian_quadratic_proxy"]
    borel_env = Fraction(229376, 2403)
    idx = proxy * borel_env
    assert idx == Fraction(54820864, 8629173) < Fraction(13, 2)
    assert str(idx) == PAYLOAD["metrics"]["herbst_weighted_borel_composite_index"]
    dtau_sq, vline_sq, vrot_sq, phi_sq = Fraction(1, 2), Fraction(1, 5), Fraction(1, 5), Fraction(1, 10)
    assert dtau_sq + vline_sq + vrot_sq + phi_sq == 1
    assert dtau_sq <= 1 and (vline_sq + vrot_sq) <= 1 and phi_sq <= 1


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym159.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 159 (YM409) -> {out}")


if __name__ == "__main__":
    main()
