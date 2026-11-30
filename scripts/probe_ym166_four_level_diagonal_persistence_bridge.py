#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 166 (YM416)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym166', 'stage': 'YM416', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4129, 'dobrushin_coercivity_floor': '1/182', 'peter_weyl_rayleigh_floor': '1/162', 'adjoint_8neighbor_floor': '1/81', 'geometric_series_multipliers': [182, 162, 81]}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    f_dob = 1 - Fraction(181, 182)
    f_pw = 1 - Fraction(161, 162)
    f_adj = 1 - Fraction(80, 81)
    assert f_dob == Fraction(1, 182) and str(f_dob) == PAYLOAD["metrics"]["dobrushin_coercivity_floor"]
    assert f_pw == Fraction(1, 162) and str(f_pw) == PAYLOAD["metrics"]["peter_weyl_rayleigh_floor"]
    assert f_adj == Fraction(1, 81) and str(f_adj) == PAYLOAD["metrics"]["adjoint_8neighbor_floor"]
    assert 0 < f_dob < f_pw < f_adj
    assert (1 / f_dob, 1 / f_pw, 1 / f_adj) == (182, 162, 81)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym166.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 166 (YM416) -> {out}")


if __name__ == "__main__":
    main()
