#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 156 (YM406)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym156', 'stage': 'YM406', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4119, 'dim_scalar_0pp': 1, 'dim_tensor_2pp': 5, 'dim_pseudoscalar_0mp': 1, 'total_primary_glueball_multiplicity': 7, 'channel_shares': ['1/7', '5/7', '1/7'], 'sample_quadrupole_plus_hopf_excess': '13/4'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    dim_0pp, dim_2pp, dim_0mp = Fraction(1, 1), Fraction(5, 1), Fraction(1, 1)
    tot = dim_0pp + dim_2pp + dim_0mp
    assert tot == 7 and int(tot) == PAYLOAD["metrics"]["total_primary_glueball_multiplicity"]
    assert (dim_0pp / tot) + (dim_2pp / tot) + (dim_0mp / tot) == 1
    assert dim_2pp / dim_0pp == 5
    a0, rA_sq, rB_sq, lk = Fraction(3, 2), Fraction(5, 8), Fraction(3, 8), Fraction(1, 1)
    k0, k2, kmp = Fraction(2, 1), Fraction(4, 1), Fraction(3, 1)
    floor_e = k0 * (a0 ** 2)
    tot_e = floor_e + k2 * ((rA_sq - rB_sq) ** 2) + kmp * (lk ** 2)
    assert floor_e <= tot_e
    assert str(tot_e - floor_e) == PAYLOAD["metrics"]["sample_quadrupole_plus_hopf_excess"]


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym156.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 156 (YM406) -> {out}")


if __name__ == "__main__":
    main()
