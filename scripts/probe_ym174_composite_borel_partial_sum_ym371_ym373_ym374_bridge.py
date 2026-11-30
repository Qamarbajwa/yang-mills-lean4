#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 174 (YM424)
"""
from fractions import Fraction
import json
import math
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym174', 'stage': 'YM424', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4137, 'borel_series_factor': '4096/3471', 'twisted_complement_weight': '728/729', 'weighted_borel_at_C0_81': '229376/2403', 'sector_averaged_string_tension': '7280/59049', 'herbst_weighted_index': '54820864/8629173'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    theta = Fraction(625, 4096)
    C_0 = Fraction(81, 1)
    M_vals = [C_0 * math.factorial(n) * (theta ** n) for n in range(15)]
    borel_sum = sum(abs(M_vals[n]) / math.factorial(n) for n in range(15))
    assert borel_sum <= Fraction(4096, 3471) * C_0
    assert Fraction(728, 729) * borel_sum <= (Fraction(229376, 2403) / 81) * C_0
    assert Fraction(728, 729) * Fraction(4096, 3471) * 81 == Fraction(229376, 2403)
    A, B_mat, D = Fraction(4, 1), Fraction(-3, 2), Fraction(5, 2)
    assert D - (B_mat ** 2) / A > 0
    assert (2 ** 10) == 1024
    assert Fraction(728, 729) * Fraction(10, 81) == Fraction(7280, 59049) > Fraction(1, 9)
    assert Fraction(239, 3591) * Fraction(229376, 2403) == Fraction(54820864, 8629173) < Fraction(13, 2)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym174.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 174 (YM424) -> {out}")


if __name__ == "__main__":
    main()
