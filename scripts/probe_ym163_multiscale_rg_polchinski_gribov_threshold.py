#!/usr/bin/env python3
"""
Authors: Qamar Munawer
Methodology: ai is being used as a tool
Epistemic Status: status: verified-finite | open_horizon_lock: STRICTLY OPEN (Hypothesis 4.1)

Probe 163 (YM413)
"""
from fractions import Fraction
import json
from pathlib import Path

PAYLOAD = {'probe_id': 'probe_ym163', 'stage': 'YM413', 'authors': 'Qamar Munawer', 'methodology': 'ai is being used as a tool', 'epistemic_status': 'status: verified-finite', 'open_horizon_lock': 'STRICTLY OPEN (Hypothesis 4.1)', 'pdf_write_deferred_per_user_directive': True, 'metrics': {'target_lake_build_jobs': 4126, 'polchinski_gribov_reserve_margin': '1/189', 'rg_geometric_series_multiplier': '4096/3471', 'residual_scale0_gribov_threshold': '1157/258048'}, 'all_assertions_passed': True}


def verify_assertions() -> None:
    reserve = Fraction(1, 3) - (Fraction(700, 3591) + Fraction(478, 3591))
    rg_mult = Fraction(1, 1) / (1 - Fraction(625, 4096))
    thresh = reserve / rg_mult
    assert reserve == Fraction(1, 189)
    assert rg_mult == Fraction(4096, 3471)
    assert thresh == Fraction(1157, 258048) and str(thresh) == PAYLOAD["metrics"]["residual_scale0_gribov_threshold"]
    assert Fraction(1, 225) < thresh < reserve
    eps0 = Fraction(1, 250)
    assert eps0 < thresh
    assert (Fraction(1178, 3591) + eps0 * rg_mult) < Fraction(1, 3)


def main() -> None:
    verify_assertions()
    out = Path("probes/probe_ym163.json")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(PAYLOAD, indent=2), encoding="utf-8")
    print(f"[PASS] Probe 163 (YM413) -> {out}")


if __name__ == "__main__":
    main()
